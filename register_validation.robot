*** Settings ***
Resource   ../resources/common.robot
Resource   ../resources/db.robot

*** Test Cases ***

# =========================
# ✅ VALID CASE
# =========================
Register Valid User
    Open Browser To Register Page

    ${username}=    Generate Random Username
    ${email}=       Set Variable    ${username}@mail.com

    Input Registration Form    ${username}    ${PASSWORD}    ${email}
    Click Button    Submit

    Wait Until Location Contains    registrationComplete    10s
    Page Should Contain    Congratulations

    Verify User Exists In DB    ${username}

    Close Browser Session


# =========================
# ❌ USERNAME TESTS
# =========================

Register Empty Username
    Open Browser To Register Page

    Input Registration Form        ${PASSWORD}    test@mail.com
    Click Button    Submit

    Page Should Contain    Username is required

    Close Browser Session


Register Space Username
    Open Browser To Register Page

    ${username}=    Set Variable    ${SPACE}${SPACE}
    Input Registration Form    ${username}    ${PASSWORD}    test@mail.com
    Click Button    Submit

    Page Should Contain    Username is required

    Close Browser Session


Register Numeric Username
    Open Browser To Register Page

    Input Registration Form    123456    ${PASSWORD}    test@mail.com
    Click Button    Submit

    Page Should Contain    Invalid username

    Close Browser Session


Register Special Username
    Open Browser To Register Page

    Input Registration Form    @@@###    ${PASSWORD}    test@mail.com
    Click Button    Submit

    Page Should Contain    Invalid username

    Close Browser Session


Register Min Length Username
    Open Browser To Register Page

    Input Registration Form    ab    ${PASSWORD}    min@mail.com
    Click Button    Submit

    Wait Until Location Contains    registrationComplete    10s

    Verify User Exists In DB    ab

    Close Browser Session


# =========================
# ❌ EMAIL TESTS
# =========================

Register Invalid Email No @
    Open Browser To Register Page

    Input Registration Form    user123    ${PASSWORD}    testmail.com
    Click Button    Submit

    Page Should Contain    Invalid email

    Close Browser Session


Register Invalid Email No Domain
    Open Browser To Register Page

    Input Registration Form    user123    ${PASSWORD}    test@
    Click Button    Submit

    Page Should Contain    Invalid email

    Close Browser Session


# =========================
# ❌ PASSWORD TESTS
# =========================

Register Weak Password
    Open Browser To Register Page

    Input Registration Form    user123    123    weak@mail.com
    Click Button    Submit

    Page Should Contain    Password too short

    Close Browser Session


Register Password Mismatch
    Open Browser To Register Page

    Input Text    name=username    user123
    Input Text    name=email       test@mail.com
    Input Text    name=password    Test@123
    Input Text    xpath=(//input[@type='password'])[2]    Test@999

    Click Button    Submit

    Page Should Contain    Passwords do not match

    Close Browser Session
