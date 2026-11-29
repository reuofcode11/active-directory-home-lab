# Active Directory Home Lab — Windows Server Administration

A small, simulated organization built to practise identity and access management: a Windows Server 2022 domain controller and a domain-joined client in VirtualBox, with users, groups, Group Policy, department file shares, DHCP and PowerShell automation. It also includes troubleshooting cases, Linux exercises and a small AI-assisted IT support experiment.

**Status:** built and tested on 27–29 November 2026. Items that were only partly tested are listed under [Limitations](#limitations).

**How this was built:** I independently built and tested this lab in my own virtual environment, collaborating with AI assistants to brainstorm, design, and write the PowerShell scripts. The scripts and documentation were developed and refined through this collaboration, while I personally executed the scripts, tested their functionality, and documented the results.

## Skills practised

- Windows Server 2022: AD DS, DNS, DHCP, OUs, security groups, Group Policy, SMB and NTFS permissions
- PowerShell: running and testing scripts for provisioning, onboarding, offboarding, auditing and inventory
- Troubleshooting: domain join, DNS, account lockout, Group Policy and share access
- Linux: users, permissions, services, processes, logs and networking

## Topology

```mermaid
flowchart LR
    subgraph LAB["VirtualBox internal network: labnet (192.168.10.0/24)"]
        PC["CLIENT01<br/>Windows Server 2022 member server<br/>DHCP lease 192.168.10.100"]
        DC["DC01<br/>Windows Server 2022<br/>AD DS + DNS + DHCP<br/>192.168.10.10"]
        PC <-->|"DNS, DHCP, domain services, Group Policy, SMB"| DC
    end
```

## Environment

| Item | Value |
|---|---|
| Host | MacBook Air (Intel Core i5-5350U, 8 GB RAM), macOS, VirtualBox |
| `DC01` | Windows Server 2022 Standard Evaluation: AD DS, DNS, DHCP (memory lowered from 4 GB to 2 GB before adding the client) |
| `CLIENT01` | Windows Server 2022 Standard Evaluation as a domain member server (2 GB) |
| `UbuntuLab` | Ubuntu Server 26.04.1 LTS (2 GB, NAT), run for the Linux exercises |

Domain: `corp.example.test` (NetBIOS `CORP`). The client used the static address `192.168.10.20` at first and later a DHCP lease. All names and addresses are for the lab only.

## Key results

### Re-running user provisioning creates no duplicates

![Re-running user provisioning creates no duplicates](screenshots/07-rerun-no-duplicates.jpg)

### Group Policy applied on the client

![Group Policy applied on the client](screenshots/10-gpresult-client.jpg)

### Account lockout traced with Security event 4740

![Account lockout traced with Security event 4740](screenshots/14-event-4740.jpg)

### Department access: each user reaches only their own share

| User | Department | `IT_Share` | `HR_Share` | `Finance_Share` |
|---|---|---|---|---|
| `amartin` | IT | [Allowed](screenshots/photo-share-restored.jpg) | [Denied](screenshots/24-amartin-hr-denied.jpg) | [Denied](screenshots/photo-share-restored.jpg) |
| `htest` | HR | [Denied](screenshots/20-htest-it-finance-denied.jpg) | [Allowed](screenshots/21-htest-hr-allowed.jpg) | [Denied](screenshots/20-htest-it-finance-denied.jpg) |
| `mchen` | Finance | [Denied](screenshots/22-mchen-it-hr-denied.jpg) | [Denied](screenshots/22-mchen-it-hr-denied.jpg) | [Allowed](screenshots/23-mchen-finance-allowed.jpg) |

Tested on `CLIENT01` on 29 November with `dir`, after confirming the user with `whoami`. *Allowed* means the empty share was listed without an error; *Denied* means `Access is denied`. Select a result to see its screenshot.

Write access was tested with `amartin`: a file was created and read in `IT_Share`, and creating a file in `HR_Share` was denied ([screenshot](screenshots/25-write-test.jpg)).

### Offboarding with a `-WhatIf` preview

![Offboarding with preview](screenshots/04-offboarding.jpg)

### Client DHCP lease

![Client DHCP lease](screenshots/13-dhcp-client.jpg)

## PowerShell scripts

| Script | Purpose |
|---|---|
| [`01-Create-DirectoryStructure.ps1`](scripts/01-Create-DirectoryStructure.ps1) | OUs and department security groups |
| [`02-Provision-Users.ps1`](scripts/02-Provision-Users.ps1) | CSV user provisioning with validation and logging |
| [`03-Audit-Directory.ps1`](scripts/03-Audit-Directory.ps1) | User and group membership CSV reports |
| [`04-Offboard-User.ps1`](scripts/04-Offboard-User.ps1) | Safe offboarding with `-WhatIf` preview |
| [`05-Create-DepartmentShares.ps1`](scripts/05-Create-DepartmentShares.ps1) | Department shares and permissions |
| [`06-Configure-DHCP.ps1`](scripts/06-Configure-DHCP.ps1) | DHCP for the isolated network |
| [`07-Onboard-Employee.ps1`](scripts/07-Onboard-Employee.ps1) | Onboard one employee (reuses script 02) |
| [`08-Get-AssetInventory.ps1`](scripts/08-Get-AssetInventory.ps1) | Hardware and OS inventory to CSV |

## Limitations

- A learning lab on one laptop, not a production design.
- One domain controller, which also hosts the file shares; in production, shares belong on a file server.
- Share permissions are granted directly to global groups; domain local groups were not used.
- Write access was tested for one user only (`amartin`); the other users were tested by listing folders.
- Remote asset inventory and macOS administration were tested in the lab, but the documentation has not yet been updated to reflect these tests.
- DNS case: sign-in with the wrong DNS server was not tested.
- Domain join case: diagnostic command output was not captured while the fault was active.
  
-The remaining tickets (T3 and T4) will be completed, and the project documentation will be updated accordingly. I also plan to expand the lab by tackling more complex real-world IT issues, covering a wider range of problems employees may encounter, and developing smart, efficient, and practical solutions that minimize downtime and support business operations.

## Future Improvements

Planned next phases. None of these are implemented yet.

### AI-Powered IT Support Assistant

Connect my RAG system to the lab's technical documentation to help technicians resolve support tickets.

1. **Retrieve:** Index the lab documentation and troubleshooting guides, and return relevant procedures with source citations.
2. **Evaluate:** Measure retrieval accuracy on test questions based on verified lab scenarios, and document failures.
3. **Assist:** Add ticket classification and step-by-step recommendations, clearly separating lab-tested solutions from unverified suggestions. A technician reviews every recommendation before applying it.
4. **Improve:** Add reviewed, resolved cases to the knowledge base and re-run the evaluation.

### Infrastructure and Security

- **Security hardening:** Apply Microsoft security baselines, manage local administrator passwords with Windows LAPS, and separate administrator accounts using a tiered model.
- **Hybrid identity:** Synchronize on-premises users to Microsoft Entra ID, then explore multi-factor authentication and Conditional Access.
- **Resilience and recovery:** Add a second domain controller, enable the AD Recycle Bin, and test backup and restore with a documented recovery runbook.
- **Monitoring:** Centralize security events with Windows Event Forwarding and flag account lockouts and privileged group changes.


## Documentation

- [Setup guide](docs/setup.md)
- [Lab results: checklist and all screenshots](docs/lab-results.md)
- [Troubleshooting cases](troubleshooting/README.md)
- [Linux administration practice](linux/README.md)
- [AI-assisted IT support experiment](ai-support/README.md)
