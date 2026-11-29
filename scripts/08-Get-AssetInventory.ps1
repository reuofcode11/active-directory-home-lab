# Collects a basic hardware and OS inventory and exports it to CSV.
# Local:  .\scripts\08-Get-AssetInventory.ps1
# Remote: .\scripts\08-Get-AssetInventory.ps1 -ComputerName DC01,CLIENT01
# Remote collection needs PowerShell remoting (WinRM) and admin rights on the target.

[CmdletBinding()]
param(
    [string[]]$ComputerName = @($env:COMPUTERNAME),
    [string]$OutputPath = ".\output\asset-inventory.csv"
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Path (Split-Path -Parent $OutputPath) -Force | Out-Null

$collect = {
    $ErrorActionPreference = "Stop"
    $os = Get-CimInstance Win32_OperatingSystem
    $system = Get-CimInstance Win32_ComputerSystem
    $cpu = @(Get-CimInstance Win32_Processor)
    $key = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI"
    $lastUser = (Get-ItemProperty -Path $key -ErrorAction SilentlyContinue).LastLoggedOnUser
    [PSCustomObject]@{
        ComputerName     = $env:COMPUTERNAME
        OperatingSystem  = $os.Caption
        OSVersion        = $os.Version
        MemoryGB         = [math]::Round($system.TotalPhysicalMemory / 1GB, 1)
        Processor        = ($cpu.Name -join "; ")
        LastLoggedOnUser = $lastUser
        LastBootTime     = $os.LastBootUpTime
    }
}

$results = foreach ($computer in $ComputerName) {
    $row = [ordered]@{
        Target = $computer; Status = "Collected"; ComputerName = $null; OperatingSystem = $null
        OSVersion = $null; MemoryGB = $null; Processor = $null; LastLoggedOnUser = $null
        LastBootTime = $null; CollectedAt = (Get-Date -Format s); Error = $null
    }
    try {
        if ($computer -in @($env:COMPUTERNAME, "localhost", ".")) { $data = & $collect }
        else { $data = Invoke-Command -ComputerName $computer -ScriptBlock $collect }
        foreach ($name in "ComputerName", "OperatingSystem", "OSVersion", "MemoryGB",
                          "Processor", "LastLoggedOnUser", "LastBootTime") {
            $row[$name] = $data.$name
        }
    }
    catch {
        $row.Status = "Failed"
        $row.Error = $_.Exception.Message
        Write-Warning "${computer}: $($row.Error)"
    }
    [PSCustomObject]$row
}

$results | Export-Csv -LiteralPath $OutputPath -NoTypeInformation -Encoding UTF8
Write-Host "Inventory saved to $OutputPath"
