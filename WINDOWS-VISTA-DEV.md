# The vista-forge toolkit on Windows

Everything for Windows 11, in the order you do it: the toolkit, a VistA of your
own in Docker, and VS Code. You start every command from Terminal, which opens
in PowerShell. A local VistA runs in Ubuntu, inside Windows, and the page says
each time how to get there.

Other systems: [Mac](MAC-VISTA-DEV.md), [Linux](LINUX-VISTA-DEV.md).

## Contents

- [Prerequisites](#prerequisites)
- [Install the toolkit](#install-the-toolkit)
- [Install a local VistA](#install-a-local-vista)
- [Access a remote VistA (optional)](#access-a-remote-vista-optional)
- [Set up VS Code (optional)](#set-up-vs-code-optional)
- [Your first app](#your-first-app)
- [Work with your local VistA](#work-with-your-local-vista)
- [Update](#update)
- [Troubleshooting](#troubleshooting)
- [Uninstall](#uninstall)

## Prerequisites

- **Windows 11,** kept up to date, on a 64-bit Intel or AMD processor with
  virtualization turned on. It is on for most laptops; if it is not, the WSL
  install says so.
- **16 GB of memory and 30 GB of free disk on drive C.** Ubuntu takes up to half
  the memory while it runs.
- **Terminal,** which comes with Windows 11 and opens in PowerShell.
- **WSL with Ubuntu 24.04,** for a local VistA: see below.
- **Optional: [VS Code](https://code.visualstudio.com)** 1.125 or later, on
  Windows: see below.

You do not install Docker yourself: the local VistA's setup script puts it in
Ubuntu. If you will use only a remote VistA, you need neither WSL nor much disk
space.

### WSL with Ubuntu

WSL runs Linux inside Windows. Right-click **Start**, choose **Terminal
(Admin)**, and install it:

```powershell
wsl --install -d Ubuntu-24.04
```

Restart Windows if it asks you to. The first time Ubuntu opens, it asks you to
choose a user name and password for it; `sudo` asks for that password later.

### From PowerShell to Ubuntu, and back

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

### VS Code's WSL extension

After installing VS Code, open a new Terminal window and add its **WSL**
extension, in PowerShell:

```powershell
code --install-extension ms-vscode-remote.remote-wsl
```

## Install the toolkit

Install it where you will work: in Ubuntu for a local VistA, in PowerShell for a
remote one, or in both.

### In Ubuntu, for a local VistA

The [local VistA's setup script](#install-a-local-vista) does this for you. To
install the toolkit alone, follow these steps.

Open Terminal, which starts in PowerShell, and go into Ubuntu:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Then install the toolkit there:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh
```

It installs into `~/vista-toolkit` and puts the toolkit on your `PATH`. To
check it, open a new Terminal window and go into Ubuntu again:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Then:

```sh
m --version
```

### In PowerShell, for a remote VistA

Open Terminal and run:

```powershell
irm https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-windows.ps1 | iex
```

It installs into `%LOCALAPPDATA%\vista-toolkit`, puts the toolkit on your
`Path`, and adds the extensions to VS Code if you have it. Open a new Terminal
window and check it:

```powershell
m --version
```

<details>
<summary>Install by hand</summary>

Set `$V` to the newest version on the
[Releases page](https://github.com/vista-forge/toolkit-releases/releases):

```powershell
$V = '0.1.27'
$U = "https://github.com/vista-forge/toolkit-releases/releases/download/v$V"
$Z = "vista-forge-toolkit_${V}_windows_amd64.zip"
$D = "$env:LOCALAPPDATA\vista-toolkit"
New-Item -ItemType Directory -Force $D | Out-Null; Set-Location $D
curl.exe -fLO "$U/$Z"
curl.exe -fLO "$U/SHA256SUMS"
Select-String -Quiet (Get-FileHash $Z).Hash SHA256SUMS
```

The last line must print `True`. If it prints `False`, delete the zip and
download it again. Then unpack it and put it on your `Path`:

```powershell
Expand-Archive $Z .
Rename-Item "vista-forge-toolkit-$V-windows-amd64" $V
Remove-Item $Z, SHA256SUMS
$p = [Environment]::GetEnvironmentVariable('Path', 'User')
[Environment]::SetEnvironmentVariable('Path', "$D\$V;$p", 'User')
```

</details>

<details>
<summary>Options</summary>

- `-Version V`: install release `V` instead of the newest.
- `-Dir DIR`: install under `DIR`.
- `-From DIR`: install from files you already downloaded, the archive and
  `SHA256SUMS`.
- `-NoModifyPath`: leave your `Path` alone and print what to add.
- `-NoVSCode`: leave VS Code alone.

They go after the script block:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-windows.ps1))) -NoVSCode
```

</details>

## Install a local VistA

The setup script downloads the public `worldvista/vehu` VistA, installs MSL and
VSL on it, and starts it in Docker as `myvista`. It also installs the toolkit
if it is not there, and updates it if a newer release is out.

Open Terminal and go into Ubuntu:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Then run the script there, as your own user:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

When it finishes, open a new Terminal window and go into Ubuntu again, so that
the toolkit is on your `PATH` and you are in the `docker` group:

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

### What the script does

The script, [`setup-wsl-vista-dev.sh`](setup-wsl-vista-dev.sh), checks your
machine first and changes nothing if something is missing. Then it:

1. installs Docker in Ubuntu if it is not there, and adds you to the
   `docker` group. `sudo` asks for your Ubuntu password;
2. installs the toolkit into `~/vista-toolkit` and puts it on your `PATH`;
3. downloads `worldvista/vehu`, installs MSL and VSL on it, and saves it as
   the image `vehu-dev:ready`;
4. starts your copy, `myvista`, and adds the `vista-fresh` command to
   `~/.bashrc`.

<details>
<summary>Options</summary>

They go after `| bash -s --`:

- `--version V`: install toolkit release `V` instead of the newest.
- `--name NAME`: call your VistA `NAME` instead of `myvista`.
- `--port N`: publish its RPC Broker on port `N` instead of `9430`.
- `--help`: print the options and stop.

</details>

## Access a remote VistA (optional)

If your organization provides an IRIS VistA you may develop on, the same
commands reach it through the IRIS web interface. Use a VistA you may change,
never production.

Ask whoever manages it for:

- `<server>`, its web server and port, such as `vista.example.org:52773`;
- `<namespace>`, the IRIS namespace VistA is in;
- `<account>`, an IRIS account whose roles grant use of `%Development` and
  read and write on VistA's database.

`<name>` is the name you choose for it.

Open Terminal, which starts in PowerShell, and name the VistA:

```powershell
m instance create <name> --engine iris `
    --url http://<server>/api/atelier/v1/ `
    --login <name> --set namespace=<namespace>
```

Store your account. It asks for the password:

```powershell
m instance login set <name> --user <account>
```

Give it a profile, so that VistA Compass offers it:

```powershell
v profile create <name>
```

Check that it answers and has MSL, shown as m-stdlib:

```powershell
v profile check --all
```

If MSL is missing, preview the install, which changes nothing:

```powershell
v pkg install m-stdlib --instance <name>
```

Then install it. This changes the VistA:

```powershell
v pkg install m-stdlib --instance <name> --commit
```

## Set up VS Code (optional)

Everything the toolkit does works from the command line. In VS Code, its three
extensions add:

- **M Language Tools**: lint findings as you type, and your tests run from
  the Testing view;
- **VistA Compass**: what each routine in your VistA calls, and what calls it;
- **VistA Atlas**: the VA's VistA manuals, to search and read.

### For a local VistA

The extensions go into Ubuntu, where your code is.

Open Terminal and go into Ubuntu:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Add the extensions, and again after each toolkit update:

```sh
cd ~/vista-toolkit/current/vscode
code --install-extension m-language-tools.vsix \
    --install-extension vista-compass.vsix \
    --install-extension vista-atlas.vsix
```

Then go to the folder you work in, still in Ubuntu, and open VS Code there:

```sh
code .
```

### For a remote VistA

Installing the toolkit in PowerShell added the extensions. If you installed VS
Code later, run [the install script](#in-powershell-for-a-remote-vista) again.
Open VS Code from the Start menu.

### In either window

1. Open the folder you work in. If VS Code says **Restricted Mode**, which
   keeps these extensions off, choose **Manage**, then **Trust**.
2. From the command palette (Ctrl+Shift+P), run **VistA Compass: Choose the
   VistA…** and pick `myvista`, or your remote VistA. The first time, Compass
   reads that VistA's routines, which takes a few minutes.
3. Run **VistA Atlas: Open Navigator**. The first time, it downloads the
   manuals' index, about 112 MB.

M Language Tools uses `myvista` unless you choose another VistA. For a
remote one, run **M: Choose Instance** and pick it, once in each folder.

### How VS Code works in Ubuntu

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

## Your first app

Follow **[Your first app](FIRST-APP.md)**: run an example application's tests,
ship it as a KIDS build and back it out, then write a module of your own,
test-first.

The page works on `myvista`. On a remote VistA, type its `<name>` in place of
`myvista`.

The commands are for Ubuntu, which you open from Terminal. A remote VistA is
worked on from PowerShell: open Terminal and stay out of Ubuntu. End a line
that continues with a backtick, where the page has `\`. Copy the example with
these lines:

```powershell
$T = Split-Path (Get-Command m.exe).Path
Copy-Item -Recurse "$T\toolkit\examples\user-card" $HOME
Set-Location $HOME\user-card
```

## Work with your local VistA

### Clean copies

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

### The RPC Broker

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

### Disk space and memory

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

## Update

Open Terminal and go into Ubuntu:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Then run the setup script again:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

A run with a newer release updates the toolkit, and `vehu-dev:ready` is made
again with its MSL and VSL. The older release is removed, with anything you
saved in its folder: keep your own work somewhere else.

If you use VS Code, add its extensions in Ubuntu again, as in
[Set up VS Code](#for-a-local-vista).

If you installed the toolkit in PowerShell, run
[its install script](#in-powershell-for-a-remote-vista) there again.

### Your local VistA

Your copies are left alone, with your work and the earlier release's MSL and
VSL. See where each stands:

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

## Troubleshooting

**The setup script stopped.** It says why. Put that right, then run it again: it
carries on from there.

**Your VistA does not answer.** A new copy takes a little while. Ask whether it
is up:

```bash
m instance check myvista
```

### VS Code cannot find `m`, or cannot reach Docker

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

## Uninstall

Open Terminal and run this in PowerShell:

```powershell
wsl --unregister Ubuntu-24.04
```

This deletes Ubuntu and everything in it: the toolkit, Docker, every
VistA copy and image, and your files there. Copy out anything you want
to keep first. WSL itself stays installed; to remove it, uninstall
**Windows Subsystem for Linux** in **Settings → Apps → Installed apps**.

If you installed the toolkit in PowerShell too, delete the folder
`%LOCALAPPDATA%\vista-toolkit` and take its entry off your `Path`. The VS Code
extensions are uninstalled in VS Code's Extensions view.
