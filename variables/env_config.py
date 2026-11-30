"""
Environment variable file (shared across all suites).

Switch environments from the command line, e.g.:
    robot --variable ENV:qa tests/
"""
ENVIRONMENTS = {
    "local": {"base_url": "http://127.0.0.1:5050"},
    "qa": {"base_url": "https://qa.paymentmanager.example.com"},
    "uat": {"base_url": "https://uat.paymentmanager.example.com"},
}


def get_variables(env="local"):
    cfg = ENVIRONMENTS[env]
    return {
        "ENV": env,
        "BASE_URL": cfg["base_url"],
        "API_URL": cfg["base_url"] + "/api",
        "BROWSER": "headlesschrome",
        "TIMEOUT": "10s",
        "VALID_USER": "qa_user",
        "VALID_PASSWORD": "Passw0rd!",
    }
