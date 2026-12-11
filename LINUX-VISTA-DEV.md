# VistA development on Linux

> **Tested on one machine.** The script on this page has been run from
> start to finish, with the toolkit's 0.1.11 release, on a new Ubuntu
> 24.04 virtual machine with 8 GB of memory and no Docker: it installed
> Docker, set up the toolkit and the disposable VistA, and a second run
> left it all as it was. The first steps and `vista-fresh` below were run
> there too, MSL's test suites passed on the copy, the copy came back
> after a restart, and the steps for taking it all away were followed.
> Not yet tried: a machine where Docker was already installed, another
> distribution, `sudo` asking for your password (it did not ask on that
> machine), CPRS reaching the copy's broker port, and the way forward
> after a newer release (removing the copies and `vehu-dev:ready`, then
> running the script again). If a step fails for you, the script stops with that step's own message, and running it
> again carries on from there.

This page sets up a VistA development machine on your own Linux machine
on Intel or AMD. One script, run in a terminal as your own user, gives
you:

- **Docker,** if it is not there, from your distribution's own packages.
  A Docker you already have is used as it is.
- **The vista-forge toolkit,** `m` and `v`, from its Linux release.
- **A disposable VistA,** made from the public `worldvista/vehu` image
  (its build of 18 November 2026, the one the script was tested on) with
  MSL, its native helpers and VSL already installed. It is saved once as
  the image `vehu-dev:ready`, and you work on a copy of it, the container
  and instance `myvista`. When you break it, `vista-fresh` throws the
  copy away and starts a clean one.

Everything here is open source and free for personal use. On Windows,
follow [VistA development on Windows](WINDOWS-VISTA-DEV.md) instead, and
on a Mac, [VistA development on a Mac](MAC-VISTA-DEV.md).

## System requirements

- **Linux on a 64-bit Intel or AMD processor.** An ARM machine will not
  work: the vehu image is built for Intel and AMD only.
- **Docker, or a way for the script to install it.** If Docker is
  installed and running, the script uses it as it is. If it is not
  installed, the script installs it with `apt-get`, so on a distribution
  other than Ubuntu or Debian, install Docker yourself first.
- **8 GB of memory.**
- **About 30 GB free where Docker keeps its images,** normally
  `/var/lib/docker`. The setup itself used about 16 GB. Each copy of VistA
  you work on takes a few GB more.
- **`sudo`,** if the script is to install or start Docker or add you to
  the `docker` group.
- **An internet connection.** The long step is downloading the vehu
  image.

## Run the setup script

In a terminal, as your own user:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-linux-vista-dev.sh | bash
```

The script, [`setup-linux-vista-dev.sh`](setup-linux-vista-dev.sh),
first checks that it is on Linux, not in WSL, on Intel or AMD, with
enough free space, and that it can install and start Docker if Docker is
not running. It changes nothing if one of those falls short. It lists
what it is about to install, then does it:

1. **Docker,** with `apt-get install docker.io`, if Docker is not there.
   It starts it, and adds you to the `docker` group. `sudo` asks for
   your password here. A Docker that already answers is left alone.
2. **The toolkit,** with its Linux install script, unchanged, into
   `~/vista-forge-toolkit/current`. It adds a line to `~/.bashrc` that
   puts the toolkit on your `PATH`.
3. **The vehu image,** downloaded once.
4. **`vehu-dev:ready`.** It installs MSL, its native helpers and VSL on a
   copy of vehu in a container of its own, with the commands the
   toolkit's start page uses, stops it cleanly, and saves it.
5. **Your copy, `myvista`.** It starts the copy from `vehu-dev:ready`,
   names it to the tools, gives it a `v` profile, which marks it as a
   VistA so that VistA Compass offers it, and names the Broker and one
   demonstration person in it, makes it the default instance when none
   is saved, and says hello from it.
6. **`vista-fresh`,** a few lines in `~/.bashrc`.

You can run the script again at any time. Each step already done is left
as it is, so after a failure, running it again carries on from there.

A run with a newer release changes the toolkit: the `m` and `v` programs
are the newer release's. It leaves the image `vehu-dev:ready` and every
copy started from it, `myvista` and any made with `vista-fresh NAME`, as
they are, with the earlier release's MSL and VSL on them. To have the
newer release's MSL and VSL, remove the copies and the image, then run
the script again. It finds the vehu image, builds `vehu-dev:ready` with
the newer release's MSL and VSL, and starts a new `myvista`; the
instance and the profile are still there:

```bash
docker rm -f myvista
docker rmi vehu-dev:ready
```

Add a `docker rm -f NAME` line for each other copy. What a copy held goes
with it: to keep one, save it as an image first, with the last row of the
table under "A disposable VistA".

Options go after `| bash -s --`:

- `--version V`: install toolkit release `V`, such as `0.1.11`, instead
  of the newest.
- `--name NAME`: call your VistA copy `NAME` instead of `myvista`.
- `--port N`: publish its RPC Broker on port `N` instead of `9430`,
  when another program on your machine already uses `9430`.
- `--help`: print the options and stop.

## First steps

Open a new terminal, so that the toolkit is on your `PATH`. If the
script added you to the `docker` group, log out and in again first: only
a new login is in the group. Then:

```bash
m engine status --instance myvista
m engine exec --instance myvista 'write "hello",!'
v db rows 19 --max 3 --instance myvista
```

These show your VistA and its engine, run a line of M on it, and read
the first three entries of its OPTION file through VSL.

To run MSL's own test suites on your copy:

```bash
cd ~/vista-forge-toolkit/current/m-stdlib/tests
m test --instance myvista *TST.m
```

From here, the toolkit's own `README.md`, in
`~/vista-forge-toolkit/current`, and the start page lead on: a first
program written test-first, the worked examples, and shipping your work
as a KIDS build. Skip the start page's steps that install MSL and VSL:
your copy already has them.

## A disposable VistA

Your copy, `myvista`, is yours to break. Nothing you do to it changes
`vehu-dev:ready`.

| To | Type in a terminal |
|---|---|
| Throw `myvista` away and start a clean copy | `vista-fresh` |
| Start a second copy, `scratch`, beside it | `vista-fresh scratch` |
| Throw `scratch` away for good | `docker rm -f scratch && m instance remove scratch` |
| Stop or start a copy | `m engine down --instance myvista`, `m engine up --instance myvista` |
| Save a copy as it is now, to start from later | `m engine down --instance myvista && docker commit myvista vehu-dev:mine && m engine up --instance myvista` |

`vista-fresh` starts a copy from `vehu-dev:ready`. It is a few lines in
your `~/.bashrc`, so you can read it or change which image it starts
from. A new copy takes a little while to answer after it starts;
`m instance check myvista` tells you when it does. Each copy uses a few
GB of disk once you have worked on it, and gives them back when it is
thrown away.

Copies start again by themselves whenever Docker starts, unless you
stopped them.

## Your editor

When VS Code's `code` is on your `PATH`, the setup installed the toolkit's
extensions, M Language Tools and VistA Compass, and from release 0.1.14
VistA Atlas, into it. If VS Code was not there yet, install it and run
the setup again, or, in VS Code, open the Extensions view, choose
**… → Install from VSIX…**, and install them from
`~/vista-forge-toolkit/current/vscode/`: `m-language-tools.vsix` first,
then `vista-compass.vsix`, then `vista-atlas.vsix` if it is there.
VistA Atlas shows the VA's manuals: run **VistA Atlas: Open Navigator**
from the command palette; the first time, it downloads the manuals index,
one file of 111,903,477 bytes.

M Language Tools runs tests, coverage and code on the default instance,
`myvista`, with nothing to choose. Choose your copy once in Compass:
**VistA Compass: Choose the VistA…** from the command palette
(Ctrl+Shift+P), then `myvista`.

## The RPC Broker

Your copy `myvista` answers the RPC Broker at `127.0.0.1`, port `9430`
(or the port you gave `--port`), on this machine alone, never on the
network it is on: vehu's demo people have well-known sign-ons. CPRS is
a Windows program and not part of this setup.

The setup's profile for `myvista` names the Broker address and one
person, `ten`: the demonstration person VEHU,TEN. VEHU,TEN is not a
programmer, so VistA checks what that person may call, as it would for a
clinician. The profile holds no code, only the names of two variables,
`VISTA_TEN_ACCESS` and `VISTA_TEN_VERIFY`. Set both in your own shell to
VEHU,TEN's access and verify codes, which the copy's sign-on greeting
lists; this prints it:

```
v db get 8989.3 1 --fields 240 --instance myvista
```

`v profile inspect myvista` shows what the profile holds. A copy made by
an earlier release's setup has a profile without these; one line fills
it (with the port you gave `--port`, if you gave one, in place of
`9430`):

```
v profile update myvista --broker 127.0.0.1:9430 \
  --identity ten=VISTA_TEN_ACCESS,VISTA_TEN_VERIFY
```

## Taking it all away

In a terminal:

```bash
docker rm -f myvista && v profile remove myvista
m instance remove myvista
docker rmi vehu-dev:ready worldvista/vehu@sha256:191e9615961bededc55fe8bee15dfe3f92f7fd35e8c0376ff120790787ba61d5
rm -r ~/vista-forge-toolkit ~/data/vista-forge/run-lock
rmdir ~/data/vista-forge ~/data
```

`run-lock` holds the tools' lock files; `rmdir` removes the folders
above it only if nothing else is in them. Then delete the toolkit's
lines from `~/.bashrc`: the `PATH` line under
`# The vista-forge toolkit`, and the `vista-fresh` function under
`# vista-forge: vista-fresh`. Copies made with `vista-fresh NAME` are
removed as `myvista` is, without the `v profile` line. If the script installed Docker,
`sudo apt-get remove docker.io` removes it, and
`sudo gpasswd -d $USER docker` takes you out of its group.
