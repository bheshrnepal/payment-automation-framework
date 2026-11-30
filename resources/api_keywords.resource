*** Settings ***
Documentation     Reusable REST API keywords built on RequestsLibrary.
Resource          common.resource


*** Keywords ***
Create API Session
    [Documentation]    Gets a bearer token and opens an authenticated session named "pm".
    Create Session    auth    ${API_URL}    verify=${False}
    ${body}=    Create Dictionary    username=${VALID_USER}    password=${VALID_PASSWORD}
    ${resp}=    POST On Session    auth    /auth/token    json=${body}    expected_status=200
    ${token}=    Set Variable    ${resp.json()}[access_token]
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    Create Session    pm    ${API_URL}    headers=${headers}    verify=${False}

Post Payment
    [Arguments]    ${payload}    ${expected_status}=201    ${session}=pm
    ${resp}=    POST On Session    ${session}    /payments    json=${payload}    expected_status=${expected_status}
    RETURN    ${resp}

Get Payment
    [Arguments]    ${payment_id}    ${expected_status}=200
    ${resp}=    GET On Session    pm    /payments/${payment_id}    expected_status=${expected_status}
    RETURN    ${resp}

Build Payment Payload
    [Arguments]    ${type}    ${amount}    ${beneficiary}    ${routing}=${EMPTY}    ${swift}=${EMPTY}
    ${payload}=    Create Dictionary    payment_type=${type}    amount=${amount}
    ...    beneficiary=${beneficiary}    routing_number=${routing}    swift_code=${swift}
    RETURN    ${payload}
