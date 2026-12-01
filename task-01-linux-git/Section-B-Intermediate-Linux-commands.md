# Section B — Intermediate Linux commands

- `find ~ -type f -name "*.cpp"` (~ home / -type f : file /)
---
- `grep -ri --include="*.log" "ERROR" ~` (-r recursively / -i ignor cases / --include all files end with .log / "the word" / path)
---
- `grep -c "WARNING" robot.log` (-c counts matching lines)
---
- `echo "Robot started" > robot.log` overwrites the file (or creates it).
- `echo "Robot started" >> robot.log` appends new content to the end of the file without deleting existing content (or creates it).
---
- `python3 navigation.py > output.log 2> errors.log` redirects stdout (file descriptor 1) and 2> redirects stderr (file descriptor 2).
---
- `df -h` (shows free space per filesystem -h human easy to read)
- `du -sh robot_ws` (total for the directory -h human easy to read)
---
- `tar -czvf robot_backup.tar.gz robot_ws` create (c), gzip comprass (z), verbose show the process(v), file (f)
- `tar -xzvf robot_backup.tar.gz` extract (x)
---
| Symbol | Function | Example |
|---|---|---|
| `\|` | Pipe: passes output of one command as input to another | `uv pip list \| grep "numpy"` |
| `&&` | Runs the next command only if the previous succeeds | `mkdir build && cd build` |
| `\|\|` | Runs the next command only if the previous fails | `cd robot_ws \|\| echo "missing"` |
| `&` | Runs a command in the background | `python3 test.py &` |
| `*` | Wildcard: matches any number of characters | `ls *.log` |
| `$` | Variable expansion: retrieves a variable's value | `echo $HOME` |
| `$( )` | Command substitution: executes a command and uses its output | `echo $(date)` |
| `$$` | Returns the current shell's PID | `echo $$` |