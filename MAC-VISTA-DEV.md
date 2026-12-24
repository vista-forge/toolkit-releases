# VistA development on a Mac

One script sets up a VistA development machine on a Mac with Apple Silicon:
the vista-forge toolkit, and `myvista`, a disposable VistA that runs on the
Mac's own processor, with no emulation. It is made from the public
`worldvista/vehu` image. When you break it, `vista-fresh` replaces it with a
clean one.

Other systems: [Windows](WINDOWS-VISTA-DEV.md), [Linux](LINUX-VISTA-DEV.md).

## System requirements

- **A Mac with Apple Silicon** (M1 or later). An Intel Mac will not
  work.
- **8 GB of memory** or more.
- **40 GB free disk.**
- **Administrator rights once,** to install Docker Desktop.
- **An internet connection.** The script downloads about 1.7 GB.

## Prerequisites

### 1. Docker Desktop (required)

Download **Docker Desktop for Mac with Apple Silicon** from
<https://www.docker.com/products/docker-desktop/>, install it, and start
it once, so that it finishes setting itself up. The script needs it
running.

Docker Desktop is free for personal use, education, non-commercial open
source projects and small businesses (fewer than 250 employees and less
than $10 million a year in revenue). Other organisations need a paid
Docker subscription for it.

To have your VistA copies start whenever you sign in to the Mac, turn on
**Start Docker Desktop when you sign in to your computer** in Docker
Desktop's **Settings → General**.

### 2. VS Code (recommended)

Install [VS Code](https://code.visualstudio.com) and start it once before
you run the script, which adds the toolkit's extensions to it. If you
install it later, run the script again.

## Run the setup script

In Terminal, as your own user:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-mac-vista-dev.sh | bash
```

Keep the Mac on power with its lid open until it finishes.

The script, [`setup-mac-vista-dev.sh`](setup-mac-vista-dev.sh), checks your
Mac first and changes nothing if something is missing. Then it:

1. installs the toolkit into `~/vista-toolkit`, puts it on your `PATH`, and
   adds its extensions to VS Code;
2. builds `vehu-dev:arm`, vehu's VistA on YottaDB for Apple Silicon;
3. installs MSL and VSL on it, and saves it as the image `vehu-dev:ready`;
4. starts your copy, `myvista`, and adds the `vista-fresh` command to
   `~/.zshrc`.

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

Open a new Terminal window, so that the toolkit is on your `PATH`.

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

| To | Type in Terminal |
|---|---|
| Throw `myvista` away and start a clean copy | `vista-fresh` |
| Start a second copy, `scratch`, beside it | `vista-fresh scratch` |
| Throw `scratch` away for good | `docker rm -f scratch && m instance remove scratch` |
| Stop or start a copy | `m engine down --instance myvista`, `m engine up --instance myvista` |
| Save a copy as it is now, to start from later | `m engine down --instance myvista && docker commit myvista vehu-dev:mine && m engine up --instance myvista` |

A new copy takes a little while to answer; `m instance check myvista` tells
you when it does. Each copy uses a few GB of disk, and gives them back when
it is thrown away. Copies start again by themselves with Docker Desktop,
unless you stopped them.

## Your editor

The script adds M Language Tools, VistA Compass and VistA Atlas to VS Code.
If VS Code was open, reload its window: **Developer: Reload Window**.

- **M Language Tools** runs tests, coverage and code on `myvista`, with
  nothing to choose.
- **VistA Compass** shows what your VistA's routines call and are called by.
  Choose your VistA once: **VistA Compass: Choose the VistA…** from the
  command palette (Cmd+Shift+P), then `myvista`.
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

## Disk space and memory

Docker Desktop's **Settings → Resources** sets how much memory and disk it
may use. After the setup, this frees Docker's build cache, 11 GB or more. It
empties all of it, not only this setup's part:

```bash
docker builder prune -a
```

## Uninstall

In Terminal:

```bash
docker rm -f myvista && v profile remove myvista
m instance remove myvista
docker rmi vehu-dev:ready vehu-dev:arm
docker builder prune -a
rm -r ~/vista-toolkit ~/data/vista-forge/run-lock
rmdir ~/data/vista-forge ~/data
```

`run-lock` holds the tools' lock files; `rmdir` removes the folders
above it only if nothing else is in them. Then delete the toolkit's
lines from `~/.zshrc` (or `~/.bash_profile`):
the `PATH` line under `# The vista-forge toolkit`, and the `vista-fresh`
function under `# vista-forge: vista-fresh`. Copies made with
`vista-fresh NAME` are removed as `myvista` is, without the `v profile`
line. The VS Code extensions are uninstalled in VS Code's Extensions
view. Docker Desktop stays
installed; to remove it, use **Troubleshoot → Uninstall** in Docker
Desktop, then move it from Applications to the Bin.
