# Onboards one new employee by reusing the validated logic in script 02.
# Example (from the project root):
# .\scripts\07-Onboard-Employee.ps1 -GivenName Sara -Surname Test -SamAccountName stest -Department IT

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$GivenName,
    [Parameter(Mandatory = $true)][string]$Surname,
    [Parameter(Mandatory = $true)][string]$SamAccountName,
    [Parameter(Mandatory = $true)][ValidateSet("IT", "HR", "Finance")][string]$Department
)

$ErrorActionPreference = "Stop"
$tempCsv = [System.IO.Path]::GetTempFileName()
try {
    [PSCustomObject]@{
        GivenName      = $GivenName
        Surname        = $Surname
        DisplayName    = "$GivenName $Surname"
        SamAccountName = $SamAccountName
        Department     = $Department
    } | Export-Csv -LiteralPath $tempCsv -NoTypeInformation -Encoding UTF8

    & (Join-Path $PSScriptRoot "02-Provision-Users.ps1") -CsvPath $tempCsv
}
finally {
    Remove-Item -LiteralPath $tempCsv -Force -ErrorAction SilentlyContinue
}
