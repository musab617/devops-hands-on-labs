# Networking

| Task | Command |
|---|---|
| Show IP addresses | `ip a` |
| Show the gateway | `ip route` |
| Test the connection | `ping -c 3 google.com` |
| Show listening ports | `sudo ss -tlnp` |
| Test a web server | `curl -I http://localhost` |

## Reading the error

| Error | Likely cause |
|---|---|
| Connection refused | The machine answers, but nothing listens on that port |
| Timeout | No answer, often a firewall or a wrong address |
| Could not resolve host | DNS cannot find the name |
