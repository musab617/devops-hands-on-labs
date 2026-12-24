# Troubleshooting

## nginx was running, but the site did not answer (planned exercise)

- **Symptom:** `Connection refused` on port 80
- **Checked:** `systemctl` showed nginx as active, `ss -tlnp` showed port 8081
- **Fix:** corrected the port, ran `sudo nginx -t`, restarted nginx
- **Lesson:** a running service is not always listening on the right port

## A log file kept growing (SadServers lab "Saint John")

- **Checked:** found the process with `lsof`
- **Fix:** stopped it with `kill`, then confirmed the log stopped growing
- **Lesson:** find out what a process is before stopping it

## A container lost its data

- **Symptom:** the visit counter went back to 1 after `docker compose down`
- **Fix:** added a named volume for Redis
- **Lesson:** containers are disposable, so important data belongs in a volume
