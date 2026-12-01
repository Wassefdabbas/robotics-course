# Section E — Git and real-world troubleshooting

- **Working Directory**: actual files on disk that we working on and edit | `git status`
- **Staging Area**: changes for the next commit | `git add file`
- **Local repository**: save the changes in .git folder | `git commit`
- **Remote repository**: the copy of files on github or gitlab | `git push`


`git status`
`git add .` (or `git add files name`)
`git commit -m "Add project files"` (-m : message)
`git push origin main`

---

- `cd ~/robot_ws`
- `git init`
- `git config user.name "wassefdabbas"`
- `git config user.email "wassef.dabbas@gmail.com"`
- `git add .` (or git add files name)
- `git commit -m "Initial commit"`
- `git branch -M main`
- `git remote add origin git@github.com:USER/REPO.git`
- `git push -u origin main` (-u: upstream tracking)

---

- `git switch main`
- `git switch -c feature/localization` (create and switch)
- `git add .`
- `git commit -m "Add localization changes"`
- `git push -u origin feature/localization` (push to GitHub)
- `git switch main` (back to main)
- `git merge feature/localization` (merge locally)
- `git branch -d feature/localization ` (delete local branch safe: only if merged)

---

- Both engineers modified the same line in `controller.cpp` differently. Git cannot automatically decide which change to keep, so it creates a merge `conflict` that requires manual resolution.
- `HEAD` is the latest commit of the branch you are currently on when running git merge. The section between `<<<<<<< HEAD` and `=======` is your side. The section after `=======` is the incoming branch (feature/navigation)
- Edit the file, delete the three marker lines and keep one correct line: `double max_speed = 1.5;`
- `git add controller.cpp`
- `git commit -m "Resolve merge conflict"`

- `git merge --abort` (This cancels the merge and returns the working tree to its pre-merge state, as far as possible.)

---

- `git reset --soft HEAD~1`: Removes the last commit, keeps changes staged and in the working directory. (need git commit)
- `git reset --mixed HEAD~1`: Removes the last commit, unstages changes but keeps them in the working directory. (need git add, git commit)
- `git reset --hard HEAD~1`: Removes the last commit and discards its changes from staging and the working directory.(delete)
- `git revert HEAD`: Keeps the original commit and creates a new commit to reverse its changes. Best for shared branches.

---

- `git stash push -u -m "WIP slam"` (save the changes temp/ -u: untracked/ -m: message)
- `git switch main`
- `git add fixed files`
- `git commit -m "Fix bug"`
- `git push origin main`
- `git switch feature/slam`
- `git stash pop` (restore unfinished work)


- we can check with `git stash list`

- `git stash applay`: restore changes, and KEEP a copy in stash list
- `git stash pop`: restore changes, and DELETE from stash list

---
```text
A---B---E         (main)
     \
      C---D       (feature)
```
- **merge:** Combines both branches and creates a new merge commit (M), preserving history.
```text
A---B---E-------M    (main)
     \         /
      C-------D      (feature)
```

- **rebase:** Reapplies feature commits on top of main, creating new commits (C', D') and rewriting history.
```text
A---B---E            (main)
         \
          C'---D'    (feature)
```

- Rebase rewrites commit history because it creates new commits with different IDs.

- Rebasing a shared branch can cause problems because other team members may still have the old commits, leading to history conflicts and push/pull issues.

- Merge is safer for shared branches because it preserves the existing commit history.
---          
- a
  - You are authenticated with the wrong GitHub account.
  - Your account with no write permission to this repo.
  - Wrong remote URL (pointing at a repository you do not own)

- b
  - authentication: proving who you are
  - authorization: what you are allowed to do

- c
  - `git remote -v` 
  - Displays the remote repository URLs used for fetching and pushing.

- No. GitHub does not accept account passwords for Git operations over HTTPS. Use a Personal Access Token (PAT) instead.

- e
  - PAT
    - Create a PAT from GitHub Settings > Developer settings > Personal access tokens
    - `git remote set-url origin https://github.com/company/robotics.git`
    - `git push origin feature/navigation` (then username = your GitHub user, password = the token)
    - `git config --global credential.helper store` (this optinal for save the auth)

  - SSH
    - `ssh-keygen -t ed25519 -C "email@ex.com"` (Generate two keys private and public)
    - Add the public key (`~/.ssh/id_ed25519.pub`) to GitHub > Settings > SSH and GPG keys.
    - `git remote set-url origin git@github.com:company/robotics.git` (Change the connection from HTTPS to SSH)
    - `ssh -T git@github.com` (Test the SSH connection)

- No. Authentication only proves your identity we also need write permission on the repository.

- `sudo git push` does not solve the problem because sudo only grants root privileges on the local machine. It does not grant write permissions on GitHub.

---

- `git reflog` (shows the recent movements of HEAD, including the commits before the reset)
- `git reset --hard <commit-hash>` (This moves the current branch back to that commit and restores its files)
- Usually, no. Git generally cannot recover uncommitted changes discarded by git` reset --hard`, because they were not committed or stored in Git's history.
but sometimes can recover them if IDE has local history or backup.

- `git log`: Shows the commit history of the current branch.
- `git reflog`: Shows the history of where HEAD and branch references have pointed, including resets and other movements.

---

- `ls -ld robot_ws` (look first)
- fix owenrship
  - `sudo chown -R "$USER":"$USER" robot_ws`
  - `cd robot_ws`
  - `ls -la`
- Make the startup script executable
  - `chmod u+x scripts/start.sh`
  - `./scripts/start.sh`
- Sync with remote without losing work (no force push)
  - `git status`
  - `git stash push -m "Save work before syncing main"` (saves my tracked changes; untracked files are not needed here)
  - `git fetch origin`
  - `git pull --rebase origin main` (--rebase Q47)
  (if we have conflict, we have to solve it manually then)
  - `git add conflicted-file`
  - `git rebase --continue`
  - `git stash pop` (to get our work)
- Stop tracking build artifacts
  - `nano .gitignore`
  - add `build/` `install/` `log/` 
  - `git status` (they should no longer appear)
- Commit only the intended changes (no `git add .`)
  - `git add config/params.yaml`
  - `git commit -m "Update parameters in params.yaml"`
  - `git add .gitignore`
  - `git commit -m "Ignore colcon build, install and log directories"`
  - `git status`
- Push
  - `git push origin main`

- sudo
  - It is bad practice because it gives commands unnecessary `root` privileges and may create files owned by `root`, causing permission problems. Use `sudo` only when administrator privileges are required.

- main
  - It is bad practice because it can overwrite remote history and remove commits pushed by other team members, resulting in lost work. Use `git pull --rebase` to synchronize changes safely.