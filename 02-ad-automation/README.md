# Project 2: Joiner, Mover, Leaver Automation (PowerShell)

## Goal
Automate the three core account lifecycle events in Active Directory so they are done the same way every time, instead of by hand: a new hire (joiner), a department change (mover), and an employee leaving (leaver).

All users in this lab are made-up test accounts.

## Why this matters
Manual account changes are slow and easy to get wrong. A missed group removal or a forgotten disable can leave someone with access they should no longer have. Scripting these steps makes access changes consistent, supports least privilege, and leaves a clear record of what was done and when.

## Lab environment
- Windows Server running Active Directory Domain Services on AWS EC2 (domain: `corp.local`)
- Lab users and groups in the `Portfolio-Lab` OU, built in [Project 1](../01-hybrid-identity)
- Scripts written in PowerShell using the Active Directory module

## The scripts

| Script | What it does |
|--------|--------------|
| `New-Joiner.ps1` | Creates a user in the correct department OU, sets their department, forces a password change at first logon, and adds them to their department's security group. |
| `Move-Employee.ps1` | Moves a user to a new department OU, updates their department attribute, removes them from the old department group, and adds them to the new one. |
| `Disable-Employee.ps1` | Disables the account, removes all group memberships, records the disable date in the description, and moves the account to a `Disabled` OU (created automatically if missing). |

## How to run them
```powershell
.\New-Joiner.ps1 -FirstName Nora -LastName Webb -Department Sales
.\Move-Employee.ps1 -Username nwebb -NewDepartment Finance
.\Disable-Employee.ps1 -Username nwebb
```

## Design choices
- **No passwords in the script.** The joiner script asks for the temporary password when it runs, so nothing sensitive is stored in the file or on GitHub.
- **Safe to run twice.** Each script checks first (does the user already exist, are they already in that department, are they already disabled) and stops with a warning instead of making a bad change.
- **Input validation.** Department names are limited to the four valid values, so a typo is rejected instead of creating a bad account.
- **Disabled, not deleted.** The leaver script keeps the account in a `Disabled` OU with the date noted, which preserves an audit trail.

## Tests
I ran the full lifecycle on one test user and checked the result in Active Directory after each step.

| # | Scenario | Command | Result |
|---|----------|---------|--------|
| 1 | **Joiner** | Created Nora Webb in Sales | User created in `OU=Sales`, enabled, department `Sales`, member of `GRP-Sales-Users` |
| 2 | **Mover** | Moved `nwebb` from Sales to Finance | User moved to `OU=Finance`, department `Finance`, removed from the Sales group and added to `GRP-Finance-Users` |
| 3 | **Leaver** | Disabled `nwebb` | Account disabled, all groups removed, description set to the disable date, moved to `OU=Disabled` |

## What I learned
- How to use the Active Directory PowerShell module to create, move, change and disable accounts.
- How to build scripts that validate input and fail safely.
- How a joiner, mover and leaver flow maps to real access management work: least privilege, clean offboarding and an audit trail.

## Notes and limits
- I built these scripts with AI assistance and tested each one myself in my lab.
- I also tried connecting to Microsoft Graph PowerShell to check results in Entra ID, but the sign-in was blocked in my trial tenant, so I left that out. Because the lab uses Cloud Sync from Project 1, changes made by these scripts flow to Entra ID automatically.
