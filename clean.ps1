Stop-Service -Name dps, sysmain, pcasvc, eventlog -Force -ErrorAction SilentlyContinue

Remove-Item "$env:TEMP\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:windir\Temp\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:windir\appcompat\Programs\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:windir\appcompat\pca\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:windir\appcompat\AIDD\Buffer\*.txt" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:windir\appcompat\AIDD\ProcessLoadedDllList.db" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:windir\appcompat\AIDD\AIDDProcessLoadedDllListDBdump.txt" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\CustomDestinations\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:APPDATA\Microsoft\Windows\Recent\AutomaticDestinations\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\*" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:windir\Prefetch\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:ProgramData\NVIDIA Corporation\Drs\nvAppTimestamps" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:windir\System32\sru\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:ProgramData\Microsoft\Windows\WER\ReportArchive\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\CrashDumps\*" -Force -Recurse -ErrorAction SilentlyContinue
Remove-Item "$env:windir\System32\winevt\Logs\*" -Force -Recurse -ErrorAction SilentlyContinue

Clear-DnsClientCache
Clear-RecycleBin -Force -Confirm:$false -ErrorAction SilentlyContinue

reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\AppCompatCache" /v AppCompatCache /f 2>$null
reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell" /f 2>$null
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\RecentDocs" /va /f 2>$null
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist" /f 2>$null
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU" /va /f 2>$null
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\AppCompatFlags\Compatibility Assistant\Store" /f 2>$null
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FeatureUsage" /f 2>$null
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\ComDlg32" /f 2>$null
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\TypedPaths" /va /f 2>$null

$bamKey = "SYSTEM\CurrentControlSet\Services\bam\State\UserSettings"
$subkeys = reg query "HKLM\$bamKey" 2>$null | Where-Object { $_ -match "HKEY_" }

$perms = @("\Registry\Machine\$bamKey [1 17]")
foreach ($k in $subkeys) {
    $rel = $k -replace "^HKEY_LOCAL_MACHINE\\", ""
    $perms += "\Registry\Machine\$rel [1 17]"
}
$perms | Set-Content "$env:TEMP\bam_perms.txt"
regini "$env:TEMP\bam_perms.txt" 2>$null

foreach ($k in $subkeys) {
    reg delete $k /f 2>$null
}

$restore = @("\Registry\Machine\$bamKey [2 17]")
$remaining = reg query "HKLM\$bamKey" 2>$null | Where-Object { $_ -match "HKEY_" }
foreach ($k in $remaining) {
    $rel = $k -replace "^HKEY_LOCAL_MACHINE\\", ""
    $restore += "\Registry\Machine\$rel [2 17]"
}
$restore | Set-Content "$env:TEMP\bam_restore.txt"
regini "$env:TEMP\bam_restore.txt" 2>$null

Remove-Item "$env:TEMP\bam_perms.txt" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:TEMP\bam_restore.txt" -Force -ErrorAction SilentlyContinue

Get-WmiObject Win32_Volume |
    Where-Object { $_.DriveLetter -and $_.DriveType -eq 3 } |
    ForEach-Object {
        fsutil usn deletejournal /d $_.DriveLetter 2>$null
    }
