*** Settings ***
Library    SeleniumLibrary
Library    DatabaseLibrary
Resource   ../resources/common.robot

*** Variables ***
${BASE_URL}    http://localhost:8080/jforum-2.8.3

${DB_NAME}       jforum
${DB_USER}       jforum
${DB_PASSWORD}   jforum123
${DB_HOST}       localhost
${DB_PORT}       3306


*** Test Cases ***

Register Valid User With DB Check
    Open Browser    ${BASE_URL}    chrome
    Maximize Browser Window

    ${rand}=    Evaluate    random.randint(1000,9999)    random
    ${username}=    Set Variable    user${rand}
    ${email}=       Set Variable    ${username}@mail.com

    Go To    ${BASE_URL}

    Wait Until Element Is Visible    link=Register    10s
    Click Link    Register

    Wait Until Element Is Visible    xpath=//input[@value='I agree to these terms']    10s
    Click Element    xpath=//input[@value='I agree to these terms']

    Wait Until Element Is Visible    name=username    10s

    Input Text    name=username    ${username}
    Input Text    name=email       ${email}
    Input Text    name=password    ${PASSWORD}
    Input Text    xpath=(//input[@type='password'])[2]    ${PASSWORD}

    Click Button    Submit

    Wait Until Page Contains    Registration Complete    10s

    Log    ✅ Registered User: ${username}

    Sleep    2

    # 🔥 DB VERIFY
    Connect To Database    pymysql    ${DB_NAME}    ${DB_USER}    ${DB_PASSWORD}    ${DB_HOST}    ${DB_PORT}

    ${query}=    Set Variable    SELECT username FROM jforum_users WHERE username='${username}';
    ${result}=    Query    ${query}

    Log    📦 DB Result: ${result}

    Should Not Be Empty    ${result}

    Disconnect From Database

    Close Browser
