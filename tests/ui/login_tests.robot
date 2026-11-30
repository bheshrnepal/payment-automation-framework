*** Settings ***
Documentation     UI tests for Payment Manager login and logout.
Resource          ../../resources/pages/LoginPage.resource
Resource          ../../resources/pages/DashboardPage.resource
Suite Setup       Open Payment Manager
Suite Teardown    Close All Test Browsers
Test Setup        Go To    ${BASE_URL}
Test Tags         ui    login


*** Test Cases ***
TC_UI_001 Valid User Can Log In
    [Tags]    smoke
    Login As Valid User
    Welcome Message Should Show User    ${VALID_USER}
    Logout

TC_UI_002 Invalid Login Is Rejected
    [Documentation]    Data-driven: each row is one test run with different data.
    [Template]    Invalid Login Should Fail
    # username      password
    qa_user         WrongPass
    unknown_user    Passw0rd!
    ${EMPTY}        ${EMPTY}


*** Keywords ***
Invalid Login Should Fail
    [Arguments]    ${username}    ${password}
    Go To    ${BASE_URL}
    Login As    ${username}    ${password}
    Login Error Should Be Shown
