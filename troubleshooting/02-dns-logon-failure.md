# Wrong DNS server breaks name lookup

**Status:** Tested (lookup only; sign-in with wrong DNS not tested)

## Problem
The DNS server on the joined client was set to the unused address `192.168.10.250`. The fault was run on 28 November and repeated on 29 November to capture the failed lookup.

## Symptoms
`nslookup corp.example.test` sent requests to `192.168.10.250`, timed out and returned no address.

## Diagnosis
`ipconfig /all` (first run) and the `nslookup` output (second run) showed the wrong DNS server.

## Cause
The client DNS setting pointed to an unused address.

## Fix
First run: set the DNS server back to `192.168.10.10` and flushed the DNS cache. Second run: reset the adapter to automatic DNS (`-ResetServerAddresses`, the client uses DHCP) and cleared the cache.

## Verification
After both runs, `nslookup corp.example.test` returned `192.168.10.10`. It also printed timeouts and `Server: UnKnown`; their cause was not investigated.

Evidence: [failed lookup](../screenshots/27-dns-failure.jpg), [restored lookup](../screenshots/28-dns-restored.jpg), [first run: wrong setting and fix](../screenshots/photo-dns-fix.jpg)

## Reference commands
Useful checks for this symptom; not all of them were run in this lab.

```powershell
ipconfig /all
nslookup corp.example.test
ipconfig /flushdns
nltest /dsgetdc:corp.example.test
```
