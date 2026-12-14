# Backup

restic backs up `$HOME` to a Backblaze B2 bucket (S3 API) every night at 03:00, from a systemd user timer. If the laptop was off or asleep then, the backup runs after the next boot or login. It is skipped on a metered connection. healthchecks.io emails when a backup fails or doesn't happen.

- `.backup.sh`: backup, then `forget --prune` (7 daily, 4 weekly, 12 monthly snapshots), then `check --read-data-subset=100M`
- `.backup-ignore`: restic exclude patterns
- `.config/systemd/user/backup.{service,timer}`
- `~/.backup-config.sh`: secrets, not tracked

## Setting up a new device

1. Install the dependencies: `sudo apt install restic jq curl`. NetworkManager (`nm-online`, `busctl`) is assumed.
2. In Backblaze, create a private bucket that keeps only the last file version, so that pruning frees space. Create an application key restricted to that bucket.
3. In healthchecks.io, create a check with a 1 day period and a grace time long enough to cover days on metered data or with the laptop off. Copy its ping URL.
4. Create `~/.backup-config.sh` with `chmod 600`. Keep the restic password in the password manager as well: without it, the backups can't be read.
   ```sh
   export RESTIC_REPOSITORY="s3:https://s3.<region>.backblazeb2.com/<bucket>"
   export RESTIC_PASSWORD="<repository password>"
   export AWS_ACCESS_KEY_ID="<B2 keyID>"
   export AWS_SECRET_ACCESS_KEY="<B2 applicationKey>"
   export HEALTHCHECKS_URL="https://hc-ping.com/<uuid>"
   ```
5. Link the files. Copying the units also works, but then repo changes won't reach them.
   ```sh
   ln -s ~/Documents/git/dotfiles/.backup.sh ~/.backup.sh
   ln -s ~/Documents/git/dotfiles/.backup-ignore ~/.backup-ignore
   mkdir -p ~/.config/systemd/user
   ln -s ~/Documents/git/dotfiles/.config/systemd/user/backup.{service,timer} ~/.config/systemd/user/
   ```
6. Initialize the repository: `(. ~/.backup-config.sh && restic init)`. Skip this step when the device reuses an existing repository.
7. Enable the timer: `systemctl --user daemon-reload && systemctl --user enable --now backup.timer`
8. Optional: `loginctl enable-linger` lets the backup run while you're logged out.
9. Test it with `systemctl --user start backup.service`, then check `journalctl --user -u backup.service` and healthchecks.io.

## Usage

- Status: `systemctl --user list-timers backup.timer`, `journalctl --user -u backup.service`
- Any restic command: `(. ~/.backup-config.sh && restic snapshots)`
- Restore: `(. ~/.backup-config.sh && restic restore latest --target /tmp/restore --include /home/<user>/<path>)`

restic keeps the repository's metadata cached in `~/.cache/restic` so that it isn't downloaded from B2 on every run. Deleting the cache is safe, but the next run downloads the metadata again.
