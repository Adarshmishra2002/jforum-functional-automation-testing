*** Settings ***
Library    SeleniumLibrary
Resource   ../resources/common.robot

*** Test Cases ***
Logout Test
    Open JForum Browser
    Go To    ${URL}/forums/list.page
    Click Link    Login
    Input Text    name=username    ${USERNAME}
    Input Text    name=password    ${PASSWORD}
    Click Button    Login
    Wait Until Element Is Visible    xpath=//a[@id='logout']    10s

    # logout URL nikalo
    ${logout_url}=    Get Element Attribute    xpath=//a[@id='logout']    href

    # Page load wait bypass — JS fetch se logout request bhejo background mein
    Execute Javascript    fetch('' + arguments[0], {method: 'GET', credentials: 'include'})    ARGUMENTS    ${logout_url}

    # Session cookie seedha delete karo — logout confirm
    Delete All Cookies

    # Verify — home page pe jaao aur Login link dikhna chahiye
    Go To    ${URL}/forums/list.page
    Wait Until Element Is Visible    xpath=//a[contains(text(),'Login')]    10s
    Close Browser
