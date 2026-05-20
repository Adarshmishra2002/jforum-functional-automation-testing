*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

*** Test Cases ***
Reply Test
    Open JForum Browser
    Click Link    Login
    Input Text    name=username    admin
    Input Text    name=password    admin
    Click Button    Login
    Sleep    3
    Click Element    xpath=//a[@id='privatemessages']
    Sleep    2
#    Click Link    Test Topic

    Click Element    //a[contains(text(),'Test Topic')]
    Sleep    2
    Click Element    xpath=//a[@class='icon_reply']
    Sleep    2
    Wait Until Element Is Visible    xpath=//textarea[@name='message']    10s
    Input Text    xpath=//textarea[@name='message']    This is automated reply
    Click Button    Submit
    Sleep    3
    Close Browser
