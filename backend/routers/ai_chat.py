from fastapi import APIRouter, HTTPException, Header
from pydantic import BaseModel
from database import get_supabase
from services import ai_service

router = APIRouter(prefix="/ai", tags=["ai"])


class ChatMessage(BaseModel):
    message: str


def _get_user_id(authorization: str) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Token requerido")
    token = authorization.split(" ")[1]
    supabase = get_supabase()
    user = supabase.auth.get_user(token)
    if not user or not user.user:
        raise HTTPException(status_code=401, detail="Token invalido")
    return user.user.id


@router.post("/chat")
async def chat_with_stylist(body: ChatMessage, authorization: str = Header(...)):
    """Chat libre con el estilista IA."""
    user_id = _get_user_id(authorization)
    supabase = get_supabase()

    clothing_result = supabase.table("clothing").select("name, category, color").eq("user_id", user_id).execute()
    closet_summary = ", ".join(
        [f"{item['name']} ({item['category']})" for item in clothing_result.data[:10]]
    ) if clothing_result.data else "closet vacio"

    response = await ai_service.get_style_advice(body.message, closet_summary)
    return {"response": response}


@router.get("/analyze/{clothing_id}")
async def analyze_item(clothing_id: str, authorization: str = Header(...)):
    """Analiza una prenda especifica con IA."""
    user_id = _get_user_id(authorization)
    supabase = get_supabase()

    result = supabase.table("clothing").select("*").eq("id", clothing_id).eq("user_id", user_id).execute()
    if not result.data:
        raise HTTPException(status_code=404, detail="Prenda no encontrada")

    item = result.data[0]
    analysis = await ai_service.analyze_clothing_item(item["image_url"], item["name"], item["category"])
    return analysis
