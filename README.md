# Payment Manager – Hybrid Robot Framework (Demo)

A small hybrid automation framework (keyword-driven, data-driven, Page Object Model) built with
**Python + Robot Framework + SeleniumLibrary + RequestsLibrary + a custom Python keyword library**.
It tests a demo "Payment Manager" banking app (ACH / WIRE / SWIFT payments) that ships in `demo_app/`.

## Folder structure

```
payment-automation-framework/
├── demo_app/app.py                  # System under test: web UI + REST API (Flask)
├── variables/env_config.py          # Environment config (local / qa / uat) -> BASE_URL, users, browser
├── resources/
│   ├── locators/locators.py         # OBJECT REPOSITORY: every element locator in one place
│   ├── common.resource              # Library imports, browser setup/teardown, shared keywords
│   ├── api_keywords.resource        # Reusable REST keywords (auth token, POST/GET payment)
│   └── pages/                       # PAGE OBJECTS (one file per screen)
│       ├── LoginPage.resource
│       ├── DashboardPage.resource
│       └── PaymentPage.resource
├── libraries/PaymentUtils.py        # CUSTOM PYTHON LIBRARY: test data + batch file validation
├── test_data/payment_negative_cases.csv   # External test data for data-driven API tests
├── tests/
│   ├── ui/login_tests.robot         # Login / logout UI tests
│   ├── ui/payment_tests.robot       # ACH, WIRE, SWIFT payment UI tests (+ template-driven negatives)
│   ├── api/payment_api_tests.robot  # REST API: auth, payloads, status codes, CSV-driven negatives
│   └── batch/batch_file_tests.robot # Batch payment file validation
├── run_tests.sh                     # Starts app, runs tests (serial or parallel with pabot)
├── Jenkinsfile                      # CI/CD pipeline: parallel run + Robot report publishing
└── requirements.txt
```

## Run it

```bash
pip3 install -r requirements.txt
./run_tests.sh                        # all 16 tests
./run_tests.sh --include smoke        # smoke only
./run_tests.sh --include api          # API only
./run_tests.sh --exclude ui           # skip browser tests
PARALLEL=1 ./run_tests.sh             # parallel with pabot
./run_tests.sh --include ui --variable HEADLESS:False --variable SPEED:0.5s   # watch it live
```

Results land in `results/` → open `report.html` (summary) and `log.html` (step-by-step detail,
screenshots on failure).

If Chrome and ChromeDriver versions don't match on your machine, either update ChromeDriver or add
`--variable DRIVER_ARGS:--disable-build-check`.

## Test coverage (16 tests)

| Suite | Tests | Covers |
|---|---|---|
| UI – Login | 2 | Valid login, data-driven invalid logins |
| UI – Payments | 4 | ACH, WIRE (approval), SWIFT, template-driven form validation |
| API | 7 | Health, create/read payments, 401 no token, 401 bad creds, 404, CSV-driven 400 errors |
| Batch | 3 | Valid ACH batch (30 records), valid SWIFT batch, corrupted trailer detected |
