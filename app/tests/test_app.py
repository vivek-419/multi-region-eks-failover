from unittest.mock import MagicMock

import pytest
from botocore.exceptions import ClientError
from fastapi.testclient import TestClient

import main


@pytest.fixture(autouse=True)
def reset_env_and_cache(monkeypatch):
    """Ensure clean environment variables and cached DynamoDB client per test."""
    monkeypatch.setenv("REGION", "us-east-1")
    monkeypatch.setenv("TABLE_NAME", "test-table")
    if hasattr(main.get_dynamodb_table, "cache_clear"):
        main.get_dynamodb_table.cache_clear()
    yield
    if hasattr(main.get_dynamodb_table, "cache_clear"):
        main.get_dynamodb_table.cache_clear()


@pytest.fixture
def client():
    return TestClient(main.app)


def test_healthz_returns_200(client):
    res = client.get("/healthz")
    assert res.status_code == 200
    assert res.json() == {"status": "ok"}


def test_region_returns_configured_region(client, monkeypatch):
    monkeypatch.setenv("REGION", "us-east-2")
    res = client.get("/region")
    assert res.status_code == 200
    assert res.json() == {"region": "us-east-2"}


def test_health_returns_200_when_dynamodb_ok(client, monkeypatch):
    mock_table = MagicMock()
    mock_table.get_item.return_value = {}
    monkeypatch.setattr(main, "get_dynamodb_table", lambda: mock_table)

    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["status"] == "healthy"
    assert res.json()["region"] == "us-east-1"


def test_health_returns_503_when_dynamodb_fails(client, monkeypatch):
    mock_table = MagicMock()
    mock_table.get_item.side_effect = ClientError(
        {"Error": {"Code": "ResourceNotFoundException", "Message": "Table missing"}},
        "GetItem",
    )
    monkeypatch.setattr(main, "get_dynamodb_table", lambda: mock_table)

    res = client.get("/health")
    assert res.status_code == 503
    assert res.json()["status"] == "unhealthy"


def test_create_and_get_item(client, monkeypatch):
    mock_table = MagicMock()
    mock_table.get_item.return_value = {
        "Item": {"id": "item-1", "value": "hello", "written_in": "us-east-1"}
    }
    monkeypatch.setattr(main, "get_dynamodb_table", lambda: mock_table)

    post_res = client.post("/items", json={"id": "item-1", "value": "hello"})
    assert post_res.status_code == 201
    assert post_res.json() == {
        "id": "item-1",
        "value": "hello",
        "written_in": "us-east-1",
    }
    mock_table.put_item.assert_called_once_with(
        Item={"id": "item-1", "value": "hello", "written_in": "us-east-1"}
    )

    get_res = client.get("/items/item-1")
    assert get_res.status_code == 200
    assert get_res.json()["value"] == "hello"


def test_get_missing_item_returns_404(client, monkeypatch):
    mock_table = MagicMock()
    mock_table.get_item.return_value = {}
    monkeypatch.setattr(main, "get_dynamodb_table", lambda: mock_table)

    res = client.get("/items/does-not-exist")
    assert res.status_code == 404
