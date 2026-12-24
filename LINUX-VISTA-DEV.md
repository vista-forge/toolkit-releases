# VistA development on Linux

One script sets up a VistA development machine on Linux: Docker if it is
not there, the vista-forge toolkit, and `myvista`, a disposable VistA made
from the public `worldvista/vehu` image. When you break it, `vista-fresh`
replaces it with a clean one.

Other systems: [Windows](WINDOWS-VISTA-DEV.md), [Mac](MAC-VISTA-DEV.md).

## System requirements

- **Linux on a 64-bit Intel or AMD processor.** An ARM machine will not
  work: the vehu image is built for Intel and AMD only.
- **Ubuntu or Debian,** or Docker already installed and running. On Ubuntu
  and Debian the script installs Docker if it is not there.
- **8 GB of memory.**
- **30 GB free** where Docker keeps its images, normally `/var/lib/docker`.
- **`sudo`,** if the script is to install Docker.
- **An internet connection.** Most of the time goes to the download.

## Run the setup script

In a terminal, as your own user:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-linux-vista-dev.sh | bash
```

The script, [`setup-linux-vista-dev.sh`](setup-linux-vista-dev.sh), checks
your machine first and changes nothing if something is missing. Then it:

1. installs Docker if it is not there, and adds you to the `docker` group;
2. installs the toolkit into `~/vista-toolkit` and puts it on your `PATH`;
3. downloads `worldvista/vehu`, installs MSL and VSL on it, and saves it as
   the image `vehu-dev:ready`;
4. starts your copy, `myvista`, and adds the `vista-fresh` command to
   `~/.bashrc`.

Options go after `| bash -s --`:

- `--version V`: install toolkit release `V` instead of the newest.
- `--name NAME`: call your VistA `NAME` instead of `myvista`.
- `--port N`: publish its RPC Broker on port `N` instead of `9430`.
- `--help`: print the options and stop.

If a step fails, the script stops and says why. Run it again to carry on
from there.

### Updating

To update, run the script again. A run with a newer release updates the
toolkit, and `vehu-dev:ready` is made again with its MSL and VSL. Your
copies are left alone, with your work and the earlier release's MSL and VSL.
See where each stands:

```bash
v profile check --all
```

Update a copy where it is, MSL first:

```bash
v pkg install m-stdlib --instance myvista --commit
v pkg install v-stdlib --instance myvista --commit
```

Or replace it with a clean one, which discards what it held:

```bash
vista-fresh
```

Optional: free the space of the old image. This removes every Docker image
that has no name, and asks first:

```bash
docker image prune
```

## First steps

Open a new terminal, so that the toolkit is on your `PATH`. If the
script added you to the `docker` group, log out and in again first: only
a new login is in the group.

Then check your VistA:

```bash
v profile check --all
```

`myvista` should be ready. Run a line of M on it, and read three entries of
its OPTION file:

```bash
m engine exec --instance myvista 'write "hello",!'
v db rows 19 --max 3 --instance myvista
```

Now follow [the first hour](FIRST-HOUR.md).

## A disposable VistA

`myvista` is yours to break. Clean copies come from `vehu-dev:ready`, which
nothing you do changes.

| To | Type in a terminal |
|---|---|
| Throw `myvista` away and start a clean copy | `vista-fresh` |
| Start a second copy, `scratch`, beside it | `vista-fresh scratch` |
| Throw `scratch` away for good | `docker rm -f scratch && m instance remove scratch` |
| Stop or start a copy | `m engine down --instance myvista`, `m engine up --instance myvista` |
| Save a copy as it is now, to start from later | `m engine down --instance myvista && docker commit myvista vehu-dev:mine && m engine up --instance myvista` |

A new copy takes a little while to answer; `m instance check myvista` tells
you when it does. Each copy uses a few GB of disk, and gives them back when
it is thrown away. Copies start again by themselves with Docker, unless
you stopped them.

## Your editor

The setup adds M Language Tools, VistA Compass and VistA Atlas to VS Code if
VS Code is installed. If you install VS Code later, run the setup again.

- **M Language Tools** runs tests, coverage and code on `myvista`, with
  nothing to choose.
- **VistA Compass** shows what your VistA's routines call and are called by.
  Choose your VistA once: **VistA Compass: Choose the VistA…** from the
  command palette (Ctrl+Shift+P), then `myvista`.
- **VistA Atlas** shows the VA's manuals: **VistA Atlas: Open Navigator**.
  The first time, it downloads its index, about 112 MB.

## The RPC Broker

`myvista` answers the RPC Broker at `127.0.0.1`, port `9430`, on this
machine alone. CPRS is not part of this setup.

The profile the setup made names one demonstration person, `ten`, who is
VEHU,TEN. To sign on as that person with `v rpc call`, set
`VISTA_TEN_ACCESS` and `VISTA_TEN_VERIFY` in your shell to VEHU,TEN's access
and verify codes. The sign-on greeting lists them:

```
v db get 8989.3 1 --fields 240 --instance myvista
```

## Uninstall

In a terminal:

```bash
docker rm -f myvista && v profile remove myvista
m instance remove myvista
docker rmi vehu-dev:ready worldvista/vehu@sha256:191e9615961bededc55fe8bee15dfe3f92f7fd35e8c0376ff120790787ba61d5
rm -r ~/vista-toolkit ~/data/vista-forge/run-lock
rmdir ~/data/vista-forge ~/data
```

`run-lock` holds the tools' lock files; `rmdir` removes the folders
above it only if nothing else is in them. Then delete the toolkit's
lines from `~/.bashrc`: the `PATH` line under
`# The vista-forge toolkit`, and the `vista-fresh` function under
`# vista-forge: vista-fresh`. Copies made with `vista-fresh NAME` are
removed as `myvista` is, without the `v profile` line.

If the script installed Docker,
`sudo apt-get remove docker.io` removes it, and
`sudo gpasswd -d $USER docker` takes you out of its group.
