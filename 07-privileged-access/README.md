# Project 7: Privileged Access Management

## Goal

Keep powerful admin access separate, limited, documented, and reviewed, so one stolen everyday password can't take over the environment.

## Tools

- Active Directory (corp.local) on AWS EC2
- PowerShell (ActiveDirectory module)

## Admin Account Policy

1. **Separate accounts:** anyone who does admin work has two accounts, a normal account for email and daily work and an admin account used only for admin tasks.
2. **No daily use:** admin accounts are not used for email, web browsing, or routine work.
3. **Naming and labeling:** admin accounts use the `adm-` prefix and a description that states their purpose, so they are easy to find and review.
4. **Protected group:** all admin accounts sit in a dedicated group (`GRP-Privileged-Admins`) in their own OU (`Admin-Accounts`), which makes them easy to list and review.
5. **Regular review:** admin accounts are included in every access review, and any admin account that is no longer needed is removed.

## What I Built

1. Created an OU named `Admin-Accounts` with protection against accidental deletion.
2. Created a security group, `GRP-Privileged-Admins`, to hold admin accounts only.
3. Created a separate admin account for an IT admin (`adm-aturner` for `aturner`), which forces a password change at first logon and has a description that states its purpose.
4. Added the admin account to the protected group.
5. Added the group to the access review from Project 5 by re-running the membership export and confirming the admin account appears.

## How Admin Access Is Requested, Approved, and Removed

1. **Request:** the requester opens a ticket (see Project 3) that states what access is needed, why, and for how long.
2. **Approval:** the requester's manager approves, and a second person from IT or security confirms. A person never approves their own request.
3. **Grant:** IT creates or enables the admin account and adds it to the protected group, with an end date for temporary access.
4. **Verification:** IT confirms the account and group membership and records the result in the ticket.
5. **Removal:** when the access is no longer needed, the end date passes, or the person leaves, IT removes the account from the group (or disables it) and closes the ticket. The access review checks for any that were missed.

## Evidence

Admin accounts appear in the group-membership export used for access reviews:

| Group | Username | Enabled | Description |
|-------|----------|---------|-------------|
| GRP-Privileged-Admins | adm-aturner | True | Admin account for aturner. Admin tasks only. |

## Principles Applied

- **Least privilege:** admin rights are held only by accounts created for that purpose.
- **Separation of duties:** requesting and approving admin access are done by different people.
- **Audit evidence:** admin accounts are grouped, labeled, and included in access reviews.

These support access control requirements in frameworks such as SOX IT general controls and NIST SP 800-53 (AC-2 account management, AC-5 separation of duties, AC-6 least privilege).

## Note on Scope

This project was done in the Active Directory lab. Microsoft Entra Privileged Identity Management (just-in-time admin access with approval and time limits) needs a license that my trial tenant does not include, so I did not build it. The process above describes how requests, approvals, and removal work; the lab shows the account structure and the review.

## Business Impact

Admin accounts can change almost anything, so they are the highest-value target for attackers. Keeping them separate, labeled, and reviewed limits the damage from a stolen everyday password and gives auditors a clear list of who holds powerful access.
