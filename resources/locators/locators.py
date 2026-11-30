"""
OBJECT REPOSITORY
-----------------
Every screen element the tests touch is stored here, ONE time, by page.
If a developer changes an element ID, you fix it here and every test keeps working.
(Same idea as a UFT Object Repository or Tosca Modules.)
"""

# Login page
LOGIN_USERNAME = "id:username"
LOGIN_PASSWORD = "id:password"
LOGIN_BUTTON = "id:login-btn"
LOGIN_ERROR = "id:login-error"

# Dashboard page
DASHBOARD_WELCOME = "id:welcome-msg"
DASHBOARD_NEW_PAYMENT = "id:new-payment-link"
DASHBOARD_LOGOUT = "id:logout-link"

# Create Payment page
PAYMENT_TYPE = "id:payment-type"
PAYMENT_AMOUNT = "id:amount"
PAYMENT_BENEFICIARY = "id:beneficiary"
PAYMENT_ROUTING = "id:routing-number"
PAYMENT_SWIFT = "id:swift-code"
PAYMENT_SUBMIT = "id:submit-payment"
PAYMENT_FORM_ERROR = "id:form-error"

# Confirmation page
CONFIRM_MESSAGE = "id:confirm-msg"
CONFIRM_PAYMENT_ID = "id:payment-id"
CONFIRM_STATUS = "id:payment-status"

# Common
PAGE_TITLE = "id:page-title"
