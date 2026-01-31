from pydantic import BaseModel
from typing import Optional

class TodoCreate(BaseModel):
    title: str
    description: Optional[str] = None

class TodoItem(TodoCreate):
    id: str
    completed: bool = False
