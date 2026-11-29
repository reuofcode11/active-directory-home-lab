# Client cannot join the domain

**Status:** Tested

## Problem
`CLIENT01` was unjoined, its virtual network adapter was disconnected in VirtualBox, and a domain join was attempted.

## Symptoms
With the adapter disconnected, `Add-Computer` failed: "The specified domain either does not exist or could not be contacted."

## Diagnosis
Output of diagnostic commands was not captured. While preparing the case, unjoining from a domain-admin session returned "Access is denied"; it was run again from the local Administrator account. A first local password was rejected for not meeting the length, complexity or history requirements.

## Cause
The disconnected adapter (introduced on purpose).

## Fix
Reconnected the adapter and joined the domain again.

## Verification
After the rejoin, `Get-ADComputer CLIENT01` showed `Enabled: True` in the Workstations OU (the same screenshot also shows the OU moves from case 4). On 29 November, `CLIENT01` reported the domain `corp.example.test` and `Test-ComputerSecureChannel -Verbose` returned `True`.

Evidence: [join error](../screenshots/photo-join-error.jpg), [computer object after rejoin](../screenshots/18-computer-ou-fix.jpg), [secure channel check](../screenshots/26-secure-channel.jpg)

## Reference commands
Useful checks for this symptom; not all of them were run in this lab.

```powershell
ipconfig /all
ping 192.168.10.10
Test-NetConnection 192.168.10.10 -Port 389
nltest /dsgetdc:corp.example.test
w32tm /query /status
```
