import httpx
import base64
import json
from typing import Optional, List

OLLAMA_URL = "http://localhost:11434"
VISION_MODEL = "llava:7b"
CHAT_MODEL = "granite4.1:30b-q3_K_S"

STYLE_CONTEXT = """
El usuario tiene un estilo baggy/casual urbano. Le gusta la ropa holgada, comoda y con onda streetwear.
Piensa en marcas como Supreme, Off-White, Carhartt, New Balance, Jordan, oversized hoodies,
cargo pants, joggers anchos, sneakers chunky. Colores neutros (negro, gris, beige, blanco) con
pops de color. El usuario esta cambiando de un estilo formal a uno mas relajado y urbano.
"""


async def _image_url_to_base64(url: str) -> str:
    async with httpx.AsyncClient() as client:
        response = await client.get(url)
        return base64.standard_b64encode(response.content).decode("utf-8")


async def _ollama_generate(model: str, prompt: str, images: Optional[List[str]] = None) -> str:
    payload = {"model": model, "prompt": prompt, "stream": False}
    if images:
        payload["images"] = images

    async with httpx.AsyncClient(timeout=120.0) as client:
        response = await client.post(f"{OLLAMA_URL}/api/generate", json=payload)
        response.raise_for_status()
        return response.json()["response"]


async def analyze_clothing_item(image_url: str, name: str, category: str) -> dict:
    image_b64 = await _image_url_to_base64(image_url)

    prompt = f"""Analiza esta prenda de ropa.
Nombre: {name}
Categoria: {category}

Contexto: El usuario tiene estilo baggy/urbano streetwear.

Responde SOLO con este JSON, sin texto extra:
{{
  "descripcion": "descripcion breve de la prenda",
  "colores_detectados": ["color1", "color2"],
  "con_que_combina": ["idea de combinacion 1", "idea 2", "idea 3"],
  "tips_estilo": "consejo especifico para estilo baggy/urbano con esta prenda"
}}"""

    raw = await _ollama_generate(VISION_MODEL, prompt, images=[image_b64])
    start = raw.find("{")
    end = raw.rfind("}") + 1
    if start == -1:
        return {
            "descripcion": f"Prenda: {name}",
            "colores_detectados": [],
            "con_que_combina": ["Combina con pantalones baggy", "Va bien con sneakers"],
            "tips_estilo": "Ponla oversized para un look mas urbano",
        }
    return json.loads(raw[start:end])


async def suggest_outfit(clothing_items: List[dict], occasion: str = "casual") -> dict:
    items_text = "\n".join(
        [f"- {item['name']} ({item['category']}) - Color: {item.get('color', 'N/A')}"
         for item in clothing_items]
    )

    prompt = f"""Eres un estilista experto en moda urbana y streetwear baggy.

{STYLE_CONTEXT}

Prendas disponibles:
{items_text}

Ocasion: {occasion}

Crea 3 outfits. Responde SOLO con este JSON:
{{
  "outfits": [
    {{
      "nombre": "nombre creativo del outfit",
      "prendas": ["nombre prenda 1", "nombre prenda 2"],
      "descripcion": "como se veria y que vibe transmite",
      "consejo": "tip para llevar este outfit con estilo baggy"
    }}
  ]
}}"""

    raw = await _ollama_generate(CHAT_MODEL, prompt)
    start = raw.find("{")
    end = raw.rfind("}") + 1
    if start == -1:
        return {"outfits": []}
    return json.loads(raw[start:end])


async def get_style_advice(user_message: str, closet_summary: str) -> str:
    prompt = f"""Eres un estilista personal experto en moda urbana streetwear y estilo baggy.
Eres amigable, directo y das consejos practicos en español.
{STYLE_CONTEXT}

El closet del usuario tiene: {closet_summary}

Pregunta del usuario: {user_message}

Responde en español, de forma concisa y con tips utiles. Maximo 3 parrafos."""

    return await _ollama_generate(CHAT_MODEL, prompt)
