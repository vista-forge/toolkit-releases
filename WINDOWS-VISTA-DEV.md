# The vista-forge toolkit on Windows

Windows 11, a VistA of your own in Docker, the toolkit and VS Code. The page has
three parts: [Installation](#installation), done once and in order;
[Manage VistA instances](#manage-vista-instances), for every day after; and
[Remote VistA on IRIS](#remote-vista-on-iris-optional), the special case.
Select a step to open it.

Other systems: [Mac](MAC-VISTA-DEV.md), [Linux](LINUX-VISTA-DEV.md).

## Contents

- [Installation](#installation)
  - 1. Shell environments: Windows host (PowerShell) and WSL guest (bash)
  - 2. Prerequisites
    - Install WSL 2 and Ubuntu 24.04
    - Enter and exit the WSL shell
    - Install VS Code and the WSL extension
  - 3. Install VistA
    - Setup script steps
  - 4. Set up VS Code
    - Open a WSL folder in VS Code
    - Configure the extensions
    - VS Code WSL remote architecture
    - Access WSL files from Windows
    - Run Windows programs from WSL (interop)
  - 5. First application tutorial
  - Install the toolkit only, without VistA
- [Manage VistA instances](#manage-vista-instances)
  - Reset, add and remove instances
  - Terminal file manager and editor (ranger, micro)
  - The RPC Broker
  - WSL disk and memory limits
  - Update
    - Update VistA instances
  - Troubleshooting
    - `code`: command not found in WSL
    - VS Code cannot find `m`, or cannot reach Docker
  - Uninstall
- [Remote VistA on IRIS (optional)](#remote-vista-on-iris-optional)
  - Install the toolkit in PowerShell
  - VS Code extensions for a remote VistA

## Installation

Do these once, in order.

<details>
<summary><b>1. Shell environments: Windows host (PowerShell) and WSL guest (bash)</b></summary>

Terminal can be in one of two places. The **Windows host** runs PowerShell.
The **Ubuntu guest** runs inside Windows, under WSL, and its shell is bash.
Each command on this page runs in one of them, and its box says which:
`powershell` for the Windows host, `bash` or `sh` for the Ubuntu guest.

**With VistA, work in the Ubuntu guest.** VistA, Docker, the toolkit (`m` and
`v`), and your code are all in Ubuntu. Open Terminal, type `wsl` (and `cd ~`
until VistA is installed), and stay there:

- `m` and `v` on the command line;
- your project folders, under your Ubuntu home folder;
- `code .`, which opens VS Code on Windows, working inside Ubuntu. Editing,
  lint, tests and Compass all run in Ubuntu from there.

Your routines are in two places, both in Ubuntu: your source files in your
project folder, and the routines in VistA's database, in the `myvista`
container. None of it is in your Windows folders.

**Use the Windows host only to manage WSL itself:** installing it, `wsl --shutdown`,
`wsl --manage`, `.wslconfig`, and uninstalling Ubuntu. Also installing VS Code
and its WSL extension, once.

**The toolkit on the Windows host is for a remote VistA without WSL.** If you will
only reach a VistA your organization runs, you can skip Ubuntu and install the
toolkit in PowerShell instead. The toolkit in Ubuntu reaches a remote VistA
too, with the same commands, so with VistA installed you do not need it in
PowerShell.

| You are in | Prompt | Use it for |
|---|---|---|
| Windows host (PowerShell) | `PS C:\Users\<you>>` | Managing WSL; a remote VistA without WSL |
| Ubuntu guest (bash) | `<you>@ubuntu:~$` | Everything else: `m`, `v`, Docker, `code .` |

</details>

<details>
<summary><b>2. Prerequisites</b></summary>

- **Windows 11,** kept up to date, on a 64-bit Intel or AMD processor with
  virtualization turned on. It is on for most laptops; if it is not, the WSL
  install says so.
- **16 GB of memory and 30 GB of free disk on drive C.** Ubuntu takes up to half
  the memory while it runs.
- **Terminal,** which comes with Windows 11 and opens in PowerShell.
- **WSL with Ubuntu 24.04,** for VistA: see below.
- **[VS Code](https://code.visualstudio.com)** 1.125 or later, on Windows,
  with its WSL extension: see below. It is where you work: lint as you type,
  tests, Compass and Atlas.

You do not install Docker yourself: the VistA setup script puts it in
Ubuntu. If you will use only a remote VistA, you need neither WSL nor much disk
space.

#### Install WSL 2 and Ubuntu 24.04

WSL runs Linux inside Windows. Right-click **Start**, choose **Terminal
(Admin)**, and install it:

```powershell
wsl --install -d Ubuntu-24.04
```

Restart Windows if it asks you to. The first time Ubuntu opens, it asks you to
choose a user name and password for it; `sudo` asks for that password later.

#### Enter and exit the WSL shell

To go into Ubuntu, open Terminal and type:

```powershell
wsl
```

The prompt changes from `PS C:\Users\<you>>` to
`<you>@<computer>:/mnt/c/Users/<you>$`. What you type now runs in Ubuntu, but
you are still in your Windows folder. Go to your home folder in Ubuntu:

```bash
cd ~
```

The prompt ends in `~$`. Once you have installed VistA (step 3 of [Installation](#installation)),
`wsl` opens there by itself and you can skip `cd ~`. To go back to PowerShell:

```bash
exit
```

To tell which one you are in, look at the start of the prompt.
`PS C:\Users\<you>>` is PowerShell. `<you>@<computer>:...$`, such as
`<you>@<computer>:~$`, is Ubuntu, wherever you are in it. WSL shows your
Windows computer's name there at first; after the
VistA setup (step 3) the prompt reads
`<you>@ubuntu:~$`, and coming in from PowerShell prints:

```
Now in Ubuntu (WSL), in ~. Type exit to go back to PowerShell.
```

The Terminal tab shows the same `<you>@...` while you are in Ubuntu, and
**PowerShell** when you are back. If you are not sure, type:

```bash
uname
```

Ubuntu prints `Linux`; PowerShell says it does not know the command.

In your Windows folder, before `cd ~`, `ls` shows folders blue on green and
files in green. That is expected: Ubuntu sees every file on the Windows drive
as open to everyone, and colors them as a warning. After `cd ~` the colors are
plain, and after the setup script folders show plain blue everywhere.

#### Install VS Code and the WSL extension

Install VS Code on Windows, not in Ubuntu. In Terminal, in PowerShell:

```powershell
winget install Microsoft.VisualStudioCode
```

Or download it from [code.visualstudio.com](https://code.visualstudio.com). Then
open a new Terminal window and add its **WSL** extension, in PowerShell:

```powershell
code --install-extension ms-vscode-remote.remote-wsl
```

The VistA setup script stops, changing nothing, if VS Code is missing.

</details>

<details>
<summary><b>3. Install VistA</b></summary>

The setup script downloads the public `worldvista/vehu` VistA, installs MSL and
VSL on it, and starts it in Docker as `myvista`. It also installs the toolkit
if it is not there, and updates it if a newer release is out.

Open Terminal and go into Ubuntu:

```powershell
wsl
```

```bash
cd ~
```

Then run the script there, as your own user:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

When it finishes, open a new Terminal window and go into Ubuntu again, so that
the toolkit is on your `PATH` and you are in the `docker` group. From now on,
`wsl` opens in your Ubuntu home folder:

```powershell
wsl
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

#### Setup script steps

The script, [`setup-wsl-vista-dev.sh`](setup-wsl-vista-dev.sh), checks your
machine first, VS Code included, and changes nothing if something is missing.
Then it:

1. installs Docker in Ubuntu if it is not there, and adds you to the
   `docker` group, with `ranger`, `micro`, `wslu`, `tree` and `htop` if they
   are not there. `sudo` asks for your Ubuntu password;
2. installs the toolkit into `~/vista-toolkit` and puts it on your `PATH`;
3. downloads `worldvista/vehu`, installs MSL and VSL on it, and saves it as
   the image `vehu-dev:ready`;
4. starts your copy, `myvista`, and adds the `vista-fresh` command to
   `~/.bashrc`, with a line that makes `wsl` start in your Ubuntu home
   folder, `micro` as your editor unless you chose one, `ubuntu` in the
   prompt, readable colors, and a line on coming in from PowerShell;
5. adds the toolkit's three extensions to VS Code's WSL side, on every run.

<details>
<summary>Options</summary>

They go after `| bash -s --`:

- `--version V`: install toolkit release `V` instead of the newest.
- `--name NAME`: call your VistA `NAME` instead of `myvista`.
- `--port N`: publish its RPC Broker on port `N` instead of `9430`.
- `--help`: print the options and stop.

</details>

</details>

<details>
<summary><b>4. Set up VS Code</b></summary>

VS Code is where you work on your code. The toolkit's three extensions add:

- **M Language Tools**: lint findings as you type, and your tests run from
  the Testing view;
- **VistA Compass**: what each routine in your VistA calls, and what calls it;
- **VistA Atlas**: the VA's VistA manuals, to search and read.

#### Open a WSL folder in VS Code

The VistA setup script (step 3) added the extensions to VS Code's
WSL side, in Ubuntu, where your code is. Running it again after a toolkit
update brings them up to date.

Open Terminal and go into Ubuntu:

```powershell
wsl
```

Then go to the folder you work in and open VS Code there:

```sh
code .
```

#### Configure the extensions

1. Open the folder you work in. If VS Code says **Restricted Mode**, which
   keeps these extensions off, choose **Manage**, then **Trust**.
2. From the command palette (Ctrl+Shift+P), run **VistA Compass: Choose the
   VistA…** and pick `myvista`, or your remote VistA. The first time, Compass
   reads that VistA's routines, which takes a few minutes.
3. Run **VistA Atlas: Open Navigator**. The first time, it downloads the
   manuals' index, about 112 MB.

M Language Tools uses `myvista` unless you choose another VistA. For a
remote one, run **M: Choose Instance** and pick it, once in each folder.

#### VS Code WSL remote architecture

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

#### Access WSL files from Windows

Keep your work under your Ubuntu home folder, not under `/mnt/c`. Microsoft
[recommends it](https://learn.microsoft.com/en-us/windows/wsl/filesystems):
"For the fastest performance speed, store your files in the WSL file system if
you are working in a Linux command line." Windows reaches
Ubuntu's files too. In File Explorer, type
`\\wsl.localhost\Ubuntu-24.04\home\<you>` in the address bar, with your
Ubuntu user name in place of `<you>`. Or open the folder you are in from
Ubuntu:

```bash
explorer.exe .
```

Use this to copy files in and out. Edit them in a WSL window, where the
toolkit and its extensions are.

#### Run Windows programs from WSL (interop)

Ubuntu runs Windows programs by name, with `.exe` on the end:

| To | Type in Ubuntu |
|---|---|
| Open the folder you are in, in File Explorer | `explorer.exe .` |
| Open it in VS Code | `code .` |
| Open a file in the Windows app for its kind | `wslview README.md` |
| Copy what a command prints to the Windows clipboard | `m --version \| clip.exe` |

`wslview` comes with the setup script. If none of these is found, see
`code`: command not found in WSL, under Troubleshooting in
[Manage VistA instances](#manage-vista-instances).

</details>

<details>
<summary><b>5. First application tutorial</b></summary>

Follow **[First application tutorial](FIRST-APP.md)**: run an example application's tests,
ship it as a KIDS build and back it out, then write a module of your own,
test-first.

The page works on `myvista`. On a remote VistA, type its `<name>` in place of
`myvista`.

The commands are for Ubuntu, which you open from Terminal; that includes a
remote VistA. If you skipped WSL and installed the toolkit in PowerShell
only, work in PowerShell instead. End a line that continues with a backtick,
where the page has `\`. Copy the example with these lines:

```powershell
$T = Split-Path (Get-Command m.exe).Path
Copy-Item -Recurse "$T\toolkit\examples\user-card" $HOME
Set-Location $HOME\user-card
```

</details>

<details>
<summary><b>Install the toolkit only, without VistA</b></summary>

Install it in Ubuntu. For a remote VistA without WSL, install it in
PowerShell instead: see [Remote VistA on IRIS](#remote-vista-on-iris-optional),
at the end.

The VistA setup script (step 3) does this for you. To
install the toolkit alone, follow these steps.

Open Terminal, which starts in PowerShell, and go into Ubuntu:

```powershell
wsl
```

```bash
cd ~
```

Then install the toolkit there:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh
```

It installs into `~/vista-toolkit` and puts the toolkit on your `PATH`. To
check it, open a new Terminal window and go into Ubuntu again:

```powershell
wsl
```

```bash
cd ~
```

Then:

```sh
m --version
```

</details>

## Manage VistA instances

Day-to-day work after installation.

<details>
<summary><b>Reset, add and remove instances</b></summary>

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

</details>

<details>
<summary><b>Terminal file manager and editor (ranger, micro)</b></summary>

The setup script installs these for getting around in Ubuntu's terminal:

- `ranger` browses folders. The arrow keys move, Enter opens a file in
  `micro`, and `q` quits.
- `micro` edits a file, with keys as in most Windows editors: Ctrl+S saves,
  Ctrl+Q quits, Ctrl+F finds, Ctrl+C and Ctrl+V copy and paste.
- `tree` shows a folder's layout, and `htop` the running programs, as Task
  Manager does. `q` quits `htop`.

```bash
ranger ~/user-card
micro ~/user-card/README.md
tree ~/user-card
htop
```

For real work on your code, `code .` opens VS Code, with lint and tests.

</details>

<details>
<summary><b>The RPC Broker</b></summary>

`myvista` answers the RPC Broker at `127.0.0.1`, port `9430`, from
Windows as well as Ubuntu, on this machine alone. CPRS is not part of this
setup.

The profile the setup made names one demonstration person, `ten`, who is
VEHU,TEN. To sign on as that person with `v rpc call`, set
`VISTA_TEN_ACCESS` and `VISTA_TEN_VERIFY` in your shell to VEHU,TEN's access
and verify codes. The sign-on greeting lists them:

```bash
v db get 8989.3 1 --fields 240 --instance myvista
```

</details>

<details>
<summary><b>WSL disk and memory limits</b></summary>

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

</details>

<details>
<summary><b>Update</b></summary>

Open Terminal and go into Ubuntu:

```powershell
wsl
```

Then run the setup script again:

```bash
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

A run with a newer release updates the toolkit, and `vehu-dev:ready` is made
again with its MSL and VSL. The older release is removed, with anything you
saved in its folder: keep your own work somewhere else.

It also brings VS Code's extensions up to date.

If you installed the toolkit in PowerShell, run
[its install script](#remote-vista-on-iris-optional) there again.

#### Update VistA instances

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

</details>

<details>
<summary><b>Troubleshooting</b></summary>

**The setup script stopped.** It says why. Put that right, then run it again: it
carries on from there.

**Your VistA does not answer.** A new copy takes a little while. Ask whether it
is up:

```bash
m instance check myvista
```

#### `code`: command not found in WSL

Ubuntu finds `code` through your Windows `Path`. Do not run the
`sudo snap install code` it suggests: that installs a second VS Code inside
Ubuntu, and you want the one on Windows.

If you installed VS Code while Ubuntu was running, Ubuntu has not seen it yet.
Run this in PowerShell, then go into Ubuntu again:

```powershell
wsl --shutdown
```

If `code` is still not found, your `/etc/wsl.conf` may say
`appendWindowsPath=false`, which keeps the Windows `Path` out of Ubuntu.
Link `code` from your Windows VS Code into Ubuntu instead. Put your Windows
user name in place of `<you>`:

```bash
mkdir -p ~/.local/bin
ln -s "/mnt/c/Users/<you>/AppData/Local/Programs/Microsoft VS Code/bin/code" ~/.local/bin/code
```

If VS Code was installed for all users, the path starts
`/mnt/c/Program Files/Microsoft VS Code` instead. Open a new Terminal window
and go into Ubuntu again; `code --version` now answers.

#### VS Code cannot find `m`, or cannot reach Docker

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

</details>

<details>
<summary><b>Uninstall</b></summary>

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

</details>

## Remote VistA on IRIS (optional)

If your organization provides an IRIS VistA you may develop on, the same
commands reach it through the IRIS web interface. Use a VistA you may change,
never production. The commands here are for PowerShell; without WSL, first
[install the toolkit there](#remote-vista-on-iris-optional), below.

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

<details>
<summary><b>Install the toolkit in PowerShell</b></summary>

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

</details>

<details>
<summary><b>VS Code extensions for a remote VistA</b></summary>

Installing the toolkit in PowerShell added the extensions. If you installed VS
Code later, run [the install script](#remote-vista-on-iris-optional) again.
Open VS Code from the Start menu.

</details>
