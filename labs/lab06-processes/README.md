# Lab 6 — Live processes and memory pressure
Pair:None  Driver first half:Moldir
Machine:Huawei,  guests: Windows 11 (lab02), Ubuntu Server (lab01)
Date: 23.11.2026

## What I did
Windows guest: started notepad.exe, found it in Task Manager (Details) and Process Explorer.
Linux guest:
    sleep 1800 &
    htop
    ps -o pid,ppid,cmd -p 2088
    ls /proc/2088/fd
Memory pressure (script eat.py allocates 50 MB per 0.5 s):
    free -h            # before, during, after
    sudo journalctl -k | grep -iE 'oom|killed process'
Windows event log:
    Get-WinEvent -FilterHashtable @{LogName='System';ProviderName='Microsoft-Windows-Resource-Exhaustion-Detector'} -MaxEvents 5

## Result
Note: Windows and Linux have no common process, so I compared the tools
on notepad.exe (Windows) and sleep 1800 (Linux).

| | Task Manager | Process Explorer | htop / ps |
|---|---|---|---|
| Process | notepad.exe | notepad.exe | sleep 1800 |
| PID | 7416 | 7416 | 2088 |
| Parent | not shown | explorer.exe (4456) | bash (2056), from ps |
| Memory | 3,784 K (active private working set) | Working Set 17,128 K; Private Bytes 40,056 K | RES 7740 K; VIRT 16112 K |
| Handles / fd | column not found | 996 handles | 3 fd (0, 1, 2) |

Where the tools disagree:
- Same Notepad: 3,784 K in Task Manager vs 17,128 K in Process Explorer.
  Likely cause: different counters (private vs. including shared pages).
- Parent process: shown by Process Explorer and ps, not in Task Manager Details.
- Same idea, different names: handles (Windows) vs file descriptors (Linux),
  Working Set vs RES.

Memory pressure on Linux (1.6 Gi RAM, 1.6 Gi swap):
| | used | free | available | swap used |
|---|---|---|---|---|
| before | 526Mi | 424Mi | 1.0Gi | 12Ki |
| during | 1.5Gi | 79Mi | 66Mi | 634Mi |
| after | 482Mi | 832Mi | 1.1Gi | 15Mi |

Kernel log (15:27:39): oom-killer was invoked and "Out of memory: Killed
process 2529 (python3)". The terminal during the test: [write what you saw].

Windows: no events from Resource-Exhaustion-Detector were found, because
only the Linux guest was put under memory pressure.

## What did not work the first time
- "Select columns" was not available in Task Manager, so handles were not shown there.
- I typed "python 3" instead of "python3": command not found, no load was
  created and the 8 "during" samples were normal. I deleted them and re-ran.
- eat.py had len(1) instead of len(l): TypeError, fixed with sed.
- I first searched the Windows log by Id=2004 and got an unrelated
  Microsoft-Windows-Setup event; I switched to searching by provider.

## Evidence
- [evidence/task-manager1.png](evidence/task-manager1.png) — Notepad PID 7416
- [evidence/process-explorer1.png](evidence/process-explorer1.png) — same process, parent and counters
- [evidence/htop.png](evidence/htop.png) — sleep 1800 in htop
- [evidence/memory-pressure.txt](evidence/memory-pressure.txt) — free -h before/during/after
- [evidence/kernel-log-extract.txt](evidence/kernel-log-extract.txt) — OOM killer entry
- [evidence/windows-event-log1.png](evidence/windows-event-log1.png) — no matching Windows events
