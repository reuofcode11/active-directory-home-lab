# Exports a basic user inventory and department group membership.
# Example (from the project root): .\scripts\03-Audit-Directory.ps1 -OutputPath .\output

[CmdletBinding()]
param(
    [string]$OutputPath = ".\output"
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

$baseDN = "OU=Corp,$((Get-ADDomain).DistinguishedName)"

Get-ADUser -Filter * -SearchBase $baseDN -Properties Department, LastLogonDate |
    Select-Object Name, SamAccountName, Enabled, Department, LastLogonDate, DistinguishedName |
    Export-Csv -NoTypeInformation -Encoding UTF8 -Path (Join-Path $OutputPath "users-audit.csv")

$membership = foreach ($groupName in "GG_IT_Users", "GG_HR_Users", "GG_Finance_Users") {
    try {
        Get-ADGroupMember -Identity $groupName -Recursive |
            Select-Object @{Name = "Group"; Expression = { $groupName } }, Name, SamAccountName, ObjectClass
    }
    catch {
        Write-Warning "Could not read ${groupName}: $($_.Exception.Message)"
    }
}

$membership | Export-Csv -NoTypeInformation -Encoding UTF8 -Path (Join-Path $OutputPath "group-membership-audit.csv")
Write-Host "Audit exports saved to $OutputPath" -ForegroundColor Green
