#!/bin/sh
# Builds suq and installs it as a desktop app.
#   macOS:  $APPDIR/Suq.app                    (APPDIR defaults to /Applications)
#   others: $PREFIX/bin/suq and a .desktop entry (PREFIX defaults to ~/.local)
# Run ./install.sh -u to uninstall.
set -eu

cd "$(dirname "$0")"

uninstall=0
if [ "${1:-}" = -u ]; then
	uninstall=1
fi

# Fails unless every shared library the binary needs ships with the OS,
# i.e. raylib and everything else of ours is linked in statically.
check_static() {
	case "$(uname)" in
	Darwin)
		# Libraries are the indented lines; universal binaries also
		# have an unindented header line per architecture.
		libs=$(otool -L "$1" | awk '/^[ \t]/ { print $1 }' |
		    grep -v -e '^/System/Library/' -e '^/usr/lib/' || true)
		;;
	*)
		# Anything outside the system library directories is ours.
		libs=$(ldd "$1" | awk '/=>/ { print $3 }' |
		    grep -v -E '^/(usr/)?lib(64|32)?/' || true)
		;;
	esac
	if [ -n "$libs" ]; then
		echo "install.sh: $1 links non-system libraries:" >&2
		echo "$libs" >&2
		exit 1
	fi
}

install_mac() {
	app=${APPDIR:-/Applications}/Suq.app
	if [ "$uninstall" = 1 ]; then
		rm -rf "$app"
		echo "removed $app"
		return
	fi

	staged=build/Suq.app
	rm -rf "$staged"
	mkdir -p "$staged/Contents/MacOS"
	cp build/suq "$staged/Contents/MacOS/suq"
	printf 'APPL????' >"$staged/Contents/PkgInfo"
	cat >"$staged/Contents/Info.plist" <<-EOF
	<?xml version="1.0" encoding="UTF-8"?>
	<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
	<plist version="1.0">
	<dict>
		<key>CFBundleName</key>			<string>Suq</string>
		<key>CFBundleDisplayName</key>		<string>Suq</string>
		<key>CFBundleIdentifier</key>		<string>org.suq.Suq</string>
		<key>CFBundleExecutable</key>		<string>suq</string>
		<key>CFBundlePackageType</key>		<string>APPL</string>
		<key>CFBundleShortVersionString</key>	<string>0.$build_number</string>
		<key>CFBundleVersion</key>		<string>$build_number</string>
		<key>CFBundleInfoDictionaryVersion</key>	<string>6.0</string>
		<key>LSApplicationCategoryType</key>	<string>public.app-category.productivity</string>
		<key>NSHighResolutionCapable</key>	<true/>
	</dict>
	</plist>
	EOF
	codesign --force --sign - "$staged" >/dev/null 2>&1 || true

	rm -rf "$app"
	mkdir -p "$(dirname "$app")"
	cp -R "$staged" "$app"
	echo "installed $app"
}

install_unix() {
	prefix=${PREFIX:-$HOME/.local}
	bin=$prefix/bin/suq
	desktop=${XDG_DATA_HOME:-$HOME/.local/share}/applications/suq.desktop
	if [ "$uninstall" = 1 ]; then
		rm -f "$bin" "$desktop"
		echo "removed $bin and $desktop"
		return
	fi

	mkdir -p "$(dirname "$bin")" "$(dirname "$desktop")"
	cp build/suq "$bin.tmp"
	mv "$bin.tmp" "$bin"
	cat >"$desktop" <<-EOF
	[Desktop Entry]
	Type=Application
	Name=Suq
	Comment=Keyboard-driven speaker queue for meetings
	Exec=$bin
	Terminal=false
	Categories=Office;Utility;
	EOF
	echo "installed $bin and $desktop"
}

if [ "$uninstall" = 0 ]; then
	./build.sh
	check_static build/suq
	build_number=$(git rev-list --count HEAD 2>/dev/null || echo 0)
fi

case "$(uname)" in
Darwin)	install_mac ;;
*)	install_unix ;;
esac
