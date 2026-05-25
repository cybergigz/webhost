import platform
import socket
import os
import sys
from datetime import datetime, timezone
from flask import Flask
import requests

API_URL = os.getenv("API_URL", "http://postgrest:3000")

app = Flask(__name__)


@app.route("/")
def index():
    return """
    <html>
    <head><title>Python / Flask</title></head>
    <body style="font-family:sans-serif;text-align:center;padding:60px">
        <h1>Python Flask App</h1>
        <p>Running on port <strong>8001</strong></p>
        <p>
          <a href="/status">View System Status</a> |
          <a href="/items">Items (via PostgREST)</a>
        </p>
    </body>
    </html>
    """


@app.route("/status")
def status():
    info = {
        "service": "Python Flask",
        "port": 8001,
        "python_version": sys.version,
        "platform": platform.platform(),
        "hostname": socket.gethostname(),
        "cpu_count": os.cpu_count(),
        "api_url": API_URL,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "environment": dict(os.environ),
    }
    return f"""
    <!DOCTYPE html>
    <html>
    <head>
      <title>Python Status</title>
      <style>
        body {{ font-family: sans-serif; padding: 40px; background: #f0f4f8; }}
        h1 {{ color: #3776ab; }}
        table {{ border-collapse: collapse; width: 100%; max-width: 800px; background: white; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }}
        th, td {{ padding: 12px 16px; text-align: left; border-bottom: 1px solid #e2e8f0; }}
        th {{ background: #3776ab; color: white; width: 200px; }}
        tr:last-child td {{ border-bottom: none; }}
        .env-block {{ background: #1e1e1e; color: #d4d4d4; padding: 16px; border-radius: 8px; font-size: 13px; max-height: 300px; overflow-y: auto; white-space: pre-wrap; word-break: break-all; margin-top: 24px; max-width: 800px; }}
        a {{ color: #3776ab; }}
      </style>
    </head>
    <body>
      <h1>🐍 Python Flask — System Status</h1>
      <table>
        <tr><th>Service</th><td>{info['service']}</td></tr>
        <tr><th>Port</th><td>{info['port']}</td></tr>
        <tr><th>Python Version</th><td>{info['python_version']}</td></tr>
        <tr><th>Platform</th><td>{info['platform']}</td></tr>
        <tr><th>Hostname</th><td>{info['hostname']}</td></tr>
        <tr><th>CPU Count</th><td>{info['cpu_count']}</td></tr>
        <tr><th>API URL</th><td>{info['api_url']}</td></tr>
        <tr><th>Timestamp (UTC)</th><td>{info['timestamp']}</td></tr>
      </table>
      <h2>Environment Variables</h2>
      <div class="env-block">{chr(10).join(f"{k}={v}" for k, v in sorted(info['environment'].items()))}</div>
      <p><a href="/">← Back</a></p>
    </body>
    </html>
    """


@app.route("/items")
def items():
    try:
        r = requests.get(f"{API_URL}/items", timeout=5)
        r.raise_for_status()
        rows = r.json()
        status_label = "ok"
        error = None
    except Exception as e:
        rows = []
        status_label = "error"
        error = str(e)

    rows_html = "".join(
        f"<tr><td>{x.get('id')}</td><td>{x.get('name')}</td>"
        f"<td>{x.get('description') or ''}</td><td>{x.get('price')}</td>"
        f"<td>{x.get('created_at')}</td></tr>"
        for x in rows
    )

    err_block = (
        f'<p style="color:red"><strong>Error:</strong> {error}</p>' if error else ""
    )

    return f"""
    <!DOCTYPE html>
    <html>
    <head>
      <title>Python — Items</title>
      <style>
        body {{ font-family: sans-serif; padding: 40px; background: #f0f4f8; }}
        h1 {{ color: #3776ab; }}
        table {{ border-collapse: collapse; width: 100%; max-width: 900px; background: white; border-radius: 8px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }}
        th, td {{ padding: 10px 14px; text-align: left; border-bottom: 1px solid #e2e8f0; }}
        th {{ background: #3776ab; color: white; }}
        tr:last-child td {{ border-bottom: none; }}
        a {{ color: #3776ab; }}
      </style>
    </head>
    <body>
      <h1>🐍 Python — Items (status: {status_label})</h1>
      <p>Source: <code>{API_URL}/items</code></p>
      {err_block}
      <table>
        <thead><tr><th>ID</th><th>Name</th><th>Description</th><th>Price</th><th>Created</th></tr></thead>
        <tbody>{rows_html or '<tr><td colspan="5">No data</td></tr>'}</tbody>
      </table>
      <p><a href="/">← Back</a></p>
    </body>
    </html>
    """


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
