# Offboards a lab user: disables the account, removes its direct group
# memberships (except the primary group), logs them, and moves it to the Disabled Users OU. Nothing is deleted.
# Preview first: .\scripts\04-Offboard-User.ps1 -SamAccountName nwilson -WhatIf

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = "High")]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9._-]{1,20}$')]
    [string]$SamAccountName,
    [string]$LogPath = ".\output\offboarding.log"
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

$baseDN = "OU=Corp,$((Get-ADDomain).DistinguishedName)"
$disabledOU = "OU=Disabled Users,$baseDN"
$user = Get-ADUser -Identity $SamAccountName -Properties MemberOf

$inUsers = $user.DistinguishedName.EndsWith(",OU=Users,$baseDN", [StringComparison]::OrdinalIgnoreCase)
$inDisabled = $user.DistinguishedName.EndsWith(",$disabledOU", [StringComparison]::OrdinalIgnoreCase)
if (-not ($inUsers -or $inDisabled)) {
    throw "Refusing: $SamAccountName is outside the lab user OUs."
}

if ($PSCmdlet.ShouldProcess($SamAccountName, "Disable, remove group memberships, and move")) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $LogPath) -Force | Out-Null
    try {
        Disable-ADAccount -Identity $user.ObjectGUID

        # MemberOf lists direct memberships and excludes the primary group.
        $removed = @()
        foreach ($groupDN in @($user.MemberOf)) {
            # Record before removal so memberships can be restored if needed.
            Add-Content -LiteralPath $LogPath -Value "$(Get-Date -Format s) REMOVING $SamAccountName from $groupDN" -Encoding UTF8
            Remove-ADGroupMember -Identity $groupDN -Members $user.ObjectGUID.ToString() -Confirm:$false
            $removed += $groupDN
        }

        if (-not $inDisabled) {
            Move-ADObject -Identity $user.ObjectGUID -TargetPath $disabledOU
        }
        $message = "OK Offboarded $SamAccountName. Removed groups: $($removed -join '; ')"
        Add-Content -LiteralPath $LogPath -Value "$(Get-Date -Format s) $message" -Encoding UTF8
        Write-Host $message -ForegroundColor Green
    }
    catch {
        Add-Content -LiteralPath $LogPath -Value "$(Get-Date -Format s) ERROR $SamAccountName $($_.Exception.Message)" -Encoding UTF8
        throw
    }
}
