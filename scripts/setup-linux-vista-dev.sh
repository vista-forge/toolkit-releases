#!/usr/bin/env bash
# setup-linux-vista-dev.sh: a VistA development machine on Linux
# ==============================================================
#
# WHAT IT IS FOR
#
# A developer with a Linux machine on Intel or AMD wants to write and test M
# code against a real VistA they are free to break. This script gives them
# one. The page that goes with it is LINUX-VISTA-DEV.md, beside this script.
# Windows (WSL) and the Mac have scripts of their own,
# setup-wsl-vista-dev.sh and setup-mac-vista-dev.sh.
#
# It runs as the developer's own user, typed in Terminal:
#
#   curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/scripts/setup-linux-vista-dev.sh | bash
#
# Options go after `| bash -s --`; `--help` lists them.
#
# WHAT IT DOES, IN ORDER
#
#   1. Checks, before changing anything: that this is Linux, not WSL, on an
#      Intel or AMD processor, not run as root, with VS Code's `code` found,
#      with about 30 GB free where
#      Docker keeps its images, and, if Docker is not installed, with
#      apt-get (Ubuntu or Debian) and systemd to install and start it. If
#      one falls short it stops and says how to fix it.
#   2. Prints what it is about to install.
#   3. Docker: if Docker already answers, it is used as it is. If not, it
#      installs the distribution's own `docker.io` package when Docker is
#      missing (sudo asks for the password), starts it, and adds the user
#      to the `docker` group so they can use it without sudo.
#   4. to 8. The same as setup-wsl-vista-dev.sh's, in the same function,
#      setup_rest, kept identical by a test: the toolkit with its own
#      install-linux.sh; the public worldvista/vehu image, its build of
#      2026-11-18, named by its digest; the image vehu-dev:ready, vehu with
#      MSL, its native helpers and VSL installed; vista-fresh in ~/.bashrc;
#      and the developer's own copy, the container and instance myvista,
#      its RPC Broker on 127.0.0.1:9430, which it says hello from.
#
# Every step looks first for what it would make and leaves it alone if it
# is already there, so after a failure, running the line again carries on
# from where it stopped. Two things are brought up to date when it is run
# again with a newer toolkit release: vehu-dev:ready is made again with that
# release's MSL and VSL, and the copy's profile gains what it lacks. The
# copy itself is never touched.
#
# WHY IT IS BUILT THIS WAY
#
#   - One script with the WSL one's second half. WSL's Ubuntu is Linux;
#     only the checks and the Docker step differ, so the rest is shared
#     word for word rather than written twice.
#   - A Docker that already answers is left alone, whether it is the
#     distribution's package, Docker's own, Docker Desktop or rootless.
#     Only a machine with no Docker gets one, from the distribution's own
#     packages, which are free for any use.
#   - A ready image built once, then copies of it. Installing MSL and VSL
#     takes minutes; starting a copy of an image that already has them
#     takes seconds, so a broken VistA costs nothing to replace.
#   - Only 127.0.0.1. The broker port is published to this machine alone,
#     never to the network it is on: vehu's demo users have well-known
#     sign-ons.
#   - The whole script is in functions, and the only line that runs
#     anything is the last one, `main "$@"`. Bash has therefore read the
#     whole script from the pipe before any of it runs, so a dropped
#     download can never run half a script, and nothing the script starts
#     can swallow the rest of it from the pipe.

# main [OPTIONS]: the checks, Docker, and then setup_rest, below, for the
# rest. Stops at the first command that fails (set -e), at an unset
# variable (set -u), and at a failure anywhere in a pipe (pipefail).
main() {
	set -euo pipefail
	# Where things come from. BASE is the public VistA image; READY is the
	# one this script makes from it; NEED_GB is the free space it asks for.
	local ME=setup-linux-vista-dev.sh
	local TOOLKIT_SCRIPT=https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/scripts/install-linux.sh
	local PAGES=https://github.com/vista-forge/toolkit-releases/blob/main
	# BASE is pinned to one build of vehu, the one this script was tested
	# on (and the WSL and Mac scripts too), so a new vehu never reaches a
	# developer untested.
	local BASE=worldvista/vehu@sha256:191e9615961bededc55fe8bee15dfe3f92f7fd35e8c0376ff120790787ba61d5
	local READY=vehu-dev:ready NEED_GB=30
	# The options' defaults. An empty version means the newest release.
	local version='' name=myvista port=9430

	usage() {
		cat <<'EOF'
Sets up a VistA development machine on Linux: Docker if it is not there,
the vista-forge toolkit, and a disposable VistA (vehu) to work on.

Options (after `| bash -s --` when the script is piped):
  --version V   install toolkit release V, such as 0.1.11, instead of the
                newest
  --name NAME   call your VistA copy, its container and its instance NAME
                instead of myvista
  --port N      publish its RPC Broker on 127.0.0.1 port N instead of 9430,
                when another program already uses 9430
  --help        print this and stop
EOF
	}
	# say prints a line for the developer; die prints a reason and stops.
	say() { printf '%s\n' "$*"; }
	die() {
		printf '%s: %s\n' "$ME" "$*" >&2
		exit 1
	}

	# ---- The options ------------------------------------------------------
	# Each is checked before anything else happens, so a typing mistake
	# never leaves a half-made machine.
	while [ $# -gt 0 ]; do
		case $1 in
		--version)
			[ $# -ge 2 ] || die "--version needs a release, such as 0.1.11"
			version=${2#v}
			shift 2
			;;
		--name)
			[ $# -ge 2 ] || die "--name needs a name"
			name=$2
			shift 2
			;;
		--port)
			[ $# -ge 2 ] || die "--port needs a port number"
			port=$2
			shift 2
			;;
		--help | -h)
			usage
			exit 0
			;;
		*) die "unknown option $1; --help lists the options" ;;
		esac
	done
	[[ $name =~ ^[a-z][a-z0-9_-]*$ ]] || die "--name takes lower-case letters, digits, - and _, starting with a letter: $name"
	[[ $port =~ ^[1-9][0-9]{0,4}$ ]] && [ "$port" -le 65535 ] || die "--port takes a port number from 1 to 65535: $port"
	[ -z "$version" ] || [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "--version takes a release number such as 0.1.11: $version"

	# ---- Checks, before anything changes -----------------------------------
	case $(uname -s) in
	Linux) ;;
	Darwin) die "this is for Linux; on a Mac, follow $PAGES/MAC-VISTA-DEV.md" ;;
	*) die "this is for Linux; this is $(uname -s)" ;;
	esac
	# WSL's Linux kernel names itself "...-microsoft-standard-WSL2". WSL has
	# a script of its own, which checks drive C and speaks of Windows.
	case $(uname -r) in
	*[Mm]icrosoft*) die "this is WSL: follow $PAGES/WINDOWS-VISTA-DEV.md, whose script is made for it" ;;
	esac
	case $(uname -m) in
	x86_64 | amd64) ;;
	*) die "the vehu image is built for Intel or AMD (x86_64); this machine is $(uname -m)" ;;
	esac
	# Everything belongs to the developer's own user, who uses it daily;
	# only the Docker steps need root, and they ask through sudo.
	[ "$(id -u)" != 0 ] || die "run this as your own user, not as root: it asks for sudo when it needs it"
	# VS Code is where the work is done, so it is needed too. Its `code` is
	# on PATH once it is installed, and in VS Code's own terminal when this
	# machine is reached with its Remote - SSH extension.
	command -v code >/dev/null 2>&1 || die "VS Code was not found as code: install it from https://code.visualstudio.com, or, working on this machine over VS Code's Remote - SSH, run this in VS Code's own terminal. Then run this again"
	# Docker that already answers is used as it is. Otherwise this installs
	# it, if it is missing, with apt-get, and starts it with systemd.
	local docker_ok=no
	docker info >/dev/null 2>&1 && docker_ok=yes
	# Docker keeps its images under /var/lib/docker, or under /var/lib
	# before it is installed. Docker set up elsewhere may keep them on
	# another disk; the check is then only a guide. Once vehu is downloaded
	# most of the room is already taken, so a second run skips the check.
	local where free_gb
	if [ $docker_ok = yes ] && docker image inspect "$BASE" >/dev/null 2>&1; then
		say "Skipped the free-space check: vehu is already downloaded."
	else
		for where in /var/lib/docker /var/lib /; do
			[ -d "$where" ] && break
		done
		free_gb=$(df -Pk "$where" | awk 'NR==2 {print int($4 / 1048576)}')
		[ "$free_gb" -ge $NEED_GB ] || die "this needs about $NEED_GB GB free at $where for Docker and VistA; $free_gb GB is free"
	fi
	if [ $docker_ok = no ]; then
		command -v docker >/dev/null 2>&1 || command -v apt-get >/dev/null 2>&1 ||
			die "Docker is not installed, and this installs it only with apt-get (Ubuntu or Debian): install Docker from your distribution's packages, start it, and run this again"
		[ -d /run/systemd/system ] ||
			die "Docker is not answering, and this starts it only with systemd, which is not running: start Docker, and run this again"
	fi

	# Say what is about to be installed before installing any of it.
	say "This installs, on this machine:"
	[ $docker_ok = yes ] || say "  - Docker, from your distribution's own packages (docker.io), if it is not there"
	say "  - the vista-forge toolkit, in ~/vista-toolkit"
	say "  - in VS Code, if its code is on your PATH, the toolkit's extensions M Language Tools, VistA Compass and VistA Atlas"
	say "  - the public image worldvista/vehu (its build of 2026-11-18), about 9 GB once unpacked"
	say "  - the image $READY: vehu with MSL, its native helpers and VSL"
	say "  - your VistA copy, the container and instance $name, its RPC Broker on 127.0.0.1:$port"
	say "  - vista-fresh, a few lines in ~/.bashrc"
	say ""

	# ---- Docker -------------------------------------------------------------
	# Each command reads nothing from the terminal (</dev/null): the script
	# arrives through a pipe, and a command reading it would swallow the
	# script. sudo asks for the password at the terminal itself.
	if [ $docker_ok = no ]; then
		if ! command -v docker >/dev/null 2>&1; then
			say "Installing Docker. sudo asks for your password."
			sudo DEBIAN_FRONTEND=noninteractive apt-get update -q </dev/null
			sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q docker.io </dev/null
		fi
		if ! systemctl is-active --quiet docker; then
			sudo systemctl enable --now docker </dev/null
		fi
		# Being in the docker group lets the user run docker without sudo.
		if ! id -nG | tr ' ' '\n' | grep -qx docker; then
			say "Adding $(id -un) to the docker group."
			sudo usermod -aG docker "$(id -un)" </dev/null
		fi
	fi

	# ---- The rest, as a member of the docker group ------------------------
	# A new group takes effect only in a new login, and this shell started
	# before the user joined it. So the rest is written to a small temporary
	# script (setup_rest and the two helpers it uses) and run under
	# `sg docker`, which starts a shell that is already in the group. If
	# docker already answers, as on a second run, it is run directly.
	local rest
	rest=$(mktemp)
	{
		declare -f say die setup_rest
		printf 'set -euo pipefail\nME=%s\nsetup_rest "$@"\n' "$ME"
	} >"$rest"
	if docker info >/dev/null 2>&1; then
		bash "$rest" "$name" "$BASE" "$READY" "$TOOLKIT_SCRIPT" "$version" "$port" </dev/null
	else
		sg docker -c "bash $rest $name $BASE $READY $TOOLKIT_SCRIPT '$version' $port" </dev/null
	fi
	rm -f "$rest"

	# What to do next. A new terminal picks up the PATH line in ~/.bashrc
	# and, if this script added it, the docker group; this one has neither.
	say ""
	say "Done. Your VistA development machine is ready."
	say "Open a new Terminal window first (log out and in again if this script added you to the docker group)."
	say "  Your VistA:  m engine status --instance $name"
	say "  Start over:  vista-fresh   (throws $name away and starts a clean copy)"
	say "  The toolkit: ~/vista-toolkit/current, and its README.md"
	say "  In VS Code:  choose $name once with VistA Compass: Choose the VistA…, from Ctrl+Shift+P."
	say "               M Language Tools uses the default instance: $name, unless another was saved."
}

# setup_rest NAME BASE READY TOOLKIT_SCRIPT VERSION PORT installs the toolkit
# and the disposable VistA: steps 4 to 8 at the top of this file. It runs in
# a shell of its own, in the docker group, so it is given everything it
# needs as arguments.
setup_rest() {
	local name=$1 base=$2 ready=$3 toolkit_script=$4 version=$5 port=$6
	local tk=$HOME/vista-toolkit/current

	# wait_for INSTANCE: until its engine answers, for up to three minutes.
	# A VistA container takes a little while to start its database.
	wait_for() {
		local i
		for i in $(seq 1 60); do
			m instance check "$1" >/dev/null 2>&1 && return 0
			sleep 3
		done
		die "$1 did not answer within three minutes: m instance check $1 says why"
	}

	# Step 4, the toolkit, with its own Linux install script, unchanged. A
	# release already installed is left as it is.
	if [ -n "$version" ]; then
		curl -fsSL "$toolkit_script" | sh -s -- --version "$version"
	else
		curl -fsSL "$toolkit_script" | sh
	fi
	export PATH="$tk:$PATH"

	# Step 5, the public image, downloaded once.
	if ! docker image inspect "$base" >/dev/null 2>&1; then
		say "Downloading worldvista/vehu, about 9 GB once unpacked: this is the long step."
		docker pull "$base"
	fi

	# Step 6, vehu-dev:ready: vehu with MSL, its native helpers and VSL
	# installed, made once in a container of its own (vista-forge-build)
	# that is then stopped cleanly, saved as an image and removed.
	#   - `v pkg install ... --commit` installs a KIDS build for real;
	#     --auto-snapshot first saves what it would replace.
	#   - `m callouts install` builds MSL's native helpers (small C libraries
	#     it calls for hashing, random numbers and the like) in a throwaway
	#     container and copies them in.
	#   - `v pkg verify` checks every routine and record the build installed.
	#   - `m engine down` stops the database cleanly, so the saved image
	#     starts without recovery.
	# The image carries the toolkit release it was made with, in the label
	# vista-forge.toolkit. One made with another release, or before images
	# had the label, holds that release's MSL and VSL, so it is made again:
	# vista-fresh would otherwise take a copy backwards. The name moves to
	# the new image only at the end, so a failure leaves the old one in use.
	# The old one is kept without a name, since copies may be running on it.
	# A build container left behind by a failed run is removed first.
	local release made_with outdated=no
	release=$(basename "$(cd "$tk" && pwd -P)")
	made_with=$(docker image inspect -f '{{index .Config.Labels "vista-forge.toolkit"}}' "$ready" 2>/dev/null) || made_with=''
	if [ "$made_with" != "$release" ]; then
		if docker image inspect "$ready" >/dev/null 2>&1; then
			outdated=yes
			say "$ready was made with another toolkit release: making it again with $release."
		fi
		local b=vista-forge-build
		docker rm -f "$b" >/dev/null 2>&1 || true
		m instance remove "$b" >/dev/null 2>&1 || true
		docker run -d --name "$b" "$base" >/dev/null
		m instance create "$b" --engine ydb --container "$b" --start
		wait_for "$b"
		say "Installing MSL, its native helpers and VSL: a few minutes."
		(
			cd "$tk"
			v pkg install m-stdlib --instance "$b" --commit --auto-snapshot --register-package 'M STANDARD LIBRARY'
			m callouts install --instance "$b" --source m-stdlib
			v pkg install v-stdlib --instance "$b" --commit --auto-snapshot
			v pkg verify m-stdlib --instance "$b"
			v pkg verify v-stdlib --instance "$b"
		)
		m engine down --instance "$b"
		# Docker failed here once with "invalid tar header", then saved the
		# same container every time it was asked again (Docker 29.1.3).
		docker commit --change "LABEL vista-forge.toolkit=$release" "$b" "$ready" >/dev/null || {
			say "Docker did not save it. Trying once more."
			docker commit --change "LABEL vista-forge.toolkit=$release" "$b" "$ready" >/dev/null
		}
		docker rm "$b" >/dev/null
		m instance remove "$b"
		say "Saved $ready."
		if [ $outdated = yes ]; then
			say "The image it replaces was kept without a name. Once no copy runs on it, this frees its space:"
			say "    docker image prune"
			say ""
		fi
	fi

	# Step 7, vista-fresh, in ~/.bashrc, once (the marker comment says it is
	# there). Inside the text written, \$ is a dollar sign kept for when the
	# function runs; a bare $name, $ready or $port is filled in now. Copies
	# are started with --restart unless-stopped, so they come back by
	# themselves when Docker starts, unless the developer stopped them.
	if ! grep -q '^# vista-forge: vista-fresh' "$HOME/.bashrc" 2>/dev/null; then
		cat >>"$HOME/.bashrc" <<EOF

# vista-forge: vista-fresh [NAME] throws the VistA copy NAME ($name if not
# given) away and starts a clean one from $ready. Only $name publishes its
# RPC Broker, on 127.0.0.1 port $port.
vista-fresh() {
	local n=\${1:-$name} ports=
	[ "\$n" = $name ] && ports="-p 127.0.0.1:$port:9430"
	docker rm -f "\$n" >/dev/null 2>&1 || true
	docker run -d --name "\$n" --restart unless-stopped \$ports $ready >/dev/null || return
	m instance inspect "\$n" >/dev/null 2>&1 ||
		m instance create "\$n" --engine ydb --container "\$n" --start >/dev/null || return
	echo "\$n is a clean copy of $ready; m instance check \$n says when it answers."
}
EOF
	fi

	# Step 8, the developer's copy. One already there is left as it is,
	# whatever has been done to it. `m instance create` gives the tools the
	# name; the instance list is ~/.config/m/instances.toml. `v profile
	# create` marks the instance as a VistA in the same file: VistA Compass
	# offers only the instances a profile names. It needs no sign-on. The
	# profile names the Broker address published above and one person,
	# `ten`, by the names of two variables the person sets in their own
	# shell, VISTA_TEN_ACCESS and VISTA_TEN_VERIFY; it holds no code. A
	# profile already there gains what it lacks, as one made by a release
	# before 0.1.13 lacks both, and nothing it holds is changed. With
	# no default instance saved, the copy becomes it: `m` and M Language
	# Tools use it when nothing names an instance, so the first run needs no
	# choosing. A default already saved is the developer's and is left alone.
	# A container that was made but never started holds nothing yet: an
	# earlier run whose `docker run` failed, as when something else had the
	# port. It is made again, so that it does start.
	if [ "$(docker container inspect -f '{{.State.Status}}' "$name" 2>/dev/null)" = created ]; then
		say "The container $name was made but never started; making it again."
		docker rm "$name" >/dev/null
	fi
	if docker container inspect "$name" >/dev/null 2>&1; then
		say "The container $name is already there and was left as it is."
		if [ $outdated = yes ]; then
			say "It keeps the MSL and VSL it had. This says how to bring them up to date:"
			say "    v profile check --all"
			say ""
		fi
	else
		docker run -d --name "$name" --restart unless-stopped -p "127.0.0.1:$port:9430" "$ready" >/dev/null
	fi
	m instance inspect "$name" >/dev/null 2>&1 ||
		m instance create "$name" --engine ydb --container "$name" --start
	if v profile inspect "$name" >/dev/null 2>&1; then
		local profile broker
		profile=$(v profile inspect "$name" -o json)
		if [[ $profile != *'"broker":'* ]]; then
			broker=$(docker port "$name" 9430/tcp 2>/dev/null | head -n 1) || broker=''
			[ -z "$broker" ] || v profile update "$name" --broker "$broker"
		fi
		if [[ $profile != *'"accessEnv":'* ]]; then
			v profile update "$name" --identity ten=VISTA_TEN_ACCESS,VISTA_TEN_VERIFY
		fi
	else
		v profile create "$name" --broker "127.0.0.1:$port" --identity ten=VISTA_TEN_ACCESS,VISTA_TEN_VERIFY
	fi
	m instance list -o json | grep '"default": true' >/dev/null ||
		m instance use "$name"
	wait_for "$name"
	# Prove it works: a line of M run on the copy, then the engine's health.
	m engine exec --instance "$name" 'write "hello from VistA",!'
	m engine health --instance "$name"
}

# Everything above only defines functions; this line runs the script. It is
# the last line so that bash has read the whole file before anything runs.

main "$@"
