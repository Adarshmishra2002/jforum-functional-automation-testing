*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

*** Test Cases ***
Login Test
    Open JForum Browser
    Click Link    Login
    Input Text    name=username    ${USERNAME}
    Input Text    name=password    ${PASSWORD}
    Click Button    Login
    Sleep    3
    ${page}=    Get Source
    Should Contain    ${page}    Logout
    Close Browser
