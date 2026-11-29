# User cannot access a shared folder

**Status:** Tested

## Problem
`amartin` was removed from `GG_IT_Users` and signed out and in.

## Symptoms
After removal from `GG_IT_Users` and a new sign-in, `amartin` was denied `\\DC01\IT_Share`.

## Diagnosis
`Get-ADPrincipalGroupMembership amartin` showed only Domain Users.

## Cause
`amartin` was no longer a member of the department group.

## Fix
Added `amartin` back to `GG_IT_Users` and confirmed the membership.

## Verification
Signed in as `corp\amartin` on 29 November, `dir \\DC01\IT_Share` returned no error (the folder is empty), while `Finance_Share` returned `Access is denied`.

Evidence: [access denied](../screenshots/photo-share-denied-after-removal.jpg), [membership before and after](../screenshots/17-group-membership-fix.jpg), [access restored](../screenshots/photo-share-restored.jpg)

## Reference commands
Useful checks for this symptom; not all of them were run in this lab.

```powershell
whoami /groups   # as the user
Get-ADPrincipalGroupMembership <user>   # on DC01
Get-SmbShareAccess -Name IT_Share
Get-Acl C:\LabShares\IT | Format-List
```
