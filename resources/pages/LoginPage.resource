*** Settings ***
Documentation     PAGE OBJECT: Login page. Holds only the actions a user can do on this page.
Resource          ../common.resource


*** Keywords ***
Login As
    [Arguments]    ${username}    ${password}
    Input Text        ${LOGIN_USERNAME}    ${username}
    Input Password    ${LOGIN_PASSWORD}    ${password}
    Click Button      ${LOGIN_BUTTON}

Login As Valid User
    Login As    ${VALID_USER}    ${VALID_PASSWORD}
    Page Title Should Be    Dashboard

Login Error Should Be Shown
    [Arguments]    ${message}=Invalid username or password
    Wait Until Element Is Visible    ${LOGIN_ERROR}
    Element Text Should Be           ${LOGIN_ERROR}    ${message}
