*** Settings ***
Library    DatabaseLibrary

*** Variables ***
${DB_HOST}    localhost
${DB_NAME}    jforum
${DB_USER}    jforum
${DB_PASS}    jforum123

*** Keywords ***
Connect DB
    Connect To Database    pymysql    ${DB_NAME}    ${DB_USER}    ${DB_PASS}    ${DB_HOST}

Verify User Exists In DB
    [Arguments]    ${username}

    Connect DB
    ${result}=    Query    SELECT username FROM jforum_users WHERE username='${username}'
    Should Not Be Empty    ${result}

Verify User Not Exists In DB
    [Arguments]    ${username}

    Connect DB
    ${result}=    Query    SELECT username FROM jforum_users WHERE username='${username}'
    Should Be Empty    ${result}
