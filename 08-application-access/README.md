# Project 8: Application Access (Workload Identities)

## Goal

Understand how applications get identities and permissions in Microsoft Entra ID, control what an app is allowed to do, and decide who can approve that access.

## Tools

- Microsoft Entra ID (App registrations, Enterprise applications, Consent and permissions)
- Microsoft Graph (as the API the app requests access to)

## What I Built

1. **App registration:** created `Portfolio-Test-App` as a single-tenant app (only accounts in my organization can use it).
2. **API permissions:** added two Microsoft Graph permissions:
   - `User.Read` (delegated): the app reads the signed-in user's own profile. No admin consent required.
   - `User.Read.All` (application): the app reads every user's profile without a signed-in user. Admin consent required.
3. **Admin consent:** reviewed that `User.Read.All` showed "Not granted," then granted admin consent. Both permissions then showed as granted.
4. **App role:** created a custom role, `Report Viewer` (value `Report.Read`), that the app can use to decide what a user may do.
5. **Role assignment:** assigned the `Report Viewer` role to a user through the app's enterprise application.
6. **Consent settings:** changed the tenant's user consent setting from the Microsoft-managed default to **Do not allow user consent**, so only admins can approve app access.

## App Registration vs Enterprise Application vs Service Principal

- **App registration:** the app's definition in its home tenant, like a blueprint. It holds the app's ID, the permissions it asks for, and the roles it defines.
- **Service principal:** the app's identity inside a specific tenant. It is the object that actually receives access and appears in sign-in logs.
- **Enterprise application:** the portal view of a service principal. It is where an admin assigns users, configures SSO, and manages consent for the app in their tenant.

When you register an app, Entra creates the app registration and a matching service principal (shown as an enterprise application) in the same tenant.

## Delegated vs Application Permissions

| Type | The app acts... | Example here | Consent |
|------|-----------------|--------------|---------|
| Delegated | on behalf of a signed-in user, limited to what that user can do | `User.Read` | Usually a user can consent |
| Application | as itself, with no user present | `User.Read.All` | Always needs an admin |

## Principles Applied

- **Least privilege:** apps are granted only the permissions they need, and broad application permissions need admin approval.
- **Controlled consent:** with user consent turned off, every app access request goes through an admin.
- **Role-based access in apps:** an app role lets assigned users get specific capabilities without giving everyone the same access.

## Note on Scope

I did not run a sign-in or call the API with this test app, so the project covers configuration and settings, not app behavior. In production, turning off user consent is usually paired with an admin consent workflow, so users can request approval for an app instead of being blocked. I did not set that up.

## Business Impact

If users can approve apps themselves, one tricked user can give a malicious app access to company data. Restricting consent, reviewing each app's permissions, and limiting powerful application permissions to admin approval reduces the risk of data exposure through third-party and internal apps.
