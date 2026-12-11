# Lab 9 — The help-system scavenger hunt

Pair: <surname> / <partner surname>   Driver first half: <who>
Machine: Windows, PowerShell 7.7.1
Date: 10.12.2026

## What I did

First I downloaded the help files. There is no Russian help, so I used the English one:

```powershell
Update-Help -UICulture en-US -Force
```

### Question 1
Answer: Stop-Service, parameter -Force
Path: Get-Command *service* → Get-Help Stop-Service -Parameter *

### Question 2
Answer: Get-Command -Noun Process
Path: Get-Help Get-Command -Parameter *Noun* → Get-Command -Noun Process

### Question 3
Answer: -Recurse (goes into subfolders), -Depth (limits how many levels deep)
Path: Get-Help Get-ChildItem -Parameter *

### Question 4
Answer: Get-ChildItem -Hidden
Path: Get-Help Get-ChildItem -Parameter * (the description of -Hidden says "To get only hidden items")

### Question 5
Answer: ? → Where-Object, % → ForEach-Object, sort → Sort-Object
Path: Get-Command *alias* → Get-Help Get-Alias -Examples → Get-Alias -Name '[?]', '%', 'sort'

### Question 6
Answer: Get-Content -Path file.txt -Tail 10
Path: Get-Command *content* → Get-Help Get-Content -Parameter *Tail*

### Question 7
Answer: topic about_Comparison_Operators; the case-sensitive equality operator is -ceq
Path: Get-Help about_*comparison*

### Question 8
Answer: property WorkingSet (WorkingSet64), the amount of RAM the process is using right now
Path: Get-Process -Id $PID | Get-Member -MemberType Property → found WorkingSet in the list

### Question 9
Answer: Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, CPU
Path: Get-Command -Noun Object → Get-Help Sort-Object -Parameter *Desc* → Get-Help Select-Object -Parameter *First*

### Question 10
Answer: Test-NetConnection, parameter -Port
Path: Get-Command *connection* → Get-Help Test-NetConnection -Parameter *Port* → Test-NetConnection -ComputerName localhost -Port 135 (TcpTestSucceeded: True)

### Question 11
Answer: Import-Csv, parameter -Delimiter ';' (for example Import-Csv file.csv -Delimiter ';')
Path: Get-Command *csv* → Get-Help Import-Csv -Parameter *Delim*

### Question 12
Answer: MachinePolicy = Undefined, UserPolicy = Undefined, Process = Undefined, CurrentUser = Undefined, LocalMachine = RemoteSigned (effective policy: RemoteSigned). The scopes are explained in about_Execution_Policies
Path: Get-Command *ExecutionPolicy* → Get-Help Get-ExecutionPolicy -Parameter *List* → Get-ExecutionPolicy -List → Get-Help about_*execution*

### Question 13
Answer: Get-WinEvent -LogName System -MaxEvents 20
Path: Get-Command *EventLog* (only BCD commands found, Get-EventLog does not exist in PowerShell 7) → Get-Command *Event* → Get-Help Get-WinEvent -Parameter LogName, MaxEvents → Get-WinEvent -LogName System -MaxEvents 20

### Question 14
Answer: Get-Date returns an object of type System.DateTime; the method that gives the date 30 days from now is AddDays: (Get-Date).AddDays(30) → 9 January 2027
Path: Get-Date | Get-Member -MemberType Method -Name Add* → (Get-Date).AddDays(30)

### Question 15
Answer: parameter -WhatIf (alias -wi); documented in about_CommonParameters, section "Risk management parameters"
Path: Get-Help about_*common* → Get-Help about_CommonParameters | Select-String -Pattern WhatIf

## Result

### CMD comparison (questions 1, 4, 6)

#### CMD, question 1
Command: net stop service_name
Path: net help → net stop /help
Difference: the help of net stop has no parameter like -Force; it only says that stopping one service may stop the services that depend on it.

#### CMD, question 4
Command: dir /A:H
Path: dir /? → under /A, the attribute H means hidden files → dir /A:H

#### CMD, question 6
Command: no direct equivalent. Closest: more +N file.txt (starts output at line N, where N = number of lines minus 10, which has to be found separately)
Path: help → type /? (no parameters except the file name) → more /? (only +n exists, nothing for "last lines")
Difference: PowerShell does it in one step; in CMD I have to count the lines myself.

### Which was harder and why
CMD was harder. In PowerShell I found every answer by the same path: Get-Command *word* → Get-Help command -Parameter *word*. The help listed parameters by name (-Force, -Hidden, -Tail), so searching by a keyword was enough. CMD has no single path: help gives the list of commands, but each command documents itself differently (net stop /help, dir /?, more /?). The parameters I needed often do not exist: net stop has no equivalent of -Force, and for "the last 10 lines" type has no parameters while more can only start at line n (+n), so I have to count the lines myself. That is why question 6 is one command in PowerShell (Get-Content -Tail 10) and has no ready answer in CMD.

## What did not work the first time

- Update-Help first printed red errors: there is no help for the ru-RU language. Fix: `Update-Help -UICulture en-US -Force`. Errors about the modules PowerShellGet and PSResourceGet remain (their help link is broken); they do not affect this lab.
- I first checked the version in the old blue window and saw 5.1 instead of 7. PowerShell 7 was installed, but it starts with the command `pwsh`.
- For question 13, the search `Get-Command *EventLog*` did not find the right command (PowerShell 7 has no Get-EventLog). I widened it to `*Event*` and found Get-WinEvent.

## Evidence

- [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt) — output of the CMD commands for questions 1, 4 and 6 (net stop /help, dir /A:H, more /?)
