from fastapi import APIRouter, UploadFile, File, Form, HTTPException, Header
from typing import Optional, List
import uuid
from database import get_supabase
from models.clothing import ClothingResponse, ClothingCategory
from services import ai_service

router = APIRouter(prefix="/clothing", tags=["clothing"])


def _get_user_id(authorization: str) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Token requerido")
    token = authorization.split(" ")[1]
    supabase = get_supabase()
    user = supabase.auth.get_user(token)
    if not user or not user.user:
        raise HTTPException(status_code=401, detail="Token invalido")
    return user.user.id


@router.post("/", response_model=ClothingResponse)
async def add_clothing(
    name: str = Form(...),
    category: ClothingCategory = Form(...),
    color: Optional[str] = Form(None),
    brand: Optional[str] = Form(None),
    image: UploadFile = File(...),
    authorization: str = Header(...),
):
    user_id = _get_user_id(authorization)
    supabase = get_supabase()

    file_ext = image.filename.split(".")[-1] if image.filename else "jpg"
    file_path = f"{user_id}/{uuid.uuid4()}.{file_ext}"
    image_bytes = await image.read()

    supabase.storage.from_("clothing-images").upload(
        file_path,
        image_bytes,
        {"content-type": image.content_type or "image/jpeg"},
    )

    public_url = supabase.storage.from_("clothing-images").get_public_url(file_path)

    clothing_id = str(uuid.uuid4())
    data = {
        "id": clothing_id,
        "user_id": user_id,
        "name": name,
        "category": category.value,
        "color": color,
        "brand": brand,
        "tags": [],
        "image_url": public_url,
    }
    result = supabase.table("clothing").insert(data).execute()
    item = result.data[0]

    try:
        ai_data = await ai_service.analyze_clothing_item(public_url, name, category.value)
        supabase.table("clothing").update(
            {"tags": ai_data.get("con_que_combina", []),
             "color": ai_data.get("colores_detectados", [color])[0] if ai_data.get("colores_detectados") else color}
        ).eq("id", clothing_id).execute()
        item["tags"] = ai_data.get("con_que_combina", [])
    except Exception:
        pass

    return ClothingResponse(**item)


@router.get("/", response_model=List[ClothingResponse])
async def get_closet(authorization: str = Header(...)):
    user_id = _get_user_id(authorization)
    supabase = get_supabase()
    result = supabase.table("clothing").select("*").eq("user_id", user_id).order("created_at", desc=True).execute()
    return [ClothingResponse(**item) for item in result.data]


@router.delete("/{clothing_id}")
async def delete_clothing(clothing_id: str, authorization: str = Header(...)):
    user_id = _get_user_id(authorization)
    supabase = get_supabase()
    supabase.table("clothing").delete().eq("id", clothing_id).eq("user_id", user_id).execute()
    return {"message": "Prenda eliminada"}
