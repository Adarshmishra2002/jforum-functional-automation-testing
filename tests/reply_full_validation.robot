*** Settings ***
Library    SeleniumLibrary
Library    DatabaseLibrary
Resource   ../resources/common.robot

Suite Setup    Open JForum Browser
Suite Teardown    Close Browser

*** Variables ***
${DB_NAME}       jforum
${DB_USER}       jforum
${DB_PASSWORD}   jforum123
${DB_HOST}       localhost
${DB_PORT}       3306


*** Test Cases ***

Valid Reply With DB Check
    Perform Login
    Go To Reply Page

    ${rand}=    Evaluate    random.randint(1000,9999)    random
    ${msg}=    Set Variable    ReplyTest${rand}

    Execute Javascript    document.getElementsByName('message')[0].value='${msg}'
    Click Button    Submit

    Sleep    10s

    # DB VERIFY
    Connect To Database    pymysql    ${DB_NAME}    ${DB_USER}    ${DB_PASSWORD}    ${DB_HOST}    ${DB_PORT}

    ${q1}=    Set Variable    SELECT privmsgs_id FROM jforum_privmsgs ORDER BY privmsgs_id DESC LIMIT 1;
    ${r1}=    Query    ${q1}
    ${id}=    Set Variable    ${r1[0][0]}

    ${q2}=    Set Variable    SELECT privmsgs_text FROM jforum_privmsgs_text WHERE privmsgs_id=${id};
    ${r2}=    Query    ${q2}

    Log    📌 Reply DB Data: ${r2}
    Should Not Be Empty    ${r2}

    Disconnect From Database


Empty Reply Message
    Perform Login
    Go To Reply Page

    Input Text    xpath=//textarea[@name='message']    ${EMPTY}
    Click Button    Submit

    Handle Alert    ACCEPT


Special Character Reply
    Perform Login
    Go To Reply Page

    Input Text    xpath=//textarea[@name='message']    @@@###
    Click Button    Submit

    Sleep    10s


Unicode Reply
    Perform Login
    Go To Reply Page

    Input Text    xpath=//textarea[@name='message']    नमस्ते reply
    Click Button    Submit

    Sleep    10s


SQL Injection Reply
    Perform Login
    Go To Reply Page

    Input Text    xpath=//textarea[@name='message']    ' OR '1'='1
    Click Button    Submit

    Sleep    10s


XSS Reply
    Perform Login
    Go To Reply Page

    Input Text    xpath=//textarea[@name='message']    <script>alert(1)</script>
    Click Button    Submit

    Sleep    10s


Multiple Replies
    Perform Login

    FOR    ${i}    IN RANGE    1    5
        Go To Reply Page

        ${msg}=    Set Variable    StressReply${i}
        Input Text    xpath=//textarea[@name='message']    ${msg}

        Click Button    Submit

        Sleep    10s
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


Go To Reply Page
    Click Element    xpath=//a[@id='privatemessages']
    Wait Until Element Is Visible    xpath=(//a[contains(@href,'read')])[1]    10s
    Click Element    xpath=(//a[contains(@href,'read')])[1]

    Wait Until Element Is Visible    xpath=//a[contains(@class,'reply')]    10s
    Click Element    xpath=//a[contains(@class,'reply')]

    Wait Until Element Is Visible    xpath=//textarea[@name='message']    10s
