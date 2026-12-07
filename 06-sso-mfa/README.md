# Project 6: Single Sign-On (SSO), MFA, and Conditional Access

## Goal

Set up SAML single sign-on to a test application in Microsoft Entra ID, require multifactor authentication (MFA), control when MFA is required with a Conditional Access policy, and confirm a disabled user loses access.

## Tools

- Microsoft Entra ID (Enterprise applications, Conditional Access)
- Microsoft Entra SAML Toolkit (gallery test app)
- Microsoft Authenticator (MFA)

## What I Built

1. **Added a test app:** Microsoft Entra SAML Toolkit from the Entra app gallery.
2. **Created a cloud-only test user:** `testsso`, and assigned that user to the app.
3. **Configured SAML SSO on both sides:**
   - In Entra: Sign on URL, Reply URL (ACS), and Identifier, using the values the toolkit generated for my connection.
   - In the toolkit: Login URL, Entra Identifier, Logout URL, and the Entra signing certificate.
   - Registered a toolkit user whose email matches the Entra user's sign-in name, because the app matches users by email.
4. **Required MFA:** the test user enrolled in Microsoft Authenticator (push notification).
5. **Created a Conditional Access policy:** "Require MFA for SAML Toolkit", scoped to the test user and the SAML Toolkit app, grant control = require multifactor authentication, policy state = On.
6. **Disabled the user** and tried to sign in again.

## The Login Flow

1. The user opens the app's sign-in link (the app is the service provider).
2. The app redirects the user to Microsoft Entra ID (the identity provider) with a SAML request.
3. The user signs in with a password and approves the MFA prompt.
4. Entra sends the app a signed SAML assertion that says who the user is.
5. The app checks the signature using the certificate and signs the user in.

## What I Tested

| Test | Result |
|------|--------|
| Assigned user signs in through SSO with MFA | Signed in to the app |
| User who is not assigned to the app (a sync admin account) tries to sign in | Blocked with error AADSTS50105 (not assigned to the application) |
| Disabled user tries to sign in | Blocked ("account has been locked") |

## Issues I Hit

- **Wrong user was signed in:** several private browser windows shared one session, so Microsoft kept using an earlier account. Closing all private windows fixed it.
- **MFA enrollment error:** the first registration attempt returned a BadRequest error. Going to the security info page directly and adding Microsoft Authenticator again worked.
- **Security defaults blocked Conditional Access:** Conditional Access can't be created while security defaults are on, so I turned security defaults off. Entra then created Microsoft-managed policies (block legacy authentication and require MFA for all users and admins), and I added my own policy for the app.

## SAML, OIDC, and OAuth in Plain Words

- **SAML:** older, XML-based sign-in standard, common for enterprise apps. The identity provider sends the app a signed assertion saying who the user is.
- **OIDC (OpenID Connect):** newer sign-in standard built on OAuth 2.0. It uses JSON web tokens and is common in modern web and mobile apps.
- **OAuth 2.0:** a standard for giving an app limited access to something on a user's behalf. It is about authorization, not identity (OIDC adds the identity part).

## Principles Applied

- **Least privilege:** only assigned users can sign in to the app.
- **Strong authentication:** MFA protects against stolen passwords.
- **Centralized access control:** disabling one account in Entra cuts off access to the app.
- **Policy-based access:** Conditional Access decides when MFA is required.

## Note on Scope

The Conditional Access policy applies to one test user and one test app, so it is a demonstration. Okta SSO, an optional part of the original plan, was not done. In production, policies would cover groups of users and many apps, and would add conditions such as location or device state.

## Business Impact

SSO with MFA reduces password-based attacks and makes access easy to remove: when someone leaves, disabling one account cuts off every connected app. Conditional Access applies stronger checks where the risk is higher, and gives auditors a clear record of how access is controlled.
