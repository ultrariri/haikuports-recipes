#!/bin/sh
# hpkg-push.sh: sends the Haiku repository of one architecture from lion
# to fevik (see haikuports/DECISIONS.md, "Publication").
#
# Run by the build machines at the end of release.sh, through SSH: their
# key is limited to this script in ~/.ssh/authorized_keys of lion
# (restrict, from="127.0.0.1", command="…/hpkg-push.sh"), and the
# architecture comes as the SSH command. It can also be run by hand:
#	hpkg-push.sh x86_64
#
# The files come from the NFS share of the build machines
# (~/haiku-vm/shared/hpkg/ultrabill/r1beta6/<architecture>/current) and
# go to /var/www/hpkg.ultrabill.net on fevik, through the SSH entry
# fevik-hpkg (account www-data, rrsync write-only). The packages go
# first, then repo, then repo.sha256: a client never sees an index that
# names a package not sent yet.

set -e

SHARE="$HOME/haiku-vm/shared/hpkg"
BRANCH=r1beta6
LOG="$HOME/haiku-vm/hpkg-push.log"
LOCK="$HOME/haiku-vm/run/hpkg-push.lock"
DESTINATION=fevik-hpkg:

arch="${SSH_ORIGINAL_COMMAND:-$1}"
case "$arch" in
	x86_64|x86_gcc2)	;;
	*)	echo "hpkg-push.sh: unknown architecture '$arch'" >&2; exit 2 ;;
esac

current="ultrabill/$BRANCH/$arch/current"
[ -f "$SHARE/$current/repo" ] && [ -f "$SHARE/$current/repo.sha256" ] \
	|| { echo "hpkg-push.sh: no repository in $SHARE/$current" >&2; exit 1; }

mkdir -p "`dirname "$LOCK"`"
exec 9> "$LOCK"
# Both build machines may finish together: one sending at a time.
flock -w 900 9 || { echo "hpkg-push.sh: still locked" >&2; exit 1; }

send()
{
	# -R keeps the path below $SHARE ("./" marks where it starts), so
	# that the folders are made on fevik; no owner or group is sent: the
	# files belong to www-data, which writes them.
	rsync -rltR --chmod=D755,F644 --exclude='.*.tmp' \
		-e "ssh -o BatchMode=yes" "$@" "$DESTINATION"
}

# set -e does not apply in a list tested by "||": the sends are chained
# with "&&", so that repo is never sent after a failed send.
status=0
{
	echo "== `date '+%F %T'` $arch"
	send --exclude=repo --exclude=repo.sha256 "$SHARE/./$current/" \
		&& send "$SHARE/./$current/repo" \
		&& send "$SHARE/./$current/repo.sha256" \
		&& echo "sent: $current (sha256 `cat "$SHARE/$current/repo.sha256"`)"
} >> "$LOG" 2>&1 || status=$?
if [ $status -ne 0 ]; then
	tail -n 5 "$LOG" >&2
	exit 1
fi

tail -n 1 "$LOG"
