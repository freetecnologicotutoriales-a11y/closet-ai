from fastapi import APIRouter, HTTPException, Header
from typing import List
from database import get_supabase
from models.outfit import OutfitCreate, OutfitResponse
from services import ai_service
import uuid

router = APIRouter(prefix="/outfits", tags=["outfits"])


def _get_user_id(authorization: str) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Token requerido")
    token = authorization.split(" ")[1]
    supabase = get_supabase()
    user = supabase.auth.get_user(token)
    if not user or not user.user:
        raise HTTPException(status_code=401, detail="Token invalido")
    return user.user.id


@router.post("/", response_model=OutfitResponse)
async def create_outfit(outfit: OutfitCreate, authorization: str = Header(...)):
    user_id = _get_user_id(authorization)
    supabase = get_supabase()

    data = {
        "id": str(uuid.uuid4()),
        "user_id": user_id,
        "name": outfit.name,
        "clothing_ids": outfit.clothing_ids,
        "notes": outfit.notes,
    }
    result = supabase.table("outfits").insert(data).execute()
    return OutfitResponse(**result.data[0])


@router.get("/", response_model=List[OutfitResponse])
async def get_outfits(authorization: str = Header(...)):
    user_id = _get_user_id(authorization)
    supabase = get_supabase()
    result = supabase.table("outfits").select("*").eq("user_id", user_id).order("created_at", desc=True).execute()
    return [OutfitResponse(**item) for item in result.data]


@router.get("/suggest")
async def suggest_outfits(occasion: str = "casual", authorization: str = Header(...)):
    user_id = _get_user_id(authorization)
    supabase = get_supabase()

    clothing_result = supabase.table("clothing").select("name, category, color").eq("user_id", user_id).execute()
    if not clothing_result.data:
        raise HTTPException(status_code=400, detail="Tu closet esta vacio, sube prendas primero")

    return await ai_service.suggest_outfit(clothing_result.data, occasion)


@router.delete("/{outfit_id}")
async def delete_outfit(outfit_id: str, authorization: str = Header(...)):
    user_id = _get_user_id(authorization)
    supabase = get_supabase()
    supabase.table("outfits").delete().eq("id", outfit_id).eq("user_id", user_id).execute()
    return {"message": "Outfit eliminado"}
