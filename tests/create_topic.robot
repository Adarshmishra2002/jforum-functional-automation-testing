*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

*** Test Cases ***
Create Topic Test
    Open JForum Browser
    Click Link    Login
    Input Text    name=username    ${USERNAME}
    Input Text    name=password    ${PASSWORD}
    Click Button    Login
    Sleep    3
    Click Element    xpath=//a[@id='privatemessages']
    Sleep    2
    Wait Until Element Is Visible    xpath=//img[@alt='New Topic']    10s
    Click Element    xpath=//img[@alt='New Topic']
    Sleep    2
    Input Text    xpath=//input[@name='toUsername']    admin
    Input Text    name=subject    Test Topic
    Input Text    xpath=//textarea[@name='message']    This is automated test post
    Click Button    Submit
    Sleep    3
    Close Browser
