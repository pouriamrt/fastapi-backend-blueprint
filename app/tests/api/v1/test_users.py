import pytest
from fastapi.testclient import TestClient
from api.main import app

client = TestClient(app)

def test_list_users():
    response = client.get("/api/v1/users")
    assert response.status_code == 200
    assert isinstance(response.json(), list)

def test_get_user_not_found():
    response = client.get("/api/v1/users/999")
    assert response.status_code == 404
