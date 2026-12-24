#!/bin/sh
# Installs the vista-forge toolkit on Linux (Intel or AMD, x86_64):
#
#   curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh
#
# It downloads the newest release's Linux archive and SHA256SUMS, checks the
# archive against its checksum, unpacks it into ~/vista-toolkit/<version>,
# points ~/vista-toolkit/current at that folder, and puts `current` on
# your PATH in your shell's start-up file. When VS Code's `code` is on PATH,
# it then installs the toolkit's VS Code extensions, M Language Tools, VistA
# Compass and (from 0.1.14) VistA Atlas, into it; in WSL it says how to add them instead.
# Last, it removes the toolkit's earlier releases from ~/vista-toolkit.
# `sh -s -- --help` lists the options. The Mac has its own script,
# install-mac.sh.
set -eu

REPO=https://github.com/vista-forge/toolkit-releases
PLATFORM=linux_amd64
ME=install-linux.sh

usage() {
	cat <<'EOF'
Installs the vista-forge toolkit on Linux (Intel or AMD).

Options (after `| sh -s --` when the script is piped):
  --version V        install release V, such as 0.1.8, instead of the newest
  --dir DIR          install under DIR instead of ~/vista-toolkit
  --no-modify-path   leave your shell's start-up files alone and print the
                     line that puts the toolkit on your PATH
  --from DIR         install from DIR, a folder holding a release's Linux
                     archive and its SHA256SUMS, instead of downloading
  --no-vscode        leave VS Code alone: do not install the toolkit's
                     VS Code extensions into it
  --help             print this and stop
EOF
}

say() { printf '%s\n' "$*"; }
die() {
	printf '%s: %s\n' "$ME" "$*" >&2
	exit 1
}

version='' dir=$HOME/vista-toolkit modify_path=1 from='' vscode=1
while [ $# -gt 0 ]; do
	case $1 in
	--version)
		[ $# -ge 2 ] || die "--version needs a release, such as 0.1.8"
		version=${2#v}
		shift 2
		;;
	--dir)
		[ $# -ge 2 ] || die "--dir needs a folder"
		dir=$2
		shift 2
		;;
	--from)
		[ $# -ge 2 ] || die "--from needs a folder"
		from=$2
		shift 2
		;;
	--no-modify-path)
		modify_path=0
		shift
		;;
	--no-vscode)
		vscode=0
		shift
		;;
	-h | --help)
		usage
		exit 0
		;;
	*) die "unknown option $1; --help lists the options" ;;
	esac
done
[ -z "$version" ] || [ -z "$from" ] || die "give --version or --from, not both"

case $(uname -s) in
Linux) ;;
Darwin) die "this is a Mac: install with install-mac.sh instead" ;;
*) die "the toolkit is built for Linux and the Mac; this is $(uname -s)" ;;
esac
case $(uname -m) in
x86_64 | amd64) ;;
*) die "the Linux toolkit is built for Intel or AMD (x86_64); this machine is $(uname -m)" ;;
esac

if [ -n "$from" ]; then
	base=$from
elif [ -n "$version" ]; then
	base=$REPO/releases/download/v$version
else
	base=$REPO/releases/latest/download
fi

# All work is done in a folder beside the install, so the finished folder is
# moved into place in one step; on any failure it goes, and so does the
# install folder if this run made it and left it empty.
dir_existed=0
[ -d "$dir" ] && dir_existed=1
mkdir -p "$dir"
dir=$(cd "$dir" && pwd)
tmp=$(mktemp -d "$dir/.install.XXXXXX")
cleanup() {
	rm -rf "$tmp"
	[ $dir_existed = 1 ] || rmdir "$dir" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 1' INT TERM

# get copies the release file $1 into $tmp, from --from's folder or the web.
get() {
	if [ -n "$from" ]; then
		cp "$from/$1" "$tmp/$1" 2>/dev/null || die "no $1 in $from"
	elif command -v curl >/dev/null 2>&1; then
		curl -fsSL -o "$tmp/$1" "$base/$1" || die "could not download $base/$1"
	elif command -v wget >/dev/null 2>&1; then
		wget -q -O "$tmp/$1" "$base/$1" || die "could not download $base/$1"
	else
		die "downloading needs curl or wget; install one and run this again"
	fi
}

get SHA256SUMS
line=$(grep "_${PLATFORM}\.tar\.gz\$" "$tmp/SHA256SUMS" | head -n 1) || true
[ -n "$line" ] || die "that release has no Linux archive ($PLATFORM) in its SHA256SUMS"
sum=${line%% *}
archive=${line##* }
archive=${archive#\*}
release=${archive#vista-forge-toolkit_}
release=${release%_"$PLATFORM".tar.gz}
case $archive$release in
*/* | *[!A-Za-z0-9._-]*) die "SHA256SUMS names an archive this script will not unpack: $archive" ;;
esac

get "$archive"
got=$(sha256sum "$tmp/$archive" | cut -d ' ' -f 1)
[ "$got" = "$sum" ] || die "the checksum of $archive is $got, but SHA256SUMS says $sum: nothing was installed"
say "Checked $archive against SHA256SUMS."

dest=$dir/$release
if [ -e "$dest" ]; then
	say "$dest is already there and was left as it is."
else
	mkdir "$tmp/unpacked"
	tar -xzf "$tmp/$archive" -C "$tmp/unpacked"
	set -- "$tmp/unpacked"/*
	[ $# = 1 ] && [ -d "$1" ] || die "$archive does not hold one folder"
	mv "$1" "$dest"
	say "Unpacked it into $dest."
fi
ln -sfn "$release" "$dir/current"
bin=$dir/current

for prog in m v; do
	out=$("$bin/$prog" --version -o text </dev/null 2>&1) || die "$bin/$prog does not run: $out"
	say "  $prog  commit $(say "$out" | sed -n 's/^commit  *//p' | head -n 1)"
done

path_line="export PATH=\"$bin:\$PATH\""
case $(basename "${SHELL:-}") in
bash) rc=$HOME/.bashrc ;;
zsh) rc=$HOME/.zshrc ;;
*) rc='' ;;
esac
on_path=1
if [ $modify_path = 0 ] || [ -z "$rc" ]; then
	on_path=0
	say "To put the toolkit on your PATH, add this line to your shell's start-up file:"
	say "  $path_line"
elif [ -f "$rc" ] && grep -qxF "$path_line" "$rc"; then
	say "$rc already puts $bin on your PATH."
else
	printf '\n# The vista-forge toolkit, added by %s\n%s\n' "$ME" "$path_line" >>"$rc"
	say "Added $bin to your PATH in $rc."
fi

for prog in m v; do
	other=$(command -v "$prog" 2>/dev/null) || continue
	case $other in
	"$dir"/*) ;;
	*) say "Note: another $prog is on your PATH, at $other. The toolkit's PATH line puts its own first, unless a start-up file puts that folder ahead of it later." ;;
	esac
done

# The YottaDB route runs its VistA in Docker. In releases up to 0.1.8,
# Docker installed and stopped also makes every command on an IRIS VistA
# refuse (measured on 0.1.4 and 0.1.8); later releases answer.
if ! command -v docker >/dev/null 2>&1; then
	say "Docker is not installed: a VistA on IRIS needs none, and the YottaDB route runs its VistA in Docker."
elif ! docker info </dev/null >/dev/null 2>&1; then
	case $release in
	0.0.* | 0.1.[0-8]) say "Docker is installed but not running. Start it before using m and v: the YottaDB route needs it, and with $release so does a VistA on IRIS." ;;
	*) say "Docker is installed but not running. The YottaDB route needs it running; a VistA on IRIS does not." ;;
	esac
fi

# The toolkit's VS Code extensions, from its vscode/ folder (two in releases
# from 0.1.6, VistA Atlas the third from 0.1.14), installed with VS Code's own `code` program, found on PATH,
# where VS Code's packages put it (/usr/bin/code, /snap/bin/code). M
# Language Tools goes first: VistA Compass depends on it; VistA Atlas is
# third and, as the script is served for every release, only when the
# release carries it. --force makes
# VS Code hold this release's extensions even when it had newer ones. A
# failure here leaves the toolkit installed: it is said, with the way to
# install by hand, and the script carries on. In WSL a `code` on PATH is
# Windows' VS Code, and where it would put an extension is unmeasured, so
# the script says how to add them in VS Code's WSL window instead.
vsix_dir=$bin/vscode
atlas=''
files_word=two
if [ -f "$vsix_dir/vista-atlas.vsix" ]; then
	atlas=vista-atlas.vsix
	files_word=three
fi
by_hand="in VS Code, use Extensions → … → Install from VSIX… on the $files_word files in $vsix_dir, m-language-tools.vsix first"
# WSL's kernels name Microsoft in their release: WSL2's 6.6.87.2-microsoft-standard-WSL2.
wsl=0
case $(uname -r) in *[Mm]icrosoft*) wsl=1 ;; esac
if [ $vscode = 1 ]; then
	if [ ! -f "$vsix_dir/m-language-tools.vsix" ] || [ ! -f "$vsix_dir/vista-compass.vsix" ]; then
		say "Release $release carries no VS Code extensions (they are in releases from 0.1.6): VS Code was left alone."
	elif [ $wsl = 1 ]; then
		say "This is WSL, so VS Code was left alone. To add the toolkit's extensions, open VS Code on Windows, run WSL: Connect to WSL, and in that window $by_hand."
	elif ! code=$(command -v code 2>/dev/null); then
		say "VS Code was not found on your PATH (its program code), so its extensions were not installed."
		say "Install VS Code, then run this script again; or, $by_hand."
	else
		failed=''
		for ext in m-language-tools.vsix vista-compass.vsix $atlas; do
			if ! out=$("$code" --install-extension "$vsix_dir/$ext" --force </dev/null 2>&1); then
				say "VS Code could not install $ext: $out"
				failed=1
				break
			fi
		done
		if [ -n "$failed" ]; then
			say "The toolkit is installed. To add the extensions, run this script again, or, $by_hand."
		elif [ -n "$atlas" ]; then
			say "Installed M Language Tools, VistA Compass and VistA Atlas in VS Code. If VS Code is open, reload its window (Developer: Reload Window)."
		else
			say "Installed M Language Tools and VistA Compass in VS Code. If VS Code is open, reload its window (Developer: Reload Window)."
		fi
	fi
fi

# The releases before this one go, now that it is in place and has run:
# folders beside it named N.N.N, earlier than it, whose manifest says they
# hold the toolkit. A later release stays, and so does everything else:
# --dir may name a folder that holds other things.
numbered() {
	case $1 in
	*[!0-9.]* | .* | *. | *..* | *.*.*.*) return 1 ;;
	*.*.*) return 0 ;;
	*) return 1 ;;
	esac
}
if numbered "$release"; then
	for old in "$dir"/*; do
		was=${old##*/}
		numbered "$was" && [ "$was" != "$release" ] || continue
		[ -d "$old" ] && [ ! -L "$old" ] || continue
		grep -q '"bundle": "vista-forge-toolkit"' "$old/manifest.json" 2>/dev/null || continue
		first=$(printf '%s\n%s\n' "$was" "$release" | sort -t . -k 1,1n -k 2,2n -k 3,3n | head -n 1)
		[ "$first" = "$was" ] || continue
		if rm -rf "$old" 2>/dev/null; then
			say "Removed the earlier release $was."
		else
			say "The earlier release $was could not be removed whole: delete $old yourself."
		fi
	done
fi

say ""
say "The vista-forge toolkit $release is installed."
if [ $on_path = 1 ]; then
	say "Open a new terminal, or run this line in this one:"
	say "  $path_line"
fi
say "Then read $bin/README.md: the prerequisites, and where to start."

# A newer release can carry newer m-stdlib and v-stdlib than a VistA holds,
# and v then refuses some commands there. So the last thing said is how each
# VistA of this machine stands, with the commands that bring one up to date.
# It changes nothing and signs nobody on, and a VistA it cannot reach leaves
# the install standing.
if [ -f "${M_INSTANCES_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/m/instances.toml}" ]; then
	say ""
	say "Your VistAs, checked against this release (nothing was changed):"
	"$bin/v" profile check --all --timeout 30s -o text </dev/null || true
fi
