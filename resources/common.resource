*** Settings ***
Documentation     Shared setup/teardown keywords and library imports used by every suite.
Library           SeleniumLibrary    timeout=10s    run_on_failure=Capture Page Screenshot
Library           RequestsLibrary
Library           Collections
Library           OperatingSystem
Library           ../libraries/PaymentUtils.py
Variables         ../variables/env_config.py    ${ENV}
Variables         locators/locators.py


*** Variables ***
${ENV}            local
# Optional: extra ChromeDriver args, e.g. --variable DRIVER_ARGS:--disable-build-check
${DRIVER_ARGS}    ${EMPTY}
# Demo mode: --variable HEADLESS:False --variable SPEED:0.5s  (visible browser, slow motion)
${HEADLESS}       True
${SPEED}          0s


*** Keywords ***
Open Payment Manager
    [Documentation]    Opens the browser on the login page.
    ${options}=    Evaluate    selenium.webdriver.ChromeOptions()    modules=selenium.webdriver
    IF    $HEADLESS == 'True'
        Call Method    ${options}    add_argument    --headless\=new
    END
    Call Method    ${options}    add_argument    --no-sandbox
    Call Method    ${options}    add_argument    --disable-dev-shm-usage
    IF    $DRIVER_ARGS
        Open Browser    ${BASE_URL}    chrome    options=${options}    service=service_args=['${DRIVER_ARGS}']
    ELSE
        Open Browser    ${BASE_URL}    chrome    options=${options}
    END
    Set Window Size    1366    768
    Set Selenium Speed    ${SPEED}

Close All Test Browsers
    Close All Browsers

Page Title Should Be
    [Documentation]    Explicit wait: waits until the page heading shows the expected text.
    [Arguments]    ${expected}
    Wait Until Element Contains    ${PAGE_TITLE}    ${expected}
    Element Text Should Be         ${PAGE_TITLE}    ${expected}
