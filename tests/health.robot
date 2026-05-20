*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

*** Test Cases ***
Open JForum Page
    Open JForum Browser
    ${title}=    Get Title
    Should Contain    ${title}    Forum
    Sleep    2
    Close Browser
