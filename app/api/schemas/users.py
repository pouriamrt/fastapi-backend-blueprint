from pydantic import BaseModel
from typing import List

class UserOut(BaseModel):
    id: int
    name: str

class UserOutV2(BaseModel):
    id: int
    name: str
    flags: List[str] = []
