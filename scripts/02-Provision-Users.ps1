# Imports fictional lab users from CSV and adds them to department groups.
# Run only in your disposable lab domain.
# Safe to re-run: unfinished accounts created by this script are completed.
# Example (from the project root): .\scripts\02-Provision-Users.ps1 -CsvPath .\data\users.csv

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$CsvPath,
    [string]$DomainDN,
    [string]$LogPath = ".\output\provisioning.log"
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

function Write-Log {
    param([string]$Level, [string]$Message)
    $line = "{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8
    Write-Host $line
}

if (-not (Test-Path -LiteralPath $CsvPath)) { throw "CSV file not found: $CsvPath" }
$users = @(Import-Csv -LiteralPath $CsvPath)
if ($users.Count -eq 0) { throw "CSV file has no user rows." }

$required = "GivenName", "Surname", "DisplayName", "SamAccountName", "Department"
$columns = $users[0].PSObject.Properties.Name
$missing = @($required | Where-Object { $columns -notcontains $_ })
if ($missing.Count -gt 0) { throw "CSV is missing columns: $($missing -join ', ')" }

New-Item -ItemType Directory -Path (Split-Path -Parent $LogPath) -Force | Out-Null

$domain = Get-ADDomain
if (-not $DomainDN) { $DomainDN = $domain.DistinguishedName }
$baseDN = "OU=Corp,$DomainDN"
$departments = "IT", "HR", "Finance"
$pending = "LAB-PENDING"
$done = "LAB-PROVISIONED"
$legacy = "Fictional account created for Active Directory Home Lab"  # earlier script version

$initialPassword = Read-Host "Enter a temporary password for the fictional lab accounts" -AsSecureString
$failed = 0
$row = 1

foreach ($user in $users) {
    $row++
    $sam = "$($user.SamAccountName)".Trim()
    try {
        $empty = @($required | Where-Object { [string]::IsNullOrWhiteSpace($user.$_) })
        if ($empty.Count -gt 0) { throw "Empty fields: $($empty -join ', ')" }
        if ($sam -notmatch '^[A-Za-z0-9._-]{1,20}$' -or $sam.EndsWith(".")) {
            throw "Invalid SamAccountName '$sam'"
        }

        $dept = $departments | Where-Object { $_ -eq $user.Department.Trim() }
        if (-not $dept) { throw "Unknown department '$($user.Department)'" }
        $targetOU = "OU=$dept,OU=Users,$baseDN"
        $group = "GG_${dept}_Users"

        $account = Get-ADUser -Filter "SamAccountName -eq '$sam'" -Properties Description
        if (-not $account) {
            # Created disabled; enabled only after every other step succeeds.
            New-ADUser -Name $user.DisplayName -DisplayName $user.DisplayName `
                -GivenName $user.GivenName -Surname $user.Surname `
                -SamAccountName $sam -UserPrincipalName "$sam@$($domain.DNSRoot)" `
                -Department $dept -Path $targetOU -Enabled $false -Description $pending
            $account = Get-ADUser -Identity $sam -Properties Description
        }
        elseif (-not $account.DistinguishedName.EndsWith(",$targetOU", [StringComparison]::OrdinalIgnoreCase)) {
            Write-Log "WARN" "$sam exists outside the expected OU (moved or offboarded); skipped."
            continue
        }

        if ($account.Description -eq $pending) {
            Set-ADAccountPassword -Identity $sam -Reset -NewPassword $initialPassword
            Set-ADUser -Identity $sam -Department $dept -ChangePasswordAtLogon $true
            Add-ADGroupMember -Identity $group -Members $sam
            Enable-ADAccount -Identity $sam
            Set-ADUser -Identity $sam -Description $done
            Write-Log "OK" "Provisioned $sam in $dept."
        }
        elseif ($account.Description -eq $done -or
                ($account.Description -eq $legacy -and $account.Enabled)) {
            Set-ADUser -Identity $sam -Department $dept
            if ($account.Enabled) { Add-ADGroupMember -Identity $group -Members $sam }
            Write-Log "OK" "$sam already provisioned; department and group checked."
        }
        else {
            Write-Log "WARN" "$sam was not created by this script; skipped."
        }
    }
    catch {
        $failed++
        Write-Log "ERROR" "Row $row ($sam): $($_.Exception.Message)"
    }
}

Write-Log "INFO" "Finished. Rows: $($users.Count). Errors: $failed."
if ($failed -gt 0) { Write-Warning "Review $LogPath, fix the cause, then run the script again." }
