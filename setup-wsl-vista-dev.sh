#!/usr/bin/env bash
# Sets up a VistA development machine in Ubuntu in WSL2 on Windows 11, once
# WSL and Ubuntu are installed, typed in Ubuntu as your own user:
#
#   curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
#
# It installs Docker from Ubuntu's own packages, the vista-forge toolkit with
# install-linux.sh, and a disposable VistA: the public worldvista/vehu image
# with MSL, its native helpers and VSL installed, saved as the image
# vehu-dev:ready, and one copy of it running as the container and instance
# myvista. It adds vista-fresh to ~/.bashrc, which throws a copy away and
# starts a clean one. `bash -s -- --help` lists the options.
#
# Run it again whenever a step failed: each step already done is left as it
# is. The whole script is read before anything runs, so nothing it starts
# can read the rest of it from the pipe.

main() {
	set -euo pipefail
	local ME=setup-wsl-vista-dev.sh
	local TOOLKIT_SCRIPT=https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh
	local BASE=worldvista/vehu READY=vehu-dev:ready NEED_GB=30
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
	say() { printf '%s\n' "$*"; }
	die() {
		printf '%s: %s\n' "$ME" "$*" >&2
		exit 1
	}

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

	# ---- Checks, before anything changes ------------------------------
	[ "$(uname -s)" = Linux ] || die "this runs in Ubuntu in WSL2 on Windows; this is $(uname -s)"
	case $(uname -r) in
	*[Mm]icrosoft*) ;;
	*) die "this is not Ubuntu in WSL: on another Linux, follow the toolkit's start page instead" ;;
	esac
	case $(uname -m) in
	x86_64 | amd64) ;;
	*) die "the vehu image is built for Intel or AMD (x86_64); this machine is $(uname -m)" ;;
	esac
	[ "$(id -u)" != 0 ] || die "run this as your own Ubuntu user, not as root: it asks for sudo when it needs it"
	command -v apt-get >/dev/null 2>&1 || die "this needs Ubuntu's apt-get; use the Ubuntu distribution WSL installs"
	[ -d /run/systemd/system ] || die "systemd is not running, and Docker needs it: put the two lines [boot] and systemd=true in /etc/wsl.conf, run wsl --shutdown in PowerShell, open Ubuntu again and run this again"
	if [ -d /mnt/c ]; then
		local free_gb
		free_gb=$(df -Pk /mnt/c | awk 'NR==2 {print int($4 / 1048576)}')
		[ "$free_gb" -ge $NEED_GB ] || die "this needs about $NEED_GB GB free on drive C for Docker and VistA; $free_gb GB is free"
	else
		say "Skipped the free-space check: drive C is not at /mnt/c. About $NEED_GB GB is needed."
	fi

	say "This installs, in Ubuntu:"
	say "  - Docker, from Ubuntu's own packages (docker.io), if it is not there"
	say "  - the vista-forge toolkit, in ~/vista-forge-toolkit"
	say "  - the public image $BASE, about 9 GB once unpacked"
	say "  - the image $READY: vehu with MSL, its native helpers and VSL"
	say "  - your VistA copy, the container and instance $name, its RPC Broker on 127.0.0.1:$port"
	say "  - vista-fresh, a few lines in ~/.bashrc"
	say ""

	# ---- Docker -------------------------------------------------------
	if ! command -v docker >/dev/null 2>&1; then
		say "Installing Docker. sudo asks for your Ubuntu password."
		sudo DEBIAN_FRONTEND=noninteractive apt-get update -q </dev/null
		sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q docker.io </dev/null
	fi
	if ! systemctl is-active --quiet docker; then
		sudo systemctl enable --now docker </dev/null
	fi
	if ! id -nG | tr ' ' '\n' | grep -qx docker; then
		say "Adding $(id -un) to the docker group."
		sudo usermod -aG docker "$(id -un)" </dev/null
	fi

	# ---- The rest, as a member of the docker group --------------------
	# This shell started before the group was added, so the rest runs under
	# sg, which starts a new one that is in the group.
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

	say ""
	say "Done. Your VistA development machine is ready."
	say "Open a new Ubuntu window first: it has the toolkit on its PATH and is in the docker group."
	say "  Your VistA:  m engine status --instance $name"
	say "  Start over:  vista-fresh   (throws $name away and starts a clean copy)"
	say "  The toolkit: ~/vista-forge-toolkit/current, and its README.md"
}

# setup_rest NAME BASE READY TOOLKIT_SCRIPT VERSION PORT installs the toolkit and
# the disposable VistA. It runs in a shell of its own, in the docker group.
setup_rest() {
	local name=$1 base=$2 ready=$3 toolkit_script=$4 version=$5 port=$6
	local tk=$HOME/vista-forge-toolkit/current

	# wait_for INSTANCE: until its engine answers, for up to three minutes.
	wait_for() {
		local i
		for i in $(seq 1 60); do
			m instance check "$1" >/dev/null 2>&1 && return 0
			sleep 3
		done
		die "$1 did not answer within three minutes: m instance check $1 says why"
	}

	# The toolkit. A release already installed is left as it is.
	if [ -n "$version" ]; then
		curl -fsSL "$toolkit_script" | sh -s -- --version "$version"
	else
		curl -fsSL "$toolkit_script" | sh
	fi
	export PATH="$tk:$PATH"

	# The public image, downloaded once.
	if ! docker image inspect "$base" >/dev/null 2>&1; then
		say "Downloading $base, about 9 GB once unpacked: this is the long step."
		docker pull "$base"
	fi

	# vehu-dev:ready is vehu with MSL, its native helpers and VSL installed,
	# made once in a container of its own, stopped cleanly and saved.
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
			v pkg install MSL.kids --instance "$b" --commit --auto-snapshot
			m callouts install --instance "$b" --source m-stdlib
			v pkg install VSL.kids --instance "$b" --commit --auto-snapshot
			v pkg verify MSL.kids --instance "$b"
			v pkg verify VSL.kids --instance "$b"
		)
		m engine down --instance "$b"
		docker commit "$b" "$ready" >/dev/null
		docker rm "$b" >/dev/null
		m instance remove "$b"
		say "Saved $ready."
	fi

	# vista-fresh, in ~/.bashrc: throw a copy away and start a clean one.
	if ! grep -q '^# vista-forge: vista-fresh' "$HOME/.bashrc" 2>/dev/null; then
		cat >>"$HOME/.bashrc" <<EOF

# vista-forge: vista-fresh [NAME] throws the VistA copy NAME ($name if not
# given) away and starts a clean one from $ready. Only $name publishes its
# RPC Broker to Windows, on 127.0.0.1 port $port.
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

	# Your copy. One already there is left as it is.
	if docker container inspect "$name" >/dev/null 2>&1; then
		say "The container $name is already there and was left as it is."
	else
		docker run -d --name "$name" --restart unless-stopped -p "127.0.0.1:$port:9430" "$ready" >/dev/null
	fi
	m instance inspect "$name" >/dev/null 2>&1 ||
		m instance create "$name" --engine ydb --container "$name" --start
	wait_for "$name"
	m engine exec --instance "$name" 'write "hello from VistA",!'
	m engine health --instance "$name"
}

main "$@"
