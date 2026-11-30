"""
Demo "Payment Manager" application used as the system under test.

It imitates a small wholesale-banking payment app:
  * Web UI  : login page -> dashboard -> create payment (ACH / WIRE / SWIFT) -> confirmation
  * REST API: /api/auth/token, /api/payments (POST, GET), /api/payments/<id> (GET)

Run:  python demo_app/app.py      (listens on http://127.0.0.1:5050)
"""
import itertools
import uuid

from flask import Flask, jsonify, redirect, render_template_string, request, session, url_for

app = Flask(__name__)
app.secret_key = "demo-secret"

USERS = {"qa_user": "Passw0rd!"}
TOKENS = set()
PAYMENTS = {}
_ids = itertools.count(1001)

RULES = {
    "ACH": {"max": 25000.00, "needs_swift": False},
    "WIRE": {"max": 1000000.00, "needs_swift": False},
    "SWIFT": {"max": 5000000.00, "needs_swift": True},
}


def validate_payment(data):
    """Business rules shared by the UI and the API. Returns an error string or None."""
    ptype = str(data.get("payment_type", "")).upper()
    if ptype not in RULES:
        return "Invalid payment type"
    try:
        amount = float(data.get("amount", ""))
    except (TypeError, ValueError):
        return "Amount must be a number"
    if amount <= 0:
        return "Amount must be greater than zero"
    if amount > RULES[ptype]["max"]:
        return f"Amount exceeds {ptype} limit"
    routing = str(data.get("routing_number", ""))
    if ptype in ("ACH", "WIRE") and (len(routing) != 9 or not routing.isdigit()):
        return "Routing number must be 9 digits"
    if RULES[ptype]["needs_swift"]:
        swift = str(data.get("swift_code", ""))
        if len(swift) not in (8, 11) or not swift.isalnum():
            return "SWIFT code must be 8 or 11 characters"
    if not str(data.get("beneficiary", "")).strip():
        return "Beneficiary is required"
    return None


def save_payment(data):
    pid = f"PMT{next(_ids)}"
    PAYMENTS[pid] = {
        "payment_id": pid,
        "payment_type": data["payment_type"].upper(),
        "amount": round(float(data["amount"]), 2),
        "beneficiary": data["beneficiary"],
        "routing_number": data.get("routing_number", ""),
        "swift_code": data.get("swift_code", ""),
        "status": "PENDING_APPROVAL" if float(data["amount"]) >= 10000 else "SUBMITTED",
    }
    return PAYMENTS[pid]


# ----------------------------------------------------------------------------- Web UI
PAGE = """<!doctype html><html><head><title>{{ title }}</title></head><body>
<h1 id="page-title">{{ title }}</h1>{{ body|safe }}</body></html>"""


@app.route("/", methods=["GET", "POST"])
def login():
    error = ""
    if request.method == "POST":
        if USERS.get(request.form.get("username")) == request.form.get("password"):
            session["user"] = request.form["username"]
            return redirect(url_for("dashboard"))
        error = '<p id="login-error" style="color:red">Invalid username or password</p>'
    body = f"""{error}<form method="post">
      <input id="username" name="username" placeholder="Username">
      <input id="password" name="password" type="password" placeholder="Password">
      <button id="login-btn" type="submit">Log In</button></form>"""
    return render_template_string(PAGE, title="Payment Manager Login", body=body)


@app.route("/dashboard")
def dashboard():
    if "user" not in session:
        return redirect(url_for("login"))
    body = f"""<p id="welcome-msg">Welcome, {session['user']}</p>
      <a id="new-payment-link" href="/payments/new">Create Payment</a>
      <a id="logout-link" href="/logout">Log Out</a>"""
    return render_template_string(PAGE, title="Dashboard", body=body)


@app.route("/payments/new", methods=["GET", "POST"])
def new_payment():
    if "user" not in session:
        return redirect(url_for("login"))
    error = ""
    if request.method == "POST":
        err = validate_payment(request.form)
        if not err:
            p = save_payment(request.form)
            body = f"""<p id="confirm-msg">Payment created successfully</p>
              <p>Payment ID: <span id="payment-id">{p['payment_id']}</span></p>
              <p>Status: <span id="payment-status">{p['status']}</span></p>
              <a id="back-dashboard" href="/dashboard">Back to Dashboard</a>"""
            return render_template_string(PAGE, title="Payment Confirmation", body=body)
        error = f'<p id="form-error" style="color:red">{err}</p>'
    body = f"""{error}<form method="post">
      <select id="payment-type" name="payment_type">
        <option value="ACH">ACH</option><option value="WIRE">WIRE</option><option value="SWIFT">SWIFT</option>
      </select>
      <input id="amount" name="amount" placeholder="Amount">
      <input id="beneficiary" name="beneficiary" placeholder="Beneficiary name">
      <input id="routing-number" name="routing_number" placeholder="Routing number">
      <input id="swift-code" name="swift_code" placeholder="SWIFT code">
      <button id="submit-payment" type="submit">Submit Payment</button></form>"""
    return render_template_string(PAGE, title="Create Payment", body=body)


@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))


# ----------------------------------------------------------------------------- REST API
def _authorized():
    header = request.headers.get("Authorization", "")
    return header.startswith("Bearer ") and header.split(" ", 1)[1] in TOKENS


@app.post("/api/auth/token")
def get_token():
    body = request.get_json(silent=True) or {}
    if USERS.get(body.get("username")) != body.get("password"):
        return jsonify(error="Invalid credentials"), 401
    token = uuid.uuid4().hex
    TOKENS.add(token)
    return jsonify(access_token=token, token_type="Bearer"), 200


@app.post("/api/payments")
def api_create_payment():
    if not _authorized():
        return jsonify(error="Unauthorized"), 401
    body = request.get_json(silent=True) or {}
    err = validate_payment(body)
    if err:
        return jsonify(error=err), 400
    return jsonify(save_payment(body)), 201


@app.get("/api/payments/<pid>")
def api_get_payment(pid):
    if not _authorized():
        return jsonify(error="Unauthorized"), 401
    if pid not in PAYMENTS:
        return jsonify(error="Payment not found"), 404
    return jsonify(PAYMENTS[pid]), 200


@app.get("/api/health")
def health():
    return jsonify(status="UP"), 200


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5050)
