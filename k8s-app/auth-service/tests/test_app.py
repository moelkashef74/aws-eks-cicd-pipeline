import unittest
from unittest.mock import patch

from app import app


class AuthApiTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_signup_rejects_short_username(self):
        response = self.client.post(
            "/api/auth/signup",
            json={"username": "ab", "password": "valid-password"},
        )

        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json["message"], "Username must be at least 3 characters.")

    def test_signup_rejects_short_password(self):
        response = self.client.post(
            "/api/auth/signup",
            json={"username": "valid-user", "password": "short"},
        )

        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json["message"], "Password must be at least 8 characters.")

    @patch("app.ensure_database_ready")
    def test_health_reports_ready_database(self, ensure_database_ready):
        response = self.client.get("/health")

        ensure_database_ready.assert_called_once_with()
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, {"status": "UP", "database": "connected"})


if __name__ == "__main__":
    unittest.main()
