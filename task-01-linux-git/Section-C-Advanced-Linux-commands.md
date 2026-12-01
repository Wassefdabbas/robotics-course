# Section C — Advanced Linux commands


- `find ~ -type f -size +500M 2>/dev/null` (2: stderr / >: redirect output / dev/null: linux file that discards anything sent to it)
---
- `awk -F, '$2=="active" && $3>70 {print $1}' robots.txt` (-F, : separate columnns by ',' / $ for variables / $2 : second coulmn)
---
- In Linux, we have smth called Inode. Each file has an inode (file permissions, owner, size, etc.).
- `hard link:` means creating a new filename with the same inode (like the same file with a different name). Deleting `original.txt` has no effect on `hardlink.txt` because both access the same inode.
- `symbolic link:` means storing the path of `original.txt`, so when deleting `original.txt`, `symlink.txt` has nothing to point to (becomes a broken link).
---
- `ip addr`: Check the local IP address.
- `ip link`: Display network interfaces and their status.
- `ping 192.168.1.30`: Test connectivity with another computer
- `ip route`: Display the routing table and default gateway.
- `ss -tuln`: Display listening TCP/UDP ports
---
- `find ~/robot_ws/logs -type f -name "*.log" -mtime +7` (display / mtime +7: 8 days and more)
- `find ~/robot_ws/logs -type f -name "*.log" -mtime +7 -delete` (delete)
---
- `top`: cpu & ram per process in realtime
- `ps aux --sort=-%cpu`: cpu per process (ps: Process Status)
- `ps aux --sort=-%mem`: RAM per process (aux: a - process  all users / u - user format / x - background process)
- `free -h`: available memory
- `nvidia-smi`: nvidia gpu
- `df -h`: disk usage
- `ps aux --sort=-%mem | head -n 6`: top 5 RAM process (6 with the header)
---
- run in terminal `chmod +x Section-C-Q29-backup_robot_ws.sh && ./Section-C-Q29-backup_robot_ws.sh` 
to test backup create folder in same dir name `robot_ws`
---
- `ps aux | sort -nrk 3 | head -n 5`
- `ps aux`: list all prcoess status with column (USER, PID, %CPU, etc)
- `|`: pipeline, passes that list to the next command
- `sort -nrk 3`: -n numeric sort, -r reverse (highest first), -k 3 sort by column 3 (%CPU)
- `head -n 5`: show only the top 4 (first 5 lines with headline)