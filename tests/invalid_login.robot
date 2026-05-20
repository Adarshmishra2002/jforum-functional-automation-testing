*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

*** Test Cases ***
Invalid Login Test
    Open JForum Browser
    Click Link    Login
    Input Text    name=username    wronguser
    Input Text    name=password    wrongpass
    Click Button    Login
    Sleep    2
    ${page}=    Get Source
    Should Contain    ${page}    Invalid
    Close Browser

Empty Topic Test
    Open JForum Browser
    Click Link    Login
    Input Text    name=username    ${USERNAME}
    Input Text    name=password    ${PASSWORD}
    Click Button    Login
    Sleep    2
    Click Element    xpath=//a[@id='privatemessages']
    Click Element    xpath=//img[@alt='New Topic']
    Input Text    xpath=//textarea[@name='message']    Test message
    Click Button    Submit
    Sleep    2
    Handle Alert    ACCEPT
    Sleep    1
    ${page}=    Get Source
    Should Contain    ${page}    subject
    Close Browser
