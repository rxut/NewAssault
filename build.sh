#!/bin/bash
# Builds System/NewAssault_v<VERSION>.u and .int with the macOS UCC. Run from anywhere.
# The package folder must sit in the Unreal Tournament folder, next to System.
# Clients download the package, so every release gets a new version number in its name.
set -euo pipefail

VERSION=1
PKG=NewAssault_v$VERSION
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
SYS="$ROOT/System"
UCC="${UCC:-/Applications/UnrealTournamentDev.app/Contents/MacOS/UCC}"
INI="$PKG-make.ini"

# UCC compiles ../<package>/Classes, so the versioned name points at this folder's Classes.
mkdir -p "$ROOT/$PKG"
ln -sfn "$HERE/Classes" "$ROOT/$PKG/Classes"
cleanup() {
	rm -f "$ROOT/$PKG/Classes" "$SYS/$INI"
	rmdir "$ROOT/$PKG" 2>/dev/null || true
}
trap cleanup EXIT

cd "$SYS"
rm -f "$PKG.u"

{
	# Paths from the game's own ini, else UCC can't find the stock packages.
	awk '/^\[Core.System\]/{p=1;print;next} /^\[/{p=0} p' UnrealTournament.ini
	echo
	echo "[Engine.Engine]"
	echo "EditorEngine=Editor.EditorEngine"
	echo
	echo "[Editor.EditorEngine]"
	for P in Core Engine Editor UWindow Fire IpDrv UWeb UBrowser UnrealShare UnrealI UMenu Botpack IpServer UTServerAdmin UTMenu UTBrowser $PKG; do
		echo "EditPackages=$P"
	done
} > "$INI"

set +e
"$UCC" make -ini="$INI" -Silent
RC=$?
set -e

if [ $RC -ne 0 ] || [ ! -f "$PKG.u" ]; then
	echo "Build failed"
	exit 1
fi

{
	echo "[Public]"
	echo "Object=(Name=$PKG.NewAssault,Class=Class,MetaClass=Botpack.TournamentGameInfo)"
	echo "Preferences=(Caption=\"NewAssault\",Parent=\"Game Types\",Class=$PKG.NewAssault,Immediate=True)"
} > "$PKG.int"
echo "Built $SYS/$PKG.u"
