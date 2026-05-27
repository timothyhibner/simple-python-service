import os

from flask import Flask, jsonify, request

from service import save_payload

app = Flask(__name__)


@app.route("/upload", methods=["POST"])
def upload():
    s3_key = save_payload(
        body=request.get_data(),
        content_type=request.content_type or "application/octet-stream",
    )
    return jsonify({"s3_key": s3_key}), 201


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))
