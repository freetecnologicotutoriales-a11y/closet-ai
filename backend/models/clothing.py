from pydantic import BaseModel
from typing import Optional, List
from enum import Enum


class ClothingCategory(str, Enum):
    top = "top"
    bottom = "bottom"
    shoes = "shoes"
    outerwear = "outerwear"
    accessory = "accessory"
    dress = "dress"


class ClothingCreate(BaseModel):
    name: str
    category: ClothingCategory
    color: Optional[str] = None
    brand: Optional[str] = None
    tags: Optional[List[str]] = []


class ClothingResponse(BaseModel):
    id: str
    user_id: str
    name: str
    category: str
    color: Optional[str]
    brand: Optional[str]
    tags: List[str]
    image_url: str
    created_at: str
