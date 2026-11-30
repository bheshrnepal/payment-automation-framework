*** Settings ***
Documentation     PAGE OBJECT: Create Payment and Confirmation pages.
Resource          ../common.resource


*** Keywords ***
Fill Payment Form
    [Arguments]    ${type}    ${amount}    ${beneficiary}    ${routing}=${EMPTY}    ${swift}=${EMPTY}
    Select From List By Value    ${PAYMENT_TYPE}           ${type}
    Input Text                   ${PAYMENT_AMOUNT}         ${amount}
    Input Text                   ${PAYMENT_BENEFICIARY}    ${beneficiary}
    Input Text                   ${PAYMENT_ROUTING}        ${routing}
    Input Text                   ${PAYMENT_SWIFT}          ${swift}

Submit Payment
    Click Button    ${PAYMENT_SUBMIT}

Create Payment
    [Documentation]    Business-level keyword: fill the form and submit it.
    [Arguments]    ${type}    ${amount}    ${beneficiary}    ${routing}=${EMPTY}    ${swift}=${EMPTY}
    Fill Payment Form    ${type}    ${amount}    ${beneficiary}    ${routing}    ${swift}
    Submit Payment

Payment Should Be Created With Status
    [Arguments]    ${expected_status}
    Page Title Should Be      Payment Confirmation
    Element Text Should Be    ${CONFIRM_MESSAGE}    Payment created successfully
    Element Text Should Be    ${CONFIRM_STATUS}     ${expected_status}
    ${payment_id}=    Get Text    ${CONFIRM_PAYMENT_ID}
    Should Match Regexp    ${payment_id}    ^PMT\\d+$
    RETURN    ${payment_id}

Payment Form Error Should Be
    [Arguments]    ${message}
    Wait Until Element Is Visible    ${PAYMENT_FORM_ERROR}
    Element Text Should Be           ${PAYMENT_FORM_ERROR}    ${message}
