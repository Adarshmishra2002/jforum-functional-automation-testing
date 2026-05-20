*** Settings ***
Library    SeleniumLibrary

*** Variables ***
${URL}         http://localhost:8080/jforum-2.8.3
${USERNAME}    user123
${PASSWORD}    test123456
${EMAIL}       user123@test.com

*** Keywords ***
Open JForum Browser
    ${options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys
    Call Method    ${options}    add_argument    --no-sandbox
    Call Method    ${options}    add_argument    --disable-dev-shm-usage
    Call Method    ${options}    add_argument    --disable-gpu
    Create WebDriver    Chrome    options=${options}
    Set Window Size    1920    1080
    Go To    ${URL}
