# Lab 12 — Onboarding, twice

Pair:None   Driver first half:Moldir
Machine: Windows host, guest lab01 (Ubuntu Server, VMware)
Date: 27.12.2026

## Target end state

| Item | Windows | Linux |
|---|---|---|
| Account | name given as a parameter | name given as a parameter |
| Groups | Users, employees | own group, employees |
| Home directory | C:\Employees\<name> | /home/<name> |
| Permissions | user: Modify; Administrators, SYSTEM: Full | only the user (700) |
| Password | change at first logon | change at first login |

## Why these groups

A new employee needs an ordinary account and one shared group for staff
resources. No administrator or sudo rights (least privilege).

## What I did

```
sudo bash scripts/onboard.sh aigerim
.\scripts\onboard.ps1 -Name aigerim
```

## Result

Both scripts created the user. The second run refused with exit code 2.

## What did not work the first time

Pasting the script into nano over SSH did not work. I created the file
in Notepad, copied it with scp and removed Windows line endings with sed.

## Evidence

- [windows-before.txt](evidence/windows-before.txt) — Windows before
- [windows-after.txt](evidence/windows-after.txt) — Windows after
- [linux-before.txt](evidence/linux-before.txt) — Linux before
- [linux-after.txt](evidence/linux-after.txt) — Linux after
- [second-run-refusal.txt](evidence/second-run-refusal.txt) — second run refused
