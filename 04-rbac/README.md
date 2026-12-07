# Project 4: Role-Based Access Control (RBAC) and Separation of Duties

## Goal

Give people access based on their job role instead of one person at a time, and show that each role can only reach what it needs.

## Tools

- Active Directory (corp.local) on AWS EC2
- PowerShell (ActiveDirectory module)
- NTFS folder permissions (icacls)

## Role-to-Access Matrix

| Role | AD group | Access |
|------|----------|--------|
| Finance Analyst | GRP-Finance-Users | Finance folder (modify) |
| HR Specialist | GRP-HR-Users | HR folder (modify) |
| IT Admin | GRP-IT-Admins | IT folder (modify), user management |
| Sales Rep | GRP-Sales-Users | Sales folder (modify) |
| Contractor | GRP-Contractors | Company folder only (read-only) |

Every role group can also read the shared **Company** folder.

## What I Built

1. Created a new security group, `GRP-Contractors`, for contractor access.
2. Created a folder per department under `C:\CompanyShares` (Finance, HR, IT, Sales) plus a shared Company folder.
3. Removed inherited permissions on each folder so access is granted only through the role groups.
4. Gave each department group Modify rights on its own folder only, and read-only rights on the Company folder.
5. Created two test users, one Finance Analyst (`tfinance`) and one Contractor (`tcontractor`).

## Separation of Duties

These role combinations should never be held by the same person, because one person could make a change and also hide it or approve it.

| Combination | Why it is a conflict |
|-------------|----------------------|
| Finance Analyst + IT Admin | An IT Admin can change permissions and logs, so they could alter financial data and cover it up |
| HR Specialist + IT Admin | Could create an account for a fake employee and also approve the HR record |
| Contractor + any internal role | Contractors are temporary and limited; they should not collect internal access over time |
| Requester + approver of the same access request | A person must not approve their own access (see Project 3) |
| Person who creates a vendor + person who approves payment to that vendor | Prevents fraudulent payments |

## Testing

I wrote a function, `Test-RoleAccess`, that looks up a user's group memberships and checks every folder's permissions to show what the user can do there.

**Finance Analyst (`tfinance`)**

| Folder | Access |
|--------|--------|
| Company | Read and execute |
| Finance | Modify |
| HR | No access |
| IT | No access |
| Sales | No access |

**Contractor (`tcontractor`)**

| Folder | Access |
|--------|--------|
| Company | Read and execute |
| Finance | No access |
| HR | No access |
| IT | No access |
| Sales | No access |

Result: each role can reach only its own resources.

### Test script

```powershell
function Test-RoleAccess {
  param([string]$User)
  $sids = (Get-ADPrincipalGroupMembership $User).SID.Value
  foreach ($f in Get-ChildItem "C:\CompanyShares" -Directory) {
    $rights = @()
    foreach ($r in (Get-Acl $f.FullName).Access) {
      try { $sid = $r.IdentityReference.Translate([System.Security.Principal.SecurityIdentifier]).Value } catch { continue }
      if ($sids -contains $sid -and $r.AccessControlType -eq "Allow") { $rights += $r.FileSystemRights.ToString() }
    }
    $result = if ($rights.Count -eq 0) { "NO ACCESS" } else { ($rights | Select-Object -Unique) -join " | " }
    [pscustomobject]@{ User = $User; Folder = $f.Name; Access = $result }
  }
}
```

## Principles Applied

- **Least privilege:** each role gets only the access its job needs.
- **Separation of duties:** conflicting role combinations are defined and documented.
- **Audit evidence:** the role matrix and the test results show who can access what.

These principles support access control requirements in frameworks such as SOX IT general controls and NIST SP 800-53 (AC-5 separation of duties, AC-6 least privilege).

## Note on Scope

The separation-of-duties rules are documented policy. In this lab, the groups enforce the folder separation, but nothing automatically blocks someone from being added to two conflicting groups. In a production environment, an identity governance tool or an access review would catch those combinations.

## Business Impact

Role-based groups make access consistent and easy to review. They reduce the risk of excess permissions building up and of one person being able to commit and hide fraud.
