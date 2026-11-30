*** Settings ***
Documentation     UI functional and regression tests for creating ACH, WIRE and SWIFT payments.
Resource          ../../resources/pages/LoginPage.resource
Resource          ../../resources/pages/DashboardPage.resource
Resource          ../../resources/pages/PaymentPage.resource
Suite Setup       Run Keywords    Open Payment Manager    AND    Login As Valid User
Suite Teardown    Close All Test Browsers
Test Setup        Go To    ${BASE_URL}/payments/new
Test Tags         ui    payments


*** Test Cases ***
TC_UI_010 Create ACH Payment Below Approval Limit
    [Tags]    smoke    regression    ach
    ${routing}=    Generate Routing Number
    Create Payment    ACH    2500.00    Acme Supplies    ${routing}
    ${id}=    Payment Should Be Created With Status    SUBMITTED
    Log    Created payment ${id}

TC_UI_011 Create WIRE Payment Requiring Approval
    [Tags]    regression    wire
    ${routing}=    Generate Routing Number
    Create Payment    WIRE    150000.00    Pacific Holdings    ${routing}
    Payment Should Be Created With Status    PENDING_APPROVAL

TC_UI_012 Create SWIFT International Payment
    [Tags]    regression    swift
    ${swift}=    Generate Swift Code
    Create Payment    SWIFT    50000.00    Global Trade Ltd    swift=${swift}
    Payment Should Be Created With Status    PENDING_APPROVAL

TC_UI_013 Payment Form Validation Rules
    [Documentation]    Data-driven negative tests using a Test Template.
    [Tags]    regression    negative
    [Template]    Payment Should Be Rejected
    # type    amount     beneficiary    routing      swift    expected error
    ACH       0          Acme Corp      123456789    ${EMPTY}    Amount must be greater than zero
    ACH       30000      Acme Corp      123456789    ${EMPTY}    Amount exceeds ACH limit
    ACH       500        Acme Corp      12345        ${EMPTY}    Routing number must be 9 digits
    SWIFT     1000       Global Ltd     ${EMPTY}     AB12        SWIFT code must be 8 or 11 characters


*** Keywords ***
Payment Should Be Rejected
    [Arguments]    ${type}    ${amount}    ${beneficiary}    ${routing}    ${swift}    ${expected_error}
    Go To    ${BASE_URL}/payments/new
    Create Payment    ${type}    ${amount}    ${beneficiary}    ${routing}    ${swift}
    Payment Form Error Should Be    ${expected_error}
