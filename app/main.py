from fastapi import FastAPI, HTTPException
from app.models import TodoItem, TodoCreate
from typing import List
import uuid

app = FastAPI(title="Todo API", version="1.0.0")

# In-memory "database"
todos_db = []

@app.get("/")
def read_root():
    return {"message": "Todo API", "status": "healthy", "version": "1.0.0"}

@app.get("/health")
def health_check():
    return {"status": "healthy", "timestamp": "2024-01-01T00:00:00Z"}

@app.get("/todos", response_model=List[TodoItem])
def get_todos():
    return todos_db

@app.get("/todos/{todo_id}", response_model=TodoItem)
def get_todo(todo_id: str):
    for todo in todos_db:
        if todo["id"] == todo_id:
            return todo
    raise HTTPException(status_code=404, detail="Todo not found")

@app.post("/todos", response_model=TodoItem, status_code=201)
def create_todo(todo: TodoCreate):
    new_todo = {
        "id": str(uuid.uuid4()),
        "title": todo.title,
        "description": todo.description,
        "completed": False
    }
    todos_db.append(new_todo)
    return new_todo

@app.delete("/todos/{todo_id}")
def delete_todo(todo_id: str):
    for i, todo in enumerate(todos_db):
        if todo["id"] == todo_id:
            deleted_todo = todos_db.pop(i)
            return {"message": "Todo deleted", "todo": deleted_todo}
    raise HTTPException(status_code=404, detail="Todo not found")
