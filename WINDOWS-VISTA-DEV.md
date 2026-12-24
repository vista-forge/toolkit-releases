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

### 1. Terminal

Terminal comes with Windows 11 and opens in PowerShell. Every command on this
page starts from it.

### 2. WSL with Ubuntu (required)

WSL runs Linux inside Windows, with no separate virtual machine to
manage. Right-click **Start**, choose **Terminal (Admin)**, and install it:

```powershell
wsl --install -d Ubuntu-24.04
```

Restart Windows if it asks you to. The first time Ubuntu opens, it asks you
to choose a user name and password for it; `sudo` asks for that password
later.

### 3. From PowerShell to Ubuntu, and back

To go into Ubuntu, open Terminal and type:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

The prompt changes from `PS C:\Users\<you>>` to `<you>@<computer>:~$`, and
what you type now runs in Ubuntu, in your home folder there. To go back to
PowerShell:

```bash
exit
```

Commands on this page are for Ubuntu unless they say PowerShell.

### 4. VS Code (optional)

Install [VS Code](https://code.visualstudio.com) on Windows. Then open a new
Terminal window and add its **WSL** extension, in PowerShell:

```powershell
code --install-extension ms-vscode-remote.remote-wsl
```

After the script, [set up VS Code](README.md#set-up-vs-code-optional),
extensions included.

## Run the setup script

Open Terminal and go into Ubuntu:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Then run the script there, as your own user:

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

To update, run the script again, in Ubuntu. A run with a newer release
updates the toolkit, and `vehu-dev:ready` is made again with its MSL and VSL.
Your copies are left alone, with your work and the earlier release's MSL and
VSL.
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

Open a new Terminal window and go into Ubuntu again, so that the toolkit is on
your `PATH` and you are in the `docker` group:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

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

Now write [your first app](FIRST-APP.md).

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

[Set up VS Code](README.md#set-up-vs-code-optional) first: it adds the extensions
in Ubuntu and chooses your VistA.

VS Code runs on Windows and works inside Ubuntu through its **WSL**
extension. In a WSL window, the folder you open, the terminal and the
toolkit's extensions are all in Ubuntu, with `m`, `v` and your VistA. The box
at the bottom left reads **WSL: Ubuntu-24.04** in a WSL window, and is empty
in a plain Windows one.

`code .` in Ubuntu opens the folder you are in. From VS Code itself, run
**WSL: Connect to WSL** from the command palette (Ctrl+Shift+P), then
**File → Open Folder…**.

An extension installed in VS Code on Windows does not run in a WSL window:
the Extensions view lists the two apart.

### When VS Code cannot find `m`, or cannot reach Docker

If M Language Tools or Compass says `m` is not on the path, or a run
says permission was denied on Docker, the WSL window started before the
setup script finished. Close every VS Code window, then open Terminal
and run this in PowerShell:

```powershell
wsl --shutdown
```

This stops Ubuntu. It starts again, and your VistA with it, the next time
you open Ubuntu or a WSL window.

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
shrink by itself when you throw copies away. To let it shrink, open
Terminal and run this once in PowerShell:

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

Open Terminal and run this in PowerShell:

```powershell
wsl --unregister Ubuntu-24.04
```

This deletes Ubuntu and everything in it: the toolkit, Docker, every
VistA copy and image, and your files there. Copy out anything you want
to keep first. WSL itself stays installed; to remove it, uninstall
**Windows Subsystem for Linux** in **Settings → Apps → Installed apps**.
