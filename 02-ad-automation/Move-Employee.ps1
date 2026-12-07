param(
    [Parameter(Mandatory)][string]$Username,
    [Parameter(Mandatory)][ValidateSet('IT','Finance','HR','Sales')][string]$NewDepartment
)

$base = "OU=Portfolio-Lab,DC=corp,DC=local"
$groups = @{
    IT      = "GRP-IT-Admins"
    Finance = "GRP-Finance-Users"
    HR      = "GRP-HR-Users"
    Sales   = "GRP-Sales-Users"
}

$user = Get-ADUser -Filter "SamAccountName -eq '$Username'" -Properties Department
if (-not $user) {
    Write-Warning "User $Username not found. Nothing was changed."
    return
}

$old = $user.Department
if ($old -eq $NewDepartment) {
    Write-Warning "$Username is already in $NewDepartment. Nothing was changed."
    return
}

Move-ADObject -Identity $user.DistinguishedName -TargetPath "OU=$NewDepartment,$base"
Set-ADUser -Identity $Username -Department $NewDepartment

if ($groups.ContainsKey($old)) {
    Remove-ADGroupMember -Identity $groups[$old] -Members $Username -Confirm:$false
}
Add-ADGroupMember -Identity $groups[$NewDepartment] -Members $Username

Write-Output "Moved $Username from $old to $NewDepartment."
