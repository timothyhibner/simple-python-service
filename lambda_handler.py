import base64
import json

from service import save_payload


def handler(event: dict, context) -> dict:
    """AWS Lambda entry point — API Gateway proxy integration."""
    body_raw = event.get("body") or ""
    if event.get("isBase64Encoded"):
        body = base64.b64decode(body_raw)
    else:
        body = body_raw.encode() if isinstance(body_raw, str) else body_raw

    headers = {k.lower(): v for k, v in (event.get("headers") or {}).items()}
    content_type = headers.get("content-type", "application/octet-stream")

    s3_key = save_payload(body=body, content_type=content_type)

    return {
        "statusCode": 201,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"s3_key": s3_key}),
    }
