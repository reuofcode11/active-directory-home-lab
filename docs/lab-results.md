# Lab results

## Verification checklist

- [x] Domain controller is reachable from the client.
- [x] Client DNS resolves the AD domain.
- [x] Client is joined to the domain and located in the Workstations OU.
- [x] Users have the correct Department attribute.
- [x] Re-running provisioning creates no duplicates.
- [x] Offboarded user cannot sign in, was removed from its department group, and is in Disabled Users.
- [x] Each user can open their own department share and is denied on the others (see the access test below).
- [x] Client receives a DHCP lease with the correct DNS server.
- [x] Test user can sign in.
- [x] Users are located in the intended OUs.
- [x] Department groups contain the intended users.
- [x] Password and lockout policy values are confirmed on the domain (the screenshot shows complexity, length, threshold and duration; not the counter reset time).
- [x] The idle client locks after the configured inactivity limit (observed after about 10 minutes; the photo shows only the lock screen).
- [x] `gpresult` confirms the expected GPOs are applied.
- [x] Audit CSV files are generated and reviewed.
- [x] Single-employee onboarding works (`htest` was onboarded and then signed in on `CLIENT01`).
- [x] Asset inventory CSV is generated and checked (`DC01` only).
- [x] Troubleshooting cases are reproduced and fixed (see each case for what was verified).
- [x] Linux exercises are completed with notes.
- [x] AI experiment results are reviewed and recorded (T3 and T4 were not tested in the lab).

## Department access test

| User | Department | `IT_Share` | `HR_Share` | `Finance_Share` |
|---|---|---|---|---|
| `amartin` | IT | [Allowed](../screenshots/photo-share-restored.jpg) | [Denied](../screenshots/24-amartin-hr-denied.jpg) | [Denied](../screenshots/photo-share-restored.jpg) |
| `htest` | HR | [Denied](../screenshots/20-htest-it-finance-denied.jpg) | [Allowed](../screenshots/21-htest-hr-allowed.jpg) | [Denied](../screenshots/20-htest-it-finance-denied.jpg) |
| `mchen` | Finance | [Denied](../screenshots/22-mchen-it-hr-denied.jpg) | [Denied](../screenshots/22-mchen-it-hr-denied.jpg) | [Allowed](../screenshots/23-mchen-finance-allowed.jpg) |

Tested on `CLIENT01` on 29 November with `dir`, after confirming the user with `whoami`. *Allowed* means the empty share was listed without an error; *Denied* means `Access is denied`. Select a result to see its screenshot.

Write access was tested with `amartin`: a file was created and read in `IT_Share`, and creating a file in `HR_Share` was denied ([screenshot](../screenshots/25-write-test.jpg)).

`htest` is a fictional HR user added with the onboarding script for this test, because the original HR user had been offboarded.

## Screenshots

Screenshots are from the lab VMs. Files named `photo-*` are cropped phone photos; some are angled or show parts of the VirtualBox window or macOS menu bar. Reflections in the dark areas of some photos were removed. Clocks inside the VMs use a different time zone from the host.

### AD DS and DNS services running

![AD DS and DNS services running](../screenshots/15-ad-dns-services.jpg)

### OUs, groups, user provisioning and audit

![OUs, groups, user provisioning and audit](../screenshots/03-ou-provisioning-audit.jpg)

### CLIENT01 in the Workstations OU

![CLIENT01 in the Workstations OU](../screenshots/01-client-in-workstations.jpg)

### Re-running provisioning creates no duplicates

![Re-running provisioning creates no duplicates](../screenshots/07-rerun-no-duplicates.jpg)

### Offboarding with preview

![Offboarding with preview](../screenshots/04-offboarding.jpg)

### Disabled Users OU

![Disabled Users OU](../screenshots/02-disabled-users.jpg)

### Offboarded user cannot sign in

![Offboarded user cannot sign in](../screenshots/photo-disabled-signin.jpg)

### Single-employee onboarding

![Single-employee onboarding](../screenshots/05-onboarding.jpg)

### Asset inventory

![Asset inventory](../screenshots/06-asset-inventory.jpg)

### Department shares and permissions

![Department shares and permissions](../screenshots/photo-shares-script.jpg)

### IT user: IT_Share accessible again, Finance_Share denied

![IT user: IT_Share accessible again, Finance_Share denied](../screenshots/photo-share-restored.jpg)

### Onboarding an HR user

![Onboarding an HR user](../screenshots/19-onboarding-hr.jpg)

### HR user denied IT_Share and Finance_Share

![HR user denied IT_Share and Finance_Share](../screenshots/20-htest-it-finance-denied.jpg)

### HR user lists HR_Share

![HR user lists HR_Share](../screenshots/21-htest-hr-allowed.jpg)

### Finance user denied IT_Share and HR_Share

![Finance user denied IT_Share and HR_Share](../screenshots/22-mchen-it-hr-denied.jpg)

### Finance user lists Finance_Share

![Finance user lists Finance_Share](../screenshots/23-mchen-finance-allowed.jpg)

### IT user denied HR_Share

![IT user denied HR_Share](../screenshots/24-amartin-hr-denied.jpg)

### Write test: allowed in IT_Share, denied in HR_Share

![Write test: allowed in IT_Share, denied in HR_Share](../screenshots/25-write-test.jpg)

### Client domain membership and secure channel

![Client domain membership and secure channel](../screenshots/26-secure-channel.jpg)

### DNS fault: lookup fails

![DNS fault: lookup fails](../screenshots/27-dns-failure.jpg)

### DNS restored: lookup returns the domain address

![DNS restored: lookup returns the domain address](../screenshots/28-dns-restored.jpg)

### Group membership audit

![Group membership audit](../screenshots/11-group-audit.jpg)

### Password policy and offboarded account

![Password policy and offboarded account](../screenshots/08-password-policy.jpg)

### Screen-lock GPO: 600 seconds

![Screen-lock GPO: 600 seconds](../screenshots/09-screen-lock-gpo.jpg)

### gpresult on the client

![gpresult on the client](../screenshots/10-gpresult-client.jpg)

### Idle client locked

![Idle client locked](../screenshots/photo-screen-locked.jpg)

### DHCP scope

![DHCP scope](../screenshots/12-dhcp-server.jpg)

### Client DHCP lease

![Client DHCP lease](../screenshots/13-dhcp-client.jpg)
