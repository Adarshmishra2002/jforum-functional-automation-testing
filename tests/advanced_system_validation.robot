*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

Suite Setup    Open Browser    ${URL}    chrome
Suite Teardown    Close Browser

*** Variables ***
${BASE_URL}    http://localhost:8080/jforum-2.8.3


*** Test Cases ***

# =========================
# 🔐 SESSION TEST
# =========================
Session Expiry Test
    Go To    ${BASE_URL}

    Do Login

    Click Element    xpath=//a[contains(text(),'Logout')]

    Go To    ${BASE_URL}

    Wait Until Element Is Visible    xpath=//a[contains(text(),'Login')]    10s


# =========================
# 👥 ROLE TEST
# =========================
Unauthorized Admin Access
    Go To    ${BASE_URL}/admin

    Wait Until Element Is Visible    tag=body    10s


# =========================
# ⚠️ INVALID URL
# =========================
Invalid URL Test
    Go To    ${BASE_URL}/random_invalid_page

    Page Should Contain Element    tag=body


# =========================
# 🔄 FULL FLOW
# =========================
Full User Journey Test
    Go To    ${BASE_URL}

    ${rand}=    Evaluate    random.randint(1000,9999)    random
    ${username}=    Set Variable    flow${rand}
    ${email}=       Set Variable    ${username}@mail.com

    # Register
    Click Element    xpath=//a[contains(text(),'Register')]
    Wait Until Element Is Visible    xpath=//input[@value='I agree to these terms']    10s
    Click Element    xpath=//input[@value='I agree to these terms']


    Wait Until Element Is Visible    name=username    10s

    Input Text    name=username    ${username}
    Input Text    name=email       ${email}
    Input Text    name=password    ${PASSWORD}
    Input Text    xpath=(//input[@type='password'])[2]    ${PASSWORD}

    Click Button    Submit
    Sleep    2
 

    Close Browser

Suite Setup    Open Browser    ${URL}    chrome
# Login (FIXED)
    Go To    ${BASE_URL}/login.page
    Click Element    //a[@id='login']
    Wait Until Element Is Visible    name=username    10s

    Input Text    name=username    ${username}
    Input Text    name=password    ${PASSWORD}
    Click Button    Login

    Sleep    2

    # PM
    Click Element    xpath=//a[@id='privatemessages']
    Wait Until Element Is Visible    xpath=//img[@alt='New Topic']    10s
    Click Element    xpath=//img[@alt='New Topic']

    Input Text    xpath=//input[@name='toUsername']    admin
    Input Text    name=subject    FlowTest
    Input Text    xpath=//textarea[@name='message']    Full flow test

    Click Button    Submit

    Sleep    2


# =========================
# 📱 RESPONSIVE
# =========================
Mobile View Test
    Set Window Size    375    812
    Go To    ${BASE_URL}

    Page Should Contain Element    tag=body


# =========================
# 📸 SCREENSHOT TEST
# =========================
Screenshot Test
    Go To    ${BASE_URL}
    Capture Page Screenshot


*** Keywords ***

Do Login
    Go To    ${BASE_URL}

    Click Element    xpath=//a[contains(text(),'Login')]
    Wait Until Element Is Visible    name=username    10s

    Input Text    name=username    ${USERNAME}
    Input Text    name=password    ${PASSWORD}
    Click Button    Login

    Sleep    2
