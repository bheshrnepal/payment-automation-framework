*** Settings ***
Documentation     PAGE OBJECT: Dashboard page.
Resource          ../common.resource


*** Keywords ***
Welcome Message Should Show User
    [Arguments]    ${username}
    Element Text Should Be    ${DASHBOARD_WELCOME}    Welcome, ${username}

Go To Create Payment
    Click Link    ${DASHBOARD_NEW_PAYMENT}
    Page Title Should Be    Create Payment

Logout
    Click Link    ${DASHBOARD_LOGOUT}
    Page Title Should Be    Payment Manager Login
