*** Settings ***
Documentation     REST API tests for the payment gateway using RequestsLibrary:
...               authentication, request/response payloads and error codes.
Resource          ../../resources/api_keywords.resource
Suite Setup       Create API Session
Suite Teardown    Delete All Sessions
Test Tags         api


*** Test Cases ***
TC_API_001 Health Check Returns UP
    [Tags]    smoke
    ${resp}=    GET On Session    pm    /health    expected_status=200
    Should Be Equal    ${resp.json()}[status]    UP

TC_API_002 Create ACH Payment Returns 201 And Correct Body
    [Tags]    smoke    regression    ach
    ${routing}=    Generate Routing Number
    ${payload}=    Build Payment Payload    ACH    2500.00    Acme Supplies    ${routing}
    ${resp}=    Post Payment    ${payload}
    ${body}=    Set Variable    ${resp.json()}
    Dictionary Should Contain Key    ${body}    payment_id
    Should Be Equal As Strings    ${body}[payment_type]    ACH
    Should Be Equal As Numbers    ${body}[amount]          2500.00
    Should Be Equal As Strings    ${body}[status]          SUBMITTED

TC_API_003 Create Then Retrieve SWIFT Payment
    [Documentation]    End-to-end: POST a payment, then GET it back and compare.
    [Tags]    regression    swift
    ${swift}=      Generate Swift Code
    ${payload}=    Build Payment Payload    SWIFT    75000    Global Trade Ltd    swift=${swift}
    ${created}=    Post Payment    ${payload}
    ${id}=         Set Variable    ${created.json()}[payment_id]
    ${fetched}=    Get Payment    ${id}
    Should Be Equal    ${fetched.json()}    ${created.json()}
    Should Be Equal As Strings    ${fetched.json()}[status]    PENDING_APPROVAL

TC_API_004 Request Without Token Returns 401
    [Tags]    security    negative
    Create Session    no_auth    ${API_URL}
    ${payload}=    Build Payment Payload    ACH    100    Acme    123456789
    ${resp}=    Post Payment    ${payload}    expected_status=401    session=no_auth
    Should Be Equal    ${resp.json()}[error]    Unauthorized

TC_API_005 Invalid Credentials Return 401
    [Tags]    security    negative
    ${body}=    Create Dictionary    username=qa_user    password=bad
    ${resp}=    POST On Session    pm    /auth/token    json=${body}    expected_status=401
    Should Be Equal    ${resp.json()}[error]    Invalid credentials

TC_API_006 Unknown Payment Returns 404
    [Tags]    negative
    ${resp}=    Get Payment    PMT0000    expected_status=404
    Should Be Equal    ${resp.json()}[error]    Payment not found

TC_API_007 Validation Errors From CSV Test Data
    [Documentation]    Data-driven: every row in test_data/payment_negative_cases.csv
    ...                must return 400 with the expected error message.
    [Tags]    regression    negative    data-driven
    ${rows}=    Read Test Data    ${CURDIR}/../../test_data/payment_negative_cases.csv
    FOR    ${row}    IN    @{rows}
        ${payload}=    Build Payment Payload    ${row}[type]    ${row}[amount]    ${row}[beneficiary]
        ...    ${row}[routing]    ${row}[swift]
        ${resp}=    Post Payment    ${payload}    expected_status=400
        Should Be Equal    ${resp.json()}[error]    ${row}[expected_error]
        Log    PASS: ${row}[type] ${row}[amount] -> ${row}[expected_error]
    END
