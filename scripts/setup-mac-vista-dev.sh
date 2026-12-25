#!/usr/bin/env bash
# setup-mac-vista-dev.sh: a VistA development machine on a Mac with Apple Silicon
# ==============================================================================
#
# WHAT IT IS FOR
#
# A developer with their own Mac wants to write and test M code against a
# real VistA they are free to break. This script gives them one, in Docker
# on the Mac, running on the Mac's own processor. The page that goes with
# it is MAC-VISTA-DEV.md, beside this script; the same machine on Windows
# is WINDOWS-VISTA-DEV.md and setup-wsl-vista-dev.sh.
#
# BEFORE IT RUNS: WHAT THE DEVELOPER INSTALLS THEMSELVES
#
#   1. Docker Desktop for Mac (Apple Silicon), started once so that it
#      finishes setting itself up.
#   2. Optionally, VS Code.
#
# It runs as the developer's own user, typed in iTerm:
#
#   curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/scripts/setup-mac-vista-dev.sh | bash
#
# Options go after `| bash -s --`; `--help` lists them.
#
# WHAT IT DOES, IN ORDER
#
#   1. Checks, before changing anything: that this is a Mac with Apple
#      Silicon, not run as root, with Docker running and its build tool
#      (buildx) there, VS Code in Applications, and about 40 GB free on
#      the Mac's disk. If one falls short it stops and says how to fix it.
#   2. Prints what it is about to install, and keeps the Mac awake while
#      it works (caffeinate), as a long download does not survive sleep.
#   3. The vista-forge toolkit (`m`, `v` and the drivers): runs the
#      toolkit's own install-mac.sh, which checks the download against
#      SHA256SUMS, unpacks it into ~/vista-toolkit/<version>, points
#      ~/vista-toolkit/current at it and puts that on the PATH in
#      the shell's start-up file. When VS Code is installed, that script
#      also installs the toolkit's three VS Code extensions into it, M
#      Language Tools, VistA Compass and VistA Atlas (the last only when
#      the release carries it).
#   4. The image vehu-dev:arm, made once: the public worldvista/vehu image's
#      VistA moved onto YottaDB for Apple Silicon. worldvista/vehu is built
#      for Intel and AMD alone; its build of 2026-11-18 runs YottaDB r2.06,
#      which YottaDB publishes for ARM as yottadb/yottadb-debian:r2.06. The database
#      files and routines are copied out of vehu unchanged, its compiled
#      routines (which are Intel code) are left behind to be compiled again
#      on first use, its settings are pointed at the ARM YottaDB, and
#      YottaDB checks the whole database before the image is saved. Nothing
#      of Intel runs, so the Mac needs no emulation. About 1.7 GB is
#      downloaded; this is the long step.
#   5. The image vehu-dev:ready, made once: vehu-dev:arm with MSL (the M
#      standard library), its native helpers and VSL (the VistA side of the
#      `v` commands) installed, using the same commands as the toolkit's
#      start page, then stopped cleanly and saved.
#   6. vista-fresh, a short shell function added to the shell's start-up
#      file (~/.zshrc, or ~/.bash_profile for bash), which throws a VistA
#      copy away and starts a clean one from vehu-dev:ready.
#   7. The developer's own copy, the container and instance myvista,
#      started from vehu-dev:ready with its RPC Broker published on
#      127.0.0.1:9430, and given a `v` profile, which marks it as a
#      VistA, so that VistA Compass offers it. It then says hello from
#      VistA and checks the engine's health.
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
#   - The image is built on the developer's Mac from the public images, not
#     downloaded ready-made: nothing of VistA is redistributed, and the
#     recipe is the 40 lines below, for anyone to read.
#   - The Mac's own processor, not emulation. YottaDB refuses to start
#     under the emulator Docker uses for Intel images, and the database
#     files YottaDB writes on Intel read the same on ARM, so only the
#     engine underneath had to change.
#   - Docker is installed by the developer, not by this script: Docker
#     Desktop is an application with its own installer, licence and
#     settings, and installing it needs an administrator.
#   - A ready image built once, then copies of it. Installing MSL and VSL
#     takes minutes; starting a copy of an image that already has them
#     takes seconds, so a broken VistA costs nothing to replace.
#   - Only 127.0.0.1. The broker port is published to the Mac alone, never
#     to the network it is on: vehu's demo users have well-known sign-ons.
#   - The whole script is in functions, and the only line that runs
#     anything is the last one, `main "$@"`. Bash has therefore read the
#     whole script from the pipe before any of it runs, so a dropped
#     download can never run half a script, and nothing the script starts
#     can swallow the rest of it from the pipe.
#   - It is written for the bash the Mac ships, version 3.2, and the
#     vista-fresh it writes works in zsh and bash alike.

# main [OPTIONS]: the checks, then each step. Stops at the first command
# that fails (set -e), at an unset variable (set -u), and at a failure
# anywhere in a pipe (pipefail).
main() {
	set -euo pipefail
	# Where things come from. VEHU is the public VistA image and YDB the
	# public YottaDB for ARM; BASE and READY are the images this script
	# makes from them; NEED_GB is the free space it asks for.
	local ME=setup-mac-vista-dev.sh
	local TOOLKIT_SCRIPT=https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/scripts/install-mac.sh
	# VEHU is pinned to one build, the one this recipe was tested on, so a
	# new vehu (which may change its layout, as the build of 2026-11-18
	# did) never reaches a developer untested. REL is the YottaDB release
	# that build runs on, for Intel; YottaDB publishes it for ARM too.
	local VEHU=worldvista/vehu@sha256:191e9615961bededc55fe8bee15dfe3f92f7fd35e8c0376ff120790787ba61d5
	local REL=r2.06
	local YDB=yottadb/yottadb-debian:$REL
	local BASE=vehu-dev:arm READY=vehu-dev:ready NEED_GB=40
	# The options' defaults. An empty version means the newest release.
	local version='' name=myvista port=9430

	usage() {
		cat <<'EOF'
Sets up a VistA development machine on a Mac with Apple Silicon: the
vista-forge toolkit, and a disposable VistA (vehu) in Docker to work on.
Docker Desktop must be installed and running first.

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
	[ "$(uname -s)" = Darwin ] || die "this runs on a Mac with Apple Silicon; this is $(uname -s). On Windows, follow WINDOWS-VISTA-DEV.md; on Linux, LINUX-VISTA-DEV.md"
	# A terminal set to open under Rosetta reports x86_64 on Apple Silicon.
	[ "$(uname -m)" = arm64 ] || die "this needs a Mac with Apple Silicon (M1 or later); this one reports $(uname -m). On an Apple Silicon Mac, turn off Open using Rosetta in your terminal application's Get Info"
	# Everything belongs to the developer's own user, who uses it daily.
	[ "$(id -u)" != 0 ] || die "run this as your own Mac user, not as root"
	command -v docker >/dev/null 2>&1 || die "Docker is not installed: install Docker Desktop for Mac (Apple Silicon), start it once, and run this again"
	docker info >/dev/null 2>&1 || die "Docker is not running: start Docker Desktop, wait until it says it is running, and run this again"
	docker buildx version >/dev/null 2>&1 || die "Docker's build tool, buildx, is missing: Docker Desktop includes it, so start Docker Desktop once, and run this again"
	# VS Code is where the work is done, so it is needed too. It is looked
	# for where install-mac.sh looks: ~/Applications, then /Applications.
	[ -d "$HOME/Applications/Visual Studio Code.app" ] || [ -d "/Applications/Visual Studio Code.app" ] ||
		die "VS Code is not in Applications: install it from https://code.visualstudio.com (move it to Applications), start it once, and run this again"
	# Docker Desktop keeps its images in one file on the Mac's own disk.
	# Once vehu is there for ARM, most of the room is already taken, so a
	# second run skips the check.
	local free_gb
	if docker image inspect "$BASE" >/dev/null 2>&1; then
		say "Skipped the free-space check: vehu is already downloaded."
	else
		free_gb=$(df -Pk "$HOME" | awk 'NR==2 {print int($4 / 1048576)}')
		[ "$free_gb" -ge $NEED_GB ] || die "this needs about $NEED_GB GB free on the Mac's disk for Docker and VistA; $free_gb GB is free"
	fi
	# vista-fresh goes in the start-up file of the developer's shell, the
	# same one install-mac.sh puts the toolkit's PATH line in.
	local rc
	case $(basename "${SHELL:-}") in
	zsh) rc=$HOME/.zshrc ;;
	bash) rc=$HOME/.bash_profile ;;
	*) rc='' ;;
	esac

	# Say what is about to be installed before installing any of it.
	say "This installs, on this Mac:"
	say "  - the vista-forge toolkit, in ~/vista-toolkit"
	say "  - in Docker, the public images worldvista/vehu (its build of 2026-11-18) and $YDB"
	say "  - the image $BASE: vehu's VistA on YottaDB for Apple Silicon"
	say "  - the image $READY: $BASE with MSL, its native helpers and VSL"
	say "  - in VS Code, if it is installed, the toolkit's extensions M Language Tools, VistA Compass and VistA Atlas"
	say "  - your VistA copy, the container and instance $name, its RPC Broker on 127.0.0.1:$port"
	if [ -n "$rc" ]; then
		say "  - vista-fresh, a few lines in $rc"
	else
		say "  - not vista-fresh: it is written for zsh and bash, and your shell is ${SHELL:-not set}"
	fi
	say ""

	# Keep the Mac from sleeping while this script runs; caffeinate stops
	# by itself when the script does. Closing the lid still sleeps it.
	if command -v caffeinate >/dev/null 2>&1; then
		caffeinate -i -w $$ </dev/null >/dev/null 2>&1 &
	fi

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

	# Step 3, the toolkit, with its own Mac install script, unchanged. A
	# release already installed is left as it is.
	if [ -n "$version" ]; then
		curl -fsSL "$TOOLKIT_SCRIPT" | sh -s -- --version "$version"
	else
		curl -fsSL "$TOOLKIT_SCRIPT" | sh
	fi
	export PATH="$tk:$PATH"

	# Step 4, vehu-dev:arm. The recipe is the Dockerfile below, given to
	# docker build on its standard input with no other files.
	#   - The stage `src` is vehu itself, for Intel; it is only copied
	#     from, never run.
	#   - The stage `strip` copies vehu's folder onto the ARM YottaDB and
	#     changes it there, so the Intel compiled routines and old journal
	#     files it removes are not kept in the final image. It stops if
	#     vehu does not run the YottaDB release REL.
	#   - The final stage is the ARM YottaDB with vehu's folder, owned by
	#     vehu's three users as in vehu, and its database's start script
	#     (init.d). vehu's own start script, kept as the entry point,
	#     starts its RPC Broker and other listeners with socat, sets the
	#     two sign-in users' passwords with openssl, and starts the
	#     database; it also tries to start an ssh server, which is left
	#     out, so its log says sshd was not found. The base image is set
	#     for UTF-8; vehu is an M-mode VistA, hence ydb_chset=M. The tools'
	#     Docker driver runs commands as root in a login shell, so root's
	#     .bashrc reads vehu's settings, as it does in vehu.
	#   - mupip integ checks every database file the way YottaDB itself
	#     reads it, and the build stops if it finds an error. A new journal
	#     is then started, since the old one was left behind.
	if ! docker image inspect "$BASE" >/dev/null 2>&1; then
		say "Building $BASE from worldvista/vehu and $YDB: about 1.7 GB to download, then a check of the whole database."
		docker build -t "$BASE" --build-arg "VEHU=$VEHU" --build-arg "YDB=$YDB" --build-arg "REL=$REL" - <<'EOF'
# check=skip=FromPlatformFlagConstDisallowed,InvalidDefaultArgInFrom
ARG VEHU
ARG YDB
FROM --platform=linux/amd64 ${VEHU} AS src
FROM --platform=linux/arm64 ${YDB} AS strip
ARG REL
COPY --from=src /home/vehu /home/vehu
RUN set -e; cd /home/vehu; \
    grep -q "gtmver=${REL}_x86_64" etc/env || { echo "this vehu does not run YottaDB ${REL} for Intel, which this recipe is for"; exit 1; }; \
    rm -rf r/${REL}_x86_64 p/${REL}_x86_64 s/${REL}_x86_64 j/* tmp/*; \
    mkdir -p r/${REL}_aarch64 p/${REL}_aarch64 s/${REL}_aarch64; \
    ln -sfn /opt/yottadb/current lib/gtm; \
    sed -i -e "s/${REL}_x86_64/${REL}_aarch64/g" \
        -e "s#/opt/yottadb/${REL}_aarch64#/opt/yottadb/current#g" etc/env
FROM --platform=linux/arm64 ${YDB}
ENV ydb_chset=M
RUN apt-get update && apt-get install -y --no-install-recommends socat openssl procps \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -g 1000 vehu \
    && useradd -u 1000 -g 1000 -d /home/vehu -s /bin/bash vehu \
    && useradd -u 1001 -g 1000 -d /home/vehu -s /home/vehu/bin/tied.sh vehutied \
    && useradd -u 1002 -g 1000 -d /home/vehu -s /home/vehu/bin/prog.sh vehuprog \
    && echo 'source /home/vehu/etc/env' >> /root/.bashrc
COPY --from=strip --chown=1000:1000 /home/vehu /home/vehu
COPY --from=src /etc/init.d/vehuvista /etc/init.d/vehuvista
RUN su vehu -c 'cd /home/vehu/tmp && . /home/vehu/etc/env && $gtm_dist/mupip integ -region "*"' \
    && su vehu -c 'cd /home/vehu/tmp && . /home/vehu/etc/env && $gtm_dist/mupip set -journal="enable,on,before,file=/home/vehu/j/vehu.mjl" -file /home/vehu/g/vehu.dat'
WORKDIR /home/vehu
ENTRYPOINT ["/home/vehu/bin/start.sh"]
EOF
		say "Built $BASE."
	fi

	# Step 5, vehu-dev:ready: vehu-dev:arm with MSL, its native helpers and
	# VSL installed, made once in a container of its own (vista-forge-build)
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
	made_with=$(docker image inspect -f '{{index .Config.Labels "vista-forge.toolkit"}}' "$READY" 2>/dev/null) || made_with=''
	if [ "$made_with" != "$release" ]; then
		if docker image inspect "$READY" >/dev/null 2>&1; then
			outdated=yes
			say "$READY was made with another toolkit release: making it again with $release."
		fi
		local b=vista-forge-build
		docker rm -f "$b" >/dev/null 2>&1 || true
		m instance remove "$b" >/dev/null 2>&1 || true
		docker run -d --name "$b" "$BASE" >/dev/null
		m instance create "$b" --engine ydb --container "$b" --start
		wait_for "$b"
		say "Installing MSL, its native helpers and VSL: a minute or two."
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
		docker commit --change "LABEL vista-forge.toolkit=$release" "$b" "$READY" >/dev/null || {
			say "Docker did not save it. Trying once more."
			docker commit --change "LABEL vista-forge.toolkit=$release" "$b" "$READY" >/dev/null
		}
		docker rm "$b" >/dev/null
		m instance remove "$b"
		say "Saved $READY."
		if [ $outdated = yes ]; then
			say "The image it replaces was kept without a name. Once no copy runs on it, this frees its space:"
			say "    docker image prune"
			say ""
		fi
	fi

	# Step 6, vista-fresh, in the shell's start-up file, once (the marker
	# comment says it is there). Inside the text written, \$ is a dollar
	# sign kept for when the function runs; a bare $name, $READY or $port is
	# filled in now. zsh does not split an unquoted variable into words, so
	# the two docker run lines are written out rather than built from one.
	# Copies are started with --restart unless-stopped, so they come back
	# by themselves when Docker starts, unless the developer stopped them.
	if [ -n "$rc" ] && ! grep -q '^# vista-forge: vista-fresh' "$rc" 2>/dev/null; then
		cat >>"$rc" <<EOF

# vista-forge: vista-fresh [NAME] throws the VistA copy NAME ($name if not
# given) away and starts a clean one from $READY. Only $name publishes its
# RPC Broker, on 127.0.0.1 port $port.
vista-fresh() {
	local n=\${1:-$name}
	docker rm -f "\$n" >/dev/null 2>&1 || true
	if [ "\$n" = $name ]; then
		docker run -d --name "\$n" --restart unless-stopped -p 127.0.0.1:$port:9430 $READY >/dev/null || return
	else
		docker run -d --name "\$n" --restart unless-stopped $READY >/dev/null || return
	fi
	m instance inspect "\$n" >/dev/null 2>&1 ||
		m instance create "\$n" --engine ydb --container "\$n" --start >/dev/null || return
	echo "\$n is a clean copy of $READY; m instance check \$n says when it answers."
}
EOF
	fi

	# Step 7, the developer's copy. One already there is left as it is,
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
	if docker container inspect "$name" >/dev/null 2>&1; then
		say "The container $name is already there and was left as it is."
		if [ $outdated = yes ]; then
			say "It keeps the MSL and VSL it had. This says how to bring them up to date:"
			say "    v profile check --all"
			say ""
		fi
	else
		docker run -d --name "$name" --restart unless-stopped -p "127.0.0.1:$port:9430" "$READY" >/dev/null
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

	# What to do next. A new iTerm window reads the start-up file, with
	# the toolkit's PATH line and vista-fresh; this one has neither.
	say ""
	say "Done. Your VistA development machine is ready."
	say "Open a new iTerm window first: it has the toolkit on its PATH."
	say "  Your VistA:  m engine status --instance $name"
	[ -z "$rc" ] || say "  Start over:  vista-fresh   (throws $name away and starts a clean copy)"
	say "  The toolkit: ~/vista-toolkit/current, and its README.md"
	say "  In VS Code:  choose $name once with VistA Compass: Choose the VistA…, from Cmd+Shift+P."
	say "               M Language Tools uses the default instance: $name, unless another was saved."
}

# Everything above only defines functions; this line runs the script. It is
# the last line so that bash has read the whole file before anything runs.

main "$@"
