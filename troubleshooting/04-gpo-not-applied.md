# Group Policy is not applied

**Status:** Tested

## Problem
`CLIENT01` was moved from the Workstations OU to `CN=Computers` and restarted.

## Symptoms
`gpresult` listed only Default Domain Policy; the screen-lock GPO was missing.

## Diagnosis
`gpresult` and the computer's distinguished name were checked.

## Cause
`CLIENT01` was in `CN=Computers`, where the GPO linked to Workstations does not apply.

## Fix
Moved `CLIENT01` back to the Workstations OU and restarted it.

## Verification
Both GPOs are listed again.

Evidence: [GPO missing](../screenshots/photo-gpo-missing.jpg), [move and fix](../screenshots/18-computer-ou-fix.jpg), [GPO restored](../screenshots/photo-gpo-restored.jpg)

## Reference commands
Useful checks for this symptom; not all of them were run in this lab.

```powershell
gpupdate /force
gpresult /scope computer /r   # elevated
Get-ADComputer CLIENT01 | Select-Object DistinguishedName   # on DC01
```
