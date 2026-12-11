# VistA development on a Mac

> **Tested on one Mac.** The script on this page has been run from start
> to finish, with the toolkit's 0.1.11 release, on a Mac with an M1 and
> 8 GB of memory and Docker Desktop: it set up the toolkit and the
> disposable VistA, and a second run left it all as it was. The first
> steps and `vista-fresh` below were run there too, and MSL's test suites
> passed on the copy. Not yet tried: a Mac with nothing downloaded at all
> (part of the download was already in Docker there), Colima or another
> Docker in place of Docker Desktop, a restart of the Mac, CPRS
> reaching the copy's broker port, and the way forward after a newer
> release (removing the copies and `vehu-dev:ready`, then running the
> script again). Added since, on 10 December 2026:
> installing the two VS Code extensions, and the `v` profile that lets
> VistA Compass offer your copy. Both were run on the same Mac, already
> set up, but VS Code's window was not looked at afterwards. If a step
> fails for you, the script
> stops with that step's own message, and running it again carries on
> from there.

This page sets up a VistA development machine on your own Mac with Apple
Silicon. You install Docker Desktop yourself, and VS Code if you want
it. Then one script, run in Terminal, does the rest:

- **The vista-forge toolkit,** `m` and `v`, from its Mac release, and,
  when VS Code is installed, its VS Code extensions, M Language Tools and
  VistA Compass, and from release 0.1.14 VistA Atlas, which shows the
  VA's manuals.
- **A VistA that runs on your Mac's own processor.** The public
  `worldvista/vehu` image is built for Intel and AMD alone, so the
  script builds an Apple Silicon image from it on your Mac: vehu's
  database and routines, unchanged, on YottaDB's own build for Apple
  Silicon. It needs no emulation.
- **A disposable VistA,** that image with MSL, its native helpers and
  VSL already installed. It is saved once as the image `vehu-dev:ready`,
  and you work on a copy of it, the container and instance `myvista`.
  When you break it, `vista-fresh` throws the copy away and starts a
  clean one.

## System requirements

- **A Mac with Apple Silicon** (M1 or later). An Intel Mac will not
  work.
- **8 GB of memory** or more. Docker Desktop gives its Linux half of it
  by default, 4 GB on an 8 GB Mac, and that is enough.
- **About 40 GB free on the Mac's disk.** On the Mac it was tested on,
  the two images and the copy took about 13 GB inside Docker, and
  Docker's build cache kept at least 11 GB more. The script stops if
  there is less than 40 GB free.
- **Administrator rights once,** to install Docker Desktop.
- **An internet connection.** The script downloads about 1.7 GB of
  images.

## What you install yourself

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

Install [VS Code](https://code.visualstudio.com) before you run the
script, in Applications (or your own Applications folder), and start it
once. The script installs the toolkit's VS Code extensions into it.
If you install VS Code later, run the script again: it adds them then.

## Run the setup script

In Terminal, as your own user:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-mac-vista-dev.sh | bash
```

Keep the Mac on power with its lid open until it finishes: the script
keeps it from sleeping by itself, but closing the lid sleeps it anyway.

The script, [`setup-mac-vista-dev.sh`](setup-mac-vista-dev.sh), first
checks that it is on a Mac with Apple Silicon, with Docker running and
enough free space. It changes nothing if one of those falls short. It
lists what it is about to install, then does it:

1. **The toolkit,** with its Mac install script, unchanged, into
   `~/vista-forge-toolkit/current`. It adds a line to `~/.zshrc` that
   puts the toolkit on your `PATH` (`~/.bash_profile` if your shell is
   bash). When VS Code is installed, it installs the toolkit's VS Code
   extensions into it, M Language Tools and then VistA Compass, which
   needs it, and from release 0.1.14 VistA Atlas.
2. **`vehu-dev:arm`,** vehu's VistA for Apple Silicon. Docker downloads
   `worldvista/vehu` (its build of 18 November 2026, which runs YottaDB
   r2.06) and YottaDB's `yottadb/yottadb-debian:r2.06`, copies vehu's
   database and routines onto the second, and YottaDB checks the whole
   database before the image is saved. On the test Mac the whole script
   took 12 minutes, with part of the download already there.
3. **`vehu-dev:ready`.** It installs MSL, its native helpers and VSL on a
   copy of `vehu-dev:arm` in a container of its own, with the commands
   the toolkit's start page uses, stops it cleanly, and saves it.
4. **`vista-fresh`,** a few lines in `~/.zshrc` (or `~/.bash_profile`).
5. **Your copy, `myvista`.** It starts the copy from `vehu-dev:ready`,
   names it to the tools, gives it a `v` profile, which marks it as a
   VistA so that VistA Compass offers it, and names the Broker and one
   demonstration person in it, makes it the default instance when none
   is saved, and says hello from it.

You can run the script again at any time. Each step already done is left
as it is, so after a failure, running it again carries on from there.

A run with a newer release changes the toolkit: the `m` and `v` programs
are the newer release's. It leaves the image `vehu-dev:ready` and every
copy started from it, `myvista` and any made with `vista-fresh NAME`, as
they are, with the earlier release's MSL and VSL on them. To have the
newer release's MSL and VSL, remove the copies and the image, then run
the script again in Terminal. It finds `vehu-dev:arm`, builds `vehu-dev:ready` with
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
  when another program on your Mac already uses `9430`.
- `--help`: print the options and stop.

## First steps

Open a new Terminal window, so that the toolkit is on your `PATH`. Then:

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

The first time a VistA routine runs on a new copy, YottaDB compiles it
for Apple Silicon, so the first run of anything is a little slower than
the next. A copy's start-up log (`docker logs myvista`) says
`/usr/sbin/sshd: No such file or directory`: vehu's start script also
starts an ssh server, which this image leaves out, and the two passwords
the log prints are for that server's accounts.

## A disposable VistA

Your copy, `myvista`, is yours to break. Nothing you do to it changes
`vehu-dev:ready`.

| To | Type in Terminal |
|---|---|
| Throw `myvista` away and start a clean copy | `vista-fresh` |
| Start a second copy, `scratch`, beside it | `vista-fresh scratch` |
| Throw `scratch` away for good | `docker rm -f scratch && m instance remove scratch` |
| Stop or start a copy | `m engine down --instance myvista`, `m engine up --instance myvista` |
| Save a copy as it is now, to start from later | `m engine down --instance myvista && docker commit myvista vehu-dev:mine && m engine up --instance myvista` |

`vista-fresh` starts a copy from `vehu-dev:ready`. It is a few lines in
your `~/.zshrc`, so you can read it or change which image it starts
from. A new copy takes a little while to answer after it starts;
`m instance check myvista` tells you when it does. Each copy uses a few
GB of disk once you have worked on it, and gives them back when it is
thrown away.

Copies start again by themselves whenever Docker Desktop starts, unless
you stopped them.

## Your editor

The script installed M Language Tools and VistA Compass in VS Code
(and VistA Atlas, from release 0.1.14), if VS Code was there; it says so
near its start. If VS Code was open,
reload its window (**Developer: Reload Window**). Then open the folder
you will work in. M Language Tools runs tests, coverage and code on the
default instance, `myvista`, with nothing to choose; to use another
instance in a folder, run **M: Choose Instance** from the command palette
(Cmd+Shift+P). Choose your copy once in Compass: **VistA Compass: Choose
the VistA…**, then `myvista`. Compass builds its tables from it the first
time, and the choice is kept on this Mac. Both are also a click on their
items in the status bar. VistA Atlas, where the release carries it, opens
from the command palette with **VistA Atlas: Open Navigator**; the first
time, it downloads the manuals index, one file of 111,903,477 bytes. If
the script said VS Code was not found, install VS Code and run the script
again; or install the extensions by hand: in the Extensions view, choose
**… → Install from VSIX…** and install, from
`~/vista-forge-toolkit/current/vscode/`, `m-language-tools.vsix`, then
`vista-compass.vsix`, then, if it is there, `vista-atlas.vsix`. In the file chooser, Cmd+Shift+G lets you
type that folder's path.

## CPRS

Your copy `myvista` answers the RPC Broker at `127.0.0.1`, port `9430`
(or the port you gave `--port`), on the Mac. CPRS is a Windows program
and is not part of this setup. The sign-ons of vehu's demo people are in
WorldVistA's documentation for the image.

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

## Disk space and memory

Docker Desktop keeps its images and containers in one file on the Mac's
disk, and its **Settings → Resources** sets how much memory and disk its
Linux may use. Space Docker frees comes back to the Mac's disk. Once the
setup has finished, `docker builder prune -a` empties Docker's build
cache, at least 11 GB after this setup. It empties all of it, not only
this setup's part, and building `vehu-dev:arm` again later downloads its
images again.

## Taking it all away

In Terminal:

```bash
docker rm -f myvista && v profile remove myvista
m instance remove myvista
docker rmi vehu-dev:ready vehu-dev:arm
docker builder prune -a
rm -r ~/vista-forge-toolkit ~/data/vista-forge/run-lock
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
