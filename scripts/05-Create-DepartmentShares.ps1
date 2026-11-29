# Creates one shared folder per department with least-privilege permissions.
# Lab only: in production, file shares belong on a file server, not a domain controller.
# It replaces the permissions of the department folders under -RootPath.
# Run elevated on DC01, after script 01.

[CmdletBinding()]
param(
    [string]$RootPath = "C:\LabShares"
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

# Well-known SIDs work on any display language.
$systemSid = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-18")
$adminsSid = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-32-544")
$adminsName = $adminsSid.Translate([System.Security.Principal.NTAccount]).Value
$netbios = (Get-ADDomain).NetBIOSName

foreach ($dept in "IT", "HR", "Finance") {
    $group = Get-ADGroup -Identity "GG_${dept}_Users"
    $path = Join-Path $RootPath $dept
    New-Item -ItemType Directory -Path $path -Force | Out-Null

    # NTFS: stop inheritance, clear old rules, then grant only what is needed.
    $acl = Get-Acl -LiteralPath $path
    $acl.SetAccessRuleProtection($true, $false)
    foreach ($rule in @($acl.Access | Where-Object { -not $_.IsInherited })) {
        [void]$acl.RemoveAccessRule($rule)
    }
    $grants = @(
        @($systemSid, "FullControl"),
        @($adminsSid, "FullControl"),
        @($group.SID, "Modify")
    )
    foreach ($grant in $grants) {
        $newRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            $grant[0], $grant[1], "ContainerInherit,ObjectInherit", "None", "Allow")
        $acl.AddAccessRule($newRule)
    }
    Set-Acl -LiteralPath $path -AclObject $acl

    $shareName = "${dept}_Share"
    $account = "$netbios\$($group.SamAccountName)"
    $share = Get-SmbShare -Name $shareName -ErrorAction SilentlyContinue
    if (-not $share) {
        New-SmbShare -Name $shareName -Path $path -FullAccess $adminsName `
            -ChangeAccess $account -FolderEnumerationMode AccessBased | Out-Null
        Write-Host "Created share: $shareName" -ForegroundColor Green
    }
    elseif ($share.Path -ne $path) {
        Write-Warning "$shareName already points to $($share.Path); share not changed."
    }
    else {
        Write-Host "Share already exists: $shareName. Review its access below." -ForegroundColor Yellow
    }
    Get-SmbShareAccess -Name $shareName | Format-Table Name, AccountName, AccessRight
}
