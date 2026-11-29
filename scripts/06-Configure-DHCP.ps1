# Installs and configures DHCP for the isolated lab network.
# WARNING: run only when the VM's lab adapter is a VirtualBox Internal Network.
# Never run it on a bridged adapter: it can disrupt a real network.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [switch]$ConfirmIsolatedNetwork,
    [string]$ServerIP = "192.168.10.10"
)

$ErrorActionPreference = "Stop"
if (-not $ConfirmIsolatedNetwork) { throw "Confirm the network is isolated first." }
if (-not (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -eq $ServerIP })) {
    throw "This server does not have the lab IP $ServerIP."
}

Install-WindowsFeature DHCP -IncludeManagementTools | Out-Null
Import-Module DhcpServer, ActiveDirectory
Add-DhcpServerSecurityGroup
Restart-Service DHCPServer

$domainName = (Get-ADDomain).DNSRoot
$fqdn = "$env:COMPUTERNAME.$domainName"
if (-not (Get-DhcpServerInDC | Where-Object { $_.DnsName -eq $fqdn })) {
    Add-DhcpServerInDC -DnsName $fqdn -IPAddress $ServerIP
}

$scopeId = "192.168.10.0"
if (-not (Get-DhcpServerv4Scope | Where-Object { $_.ScopeId.IPAddressToString -eq $scopeId })) {
    Add-DhcpServerv4Scope -Name "Lab Clients" -StartRange 192.168.10.100 `
        -EndRange 192.168.10.200 -SubnetMask 255.255.255.0 -State Active
}
Set-DhcpServerv4OptionValue -ScopeId $scopeId -DnsServer $ServerIP -DnsDomain $domainName
Get-DhcpServerv4Scope
Write-Host "DHCP configured. Verify on the client with: ipconfig /all" -ForegroundColor Green
