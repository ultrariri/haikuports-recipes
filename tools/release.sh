#!/bin/sh
# release.sh: builds the packages of this machine's architecture and
# publishes them in the Haiku repository of ultrabill (see
# haikuports/DECISIONS.md, "Publication").
#
#	haiku64 (x86_64):		financial, sqlcipher(_devel), sqlite(_devel)
#	haiku32 (x86_gcc2, x86):	the same with the _x86 suffix
#
# 1. git pull, then "jam package" of Financial ("setarch x86 jam" on x86).
# 2. Copy of the packages to the NFS folder shared with lion
#    (/boot/home/shared = lion:~/haiku-vm/shared), under
#    hpkg/ultrabill/r1beta6/<architecture>/current/packages; an older
#    version of a package goes to hpkg-superseded/<architecture>, which is
#    not published.
# 3. Repository index of this architecture: repo.info, repo (package_repo,
#    which only Haiku has), repo.sha256.
# 4. lion is told by SSH (key limited to hpkg-push.sh): it sends the
#    repository to fevik at once.
#
# SQLCipher and SQLite are the packages built by haikuporter from
# haikuports/dev-db (in /boot/home/dev/haikuports/packages); _debuginfo
# packages are not published.
#
# Usage: release.sh			build, copy, index, then tell lion
#        release.sh --no-push	the same, without telling lion

set -e

REPOSITORY=/boot/home/dev/haiku
PORTS_PACKAGES=/boot/home/dev/haikuports/packages
SHARE=/boot/home/shared
PUSH_KEY=/boot/home/config/settings/ssh/hpkg_push
LION=debian@10.0.2.2
BASE_URL=https://hpkg.ultrabill.net
BRANCH=r1beta6

push=yes
case "$1" in
	"")			;;
	--no-push)	push=no ;;
	*)			echo "Usage: $0 [--no-push]" >&2; exit 2 ;;
esac

die()
{
	echo "release.sh: $*" >&2
	exit 1
}

case "`getarch`" in
	x86_64)		arch=x86_64; suffix=; jam="jam" ;;
	x86_gcc2)	arch=x86_gcc2; suffix=_x86; jam="setarch x86 jam" ;;
	*)			die "unknown architecture `getarch`" ;;
esac

df "$SHARE" | grep -q "File System: nfs4" \
	|| die "$SHARE is not mounted (NFS of lion)"

current="$SHARE/hpkg/ultrabill/$BRANCH/$arch/current"
superseded="$SHARE/hpkg-superseded/$arch"
mkdir -p "$current/packages" "$superseded"

# 1. Financial
cd "$REPOSITORY"
git pull -q --ff-only
cd financial
$jam -q package

# Name of a package file, read from the package itself.
packageName()
{
	package list -i "$1" | sed -n 's/^[[:space:]]*name: //p'
}

# Newest file of a package among the given files (by modification time).
newest()
{
	ls -t "$@" 2>/dev/null | head -n 1
}

# Copies a package to the share (under a temporary name, then renamed, so
# that lion never sends a half-written file), after moving the other
# versions of the same package aside.
publish()
{
	file="$1"
	[ -f "$file" ] || die "missing package: $file"
	name=`packageName "$file"`
	base=`basename "$file"`
	for old in "$current/packages"/*.hpkg; do
		[ -f "$old" ] || continue
		[ "`basename "$old"`" = "$base" ] && continue
		[ "`packageName "$old"`" = "$name" ] || continue
		mv "$old" "$superseded/"
		echo "superseded: `basename "$old"`"
	done
	cp "$file" "$current/packages/.$base.tmp"
	mv "$current/packages/.$base.tmp" "$current/packages/$base"
	echo "published: $base"
}

publish "`newest objects/financial$suffix-*-$arch.hpkg`"
for port in sqlcipher sqlite; do
	publish "`newest "$PORTS_PACKAGES/$port$suffix"-[0-9]*-$arch.hpkg`"
	publish "`newest "$PORTS_PACKAGES/$port${suffix}_devel"-[0-9]*-$arch.hpkg`"
done

# 3. Repository index
cat > "$current/repo.info" <<EOF
name ultrabill
vendor "ultrabill"
summary "Haiku packages of ultrabill: Financial, and the libraries it needs"
priority 2
baseurl $BASE_URL/ultrabill/$BRANCH/$arch/current
identifier tag:ultrabill.net,2026:repositories/ultrabill/$BRANCH/$arch
architecture $arch
EOF

work=`mktemp -d /tmp/release.XXXXXX`
cp "$current/repo.info" "$work/repo.info"
package_repo create -q -C "$work" "$work/repo.info" \
	"$current/packages"/*.hpkg
sha256sum "$work/repo" | cut -d ' ' -f 1 > "$work/repo.sha256"
cp "$work/repo" "$current/.repo.tmp"
mv "$current/.repo.tmp" "$current/repo"
cp "$work/repo.sha256" "$current/.repo.sha256.tmp"
mv "$current/.repo.sha256.tmp" "$current/repo.sha256"
rm -r "$work"
echo "index: `package_repo list "$current/repo" | grep -c .` lines," \
	"sha256 `cat "$current/repo.sha256"`"

# 4. lion sends the repository to fevik
if [ $push = yes ]; then
	[ -f "$PUSH_KEY" ] || die "missing SSH key $PUSH_KEY"
	ssh -i "$PUSH_KEY" -o BatchMode=yes -o IdentitiesOnly=yes "$LION" "$arch"
else
	echo "not sent (--no-push)"
fi
