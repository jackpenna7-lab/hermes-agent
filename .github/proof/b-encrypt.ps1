# TEMPORARY proof helper for #168081 — runs as the throwaway local user efsuser. Never merges.
$root = 'C:\efsproof'; $d = "$root\resB"; $log = "$root\logs\b-encrypt.log"
New-Item -ItemType Directory -Force $d | Out-Null
Copy-Item "$root\plain\*.ps1" $d -Force
"whoami: $(whoami)" | Out-File -Encoding utf8 $log
cipher.exe /e /a "$d\stage-msix-update.ps1" "$d\update-relaunch-waiter.ps1" 2>&1 | Out-File -Append -Encoding utf8 $log
Get-ChildItem $d | ForEach-Object { "ATTR $($_.Name): $($_.Attributes)" } | Out-File -Append -Encoding utf8 $log
cipher.exe /c "$d\stage-msix-update.ps1" 2>&1 | Out-File -Append -Encoding utf8 $log
Get-ChildItem Cert:\CurrentUser\My | ForEach-Object { "CERT $($_.Thumbprint) NotAfter=$($_.NotAfter) EKU=$($_.EnhancedKeyUsageList.ObjectId -join ',')" } | Out-File -Append -Encoding utf8 $log
New-Item -ItemType File -Force "$root\logs\b-encrypt.done" | Out-Null
