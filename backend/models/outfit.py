from pydantic import BaseModel
from typing import Optional, List


class OutfitCreate(BaseModel):
    name: str
    clothing_ids: List[str]
    notes: Optional[str] = None


class OutfitResponse(BaseModel):
    id: str
    user_id: str
    name: str
    clothing_ids: List[str]
    notes: Optional[str]
    created_at: str
