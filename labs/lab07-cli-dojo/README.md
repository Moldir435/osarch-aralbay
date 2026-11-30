# Lab 7 — CLI dojo

Pair:None
Machine:Huawei
Date:29.11.2026
Driver first half:Moldir


## What I did

I solved all 20 challenges from the command line only, with no settings windows (the only window I clicked was the UAC prompt in challenge 18). For unfamiliar commands I used `help`, `where` and `findstr` over the built-in help.

## Result

Solved: 20 of 20

| # | challenge | command | time |
|---|-----------|---------|------|
| 1 | Full path of current directory | `cd` | 19:15 |
| 2 | Computer name and account | `hostname` and `whoami` | 19:17 |
| 3 | Create C:\dojo\logs\old and C:\dojo\backup | `mkdir C:\dojo\logs\old C:\dojo\backup` | 19:21 |
| 4 | notes.txt with "dojo started" and the time | `(echo dojo started&time /t) > C:\dojo\notes.txt` | 19:25 |
| 5 | Full path of ping | `where ping` | 19:28 |
| 6 | IPv4, gateway, DNS only | `ipconfig /all \| findstr /i "IPv4 шлюз DNS-серверы"` | 19:32 |
| 7 | Processes to procs.txt, count lines | `tasklist > C:\dojo\procs.txt` and `find /c /v "" C:\dojo\procs.txt` | 19:35 |
| 8 | Start Notepad, find PID, end by PID | `start notepad`, `tasklist \| findstr /i notepad`, `taskkill /PID 2252` | 19:38 |
| 9 | Only ERROR lines of app.log | `findstr ERROR C:\dojo\logs\app.log` | 19:41 |
| 10 | Count of non-INFO lines | `findstr /v "INFO" C:\dojo\logs\app.log \| find /c /v ""` | 19:44 |
| 11 | Copy app.log to backup, sizes with one dir | `copy C:\dojo\logs\app.log C:\dojo\backup`, `dir C:\dojo\logs\app.log C:\dojo\backup\app.log` | 19:45 |
| 12 | dir error to errors.txt, nothing on screen | `dir C:\nothing-here >nul 2> C:\dojo\errors.txt` | 19:50 |
| 13 | gateway OK / DOWN | `ping -n 1 10.17.182.238 >nul && echo gateway OK \|\| echo gateway DOWN` | 19:56 |
| 14 | Lines with user1, case-insensitive, numbered | `findstr /i /n "user1" C:\dojo\logs\app.log` | 20:03 |
| 15 | scores.txt, highest first | `sort /r C:\dojo\scores.txt` | 20:11 |
| 16 | Processes over 50 MB | `tasklist /fi "memusage gt 51200"` | 20:17 |
| 17 | Process listening on TCP 135 | `netstat -ano \| findstr ":135" \| findstr LISTENING`, `tasklist /svc /fi "pid eq 1376"` | 20:26 |
| 18 | dojo.test -> 127.0.0.1, prove, undo, prove | edit `hosts`, `ping -n 1 dojo.test` before and after restoring from `hosts.bak` | 20:34 |
| 19 | Every file under C:\dojo with size | `for /r C:\dojo %f in (*) do @echo %f %~zf` | 20:41 |
| 20 | robocopy mirror with exit codes | `robocopy C:\dojo\logs C:\dojo\backup\logs /MIR /LOG+:C:\dojo\robocopy.log` and `echo %errorlevel%` | 20:47 |

### Notes

**Challenge 14.** The output has 13 lines, not one: `findstr` matches substrings, so `user1` also matches `user10`–`user19` (10 INFO lines) plus the three lines for user1 itself (INFO, ERROR, WARN).

**Challenge 17.** Port 135 is listened on by `svchost.exe` (PID 1376), which hosts the RpcEptMapper and RpcSs services. I excluded the line for port 13579 (javaw, PID 11332): it contains "135" but is a different port.

**Challenge 20.** robocopy exit codes, run by run:

- Run 1, code **1**: app.log was copied, no errors.
- Run 2 (new.txt added), code **1**: one new file was copied.
- Run 3 (new.txt deleted from the source), code **2**: the destination had an extra file that is not in the source, and the mirror removed it.
- Run 4, code **0**: source and copy are identical, nothing to do.

## What did not work the first time

- `help | findstr /i "directory"` found nothing: my help text is in Russian, so the word to search for was "каталог".
- The first Setup created only the folders; app.log and scores.txt were missing (`dir` showed 0 files). I re-ran the Setup commands and the files appeared.
- Challenge 6: the filter `DNS` also matched extra `DNS-суффикс` lines. I changed it to `DNS-серверы`.
- Challenge 12: with only `2>`, the volume label and the `dir` header still appeared on screen. I added `>nul`.
- Challenge 18: first, the cmd window was not elevated ("Access denied", and `net session` returned system error 5), so I opened cmd as administrator. Then the new line was appended glued to the last line of `hosts` (the file had no trailing newline), and `ping` did not see it. I restored the file from `hosts.bak` and added the line again with `echo.` in front, after which `dojo.test` answered from 127.0.0.1.

## Evidence

- [evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) — raw output of the five hardest challenges: 14, 17, 18, 19, 20
