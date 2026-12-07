# Lab 8 — Bandit 0–12, and your first bash script

Pair: Aralbay / <partner surname>   Driver first half: <fill in>
Machine: Windows host (PowerShell), Ubuntu Server guest `lab01`
Date: 06.12.2026

## What I did

### Bandit levels 0–12

No passwords are published here.

| Level | Command(s) | Why it worked |
|---|---|---|
| 0 | `cat readme` | The password was in an ordinary file in the home directory. |
| 1 | `cat ./-` | A file called `-` means "standard input" to commands, so the `./` prefix makes it a path. |
| 2 | `cat "./--spaces in this filename--"` | The quotes keep the spaces inside one name, and `./` stops `--` being read as an option. |
| 3 | `cd inhere`, `ls -a`, `cat ./...Hiding-From-You` | Names that start with a dot are hidden, and `ls -a` shows them. |
| 4 | `file ./*`, `cat ./-file07` | `file` reports the content type, so only the one `ASCII text` file had to be opened. |
| 5 | `find . -type f -size 1033c ! -executable`, `cat ./maybehere07/.file2` | `find` searches by properties (type, size, permissions), so no folder had to be opened by hand. |
| 6 | `find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null`, `cat /var/lib/dpkg/info/bandit7.password` | `find` can filter by owner, group and size across the whole server, and `2>/dev/null` hides the permission errors. |
| 7 | `grep millionth data.txt` | `grep` prints only the lines containing the word, so the huge file did not need reading. |
| 8 | `sort data.txt \| uniq -u` | `uniq` only compares neighbouring lines, so `sort` puts equal lines together and `-u` keeps the one that appears once. |
| 9 | `strings data.txt \| grep "=="` | `strings` pulls readable text out of a binary file, and `grep` picks the line with the `=` signs. |
| 10 | `base64 -d data.txt` | Base64 is an encoding, not encryption, and `-d` turns it back into the original text. |
| 11 | `cat data.txt \| tr 'A-Za-z' 'N-ZA-Mn-za-m'` | ROT13 shifts each letter by 13, and `tr` swaps the letters by that table. |
| 12 | `mktemp -d`, `cp ~/data.txt .`, `xxd -r data.txt > data`, then `file`, `gzip -d`, `bzip2 -d`, `tar -xf` in turn, `cat data8` | The file was a hex dump packed many times in different archive formats, so after each step I checked the type with `file` and chose the matching unpacker until plain text was left. |

### The script `scripts/bandit.sh`

I kept retyping the connection command, so the script wraps it. It takes one argument, the level number.

```bash
#!/bin/bash
if [ $# -ne 1 ]; then
echo "Usage: $0 level "
exit 1
fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then
echo "Level must be a number"
exit 1
fi
ssh "bandit$1@bandit.labs.overthewire.org" -p 2220
```

- No argument: it prints the usage line and exits with code 1.
- An argument that is not a number: it prints `Level must be a number` and exits with code 1.
- Otherwise it connects to that level on port 2220.

Commands used to prepare and check it:

```
chmod +x bandit.sh
./bandit.sh
./bandit.sh abc
script -c "./bandit.sh 5" ../evidence/script-run-level-5.txt
shellcheck bandit.sh
```

## Result

- `bandit.sh` is executable and was run against two levels (0 and 5).
- It refuses to run without an argument, with a clear message.
- ShellCheck 0.11.0 reports no findings (exit code 0).

## What did not work the first time

- **`Connection closed by ... port 2220`.** The first attempts to log in were dropped by the server. The port was reachable, because a blocked port would have timed out. The server is shared and often busy, so I waited and tried again, and it worked.
- **`Permission denied` at the password prompt.** The keyboard was on the Russian layout, so `bandit0` was typed as different characters. The password is not shown while typing, so the mistake was invisible. I switched to the English layout and typed the password by hand.
- **Pasting in the VM console.** Pasting does not work in the Ubuntu guest, so `bandit.sh` and the long commands had to be typed by hand.
- **Unfinished command.** I pressed Enter in the middle of a long command and the shell showed a `>` continuation prompt. `Ctrl+C` cancelled it, and I split the command into two shorter ones.

## Evidence

- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — the script connecting to level 5, with `ls` run on the server.
- [evidence/script-run-level-0.txt](evidence/script-run-level-0.txt) — a second run of the script, against level 0.
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — the script refusing to run without an argument.
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — `shellcheck bandit.sh` with exit code 0, so no findings.
