# TEMPORARY proof helper for #168081 — runs as efsuser in a fresh logon, with its EFS cert expired
# and self-signed EFS cert generation disabled: the OS can no longer CREATE an encrypted file for
# this user (Windows 11 Home shape), but can still decrypt the files encrypted earlier. Never merges.
$root = 'C:\efsproof'; $src = "$root\resB"; $cfg = Get-Content "$root\cfg.json" | ConvertFrom-Json
$tmp = "$root\b-tmp"; New-Item -ItemType Directory -Force $tmp | Out-Null
"whoami: $(whoami) now: $(Get-Date -Format o)" | Out-File -Encoding utf8 "$root\logs\b-run.log"
Get-ChildItem Cert:\CurrentUser\My | ForEach-Object { "CERT $($_.Thumbprint) NotAfter=$($_.NotAfter)" } | Out-File -Append -Encoding utf8 "$root\logs\b-run.log"
'fresh' | Set-Content "$tmp\fresh.txt"
cipher.exe /e "$tmp\fresh.txt" 2>&1 | Out-File -Append -Encoding utf8 "$root\logs\b-run.log"
"FRESH ATTR: $((Get-Item "$tmp\fresh.txt").Attributes)" | Out-File -Append -Encoding utf8 "$root\logs\b-run.log"
& $cfg.python "$root\proof\py_probe.py" "$src\stage-msix-update.ps1" $tmp 'userB-ntfs-expired-cert' 2>&1 | Out-File -Encoding utf8 "$root\logs\probe-userB.log"
$env:TEMP = $tmp; $env:TMP = $tmp
foreach ($leg in 'base', 'head') {
  & $cfg.node "$root\b\$leg.cjs" $leg "$src\stage-msix-update.ps1" "$src\update-relaunch-waiter.ps1" "$root\update.appinstaller" 2>&1 | Out-File -Encoding utf8 "$root\logs\leg-$leg-noefs.log"
}
New-Item -ItemType File -Force "$root\logs\b-run.done" | Out-Null
