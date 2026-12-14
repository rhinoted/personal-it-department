# Personal IT Department: audit of a Windows machine, read-only.
#
# What it does:     reads the security state and the installed programs and prints a report.
# What it does NOT: change settings, install anything, or send data.
#                   The update search asks Windows Update, as the Settings page does.
# Usage:            open PowerShell (preferably "as administrator", to see BitLocker, TPM and Secure Boot),
#                   cd to the script's folder, then:
#                   powershell -ExecutionPolicy Bypass -File .\audit-windows.ps1 -Machine laptop | Out-File -Encoding utf8 report.txt
#                   (-ExecutionPolicy Bypass applies only to this run, it does not change settings)
# Redaction:        serial numbers, MAC addresses and Wi-Fi names are not read. Emails (Microsoft account),
#                   SIDs, MACs and public IPv6 are masked before output; for shares created by the user
#                   only the count is printed.

param([string]$Machine = "windows")
$ErrorActionPreference = "SilentlyContinue"
$Version = "audit-windows.ps1 v2"
function Section($t) { "`n## $t" }
function Redact([string]$r) {
  $r = $r -replace '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}', '[PERSONAL-DATA]'
  $r = $r -replace 'S-1-5-21(-\d+)+', '[SID]'
  $r = $r -replace '\b([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}\b', '[MAC]'
  $r -replace '(?<![0-9A-Fa-f:])[23][0-9A-Fa-f]{3}:[0-9A-Fa-f:]{4,}', '[PUBLIC-IP]'
}
# prints at most 40 lines and says how many were left out
function Cut { $l = @($input); $l | Select-Object -First 40; if ($l.Count -gt 40) { "... ($($l.Count - 40) lines left out)" } }
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

& {
"=== IT DEPARTMENT REPORT ==="
"machine: $Machine"
"type: audit-windows"
"date: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
"script: $Version"
"administrator: $admin"
"=== END OF HEADER ==="

Section "system"
$os = Get-CimInstance Win32_OperatingSystem
"os: $($os.Caption) $($os.Version) build $($os.BuildNumber)"
$dv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
"version: $($dv.DisplayVersion) (UBR $($dv.UBR))"
$cs = Get-CimInstance Win32_ComputerSystem
"model: $($cs.Manufacturer) $($cs.Model)"
"ram: $([math]::Round($cs.TotalPhysicalMemory/1GB,1)) GB"
"last boot: $($os.LastBootUpTime)"
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object { "disk $($_.DeviceID) $([math]::Round($_.Size/1GB)) GB, free $([math]::Round($_.FreeSpace/1GB)) GB" }

Section "updates"
"--- latest installed updates:"
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5 | ForEach-Object { "$($_.HotFixID) $($_.InstalledOn)" }
"--- pending updates:"
try {
  $r = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher().Search("IsInstalled=0 and IsHidden=0")
  "pending: $($r.Updates.Count)"
  $r.Updates | Select-Object -First 15 | ForEach-Object { "- $($_.Title)" }
} catch { "search failed" }

Section "antivirus (Microsoft Defender)"
$mp = Get-MpComputerStatus
if ($mp) {
  "real-time protection: $($mp.RealTimeProtectionEnabled)"
  "antivirus enabled: $($mp.AntivirusEnabled)"
  "signatures updated: $($mp.AntivirusSignatureLastUpdated)"
  "last quick scan: $($mp.QuickScanEndTime)"
  "tamper protection: $($mp.IsTamperProtected)"
} else { "Defender status not available (maybe another antivirus is installed)" }
Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntivirusProduct | ForEach-Object { "registered antivirus: $($_.displayName)" }

Section "firewall"
Get-NetFirewallProfile | ForEach-Object { "$($_.Name): enabled=$($_.Enabled) inbound=$($_.DefaultInboundAction)" }

Section "system protections"
$lua = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
"UAC enabled: $($lua.EnableLUA -eq 1) (admin prompt level: $($lua.ConsentPromptBehaviorAdmin))"
$rdp = (Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server').fDenyTSConnections
"remote desktop: $(if ($rdp -eq 0) {'ON'} else {'off'})"
"execution policy: $((Get-ExecutionPolicy -List | ForEach-Object { "$($_.Scope)=$($_.ExecutionPolicy)" }) -join ', ')"
if ($admin) {
  "secure boot: $(Confirm-SecureBootUEFI)"
  $tpm = Get-Tpm; "tpm present: $($tpm.TpmPresent) ready: $($tpm.TpmReady)"
  Get-BitLockerVolume | ForEach-Object { "bitlocker $($_.MountPoint): $($_.ProtectionStatus) ($($_.VolumeStatus))" }
} else { "(secure boot, TPM and BitLocker: administrator rights needed)" }

Section "accounts"
Get-LocalUser | ForEach-Object { "$($_.Name) enabled=$($_.Enabled) last logon=$($_.LastLogon)" }
"--- administrators:"
Get-LocalGroupMember -SID S-1-5-32-544 | ForEach-Object { "$($_.Name) ($($_.PrincipalSource))" }

Section "installed programs"
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
Get-ItemProperty $keys | Where-Object { $_.DisplayName -and -not $_.SystemComponent } |
  Sort-Object DisplayName -Unique | ForEach-Object { "$($_.DisplayName) | $($_.DisplayVersion) | $($_.Publisher)" } | Cut

Section "autostart"
Get-CimInstance Win32_StartupCommand | ForEach-Object { "$($_.Name) ($($_.Location))" }
"--- automatic non-Windows services:"
Get-CimInstance Win32_Service | Where-Object { $_.StartMode -eq 'Auto' -and $_.PathName -notmatch '\\Windows\\' } |
  ForEach-Object { "$($_.Name) state=$($_.State)" } | Cut
"--- non-Microsoft scheduled tasks:"
Get-ScheduledTask | Where-Object { $_.TaskPath -notlike '\Microsoft\*' -and $_.State -ne 'Disabled' } |
  ForEach-Object { "$($_.TaskPath)$($_.TaskName)" } | Cut

Section "network"
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -ne '127.0.0.1' } | ForEach-Object { "ip: $($_.IPAddress)/$($_.PrefixLength)" }
"--- listening ports reachable from outside:"
Get-NetTCPConnection -State Listen | Where-Object { $_.LocalAddress -notin '127.0.0.1','::1' } |
  ForEach-Object { "tcp $($_.LocalAddress):$($_.LocalPort) $((Get-Process -Id $_.OwningProcess).ProcessName)" } | Sort-Object -Unique | Cut
Get-NetUDPEndpoint | Where-Object { $_.LocalAddress -notin '127.0.0.1','::1' } |
  ForEach-Object { "udp $($_.LocalAddress):$($_.LocalPort) $((Get-Process -Id $_.OwningProcess).ProcessName)" } | Sort-Object -Unique | Cut
"--- shared folders:"
$shares = @(Get-SmbShare)
"system: $(($shares | Where-Object { $_.Special } | ForEach-Object { $_.Name }) -join ', ')"
"created by the user: $(@($shares | Where-Object { -not $_.Special }).Count) (names and paths not printed)"

""
"=== END OF REPORT ==="
} | ForEach-Object { Redact "$_" }
