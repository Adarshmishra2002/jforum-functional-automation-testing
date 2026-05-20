*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

*** Test Cases ***
Duplicate User Register Test
    Open JForum Browser
    Click Link    Register
    Sleep    2
    Click Button    I agree to these terms
    Sleep    2
    Input Text    name=username    ${USERNAME}
    Input Text    name=email       ${EMAIL}
    Input Text    name=password    ${PASSWORD}
    Input Text    xpath=(//input[@type='password'])[2]    ${PASSWORD}
    Click Button    Submit
    Sleep    3
    ${page}=    Get Source
    Should Contain    ${page}    already
    Close Browser
