# Section D — Linux permissions and ownership

- `Owner rwx` = 4+2+1 = 7
- `Group r-x` = 4+0+1 = 5
- `Others ---` = 0

- a. Owner can read, write and execute / The group can read and execute (not write) / Others have no access. 
- b. No, The group has no write permission. 
- c. No, Others have no permissions at all. 
- d. 750
---

| Numeric permission | Symbolic permission |
| :---- | :---- |
| `755` | `rwxr-xr-x` |
| `644` | `rw-r--r--` |
| `700` | `rwx------` |
| `640` | `rw-r-----` |
| `770` | `rwxrwx---` |
| `640` | `rw-r-----` |
| `555` | `r-xr-xr-x` |
| `600` | `rw-------` |

---

- `chmod 754 controller.py`
- `chmod rwxr-xr-- controller.py`

---

- `chmod u+x file`
- `chmod g+w file`
- `chmod o-r file`
- `644 -> 760` / `rwxrw----`

---

- `sudo chown developer robot_ws`: change owner
- `sudo chgrp robotics robot_ws`: change group
- `sudo chown -R developer:robotics robot_ws`: recursive (owner and group together/ owner:group)
- `sudo usermod -aG robotics developer`: add developer to the robotics group, -a is essential, without it existing groups are replaced
- `id developer`: verify (also: groups developer, getent group robotics)

---

- we have `drwxr--r--` the group can only read (`r--`)
- `cd` need execute (`x`) 
- so without `x`, `cd workspace` fails, user can just read it.

---
- must run these 3 commands in order

- `find robot_ws -type d -exec chmod 755 {} +` (find all dir in robot_ws/ execute chmod for all results)
- `find robot_ws -type f -exec chmod 644 {} +` (all file will be 644)
- `find robot_ws -type f -name "*.sh" -exec chmod 755 {} +` (all .sh file will be 755)

- we don't use `chmod -R 755 robot_ws` it makes every regular file executable (main.cpp, controller.cpp, params.yaml), which breaks the 644 requirement

---

- `umask 027` (Prevent owner by nothing / group by write / other by everthing)
- files by default have premession `666` after umask `666 - 027`
- 6-0 = 6 / 6-2=4 / 6-7=0
- the new file will be `640`, `rw-r-----`

- dirs by default have premession `777` after umask `777 - 027`
- 7-0 = 7 / 7-2=5 / 7-7=0
- the new dir will be `750`, `rwxr-x---`

---

- `SUID (4000)`: Allows an executable to run with the file owner's privileges instead of the executing user's privileges.

- `SGID (2000)`: Allows an executable to run with the file's group privileges. On dirs, new files inherit the directory's group.

- `Sticky Bit (1000)`: Prevents users from deleting or renaming files owned by other users in a shared directory.

- `-rwsr-xr-x`
  - Regular file (`-`).
  - SUID is enabled (`s`), and the owner also has `x`.
  - Owner has `rwx`, Group and Others have `r-x`.
  - Numeric: `4755`.

- `drwxrwsr-x`
  - Directory (`d`).
  - SGID is enabled (`s`).
  - New files inherit the directory's group.
  - Numeric: `2775`.

- `drwxrwxrwt`
  - Directory (`d`).
  - Sticky bit is enabled (`t`).
  - Users cannot delete or rename files owned by other users.
  - Numeric: `1777`.

- `/temp` is shared dir, multiuser can store temp files
  - all user can create files inside `/temp`
  - users can delete their own files
  - users cannot delete or rename files owned by other users

---


- **Install ACL tools** (imorved method to handel premession)
  - `sudo apt install acl`

- **Create group**
  - `sudo groupadd robotics`

- **Add users to the group**
  - `sudo usermod -aG robotics ahmed`
  - `sudo usermod -aG robotics omar`
  - `sudo usermod -aG robotics sara`

- **Create shared directory**
  - `sudo mkdir -p /opt/robot_project`

- **Set ownership**
  - `sudo chown root:robotics /opt/robot_project`

- **Set permissions and enable SGID**
  - `sudo chmod 2770 /opt/robot_project`

- **Set access ACL** (-m: modify/ owner = 7/ all users in this group get 7/ Maximum effective permissions are 7/ other get 0)
  - `sudo setfacl -m u::rwx,g::rwx,m::rwx,o::--- /opt/robot_project`

- **Set default ACL**
  - `sudo setfacl -d -m u::rwx,g::rwx,m::rwx,o::--- /opt/robot_project`

- **Verify**
  - `ls -ld /opt/robot_project`
  - `getfacl /opt/robot_project`
  - `sudo -u sara touch /opt/robot_project/test.txt`
