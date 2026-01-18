import pytest
from fastapi.testclient import TestClient
from api.main import app

client = TestClient(app)

def test_list_users():
    response = client.get("/api/v2/users")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
    if data:
        assert "flags" in data[0]
