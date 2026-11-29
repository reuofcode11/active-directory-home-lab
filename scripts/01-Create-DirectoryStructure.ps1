# Creates the lab OU hierarchy and department security groups.
# Run on the lab domain controller in an elevated PowerShell session.
# Example (from the project root): .\scripts\01-Create-DirectoryStructure.ps1

[CmdletBinding()]
param(
    [string]$DomainDN
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory
if (-not $DomainDN) { $DomainDN = (Get-ADDomain).DistinguishedName }

$baseDN = "OU=Corp,$DomainDN"
$ous = @(
    @{ Name = "Corp"; Parent = $DomainDN },
    @{ Name = "Users"; Parent = $baseDN },
    @{ Name = "IT"; Parent = "OU=Users,$baseDN" },
    @{ Name = "HR"; Parent = "OU=Users,$baseDN" },
    @{ Name = "Finance"; Parent = "OU=Users,$baseDN" },
    @{ Name = "Disabled Users"; Parent = $baseDN },
    @{ Name = "Groups"; Parent = $baseDN },
    @{ Name = "Computers"; Parent = $baseDN },
    @{ Name = "Workstations"; Parent = "OU=Computers,$baseDN" }
)

foreach ($ou in $ous) {
    $dn = "OU=$($ou.Name),$($ou.Parent)"
    $existing = Get-ADOrganizationalUnit -LDAPFilter "(distinguishedName=$dn)" -ErrorAction SilentlyContinue
    if (-not $existing) {
        New-ADOrganizationalUnit -Name $ou.Name -Path $ou.Parent -ProtectedFromAccidentalDeletion $true
        Write-Host "Created OU: $dn" -ForegroundColor Green
    } else {
        Write-Host "Already exists: $dn" -ForegroundColor Yellow
    }
}

$groupsOU = "OU=Groups,$baseDN"
foreach ($groupName in @("GG_IT_Users", "GG_HR_Users", "GG_Finance_Users")) {
    if (-not (Get-ADGroup -Filter "Name -eq '$groupName'" -SearchBase $groupsOU -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $groupName -SamAccountName $groupName -GroupScope Global `
            -GroupCategory Security -Path $groupsOU -Description "Lab department security group"
        Write-Host "Created group: $groupName" -ForegroundColor Green
    }
}
