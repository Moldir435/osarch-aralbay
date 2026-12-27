# Lab 11 — One tool, two shells

Pair:None   Driver first half:Moldir
Machine:Windows host (PowerShell 7), guest lab01 (Ubuntu Server, VMware)
Date:27.12.2026

## What I did

```
pwsh -ExecutionPolicy Bypass -File scripts\tool.ps1
bash scripts/tool.sh
shellcheck scripts/tool.sh
crontab -l
Register-ScheduledTask -TaskName "Lab11Disk" ...
```

## Result

| Menu entry | PowerShell | bash |
|---|---|---|
| Disk usage | Get-PSDrive | df -h |
| Ten largest files | Get-ChildItem, Sort-Object | find, sort, sed |
| Last 20 log entries | Get-WinEvent | journalctl -n 20 |
| Logged-on users | Get-CimInstance | loginctl list-sessions |

Disk usage and logs were short in both shells. The ten largest files
entry was easier in PowerShell: Get-ChildItem returns objects, so I
sorted by the Length property. In bash I had a line of text, so I had
to print size and path with find -printf and then sort the text.

## What did not work the first time

- tool.ps1 failed with a parser error in Windows PowerShell: the Russian
  text was read with the wrong encoding. Running it in PowerShell 7 fixed it.
- `who` showed 1000 instead of my user name. The log showed AppArmor
  denying `who` access to /etc/passwd. I used `loginctl list-sessions`.

## Evidence

- [session-powershell.txt](evidence/session-powershell.txt) — PowerShell menu run
- [session-bash.txt](evidence/session-bash.txt) — bash menu run
- [bad-input-handling.txt](evidence/bad-input-handling.txt) — wrong input in both tools
- [shellcheck-clean.txt](evidence/shellcheck-clean.txt) — no findings
- [scheduled-run-proof.txt](evidence/scheduled-run-proof.txt) — cron and Task Scheduler runs
