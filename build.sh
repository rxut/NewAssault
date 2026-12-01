#!/bin/bash
# Builds System/NewAssault.u (and .int) with the macOS UCC. Run from anywhere.
# The package folder must sit in the Unreal Tournament folder, next to System.
set -euo pipefail

PKG=NewAssault
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS="$HERE/../System"
UCC="${UCC:-/Applications/UnrealTournamentDev.app/Contents/MacOS/UCC}"
INI="$PKG-make.ini"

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
rm -f "$INI"

if [ $RC -ne 0 ] || [ ! -f "$PKG.u" ]; then
	echo "Build failed"
	exit 1
fi

cp "$HERE/System/$PKG.int" "$SYS/$PKG.int"
echo "Built $SYS/$PKG.u"
