# VistA development on Windows

> **Run on Windows 11.** The script on this page has been run in WSL2,
> with Ubuntu 24.04, on a Windows 11 Pro laptop with 32 GB of memory:
> first with the toolkit's 0.1.18 release and then with 0.1.19. It
> installed Docker, with `sudo` asking for the Ubuntu password, and set
> up the toolkit and the disposable VistA. On 15 December 2026, with
> 0.1.19, the first steps below all worked there; MSL's 36 test suites
> passed on `myvista` (8,227 assertions, none failed); a second run of
> the script left everything as it was; `vista-fresh scratch` started a
> second copy that answered, and it was thrown away again; after
> `wsl --shutdown`, `myvista` started again by itself; and Windows
> opened a connection to the copy's broker port. Not yet tried: VS
> Code's WSL window and everything under "Working in VS Code", CPRS
> signing on through that port, and the way forward after a newer
> release (removing the copies and `vehu-dev:ready`, then running the
> script again). If a step fails for you, the script stops with that
> step's own message, and running it again carries on from there. The
> top of the script says step by step what it does, why, and how it was
> tested.

This page sets up a VistA development machine on your own Windows 11
laptop. You install two things yourself, WSL with Ubuntu and, if you
want it, VS Code. Then one script, run inside Ubuntu, does the rest:

- **Docker,** from Ubuntu's own packages. This is the Docker engine
  alone, not Docker Desktop.
- **The vista-forge toolkit,** `m` and `v`, from its Linux release.
- **A disposable VistA,** made from the public `worldvista/vehu` image
  (its build of 18 November 2026, the one the script was tested on) with MSL, its native helpers and VSL already installed. It is saved
  once as the image `vehu-dev:ready`, and you work on a copy of it, the
  container and instance `myvista`. When you break it, `vista-fresh`
  throws the copy away and starts a clean one.

Everything here is open source and free for personal use.

## System requirements

- **Windows 11,** kept up to date, on a 64-bit Intel or AMD processor.
  A Windows on Arm laptop will not work: the vehu image is built for
  Intel and AMD only.
- **16 GB of memory.** WSL2 takes up to half of it while Ubuntu runs.
- **About 30 GB free on drive C.** The setup itself used about 17 GB in
  a test: the vehu image is about 9 GB, and the rest is Docker, the
  toolkit and the ready copy. Each copy of VistA you work on takes a
  few GB more.
- **Virtualisation turned on** in the laptop's firmware settings. It is
  on for most laptops; if it is not, the WSL install says so.
- **Administrator rights once,** to install WSL.
- **An internet connection.** The long step is downloading the vehu
  image.

## What you install yourself

### 1. WSL with Ubuntu (required)

WSL runs Linux inside Windows, with no separate virtual machine to
manage. In PowerShell, opened with **Run as administrator**:

```powershell
wsl --install -d Ubuntu-24.04
```

Restart Windows if it asks you to. Ubuntu then opens and asks you to
choose a Linux user name and password; `sudo` asks for that password
later. To open Ubuntu again at any time, choose **Ubuntu 24.04** in the
Start menu, or type this in PowerShell:

```powershell
wsl -d Ubuntu-24.04
```

### 2. VS Code (recommended)

Install [VS Code](https://code.visualstudio.com) on Windows, then its
**WSL** extension from the Extensions view. The toolkit's own VS Code
extensions are installed after the script, as
[Working in VS Code](#working-in-vs-code) tells.

## Run the setup script

In Ubuntu, as your own user:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

The script, [`setup-wsl-vista-dev.sh`](setup-wsl-vista-dev.sh), first
checks that it is in Ubuntu in WSL, on Intel or AMD, with systemd
running and enough free space on drive C. It changes nothing if one of
those falls short. It lists what it is about to install, then does it:

1. **Docker,** with `apt-get install docker.io`, if Docker is not there.
   It starts it, and adds you to the `docker` group. `sudo` asks for
   your Ubuntu password here.
2. **The toolkit,** with its Linux install script, unchanged, into
   `~/vista-toolkit/current`. It adds a line to `~/.bashrc` that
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
the script again in Ubuntu. It finds the vehu image, builds `vehu-dev:ready` with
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

- `--version V`: install toolkit release `V`, such as `0.1.10`, instead
  of the newest.
- `--name NAME`: call your VistA copy `NAME` instead of `myvista`.
- `--port N`: publish its RPC Broker on port `N` instead of `9430`,
  when another program on your laptop already uses `9430`.
- `--help`: print the options and stop.

## First steps

Open a new Ubuntu window, so that the toolkit is on your `PATH` and you
are in the `docker` group. Then see every instance the tools know, one
row each: whether its engine is up, whether m-stdlib and v-stdlib are on
it, and whether it is ready. It changes nothing and signs nobody on:

```bash
v profile check --all
```

`myvista` should be ready. The setup gave it the `v` profile that VistA
Compass needs before it offers an instance; an instance you add yourself
with `m instance create` needs one too, `v profile create NAME`.

```bash
m engine status --instance myvista
m engine exec --instance myvista 'write "hello",!'
v db rows 19 --max 3 --instance myvista
```

These show your VistA and its engine, run a line of M on it, and read
the first three entries of its OPTION file through VSL.

To run MSL's own test suites on your copy:

```bash
cd ~/vista-toolkit/current/m-stdlib/tests
m test --instance myvista *TST.m
```

From here, the toolkit's own `README.md`, in
`~/vista-toolkit/current`, and the start page lead on: a first
program written test-first, the worked examples, and shipping your work
as a KIDS build. Skip the start page's steps that install MSL and VSL:
your copy already has them.

## A disposable VistA

Your copy, `myvista`, is yours to break. Nothing you do to it changes
`vehu-dev:ready`.

| To | Type in Ubuntu |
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

Copies start again by themselves whenever Ubuntu starts, unless you
stopped them.

## Working in VS Code

VS Code runs on Windows and works inside Ubuntu through its **WSL**
extension. In a WSL window, everything except the window itself is in
Ubuntu: the folder you open, the terminal, and the toolkit's extensions.
`m`, `v` and your VistA copy are there too. The box at the bottom left
of the window says which window you are in. It reads
**WSL: Ubuntu-24.04** in a WSL window, and is empty in a plain Windows
one. Everything below is done in a WSL window.

### Once, after the setup script

A WSL window that was open while the script ran cannot see the toolkit
or the `docker` group yet. Close every VS Code window, then run this in
PowerShell:

```powershell
wsl --shutdown
```

This stops Ubuntu. It starts again, and your VistA copy with it, the
next time you open Ubuntu or a WSL window.

### 1. Open a folder in a WSL window

`m new`, in step 4, writes into the folder it runs in. So make a folder
for your module first, then open it. In Ubuntu:

```bash
mkdir -p ~/zzhello
cd ~/zzhello
code .
```

`code .` opens the folder in a WSL window. The first time, VS Code
spends a minute installing its server in Ubuntu. Or, from VS Code
itself: run **WSL: Connect to WSL** from the command palette
(Ctrl+Shift+P), then **File → Open Folder…**, then `~/zzhello`.

### 2. Install the toolkit's extensions in that window

Open the Extensions view (Ctrl+Shift+X) and choose
**… → Install from VSIX…**. The file chooser shows Ubuntu's files.
From `~/vista-toolkit/current/vscode/`, install these, in this
order:

1. `m-language-tools.vsix`
2. `vista-compass.vsix`, which needs the first
3. `vista-atlas.vsix`, if it is there (from release 0.1.14)

Do this once; every WSL window then has them. The Extensions view lists
them under the WSL heading, not the local one. An extension installed
in VS Code on Windows itself, for example by the toolkit's Windows
install script, does not run in a WSL window. VS Code shows an
**Install in WSL: Ubuntu-24.04** button beside it instead.

### 3. Use the terminal

**Terminal → New Terminal** (Ctrl+\`) opens bash in Ubuntu, in your
folder. Every command on this page works there:

```bash
m engine status --instance myvista
```

### 4. Write a module test-first

In the terminal, make a module: a routine, its test suite and a lint
profile. This needs no engine:

```bash
m new ZZHELLO
```

That writes `src/ZZHELLO.m`, `tests/ZZHELLOTST.m` and `.m-cli.toml`.
See the test fail first, which proves it can:

```bash
m test --expect-red --instance myvista tests
```

Then write the code in `src/ZZHELLO.m` and the real test cases in
`tests/ZZHELLOTST.m`. Run the tests until they pass, in the terminal or
from the Testing view (the flask icon in the left bar):

```bash
m test --instance myvista tests
```

### 5. What each extension gives you

**M Language Tools** colours M files and shows the linter's findings as
you type: the same findings `m lint` reports. It also formats and
outlines routines. Its Testing view finds every `*TST.m` suite, runs it
on your copy, and shows which lines each run covered. **M: Execute
Selection on the Engine** runs the selected M lines. Everything runs on
the default instance, `myvista`, with nothing to choose; to use another
copy in a folder, run **M: Choose Instance**, or click the instance's
name in the status bar.

**VistA Compass** works on one VistA. Choose your copy once: run
**VistA Compass: Choose the VistA…**, then pick `myvista`. The first
time, Compass builds its tables from the copy, which takes a while. Its
sidebar shows, beside the routine in front of you, what that routine
calls and what calls it. It also shows every routine in the copy, the
state of the tools, engines, MSL and VSL, and Compass's own pages,
under Documentation.

**VistA Atlas** shows the VA's manuals in VS Code. Run
**VistA Atlas: Open Navigator**. The first time, it downloads the
manuals index, one file of 111,903,477 bytes.

### When VS Code cannot find `m`, or cannot reach Docker

If M Language Tools or Compass says `m` is not on the path, or a run
says permission was denied on Docker, the WSL window started before the
script finished. Do "Once, after the setup script", above.

If `m` is still not found, name the two programs in the window's
settings. Run **Preferences: Open Remote Settings (JSON)
(WSL: Ubuntu-24.04)** and add these two lines. Put your Ubuntu home
folder in place of `/home/<you>`; `echo $HOME` prints it:

```json
{
  "mLanguageTools.serverPath":
    "/home/<you>/vista-toolkit/current/m",
  "vistaCompass.libraries.vPath":
    "/home/<you>/vista-toolkit/current/v"
}
```

If a test run waits and then says the copy does not answer, ask `m`
whether it is up:

```bash
m instance check myvista
```

### Your files, seen from Windows

Keep your work under your Ubuntu home folder, not under `/mnt/c`: Ubuntu
reads files on the Windows drive many times more slowly. Windows reaches
Ubuntu's files too. In File Explorer, type
`\\wsl.localhost\Ubuntu-24.04\home\<you>` in the address bar, with your
Ubuntu user name in place of `<you>`. Or open the folder you are in from
Ubuntu:

```bash
explorer.exe .
```

Use this to copy files in and out. Edit them in a WSL window, where the
toolkit and its extensions are.

## CPRS

Your copy `myvista` answers the RPC Broker at `127.0.0.1`, port `9430`
(or the port you gave `--port`), on Windows as well as in Ubuntu, so a CPRS installed on Windows can sign
on to it. CPRS is not part of this setup. The sign-ons of vehu's demo
people are in WorldVistA's documentation for the image.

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

WSL keeps Ubuntu in one disk file, which grows as you work and does not
shrink by itself when you throw copies away. To let it shrink, run this
once in PowerShell:

```powershell
wsl --manage Ubuntu-24.04 --set-sparse true
```

To give WSL2 less or more memory, put this in `%UserProfile%\.wslconfig`:

```ini
[wsl2]
memory=6GB
```

Then run this in PowerShell, so that WSL starts again with it:

```powershell
wsl --shutdown
```

## Taking it all away

In PowerShell:

```powershell
wsl --unregister Ubuntu-24.04
```

This deletes Ubuntu and everything in it: the toolkit, Docker, every
VistA copy and image, and your files there. Copy out anything you want
to keep first. WSL itself stays installed; to remove it, uninstall
**Windows Subsystem for Linux** in **Settings → Apps → Installed apps**.
