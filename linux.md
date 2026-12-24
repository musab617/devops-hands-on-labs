# Linux

| Task | Command |
|---|---|
| Make a script executable | `chmod +x script.sh` |
| Change the group of a file | `sudo chgrp group file` |
| Check a service | `systemctl status nginx` |
| Restart a service | `sudo systemctl restart nginx` |
| Follow a log live | `tail -f file.log` |
| Find which program uses a file | `lsof file.log` |
| Edit scheduled jobs | `crontab -e` |

**Key lesson:** use `sudo` only when a task needs it, and give files no more access than necessary.
