"""Small health and status service used to exercise the build and deploy pipeline."""

import os
import time

from fastapi import FastAPI
from pydantic import BaseModel

STARTED_AT = time.monotonic()


class Health(BaseModel):
    status: str


class Status(BaseModel):
    service: str
    version: str
    environment: str
    uptime_seconds: float


app = FastAPI(title="Status Service", version=os.getenv("APP_VERSION", "dev"))


@app.get("/healthz", tags=["health"])
def healthz() -> Health:
    """Report that the process is up. Used by Docker and Container Apps probes."""
    return Health(status="ok")


@app.get("/status", tags=["status"])
def status() -> Status:
    """Report which build is running, where, and for how long."""
    return Status(
        service=os.getenv("APP_NAME", "status-service"),
        version=app.version,
        environment=os.getenv("APP_ENVIRONMENT", "local"),
        uptime_seconds=round(time.monotonic() - STARTED_AT, 3),
    )
