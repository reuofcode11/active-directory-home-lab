# Evaluation

AI tool and date used: Claude (Anthropic), 28–29 November 2026. The conversation was in Arabic; entries below are translated and shortened. I wrote my answers myself, without another AI tool, before seeing the AI's reply for these tickets.

| Ticket | My priority and first check | AI priority and addition | Checked in the lab |
|---|---|---|---|
| T1 Finance share | Urgent: network, server and share permissions | High: error message, who else is affected, `GG_Finance_Users` members | Partly: only a single-user access denial was reproduced |
| T2 Locked out | Urgent: Event Viewer for the cause and source of failed attempts | High: verify identity, unlock, then follow up the cause | Yes: lockout, event 4740 and unlock |
| T3 Wallpaper | Normal: device settings and any Group Policy blocking it | Low: `gpresult /r` as the user | Not tested |
| T4 Password entered on unknown link | Critical: security incident, change password now, tell the security team | High: also end sessions, check sign-in logs and the device | Not tested |
| T5 Screen-lock policy missing | Medium: domain membership and `gpresult /r` | Medium: check the OU and run `gpresult /scope computer /r` elevated | Yes: GPO case (cause was the OU) |

Steps that change the system (not read-only): unlocking an account, changing a password, ending sessions.

## My review of the AI suggestions

Written on 29 November after seeing the AI's reply (translated and shortened).

- **T1:** Agree. The error message and the number of affected users show whether the problem is general or tied to certain users, and group membership is an important check. I would not stop there: also confirm the server and share work normally and permissions have not changed. I liked that it gathered information before fixing, which saves time and avoids the wrong fix.
- **T2:** Agree. Verify the person's identity before any account action, then unlock so they can reach the meeting. The event log still matters to find the cause and source so it does not happen again. After unlocking, confirm the user can sign in.
- **T3:** Agree. `gpresult /r` shows the applied policies and whether one blocks the wallpaper change. First rule out the device settings, and run the command from the correct user account.
- **T4:** Agree with the additions. Changing the password is not enough if the attacker already used the credentials: end sessions, review sign-in logs and check the device for malware. I rate it Critical rather than High because it could compromise the account and company data.
- **T5:** A policy depends not only on domain join but also on the computer's OU, because each OU can have different linked policies. Moving the computer to the wrong place removed the policy and moving it back restored it. `gpresult /scope computer /r` helps find the cause.

## First diagnostic steps (prompt 3, ticket T1)

AI suggestion. These steps were not executed as a set in the lab.

Read-only:
1. Get the error message, who is affected and since when.
2. On the client: `Test-NetConnection DC01 -Port 445`
3. On the server: `Get-Service LanmanServer`
4. `Get-SmbShareAccess -Name Finance_Share`
5. `Get-Acl C:\LabShares\Finance | Format-List`
6. `Get-ADGroupMember GG_Finance_Users`

Changes the system (only after the cause is known): adding a user to the group, changing share or folder permissions, restarting the sharing service (disconnects users).

**My review:** Logical and well ordered. I would start with the error message, number of affected users and start time to define the scope, then check port 445, the sharing service, permissions and group membership. No permission change or service restart until the cause is identified and the action is confirmed to fit, since a restart can affect other users.

## Summary from my notes (prompt 4, ticket T5)

Input: my T5 review above. AI summary:

- **Problem:** the policy disappeared after the computer was moved to the wrong place.
- **Cause:** applied policies depend on the computer's OU.
- **Fix:** the computer was moved back.
- **Verification:** the policy applied again; `gpresult /scope computer /r` helps identify applied policies.

**My review:** It matches my experiment and adds no results that did not happen. The main lesson: a computer in the wrong OU can miss a policy even when it is joined to the domain.

## Log analysis (Security event 4740)

- **Facts in the log:** account `amartin` was locked out; caller computer `CLIENT01`.
- **Possible causes given by the AI:** repeated wrong password, a saved old password, or a service using it.
- **What the log does not show:** the cause or the number of attempts. In this lab the cause was wrong passwords entered on purpose.

## Mistakes in AI guidance noticed during the lab build

These happened while following the AI's setup instructions, outside the ticket experiment.

- It said the network properties window could be closed with the X button; afterwards the server had a `169.254.x.x` address and the static IP had to be entered again.
- It told me to restart the client with a power button on the sign-in screen; there was none, so I restarted from PowerShell.
- Its first domain-unjoin command returned "Access is denied"; running it from the local Administrator account was the workaround.

## Not tested

Tickets T3 and T4 were not reproduced in the lab.
