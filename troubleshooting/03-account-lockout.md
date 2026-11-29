# User is locked out

**Status:** Tested

## Problem
A wrong password was entered repeatedly for `amartin` on `CLIENT01`.

## Symptoms
After repeated wrong passwords, `amartin` was locked out (`LockedOut: True`).

## Diagnosis
Security event 4740 on `DC01` names `amartin` as the locked account and `CLIENT01` as the caller computer.

## Cause
Wrong passwords entered on purpose until the lockout threshold was reached.

## Fix
Ran `Unlock-ADAccount -Identity amartin`.

## Verification
`LockedOut: False`, and `amartin` signed in on the client again afterwards (see the share access case).

Evidence: [unlock](../screenshots/16-lockout-unlock.jpg), [event 4740](../screenshots/14-event-4740.jpg)

## Reference commands
Useful checks for this symptom; not all of them were run in this lab.

```powershell
Search-ADAccount -LockedOut
Get-ADUser <user> -Properties LockedOut, BadLogonCount
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 5   # on DC01, if auditing is enabled
```
