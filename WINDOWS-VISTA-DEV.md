# VistA development on Windows

One script sets up a VistA development machine on Windows 11, inside Ubuntu:
Docker, the vista-forge toolkit, and `myvista`, a disposable VistA made from
the public `worldvista/vehu` image. When you break it, `vista-fresh`
replaces it with a clean one.

Other systems: [Mac](MAC-VISTA-DEV.md), [Linux](LINUX-VISTA-DEV.md).

## System requirements

- **Windows 11,** kept up to date, on a 64-bit Intel or AMD processor.
- **16 GB of memory.** Ubuntu takes up to half of it while it runs.
- **30 GB free on drive C.**
- **Virtualisation turned on** in the laptop's firmware settings. It is
  on for most laptops; if it is not, the WSL install says so.
- **Administrator rights once,** to install WSL.
- **An internet connection.** Most of the time goes to the download.

## Prerequisites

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

The script, [`setup-wsl-vista-dev.sh`](setup-wsl-vista-dev.sh), checks your
machine first and changes nothing if something is missing. Then it:

1. installs Docker in Ubuntu if it is not there, and adds you to the
   `docker` group. `sudo` asks for your Ubuntu password;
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

Open a new Ubuntu window, so that the toolkit is on your `PATH` and you are
in the `docker` group. Then check your VistA:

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

| To | Type in Ubuntu |
|---|---|
| Throw `myvista` away and start a clean copy | `vista-fresh` |
| Start a second copy, `scratch`, beside it | `vista-fresh scratch` |
| Throw `scratch` away for good | `docker rm -f scratch && m instance remove scratch` |
| Stop or start a copy | `m engine down --instance myvista`, `m engine up --instance myvista` |
| Save a copy as it is now, to start from later | `m engine down --instance myvista && docker commit myvista vehu-dev:mine && m engine up --instance myvista` |

A new copy takes a little while to answer; `m instance check myvista` tells
you when it does. Each copy uses a few GB of disk, and gives them back when
it is thrown away. Copies start again by themselves with Ubuntu, unless
you stopped them.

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
3. `vista-atlas.vsix`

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

That writes the routine `src/ZZHELLO.m`, its test `tests/ZZHELLOTST.m`,
the project's `.m-cli.toml`, and four files for git and AI assistants.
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
manuals index, about 112 MB.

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

## The RPC Broker

`myvista` answers the RPC Broker at `127.0.0.1`, port `9430`, from
Windows as well as Ubuntu, on this machine alone. CPRS is not part of this
setup.

The profile the setup made names one demonstration person, `ten`, who is
VEHU,TEN. To sign on as that person with `v rpc call`, set
`VISTA_TEN_ACCESS` and `VISTA_TEN_VERIFY` in your shell to VEHU,TEN's access
and verify codes. The sign-on greeting lists them:

```
v db get 8989.3 1 --fields 240 --instance myvista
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

## Uninstall

In PowerShell:

```powershell
wsl --unregister Ubuntu-24.04
```

This deletes Ubuntu and everything in it: the toolkit, Docker, every
VistA copy and image, and your files there. Copy out anything you want
to keep first. WSL itself stays installed; to remove it, uninstall
**Windows Subsystem for Linux** in **Settings → Apps → Installed apps**.
