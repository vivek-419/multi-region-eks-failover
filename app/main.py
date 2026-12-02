import os
from functools import lru_cache

import boto3
from botocore.config import Config
from botocore.exceptions import BotoCoreError, ClientError
from fastapi import FastAPI, HTTPException, Response, status
from pydantic import BaseModel, Field

app = FastAPI(title="Multi-Region Failover API", version="1.0.1")


class ItemIn(BaseModel):
    """Request payload for creating or updating an item."""

    id: str = Field(..., min_length=1, max_length=128)
    value: str = Field(..., min_length=1, max_length=4096)


def get_region() -> str:
    """Return the configured deployment region without relying on AWS_REGION."""
    return os.environ.get("REGION", "local")


def get_table_name() -> str:
    """Return the configured DynamoDB table name."""
    return os.environ.get("TABLE_NAME", "failover-items")


@lru_cache(maxsize=1)
def get_dynamodb_table():
    """Create and cache a single thread-safe DynamoDB Table resource."""
    endpoint_url = os.environ.get("DYNAMODB_ENDPOINT") or None
    boto_config = Config(
        connect_timeout=2,
        read_timeout=2,
        retries={"max_attempts": 1},
    )
    dynamodb = boto3.resource(
        "dynamodb",
        region_name=get_region(),
        endpoint_url=endpoint_url,
        config=boto_config,
    )
    return dynamodb.Table(get_table_name())


@app.get("/healthz")
def healthz() -> dict[str, str]:
    """Shallow liveness/readiness check used by the ALB target group."""
    return {"status": "ok"}


@app.get("/health")
def health(response: Response) -> dict[str, str]:
    """Deep dependency check used by Route 53 health checks to trigger failover."""
    try:
        get_dynamodb_table().get_item(Key={"id": "__healthcheck__"})
        return {"status": "healthy", "region": get_region()}
    except (ClientError, BotoCoreError) as exc:
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE
        return {"status": "unhealthy", "region": get_region(), "detail": str(exc)}


@app.get("/region")
def region() -> dict[str, str]:
    """Return the active region name from the REGION environment variable."""
    return {"region": get_region()}


@app.post("/items", status_code=status.HTTP_201_CREATED)
def create_item(item: ItemIn) -> dict[str, str]:
    """Write an item to DynamoDB tagged with the region that handled the write."""
    record = {
        "id": item.id,
        "value": item.value,
        "written_in": get_region(),
    }
    try:
        get_dynamodb_table().put_item(Item=record)
    except (ClientError, BotoCoreError) as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"DynamoDB write failed: {exc}",
        ) from exc
    return record


@app.get("/items/{item_id}")
def get_item(item_id: str) -> dict[str, str]:
    """Read an item by ID from DynamoDB."""
    try:
        result = get_dynamodb_table().get_item(Key={"id": item_id})
    except (ClientError, BotoCoreError) as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"DynamoDB read failed: {exc}",
        ) from exc

    item = result.get("Item")
    if not item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Item '{item_id}' not found",
        )
    return item



print("Changes")