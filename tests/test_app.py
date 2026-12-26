import pytest
from app import app, notes


@pytest.fixture
def client():
    notes.clear()
    import app as app_module
    app_module.next_id = 1

    app.config["TESTING"] = True

    with app.test_client() as client:
        yield client

    notes.clear()
    app_module.next_id = 1


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json == {"status": "ok"}


def test_get_notes(client):
    response = client.get("/notes")
    assert response.status_code == 200
    assert response.json == []


def test_create_note(client):
    response = client.post("/notes", json={"text": "Learning CI/CD"})
    assert response.status_code == 201
    assert response.json["text"] == "Learning CI/CD"


def test_delete_note(client):
    created = client.post("/notes", json={"text": "Test note"})
    note_id = created.json["id"]

    response = client.delete(f"/notes/{note_id}")

    assert response.status_code == 200
    assert response.json == {"message": "Note deleted successfully"}


def test_create_empty_note(client):
    response = client.post("/notes", json={"text": ""})
    assert response.status_code == 400
    assert response.json == {"error": "text is required"}
