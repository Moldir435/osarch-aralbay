# Lab 10 — The fleet report

Pair:None                       Driver first half:Moldir
Machine:Huawei
Date:17.12.2026


## How to run it

Needs PowerShell 7 (Windows; the live-data part uses Get-CimInstance). From any folder:

    pwsh -File "<path to repo>\labs\lab10-pipeline\scripts\Get-FleetReport.ps1"

It reads input\staff.csv and input\inventory.csv and writes output\fleet-clean.csv and output\fleet-report.html. All paths are built from $PSScriptRoot.


## What was wrong with the input

| Problem | How I found it | Rows | What the script does |
|---|---|---|---|
| Same EmployeeId twice (E1007, E1015) | `Group-Object EmployeeId \| Where-Object Count -gt 1` | 2 | normalises, keeps the first, counts the rest |
| Department spelled 12 ways (FIN, it, I.T., Information Technology, Human Resources, sales with a space...) | `Group-Object Department -CaseSensitive` | 8 | maps to IT, Finance, HR, Sales, Logistics |
| Empty required field (E1014 no Hostname, one row no EmployeeId, E1017 no Department) | `Where-Object` with `.Trim()` on each required field | 3 | FLAGGED, reason in Issue |
| Date as dd.MM.yyyy (E1003, E1009, E1020) | `Where-Object HireDate -notmatch '^\d{4}-\d{2}-\d{2}$'` | 3 | converted to yyyy-MM-dd |
| Ambiguous date 03/04/2023 (E1011) | same command | 1 | FLAGGED |
| Impossible date 2023-02-30 (E1018) | `TryParseExact` | 1 | FLAGGED |
| Spaces and capitals (E1006, E1009, E1011, E1015) | `-cmatch '[A-Z]'` and `.Trim()` comparison | 4 | trim, e-mail to lower case |
| Machine not in inventory (E1018, E1019, one row without id) | `-notin $inv.Hostname` | 3 | FLAGGED, "no machine report" |
| Machines with no owner (ALM-OLD-07, ALM-MTG-01) | reverse `-notin` check | 2 | listed separately in the report |


## Rows

| Rows in | Duplicates removed | Flagged | OK |
|---|---|---|---|
| 25 | 2 | 6 | 17 |

Check: 25 = 17 + 6 + 2.


## What I did

1. Put `staff.csv` and `inventory.csv` into `input/`, replaced `CHANGE-ME` with my hostname `DESKTOP-1HG3BPO` (row E1001).
2. Collected live data of my machine into one object with the same columns as inventory.csv:
   ```powershell
   Get-CimInstance Win32_OperatingSystem, Win32_ComputerSystem, Win32_LogicalDisk
   Get-Uptime
   ```
3. Diagnosed `staff.csv` with read-only commands (`Group-Object`, `Where-Object`, `-notin`). Results are in the table "What was wrong with the input" below.
4. Cleaned the data in the script: trim, lower-case e-mail, department lookup table, `TryParseExact` for dates (`yyyy-MM-dd`, `dd.MM.yyyy`), flags for empty fields, duplicates removed after normalising.
5. Joined people to machines on Hostname, built the "Needs attention" list (`[double]FreeDiskGB -lt 10` or `[double]UptimeDays -gt 30`) and the list of machines with no owner.
6. Exported `fleet-clean.csv` (`Export-Csv`) and `fleet-report.html` (`ConvertTo-Html -Fragment`).
7. Ran the script from `$HOME` by its full path to prove it does not depend on the current folder.


## Result

- 25 rows in, 2 duplicates removed, 6 rows flagged, 17 OK (25 = 17 + 6 + 2).
- 7 machines in "Needs attention", 2 machines with no owner (ALM-OLD-07, ALM-MTG-01).
- Both files are produced from any folder: `output/fleet-clean.csv`, `output/fleet-report.html`.


## What did not work the first time

- **Replacing CHANGE-ME in Notepad.** Find & Replace said it could not find the text, and `Import-Csv` still showed CHANGE-ME in row E1001. I did the replacement from PowerShell instead: `(Get-Content $f -Raw) -replace 'CHANGE-ME', 'DESKTOP-1HG3BPO' | Set-Content $f -NoNewline`, then checked row E1001 again.
- **Wrong PowerShell version.** `$PSVersionTable.PSVersion` showed 5.1, but the lab needs 7 (`Get-Uptime` does not exist in 5.1). `pwsh -v` showed 7.7.1 was installed, so I started `pwsh` and worked there.
- **Decimal comma.** My live data showed `FreeDiskGB` as `348,60` while inventory.csv uses `348.6`, because of the Windows regional settings. That would break comparisons and the CSV. I fixed it by converting the numbers with `.ToString([cultureinfo]::InvariantCulture)`.
- **Obsolete parameter.** `Export-Csv -NoTypeInformation` printed a warning in PowerShell 7. It has no effect there, so I removed it.


## Evidence

- [output/fleet-clean.csv](output/fleet-clean.csv): clean data, one row per person, flagged rows included.
- [output/fleet-report.html](output/fleet-report.html): the report grouped by department.
- [scripts/Get-FleetReport.ps1](scripts/Get-FleetReport.ps1): the script that produced both files.
- [input/staff.csv](input/staff.csv): input with my hostname instead of CHANGE-ME.
