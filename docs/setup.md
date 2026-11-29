# Setup guide

How the Windows part of the lab is built. Results are in [lab-results.md](lab-results.md).

## OU structure

```text
corp.example.test
└── Corp
    ├── Users
    │   ├── IT
    │   ├── HR
    │   └── Finance
    ├── Disabled Users
    ├── Groups
    └── Computers
        └── Workstations
```

## Prerequisites

- VirtualBox (a version that supports your host operating system) and a supported Windows Server evaluation or licensed ISO.
- A client VM: Windows 11 Pro/Enterprise if the host can run it (Home cannot join a domain). On a low-resource host such as an 8 GB Mac, a second Windows Server VM as a member server is a lighter alternative; running two VMs may still be slow. This lab used a Windows Server member server.
- Both lab adapters set to **Internal Network** with the same name (`labnet`). This network has no internet access.
- Administrator access in the lab.
- The `ActiveDirectory` PowerShell module and Group Policy Management on the domain controller.
- Copy this project folder to `DC01`. Run all scripts from the project root in an elevated PowerShell session.
- If script execution is blocked, review the scripts, then run `Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned`. Files marked as downloaded may also need `Unblock-File .\scripts\*.ps1`.

## Build steps

### 1. Prepare the domain controller

1. Create the Windows Server VM. On the lab adapter, set IP `192.168.10.10`, mask `255.255.255.0`, preferred DNS `192.168.10.10`, and no default gateway.
2. Rename it to `DC01` and restart.
3. Install AD DS and DNS roles.
4. Promote the server to a new forest using `corp.example.test`.
5. Confirm the AD DS and DNS services are healthy.

Commands (run in an elevated PowerShell session on the server; review before use):

```powershell
Install-WindowsFeature AD-Domain-Services,DNS -IncludeManagementTools
Install-ADDSForest -DomainName "corp.example.test" -DomainNetbiosName "CORP" -InstallDNS
```

The promotion command restarts the server and requires you to set a Directory Services Restore Mode password interactively.

### 2. Create the OU and group structure

Review and run:

```powershell
.\scripts\01-Create-DirectoryStructure.ps1
```

### 3. Provision sample users

Edit `data\users.csv` to use fictional lab identities only. Then run:

```powershell
.\scripts\02-Provision-Users.ps1 -CsvPath .\data\users.csv
```

Each row is handled separately and logged to `output\provisioning.log`. New accounts stay disabled until every step succeeds. If a step fails (for example, a weak password), fix the cause and run the script again to complete the account.

### 4. Join the client

1. Until DHCP is configured (step 9), give the client a static address on the lab adapter: IP `192.168.10.20`, mask `255.255.255.0`, no default gateway, and DNS server `192.168.10.10` (the domain controller).
2. Verify name resolution: `nslookup corp.example.test`.
3. Join `CLIENT01` to `corp.example.test` using a delegated/domain account.
4. Restart.
5. On `DC01`, move the computer into the Workstations OU so that computer policies linked there apply:

```powershell
$dn = (Get-ADDomain).DistinguishedName
Get-ADComputer -Identity "CLIENT01" |
    Move-ADObject -TargetPath "OU=Workstations,OU=Computers,OU=Corp,$dn"
```

6. Restart the client and sign in with a lab domain account (change the temporary password when asked). If the client is a member server, standard users cannot use Remote Desktop by default; sign in at the VM console.

### 5. Configure Group Policy

**Password and lockout policy:** in this lab, edit the **Default Domain Policy** (`Computer Configuration > Policies > Windows Settings > Security Settings > Account Policies`). This avoids a separate GPO being overridden because of link order.

| Setting | Value |
|---|---|
| Minimum password length | 12 |
| Password complexity | Enabled |
| Account lockout threshold | 5 attempts |
| Account lockout duration | 15 minutes |
| Reset lockout counter after | 15 minutes |

**Screen lock:** create `Corp - Workstation Screen Lock`, link it to `Corp\Computers\Workstations`, and set `Computer Configuration > Policies > Windows Settings > Security Settings > Local Policies > Security Options > Interactive logon: Machine inactivity limit` to **600 seconds**. This is a computer setting, so it matches an OU that contains computers.

On the client, restart, then run in an **elevated** PowerShell session:

```powershell
gpupdate /force
gpresult /scope computer /r
gpresult /h C:\Users\Public\gpresult.html /f
```

On `DC01`, confirm the domain password policy:

```powershell
Get-ADDefaultDomainPasswordPolicy
```

Leave the client idle to confirm that it locks.

### 6. Run the audit script

```powershell
.\scripts\03-Audit-Directory.ps1 -OutputPath .\output
```

It exports user and group membership inventories to CSV.

### 7. Department shared folders

```powershell
.\scripts\05-Create-DepartmentShares.ps1
```

Each department group gets Modify (NTFS) and Change (share) access to its own folder only; Administrators and SYSTEM keep control. Test from the client with a standard user: `\\DC01\IT_Share` should open for an IT user, while `\\DC01\HR_Share` should be denied. Sign out and in after changing group membership. Do not test with an administrator account.

### 8. Offboard a user

```powershell
.\scripts\04-Offboard-User.ps1 -SamAccountName nwilson -WhatIf
.\scripts\04-Offboard-User.ps1 -SamAccountName nwilson
```

The account is disabled, removed from its direct group memberships (the primary group, normally Domain Users, remains), and moved to `Disabled Users`. Removed groups are recorded in `output\offboarding.log`. It is not deleted. Existing sessions are not ended immediately.

### 9. DHCP

Confirm that the lab adapter of every VM uses **Internal Network**, and that no other DHCP server is on it. Then run:

```powershell
.\scripts\06-Configure-DHCP.ps1 -ConfirmIsolatedNetwork
```

Switch the client to obtain its IP and DNS automatically, then run `ipconfig /release`, `ipconfig /renew`, and `ipconfig /all` at the VM console. Expect an address from `192.168.10.100-200` and DNS `192.168.10.10`.

### 10. Onboarding and asset inventory

```powershell
.\scripts\07-Onboard-Employee.ps1 -GivenName Sara -Surname Test -SamAccountName stest -Department IT
.\scripts\08-Get-AssetInventory.ps1
```

Onboarding covers the account, OU, and group; it does not set up the employee's device. For remote inventory use `-ComputerName`; it needs PowerShell remoting and admin rights. `Status` reports whether collection succeeded, not device health. `LastLoggedOnUser` may be empty. Sanitize the CSV before publishing.

## PowerShell scripts

| Script | Purpose |
|---|---|
| `01-Create-DirectoryStructure.ps1` | OUs and department security groups |
| `02-Provision-Users.ps1` | CSV user provisioning with validation and logging |
| `03-Audit-Directory.ps1` | User and group membership CSV reports |
| `04-Offboard-User.ps1` | Safe offboarding with `-WhatIf` preview |
| `05-Create-DepartmentShares.ps1` | Department shares and permissions |
| `06-Configure-DHCP.ps1` | DHCP for the isolated network |
| `07-Onboard-Employee.ps1` | Onboard one employee (reuses script 02) |
| `08-Get-AssetInventory.ps1` | Hardware and OS inventory to CSV |

Run scripts only in a disposable lab domain, never against an employer's production directory without authorization.
