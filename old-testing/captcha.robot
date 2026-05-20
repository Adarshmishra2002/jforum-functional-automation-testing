*** Settings ***
Library    SeleniumLibrary
Library    Process
Library    OperatingSystem
Resource   ../resources/common.robot

*** Variables ***
${BASE_URL}    http://localhost:8080/jforum-2.8.3

*** Test Cases ***
Register Until Success
    Open Browser    ${BASE_URL}    chrome
    Maximize Browser Window

    ${i}=        Set Variable    1
    ${success}=  Set Variable    False

    WHILE    ${success} == False
        Log    ===== Attempt ${i} =====

        Go To    ${BASE_URL}

        Wait Until Element Is Visible    link=Register    10s
        Click Link    Register

        Wait Until Element Is Visible    xpath=//input[@value='I agree to these terms']    10s
        Click Element    xpath=//input[@value='I agree to these terms']

        Wait Until Element Is Visible    name=username    10s

        Input Text    name=username    testuser${i}
        Input Text    name=email       test${i}@mail.com
        Input Text    name=password    ${PASSWORD}
        Input Text    xpath=(//input[@type='password'])[2]    ${PASSWORD}

        ${captcha_text}=    Solve Captcha
        Log    CAPTCHA: ${captcha_text}

        IF    '${captcha_text}' == '' or len('${captcha_text}') < 4
            Log    ⚠ Bad captcha → retry
            ${i}=    Evaluate    ${i} + 1
            CONTINUE
        END

        Wait Until Element Is Visible    name=captchaResponse    10s
        Input Text    name=captchaResponse    ${captcha_text}

        Click Button    Submit

        ${status}=    Run Keyword And Return Status    Location Should Contain    registrationComplete

        IF    ${status}
            Log    ✅ SUCCESS

            # 🔥 WAIT AFTER SUCCESS
            Sleep    3

            ${success}=    Set Variable    True
        ELSE
            Log    ❌ Failed → retry
            ${i}=    Evaluate    ${i} + 1
        END
    END

    Close Browser


*** Keywords ***
Solve Captcha
    Capture Element Screenshot    id=captcha_img    /tmp/captcha.png

    ${result}=    Run Process    python3    solve_captcha.py    /tmp/captcha.png    stdout=RETURN

    ${captcha_text}=    Set Variable    ${result.stdout.strip()}

    Log    CAPTCHA solved: ${captcha_text}

    RETURN    ${captcha_text}
