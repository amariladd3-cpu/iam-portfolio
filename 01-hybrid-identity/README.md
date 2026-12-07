# Project 1: Hybrid Identity (On-Prem Active Directory synced to Microsoft Entra ID)

## Goal
Connect an on-premises Active Directory domain to Microsoft Entra ID so that user accounts created and changed on-prem are reflected in the cloud, then test that joiner, mover, and leaver changes sync correctly.

All users in this lab are made-up test accounts.

## Lab environment
- Windows Server running Active Directory Domain Services on AWS EC2 (domain: `corp.local`)
- Microsoft Entra ID tenant (Microsoft 365 Business Premium trial)
- Microsoft Entra Cloud Sync with the Microsoft Entra Provisioning Agent installed on the domain server
- Existing lab data from an earlier project was left untouched in a separate OU, and all new work lives in its own OU

## What I built
1. **Created a clean OU structure.** A new top-level OU called `Portfolio-Lab` with child OUs `IT`, `Finance`, `HR`, `Sales`, and `Groups`.
2. **Created 10 test users** spread across the department OUs, plus 4 security groups in the `Groups` OU (`GRP-IT-Admins`, `GRP-Finance-Users`, `GRP-HR-Users`, `GRP-Sales-Users`). Each user was added to their department's group.
3. **Prepared the domain for sync.** `corp.local` is not a routable domain and cannot be verified in Entra, so I added the tenant's `.onmicrosoft.com` domain as an alternate UPN suffix and switched every user's logon name to it.
4. **Created a dedicated cloud admin account** (`syncadmin`) with the Hybrid Identity Administrator role, used only for setting up the sync agent.
5. **Installed and configured the provisioning agent** on the domain server, using a group managed service account (gMSA) created by the installer.
6. **Created a Cloud Sync configuration** (AD to Microsoft Entra ID) and **scoped it to the `Portfolio-Lab` OU only** (`OU=Portfolio-Lab,DC=corp,DC=local`), so no other objects are synced.
7. **Enabled the configuration** and confirmed all lab users and groups appeared in Entra ID.

## Why Cloud Sync
Cloud Sync uses a lightweight agent and is managed from the Entra admin center, which makes it a simple way to set up hybrid identity in a small lab. It also supports scoping to specific OUs, which I used to keep the lab isolated.

## Tests

| # | Scenario | What I did in Active Directory | Result in Entra ID |
|---|----------|-------------------------------|--------------------|
| 1 | **Leaver** | Disabled the account for Ian Park (HR) | Account status showed **Disabled** after sync |
| 2 | **Mover** | Changed Victor Hale's department from Finance to Sales and moved him from `GRP-Finance-Users` to `GRP-Sales-Users` | Department and group membership updated to Sales |
| 3 | **Joiner** | Created a new user, Test Newhire, in the IT OU | User was imported from AD and provisioned to Entra |

I used the **Provision on demand** feature to force each change through immediately and read the step-by-step results (import, scope check, match, action). Without it, the agent also picks up changes automatically within a few minutes.

## Problems I ran into and how I fixed them
- **Existing users with the same names.** My original plan reused names that already existed in an older OU, which would have caused "logon name already in use" errors. I built a separate `Portfolio-Lab` OU with new names instead of deleting or changing the existing lab.
- **Non-routable domain name.** Because `corp.local` can't be verified in Entra, I added the `.onmicrosoft.com` domain as an alternate UPN suffix and updated each user's UPN.
- **Sign-in window blocked during agent setup.** Internet Explorer Enhanced Security Configuration on Windows Server blocked the Microsoft sign-in pages. I turned it off for administrators on this lab server.
- **Agent configuration wizard did not reappear.** After the first install attempt, the configuration wizard was closed behind the sign-in error. I uninstalled and reinstalled the agent package, which launched the wizard again.
- **"The user name or password is incorrect" when creating the gMSA.** The wizard needs domain admin credentials. I confirmed my account with `whoami` (`corp\administrator`) and reset the domain Administrator password with `net user` so I knew the exact value, then the gMSA was created successfully.

## What I learned
- How hybrid identity works: users are managed on-prem and copied to Entra ID through provisioning and synchronization.
- Why UPN suffixes matter when an on-prem domain isn't routable.
- How to scope a sync to specific OUs so only intended objects reach the cloud.
- How to verify joiner, mover, and leaver changes end to end, and how to troubleshoot agent setup issues.

## Screenshots

**Provisioning agent active in the Entra admin center**

![Provisioning agent showing active status](agent-active.png)

**Lab users synced into Entra ID**

![Synced users listed in Entra ID](entra-users-synced.png)

**Test 1 (Leaver): Ian Park disabled in Active Directory shows Disabled in Entra**

![Ian Park showing Disabled in Entra](test1-disabled-user.png)

**Provision on demand: successful run**

![Provision on demand results](provision-on-demand.png)

## Business Impact

Syncing on-premises Active Directory to Microsoft Entra ID means one set of accounts controls access to both on-premises and cloud resources. When someone leaves or changes roles, the change in Active Directory carries to the cloud, which reduces the risk of former employees keeping access.
