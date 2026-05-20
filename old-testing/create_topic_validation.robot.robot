*** Settings ***
Library    SeleniumLibrary
Library    DatabaseLibrary
Resource   ../resources/common.robot

Suite Setup    Open JForum Browser
Suite Teardown    Close Browser

*** Variables ***
${VALID_USER}    admin
${DB_NAME}       jforum
${DB_USER}       jforum
${DB_PASSWORD}   jforum123
${DB_HOST}       localhost
${DB_PORT}       3306


*** Test Cases ***

# =========================
# ✅ VALID + DB VERIFY
# =========================
Valid Message With DB Check
    Perform Login
    Open PM Page
    Click New Message

    ${rand}=    Evaluate    random.randint(1000,9999)    random
    ${subject}=    Set Variable    FullTest${rand}

    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    ${subject}
    Execute Javascript    document.getElementsByName('message')[0].value='Valid message test'

    Click Button    Submit
    Wait Until Page Contains    Private Messages

    Connect To Database    pymysql    ${DB_NAME}    ${DB_USER}    ${DB_PASSWORD}    ${DB_HOST}    ${DB_PORT}

    ${q1}=    Set Variable    SELECT privmsgs_id FROM jforum_privmsgs WHERE privmsgs_subject='${subject}';
    ${r1}=    Query    ${q1}
    Should Not Be Empty    ${r1}

    ${id}=    Set Variable    ${r1[0][0]}

    ${q2}=    Set Variable    SELECT privmsgs_text FROM jforum_privmsgs_text WHERE privmsgs_id=${id};
    ${r2}=    Query    ${q2}
    Should Not Be Empty    ${r2}

    Log    📌 DB Message: ${r2}

    Disconnect From Database


# =========================
# ❌ EMPTY FIELDS
# =========================
Empty Username
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${EMPTY}
    Input Text    name=subject    Test
    Input Text    xpath=//textarea[@name='message']    Msg
    Click Button    Submit
    Handle Alert    ACCEPT


Empty Subject
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    ${EMPTY}
    Input Text    xpath=//textarea[@name='message']    Msg
    Click Button    Submit
    Handle Alert    ACCEPT


Empty Message
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    Test
    Input Text    xpath=//textarea[@name='message']    ${EMPTY}
    Click Button    Submit
    Handle Alert    ACCEPT


# =========================
# ❌ INVALID USER
# =========================
Invalid Username
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    fakeuser123
    Input Text    name=subject    Test
    Input Text    xpath=//textarea[@name='message']    Msg
    Click Button    Submit


# =========================
# 🔥 BOUNDARY TEST
# =========================
Min Length Subject
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    A
    Input Text    xpath=//textarea[@name='message']    A
    Click Button    Submit


Max Length Subject
    Perform Login
    Open PM Page
    Click New Message
    ${long}=    Evaluate    "A"*255
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    ${long}
    Input Text    xpath=//textarea[@name='message']    ${long}
    Click Button    Submit


# =========================
# 🔥 SPECIAL + UNICODE
# =========================
Special Characters
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    @@@###$$$
    Input Text    xpath=//textarea[@name='message']    !!!@@@
    Click Button    Submit


Unicode Text
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    नमस्ते
    Input Text    xpath=//textarea[@name='message']    हिंदी टेस्ट
    Click Button    Submit


# =========================
# 💣 SECURITY TESTS
# =========================
SQL Injection
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    ' OR '1'='1
    Input Text    xpath=//textarea[@name='message']    test
    Click Button    Submit


XSS Injection
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    <script>alert(1)</script>
    Input Text    xpath=//textarea[@name='message']    test
    Click Button    Submit


# =========================
# 🔥 DUPLICATE TEST
# =========================
Duplicate Message
    Perform Login
    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    DuplicateTest
    Input Text    xpath=//textarea[@name='message']    Same message
    Click Button    Submit

    Open PM Page
    Click New Message
    Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
    Input Text    name=subject    DuplicateTest
    Input Text    xpath=//textarea[@name='message']    Same message
    Click Button    Submit


# =========================
# ⚡ STRESS TEST
# =========================
Multiple Messages
    Perform Login

    FOR    ${i}    IN RANGE    1    5
        Open PM Page
        Click New Message

        ${s}=    Set Variable    Stress${i}

        Input Text    xpath=//input[@name='toUsername']    ${VALID_USER}
        Input Text    name=subject    ${s}
        Input Text    xpath=//textarea[@name='message']    load test

        Click Button    Submit
    END

*** Keywords ***

Perform Login
    ${status}=    Run Keyword And Return Status    Page Should Contain    Logout
    Run Keyword If    ${status} == False    Do Login


Do Login
    Click Link    Login
    Input Text    name=username    ${USERNAME}
    Input Text    name=password    ${PASSWORD}
    Click Button    Login
    Wait Until Page Contains    Logout    10s


Open PM Page
    Click Element    xpath=//a[@id='privatemessages']
    Wait Until Element Is Visible    xpath=//img[@alt='New Topic']    10s


Click New Message
    Click Element    xpath=//img[@alt='New Topic']
