param(
    [Parameter(Mandatory)][string]$FirstName,
    [Parameter(Mandatory)][string]$LastName,
    [Parameter(Mandatory)][ValidateSet('IT','Finance','HR','Sales')][string]$Department
)

$base = "OU=Portfolio-Lab,DC=corp,DC=local"
$groups = @{
    IT      = "GRP-IT-Admins"
    Finance = "GRP-Finance-Users"
    HR      = "GRP-HR-Users"
    Sales   = "GRP-Sales-Users"
}

$sam = ($FirstName.Substring(0,1) + $LastName).ToLower()
$upnSuffix = (Get-ADForest).UPNSuffixes | Select-Object -First 1

if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
    Write-Warning "User $sam already exists. Nothing was changed."
    return
}

$pw = Read-Host "Temporary password for $sam" -AsSecureString

New-ADUser -Name "$FirstName $LastName" `
    -GivenName $FirstName -Surname $LastName `
    -SamAccountName $sam -UserPrincipalName "$sam@$upnSuffix" `
    -Path "OU=$Department,$base" -Department $Department `
    -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true

Add-ADGroupMember -Identity $groups[$Department] -Members $sam
Write-Output "Created $sam in $Department and added to $($groups[$Department])."
