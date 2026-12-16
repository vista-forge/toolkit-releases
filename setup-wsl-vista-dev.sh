#!/usr/bin/env bash
# setup-wsl-vista-dev.sh: a VistA development machine in Ubuntu on Windows 11
# ===========================================================================
#
# WHAT IT IS FOR
#
# A developer with their own Windows 11 laptop wants to write and test M code
# against a real VistA they are free to break. This script gives them one,
# inside Ubuntu running in WSL2 (the Windows Subsystem for Linux). The page
# that goes with it is WINDOWS-VISTA-DEV.md, beside this script.
#
# BEFORE IT RUNS: WHAT THE DEVELOPER INSTALLS THEMSELVES
#
#   1. WSL with Ubuntu 24.04, from PowerShell run as administrator:
#        wsl --install -d Ubuntu-24.04
#      Ubuntu's first start asks for a Linux user name and password.
#   2. Optionally, VS Code on Windows, with its WSL extension.
#
# Nothing on the Windows side is changed by this script. It runs entirely
# inside Ubuntu, as the developer's own user, typed in Ubuntu:
#
#   curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
#
# Options go after `| bash -s --`; `--help` lists them.
#
# WHAT IT DOES, IN ORDER
#
#   1. Checks, before changing anything: that this is Ubuntu in WSL, on an
#      Intel or AMD processor, not run as root, with systemd running (Docker
#      needs it) and about 30 GB free on drive C. If one falls short it
#      stops and says how to fix it.
#   2. Prints what it is about to install.
#   3. Docker: installs Ubuntu's own `docker.io` package if Docker is not
#      there (sudo asks for the Ubuntu password), starts it, and adds the
#      user to the `docker` group so they can use it without sudo.
#   4. The vista-forge toolkit (`m`, `v` and the drivers): runs the
#      toolkit's own install-linux.sh, which checks the download against
#      SHA256SUMS, unpacks it into ~/vista-forge-toolkit/<version>, points
#      ~/vista-forge-toolkit/current at it and puts that on the PATH in
#      ~/.bashrc.
#   5. The public worldvista/vehu image from Docker Hub, its build of
#      2026-11-18, named by its digest: a VistA on YottaDB, about 9 GB
#      once unpacked. This is the long step.
#   6. The image vehu-dev:ready, made once: vehu with MSL (the M standard
#      library), its native helpers and VSL (the VistA side of the `v`
#      commands) installed, using the same commands as the toolkit's start
#      page, then stopped cleanly and saved.
#   7. vista-fresh, a short shell function added to ~/.bashrc, which throws
#      a VistA copy away and starts a clean one from vehu-dev:ready.
#   8. The developer's own copy, the container and instance myvista, started
#      from vehu-dev:ready with its RPC Broker published on 127.0.0.1:9430
#      so that CPRS on Windows can reach it. It then says hello from VistA
#      and checks the engine's health.
#
# Every step looks first for what it would make and leaves it alone if it
# is already there, so after a failure, running the line again carries on
# from where it stopped.
#
# WHY IT IS BUILT THIS WAY
#
#   - Bash inside Ubuntu, not PowerShell on Windows. An earlier version
#     installed WSL itself from PowerShell, which needed administrator
#     rights, a restart in the middle and handling of the Linux password.
#     Installing WSL by hand puts the developer in control of the one
#     change to Windows, and leaves this script with ordinary Linux work.
#   - Docker from Ubuntu's packages, not Docker Desktop: it is free for any
#     use, needs nothing on Windows, and lives and dies with Ubuntu.
#   - A ready image built once, then copies of it. Installing MSL and VSL
#     takes minutes; starting a copy of an image that already has them
#     takes seconds, so a broken VistA costs nothing to replace.
#   - Only 127.0.0.1. The broker port is published to the laptop alone,
#     never to the network it is on: vehu's demo users have well-known
#     sign-ons.
#   - The whole script is in functions, and the only line that runs
#     anything is the last one, `main "$@"`. Bash has therefore read the
#     whole script from the pipe before any of it runs, so a dropped
#     download can never run half a script, and nothing the script starts
#     can swallow the rest of it from the pipe.
#
# HOW IT WAS TESTED (2026-12-08, toolkit release 0.1.10; in WSL 2026-12-15)
#
#   - In WSL2 with Ubuntu 24.04 on a Windows 11 Pro laptop (32 GB): run
#     first with release 0.1.18, then 0.1.19; it installed Docker, with
#     sudo asking for the Ubuntu password. On 2026-12-15, with 0.1.19,
#     the page's first steps worked, MSL's 36 test suites passed (8227
#     assertions, none failed), a second run left everything as it was,
#     vista-fresh started a second copy that answered, myvista started
#     again by itself after `wsl --shutdown`, and Windows opened a
#     connection to the broker port on 127.0.0.1:9430.
#   - `make check` in the toolkit repository runs it as far as its help and
#     its refusals: outside WSL, as root, an unknown option, a bad name, a
#     bad port (internal/install/wslsetup_test.go).
#   - End to end, in a new Ubuntu 24.04 cloud image in a VirtualBox virtual
#     machine (8 GB of memory, 4 processors) standing in for WSL: a fake
#     `uname` reported WSL's kernel name, and an empty /mnt/c stood in for
#     drive C. Unchanged, the script first refused, because that machine
#     was not WSL. With the stand-ins, the published one line installed
#     docker.io, added the user to the docker group, carried on under sg in
#     the same run, installed the toolkit, downloaded vehu, built
#     vehu-dev:ready and started myvista, in 403 seconds. Ubuntu's disk use
#     went from 1.7 GB to 19 GB. In a new login, the page's first steps all
#     worked, MSL's 36 test suites passed (8192 assertions, none failed),
#     the broker port accepted a connection, and vista-fresh replaced a
#     copy in which a global had been set by one in which it had not. A
#     second run left everything as it was, and after a restart of the
#     machine myvista started again by itself.
#   - Before that, on a Linux machine that already had Docker, with a
#     throwaway home folder, the name wslcheck and port 19439: the same
#     results for the steps after Docker, plus a second copy started beside
#     the first and the page's line that saves a copy as an image.
#
#   Not yet tried: CPRS or anything else on Windows signing on through
#   the broker port, and a run after removing the copies and
#   vehu-dev:ready to take a newer release's MSL and VSL.

# main [OPTIONS]: the checks, Docker, and then setup_rest, below, for the
# rest. Stops at the first command that fails (set -e), at an unset
# variable (set -u), and at a failure anywhere in a pipe (pipefail).
main() {
	set -euo pipefail
	# Where things come from. BASE is the public VistA image; READY is the
	# one this script makes from it; NEED_GB is the free space it asks for.
	local ME=setup-wsl-vista-dev.sh
	local TOOLKIT_SCRIPT=https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh
	# BASE is pinned to one build of vehu, the one this script was tested
	# on (and the Mac's script too), so a new vehu never reaches a
	# developer untested.
	local BASE=worldvista/vehu@sha256:191e9615961bededc55fe8bee15dfe3f92f7fd35e8c0376ff120790787ba61d5
	local READY=vehu-dev:ready NEED_GB=30
	# The options' defaults. An empty version means the newest release.
	local version='' name=myvista port=9430

	usage() {
		cat <<'EOF'
Sets up a VistA development machine in Ubuntu in WSL2: Docker, the
vista-forge toolkit, and a disposable VistA (vehu) to work on.

Options (after `| bash -s --` when the script is piped):
  --version V   install toolkit release V, such as 0.1.10, instead of the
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
			[ $# -ge 2 ] || die "--version needs a release, such as 0.1.10"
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
	[ -z "$version" ] || [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "--version takes a release number such as 0.1.10: $version"

	# ---- Checks, before anything changes -----------------------------------
	# WSL's Linux kernel names itself "...-microsoft-standard-WSL2"; that is
	# how this script knows it is in WSL and not on some other Linux.
	[ "$(uname -s)" = Linux ] || die "this runs in Ubuntu in WSL2 on Windows; this is $(uname -s)"
	case $(uname -r) in
	*[Mm]icrosoft*) ;;
	*) die "this is not Ubuntu in WSL: on another Linux, follow the toolkit's start page instead" ;;
	esac
	case $(uname -m) in
	x86_64 | amd64) ;;
	*) die "the vehu image is built for Intel or AMD (x86_64); this machine is $(uname -m)" ;;
	esac
	# Everything belongs to the developer's own user, who uses it daily;
	# only the Docker steps need root, and they ask through sudo.
	[ "$(id -u)" != 0 ] || die "run this as your own Ubuntu user, not as root: it asks for sudo when it needs it"
	command -v apt-get >/dev/null 2>&1 || die "this needs Ubuntu's apt-get; use the Ubuntu distribution WSL installs"
	# Docker runs as a systemd service. Ubuntu from `wsl --install` has
	# systemd turned on; an older or hand-made one may not.
	[ -d /run/systemd/system ] || die "systemd is not running, and Docker needs it: put the two lines [boot] and systemd=true in /etc/wsl.conf, run wsl --shutdown in PowerShell, open Ubuntu again and run this again"
	# Ubuntu's disk is a file on drive C, which WSL shows as /mnt/c, so the
	# space Ubuntu can grow into is the space free on drive C.
	if [ -d /mnt/c ]; then
		local free_gb
		free_gb=$(df -Pk /mnt/c | awk 'NR==2 {print int($4 / 1048576)}')
		[ "$free_gb" -ge $NEED_GB ] || die "this needs about $NEED_GB GB free on drive C for Docker and VistA; $free_gb GB is free"
	else
		say "Skipped the free-space check: drive C is not at /mnt/c. About $NEED_GB GB is needed."
	fi

	# Say what is about to be installed before installing any of it.
	say "This installs, in Ubuntu:"
	say "  - Docker, from Ubuntu's own packages (docker.io), if it is not there"
	say "  - the vista-forge toolkit, in ~/vista-forge-toolkit"
	say "  - the public image worldvista/vehu (its build of 2026-11-18), about 9 GB once unpacked"
	say "  - the image $READY: vehu with MSL, its native helpers and VSL"
	say "  - your VistA copy, the container and instance $name, its RPC Broker on 127.0.0.1:$port"
	say "  - vista-fresh, a few lines in ~/.bashrc"
	say ""

	# ---- Docker -------------------------------------------------------------
	# Each command reads nothing from the terminal (</dev/null): the script
	# arrives through a pipe, and a command reading it would swallow the
	# script. sudo asks for the password at the terminal itself.
	if ! command -v docker >/dev/null 2>&1; then
		say "Installing Docker. sudo asks for your Ubuntu password."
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

	# What to do next. A new Ubuntu window picks up the PATH line in
	# ~/.bashrc and the docker group; this one has neither.
	say ""
	say "Done. Your VistA development machine is ready."
	say "Open a new Ubuntu window first: it has the toolkit on its PATH and is in the docker group."
	say "  Your VistA:  m engine status --instance $name"
	say "  Start over:  vista-fresh   (throws $name away and starts a clean copy)"
	say "  The toolkit: ~/vista-forge-toolkit/current, and its README.md"
	say "  In VS Code:  choose $name once with VistA Compass: Choose the VistA…, from Ctrl+Shift+P."
	say "               M Language Tools uses the default instance: $name, unless another was saved."
}

# setup_rest NAME BASE READY TOOLKIT_SCRIPT VERSION PORT installs the toolkit
# and the disposable VistA: steps 4 to 8 at the top of this file. It runs in
# a shell of its own, in the docker group, so it is given everything it
# needs as arguments.
setup_rest() {
	local name=$1 base=$2 ready=$3 toolkit_script=$4 version=$5 port=$6
	local tk=$HOME/vista-forge-toolkit/current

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
	# A build container left behind by a failed run is removed first.
	if ! docker image inspect "$ready" >/dev/null 2>&1; then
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
		docker commit "$b" "$ready" >/dev/null
		docker rm "$b" >/dev/null
		m instance remove "$b"
		say "Saved $ready."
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
	# shell, VISTA_TEN_ACCESS and VISTA_TEN_VERIFY; it holds no code. With
	# no default instance saved, the copy becomes it: `m` and M Language
	# Tools use it when nothing names an instance, so the first run needs no
	# choosing. A default already saved is the developer's and is left alone.
	if docker container inspect "$name" >/dev/null 2>&1; then
		say "The container $name is already there and was left as it is."
	else
		docker run -d --name "$name" --restart unless-stopped -p "127.0.0.1:$port:9430" "$ready" >/dev/null
	fi
	m instance inspect "$name" >/dev/null 2>&1 ||
		m instance create "$name" --engine ydb --container "$name" --start
	v profile inspect "$name" >/dev/null 2>&1 ||
		v profile create "$name" --broker "127.0.0.1:$port" --identity ten=VISTA_TEN_ACCESS,VISTA_TEN_VERIFY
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
