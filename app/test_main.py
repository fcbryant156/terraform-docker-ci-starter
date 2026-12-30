import pytest
from fastapi.testclient import TestClient

from app.main import app


@pytest.fixture
def client():
    with TestClient(app) as test_client:
        yield test_client


def test_healthz_reports_ok(client):
    response = client.get("/healthz")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_status_uses_defaults(client, monkeypatch):
    monkeypatch.delenv("APP_NAME", raising=False)
    monkeypatch.delenv("APP_ENVIRONMENT", raising=False)

    response = client.get("/status")

    assert response.status_code == 200
    body = response.json()
    assert body["service"] == "status-service"
    assert body["environment"] == "local"
    assert body["version"] == app.version
    assert body["uptime_seconds"] >= 0


def test_status_reads_environment(client, monkeypatch):
    monkeypatch.setenv("APP_NAME", "billing")
    monkeypatch.setenv("APP_ENVIRONMENT", "staging")

    body = client.get("/status").json()

    assert body["service"] == "billing"
    assert body["environment"] == "staging"


def test_unknown_path_returns_404(client):
    assert client.get("/missing").status_code == 404
