import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_health_check():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"

def test_create_todo():
    todo_data = {"title": "Test Todo", "description": "Test Description"}
    response = client.post("/todos", json=todo_data)
    assert response.status_code == 201
    data = response.json()
    assert data["title"] == todo_data["title"]
    assert "id" in data
    return data["id"]

def test_get_todos():
    response = client.get("/todos")
    assert response.status_code == 200
    assert isinstance(response.json(), list)

def test_get_single_todo():
    # First create a todo
    todo_data = {"title": "Single Todo Test"}
    create_response = client.post("/todos", json=todo_data)
    todo_id = create_response.json()["id"]
    
    # Then retrieve it
    response = client.get(f"/todos/{todo_id}")
    assert response.status_code == 200
    assert response.json()["id"] == todo_id

def test_delete_todo():
    # Create then delete
    todo_data = {"title": "To Delete"}
    create_response = client.post("/todos", json=todo_data)
    todo_id = create_response.json()["id"]
    
    delete_response = client.delete(f"/todos/{todo_id}")
    assert delete_response.status_code == 200
    
    # Verify it's gone
    get_response = client.get(f"/todos/{todo_id}")
    assert get_response.status_code == 404
