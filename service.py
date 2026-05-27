import os
import threading
from datetime import datetime, timezone

import boto3

_s3 = boto3.client("s3", region_name=os.environ.get("AWS_REGION", "us-east-1"))

_counter = 0
_lock = threading.Lock()


def _next_index() -> int:
    global _counter
    with _lock:
        idx = _counter
        _counter += 1
        return idx


def save_payload(body: bytes, content_type: str) -> str:
    """Write body to S3 and return the key."""
    bucket = os.environ["S3_BUCKET"]
    now = datetime.now(timezone.utc)
    key = (
        f"simple-service/{now.strftime('%Y-%m-%d')}"
        f"/{now.strftime('%H-%M-%S')}"
        f"/{_next_index()}/payload"
    )
    _s3.put_object(Bucket=bucket, Key=key, Body=body, ContentType=content_type)
    return key
