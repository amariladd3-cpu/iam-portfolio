param(
    [Parameter(Mandatory)][string]$Username
)

$base = "OU=Portfolio-Lab,DC=corp,DC=local"
$disabledOU = "OU=Disabled,$base"

if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$disabledOU'")) {
    New-ADOrganizationalUnit -Name "Disabled" -Path $base
}

$user = Get-ADUser -Filter "SamAccountName -eq '$Username'" -Properties MemberOf
if (-not $user) {
    Write-Warning "User $Username not found. Nothing was changed."
    return
}
if (-not $user.Enabled) {
    Write-Warning "$Username is already disabled. Nothing was changed."
    return
}

Disable-ADAccount -Identity $Username

foreach ($group in $user.MemberOf) {
    Remove-ADGroupMember -Identity $group -Members $Username -Confirm:$false
}

Set-ADUser -Identity $Username -Description "Disabled $(Get-Date -Format 'yyyy-MM-dd')"
Move-ADObject -Identity $user.DistinguishedName -TargetPath $disabledOU

Write-Output "Disabled $Username, removed from all groups, and moved to the Disabled OU."
