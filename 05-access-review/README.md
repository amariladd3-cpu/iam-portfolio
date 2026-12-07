# Project 5: Access Review (Recertification)

## Goal

Review who has access to what, find access that should not exist, remove it, and keep a record of every change.

## Tools

- Active Directory (corp.local) on AWS EC2
- PowerShell (ActiveDirectory module)
- CSV files as review evidence

## Audit Summary

| Item | Detail |
|------|--------|
| Scope | All role groups (`GRP-*`): Contractors, Finance, HR, IT Admins, Sales |
| Memberships reviewed | 14 |
| Findings | 3 |
| Actions | 3 memberships removed and logged |
| Completion date | 2026-12-07 |

## Method

1. **Planted two problems on purpose** to see whether the review would catch them:
   - A contractor (`tcontractor`) added to `GRP-IT-Admins`
   - A disabled user (`tnewhire`) left in `GRP-Sales-Users`
2. **Exported every group membership** to `group-memberships.csv` (group, username, name, department, enabled status).
3. **Reviewed each membership** using two rules and recorded a Keep or Revoke decision with a reason:
   - A disabled account should hold no group access.
   - A contractor should not hold access beyond the Company folder.
4. **Removed all Revoke items** and wrote each removal to `revocation-log.csv` with a timestamp.
5. **Re-checked** `GRP-IT-Admins` to confirm the contractor was gone.

## Findings

| Group | User | Finding | Action |
|-------|------|---------|--------|
| GRP-IT-Admins | tcontractor | Contractor holding admin access (planted) | Removed |
| GRP-Sales-Users | tnewhire | Disabled account still in a group (planted) | Removed |
| GRP-HR-Users | ipark | Disabled account still in a group (not planted; left over from earlier lab work) | Removed |

The review caught both planted problems and one real leftover I had not planted.

## Scripts Used

Export group memberships:

```powershell
New-Item -ItemType Directory -Path "C:\AccessReview" -Force | Out-Null
$out = foreach ($g in Get-ADGroup -Filter "Name -like 'GRP-*'") {
  foreach ($m in (Get-ADGroupMember $g | Where-Object objectClass -eq "user")) {
    $u = Get-ADUser $m -Properties Department, Enabled
    [pscustomobject]@{ Group = $g.Name; Username = $u.SamAccountName; Name = $u.Name; Department = $u.Department; Enabled = $u.Enabled }
  }
}
$out | Export-Csv "C:\AccessReview\group-memberships.csv" -NoTypeInformation
```

Mark each membership Keep or Revoke:

```powershell
$review = foreach ($r in Import-Csv "C:\AccessReview\group-memberships.csv") {
  $d = "Keep"; $why = "Active user in an appropriate group"
  if ($r.Enabled -eq "False") { $d = "Revoke"; $why = "Account is disabled" }
  elseif ($r.Department -eq "Contractor" -and $r.Group -ne "GRP-Contractors") { $d = "Revoke"; $why = "Contractor holds access beyond the Company folder" }
  [pscustomobject]@{ Group = $r.Group; Username = $r.Username; Name = $r.Name; Enabled = $r.Enabled; Decision = $d; Reason = $why; ReviewDate = (Get-Date -Format "yyyy-MM-dd") }
}
$review | Export-Csv "C:\AccessReview\access-review.csv" -NoTypeInformation
```

Remove access flagged as Revoke and log it:

```powershell
$log = foreach ($r in (Import-Csv "C:\AccessReview\access-review.csv" | Where-Object Decision -eq "Revoke")) {
  Remove-ADGroupMember -Identity $r.Group -Members $r.Username -Confirm:$false
  [pscustomobject]@{ Date = (Get-Date -Format "yyyy-MM-dd HH:mm"); Group = $r.Group; Username = $r.Username; Reason = $r.Reason; Action = "Removed" }
}
$log | Export-Csv "C:\AccessReview\revocation-log.csv" -NoTypeInformation
```

## Principles Applied

- **Access review (recertification):** access is checked on a schedule instead of assumed to be correct.
- **Least privilege:** access that no longer fits the person's status or role is removed.
- **Audit evidence:** the export, the decisions, and the removal log show what was found and what was done.

These support access control requirements in frameworks such as SOX IT general controls and NIST SP 800-53 (AC-2 account management, AC-6 least privilege).

## Note on Scope

In this lab, the review decisions came from rules in a script. In a real review, each group's owner or manager would mark Keep or Revoke for their people, and the script would turn those decisions into removals.

## Business Impact

Regular access reviews catch leavers who kept access and people with more access than their role needs. That reduces the risk of unauthorized access and gives auditors proof that access is controlled.
