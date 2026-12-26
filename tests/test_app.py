import json, unittest
from app.main import handle

class TestApp(unittest.TestCase):
    def test_root(self):
        s, c, b = handle("GET", "/"); self.assertEqual(s, 200)
        self.assertEqual(json.loads(b)["status"], "ok")
    def test_health_ready(self):
        for p in ("/health", "/ready"):
            s, _, b = handle("GET", p); self.assertEqual(s, 200)
    def test_metrics(self):
        handle("GET", "/health")
        s, c, b = handle("GET", "/metrics"); self.assertEqual(s, 200)
        self.assertIn("http_requests_total", b); self.assertIn("app_uptime_seconds", b)
    def test_404(self):
        s, _, _ = handle("GET", "/nope"); self.assertEqual(s, 404)
if __name__ == "__main__": unittest.main()
