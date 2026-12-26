"""Flask app with stdlib fallback so it runs/tests with zero dependencies.

Endpoints: /  /health  /ready  /metrics (Prometheus text exposition)
Metrics are hand-rolled (counter + latency summary) to avoid extra deps.
"""
import json, os, time
from collections import Counter

START = time.time()
REQUESTS = Counter()
LATENCY = {"count": 0, "sum": 0.0}

def handle(method, path):
    """Pure handler: returns (status, content_type, body). Unit-testable."""
    t0 = time.time()
    if path == "/":
        status, body = 200, {"service": "production-devsecops-platform",
                             "version": os.getenv("APP_VERSION", "1.0.0"), "status": "ok"}
        ctype = "application/json"
    elif path == "/health":
        status, body, ctype = 200, {"status": "healthy"}, "application/json"
    elif path == "/ready":
        status, body, ctype = 200, {"status": "ready"}, "application/json"
    elif path == "/metrics":
        lines = ["# HELP http_requests_total Total HTTP requests",
                 "# TYPE http_requests_total counter"]
        for (m, p, s), n in sorted(REQUESTS.items()):
            lines.append(f'http_requests_total{{method="{m}",path="{p}",status="{s}"}} {n}')
        lines += ["# HELP http_request_duration_seconds_sum Sum of request durations",
                  "# TYPE http_request_duration_seconds_sum gauge",
                  f"http_request_duration_seconds_sum {LATENCY['sum']:.6f}",
                  "# HELP app_uptime_seconds Seconds since start",
                  "# TYPE app_uptime_seconds gauge",
                  f"app_uptime_seconds {time.time()-START:.3f}"]
        status, body, ctype = 200, "\n".join(lines) + "\n", "text/plain; version=0.0.4"
    else:
        status, body, ctype = 404, {"error": "not found", "path": path}, "application/json"
    REQUESTS[(method, path, status)] += 1
    LATENCY["count"] += 1; LATENCY["sum"] += time.time() - t0
    return status, ctype, body if isinstance(body, str) else json.dumps(body)

try:  # Flask when available (Docker / pip install)
    from flask import Flask, Response, request
    app = Flask(__name__)
    @app.route("/", defaults={"path": ""}, methods=["GET", "POST"])
    @app.route("/<path:path>", methods=["GET", "POST"])
    def _all(path):
        status, ctype, body = handle(request.method, "/" + path if path else "/")
        return Response(body, status=status, content_type=ctype)
except ImportError:  # stdlib fallback: python3 -m app.main
    app = None

def main():
    port = int(os.getenv("PORT", "8080"))
    if app is not None:
        app.run(host="0.0.0.0", port=port); return
    from http.server import BaseHTTPRequestHandler, HTTPServer
    class H(BaseHTTPRequestHandler):
        def do_GET(self):
            status, ctype, body = handle("GET", self.path.split("?")[0])
            data = body.encode()
            self.send_response(status); self.send_header("Content-Type", ctype)
            self.send_header("Content-Length", str(len(data))); self.end_headers()
            self.wfile.write(data)
        def log_message(self, *a): pass
    print(f"listening on 0.0.0.0:{port} (stdlib fallback)")
    HTTPServer(("0.0.0.0", port), H).serve_forever()

if __name__ == "__main__":
    main()
