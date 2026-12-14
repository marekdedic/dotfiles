#!/bin/bash
set -uo pipefail

# Exports RESTIC_REPOSITORY, RESTIC_PASSWORD, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY and HEALTHCHECKS_URL (see BACKUP.md)
. "$HOME/.backup-config.sh"

ping() {
	curl -fsS -m 10 --retry 5 --data-raw "${2:-}" "$HEALTHCHECKS_URL$1" >/dev/null || echo "Pinging healthchecks.io failed" >&2
}

# Only numbers: restic's messages can name files
report() {
	local snapshot start end stats
	snapshot=$(restic snapshots --latest 1 --json --no-lock | jq '.[-1]')
	start=$(date -d "$(jq -r .summary.backup_start <<<"$snapshot")" +%s)
	end=$(date -d "$(jq -r .summary.backup_end <<<"$snapshot")" +%s)
	echo "snapshot $(jq -r .short_id <<<"$snapshot"), took $(((end - start) / 60))m $(((end - start) % 60))s"
	stats=$(restic stats --mode raw-data --json --no-lock)
	echo "$(jq .snapshots_count <<<"$stats") snapshots, $(numfmt --to=iec-i --suffix=B "$(jq .total_size <<<"$stats")") in the repository"
}

# After a resume or boot, the network may not be up yet
if ! nm-online -q -t 300; then
	echo "Offline, the backup didn't run" >&2
	exit 1
fi

# NetworkManager's Metered is 1 (yes) or 3 (guessed yes). A skipped run sends no ping, so a long
# stretch on metered data shows as a missing ping in healthchecks.io.
case $(busctl get-property org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager Metered) in
	"u 1" | "u 3")
		echo "Metered connection, the backup was skipped"
		exit 0
		;;
esac

ping /start
if restic backup --exclude-file "$HOME/.backup-ignore" "$HOME" &&
	restic forget --prune --keep-daily 7 --keep-weekly 4 --keep-monthly 12 &&
	restic check --read-data-subset=100M; then
	ping "" "$(report)"
else
	ping /fail
	exit 1
fi
