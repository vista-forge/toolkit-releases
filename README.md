# vista-forge toolkit

Tools for writing and testing M code on a VistA, test-first, in one
download:

- **`m` and `v`,** the commands you type: lint, tests, coverage and KIDS
  builds, on a YottaDB or an IRIS VistA;
- **the M Standard Library (MSL),** the library your code calls for JSON,
  dates, strings, tests and more, and VSL, the routines the `v` commands
  run on the VistA;
- **VS Code extensions:** M Language Tools, VistA Compass, and VistA
  Atlas, which shows the VA's manuals;
- **worked examples,** from a first routine to an application shipped as a
  KIDS build;
- **`AGENTS.md`,** a page for an AI assistant working with you.

You work on a local VistA, which runs on your own Mac, Windows or Linux
machine, or on a remote IRIS VistA your organization provides. The sections
below are in the order you do them.

## Contents

- [Prerequisites](#prerequisites)
- [Install the toolkit](#install-the-toolkit)
- [Install a local VistA](#install-a-local-vista)
- [Access a remote VistA (optional)](#access-a-remote-vista-optional)
- [Set up VS Code (optional)](#set-up-vs-code-optional)
- [Your first app](#your-first-app)
- [License and source](#license-and-source)
- [Questions and issues](#questions-and-issues)

## Prerequisites

These cover the toolkit and a local VistA. If you will use only a remote
VistA, you need neither Docker nor WSL, and little disk space.

<details>
<summary><b>Mac</b></summary>

- Apple Silicon, M1 or later. Intel Macs are not supported.
- 8 GB of memory and 40 GB of free disk.
- [iTerm](https://iterm2.com), where you type every command on these pages.
- [Docker Desktop](https://www.docker.com/products/docker-desktop/),
  installed and running.
- Optional: [VS Code](https://code.visualstudio.com) 1.125 or later.

</details>

<details>
<summary><b>Windows</b></summary>

- Windows 11 on a 64-bit Intel or AMD processor, with virtualization turned
  on.
- 16 GB of memory and 30 GB of free disk on drive C.
- Terminal, which comes with Windows 11 and opens in PowerShell. Every command
  on these pages starts from it.
- WSL with Ubuntu 24.04. Right-click **Start**, choose **Terminal (Admin)**,
  and install it:

  ```powershell
  wsl --install -d Ubuntu-24.04
  ```

  Restart Windows if it asks you to. Then open Terminal and go into Ubuntu:

  ```powershell
  wsl -d Ubuntu-24.04 --cd '~'
  ```

  The first time Ubuntu opens, it asks you to choose a user name and password
  for it. To go back to PowerShell, type `exit`.
- Optional: [VS Code](https://code.visualstudio.com) 1.125 or later on
  Windows. Add its WSL extension from PowerShell:

  ```powershell
  code --install-extension ms-vscode-remote.remote-wsl
  ```

You do not install Docker yourself: the local VistA's setup script puts it in
Ubuntu.

</details>

<details>
<summary><b>Linux</b></summary>

- A 64-bit Intel or AMD processor. ARM is not supported.
- 8 GB of memory and 30 GB of free disk.
- Terminal, where you type every command on these pages.
- Ubuntu or Debian, where the local VistA's setup script installs Docker with
  `sudo`; or another distribution with Docker installed and running.
- Optional: [VS Code](https://code.visualstudio.com) 1.125 or later.

</details>

## Install the toolkit

To update later, run the same script again. That removes the older release,
with anything you saved in its folder: keep your own work somewhere else.

<details>
<summary><b>Mac</b></summary>

Open iTerm and run:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-mac.sh | sh
```

It installs into `~/vista-toolkit`, puts the toolkit on your `PATH`, and
adds the extensions to VS Code if you have it. Open a new iTerm window and
check it:

```sh
m --version
```

<details>
<summary>Install by hand</summary>

Set `V` to the newest version on the
[Releases page](https://github.com/vista-forge/toolkit-releases/releases):

```
V=0.1.27
U=https://github.com/vista-forge/toolkit-releases/releases/download/v$V
mkdir -p ~/vista-toolkit && cd ~/vista-toolkit
curl -fLO $U/vista-forge-toolkit_${V}_darwin_arm64.tar.gz
curl -fLO $U/SHA256SUMS
shasum -a 256 -c --ignore-missing SHA256SUMS
tar xzf vista-forge-toolkit_${V}_darwin_arm64.tar.gz
mv vista-forge-toolkit-$V-darwin-arm64 $V && ln -sfn $V current
rm vista-forge-toolkit_${V}_darwin_arm64.tar.gz SHA256SUMS
echo 'export PATH="$HOME/vista-toolkit/current:$PATH"' >> ~/.zshrc
```

Download with `curl`, not a web browser. The programs are not signed by
Apple, and macOS stops a program that came through a browser, with only the
word `killed`. If that happens, run this in the unpacked folder:

```sh
xattr -dr com.apple.quarantine .
```

</details>

<details>
<summary>Options</summary>

- `--version V`: install release `V` instead of the newest.
- `--dir DIR`: install under `DIR`.
- `--from DIR`: install from files you already downloaded, the archive and
  `SHA256SUMS`.
- `--no-modify-path`: leave your `PATH` alone and print what to add.
- `--no-vscode`: leave VS Code alone.

They go after `sh -s --`:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-mac.sh | sh -s -- --no-vscode
```

</details>

</details>

<details>
<summary><b>Windows</b></summary>

Install it where you will work: in Ubuntu for a local VistA, in PowerShell
for a remote one, or in both.

**In Ubuntu:** open Terminal, which starts in PowerShell, and go into Ubuntu:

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

**In PowerShell:** open Terminal and run:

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
<summary>Install by hand in PowerShell</summary>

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
<summary>Options in PowerShell</summary>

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
<summary><b>Linux</b></summary>

Open Terminal and run:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh
```

It installs into `~/vista-toolkit`, puts the toolkit on your `PATH`, and
adds the extensions to VS Code if you have it. Open a new Terminal window and
check it:

```sh
m --version
```

<details>
<summary>Install by hand</summary>

Set `V` to the newest version on the
[Releases page](https://github.com/vista-forge/toolkit-releases/releases):

```
V=0.1.27
U=https://github.com/vista-forge/toolkit-releases/releases/download/v$V
mkdir -p ~/vista-toolkit && cd ~/vista-toolkit
curl -fLO $U/vista-forge-toolkit_${V}_linux_amd64.tar.gz
curl -fLO $U/SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
tar xzf vista-forge-toolkit_${V}_linux_amd64.tar.gz
mv vista-forge-toolkit-$V-linux-amd64 $V && ln -sfn $V current
rm vista-forge-toolkit_${V}_linux_amd64.tar.gz SHA256SUMS
echo 'export PATH="$HOME/vista-toolkit/current:$PATH"' >> ~/.bashrc
```

</details>

<details>
<summary>Options</summary>

- `--version V`: install release `V` instead of the newest.
- `--dir DIR`: install under `DIR`.
- `--from DIR`: install from files you already downloaded, the archive and
  `SHA256SUMS`.
- `--no-modify-path`: leave your `PATH` alone and print what to add.
- `--no-vscode`: leave VS Code alone.

They go after `sh -s --`:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh -s -- --no-vscode
```

</details>

</details>

## Install a local VistA

The setup script downloads the public `worldvista/vehu` VistA, installs MSL
and VSL on it, and starts it in Docker as `myvista`. Break it as you like:
`vista-fresh` replaces it with a clean one in seconds. The script also
installs the toolkit if it is not there, and updates it if a newer release is
out.

<details>
<summary><b>Mac</b></summary>

With Docker Desktop running, open iTerm and run:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-mac-vista-dev.sh | bash
```

Open a new iTerm window. Then check that `myvista` is ready:

```sh
v profile check --all
```

Options, updating and uninstall:
[VistA development on a Mac](MAC-VISTA-DEV.md).

</details>

<details>
<summary><b>Windows</b></summary>

Open Terminal, which starts in PowerShell, and go into Ubuntu:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Then run the setup script there:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

When it finishes, open a new Terminal window and go into Ubuntu again:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

Then check that `myvista` is ready:

```sh
v profile check --all
```

Options, updating and uninstall:
[VistA development on Windows](WINDOWS-VISTA-DEV.md).

</details>

<details>
<summary><b>Linux</b></summary>

Open Terminal and run:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-linux-vista-dev.sh | bash
```

If the script installed Docker, log out and in again. Open a new Terminal
window. Then check that `myvista` is ready:

```sh
v profile check --all
```

Options, updating and uninstall:
[VistA development on Linux](LINUX-VISTA-DEV.md).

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

<details>
<summary><b>Mac</b></summary>

Open iTerm and name the VistA:

```sh
m instance create <name> --engine iris \
    --url http://<server>/api/atelier/v1/ \
    --login <name> --set namespace=<namespace>
```

Store your account. It asks for the password:

```sh
m instance login set <name> --user <account>
```

Give it a profile, so that VistA Compass offers it:

```sh
v profile create <name>
```

Check that it answers and has MSL, shown as m-stdlib:

```sh
v profile check --all
```

If MSL is missing, preview the install, which changes nothing:

```sh
v pkg install m-stdlib --instance <name>
```

Then install it. This changes the VistA:

```sh
v pkg install m-stdlib --instance <name> --commit
```

</details>

<details>
<summary><b>Windows</b></summary>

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

</details>

<details>
<summary><b>Linux</b></summary>

Open Terminal and name the VistA:

```sh
m instance create <name> --engine iris \
    --url http://<server>/api/atelier/v1/ \
    --login <name> --set namespace=<namespace>
```

Store your account. It asks for the password:

```sh
m instance login set <name> --user <account>
```

Give it a profile, so that VistA Compass offers it:

```sh
v profile create <name>
```

Check that it answers and has MSL, shown as m-stdlib:

```sh
v profile check --all
```

If MSL is missing, preview the install, which changes nothing:

```sh
v pkg install m-stdlib --instance <name>
```

Then install it. This changes the VistA:

```sh
v pkg install m-stdlib --instance <name> --commit
```

</details>

## Set up VS Code (optional)

Everything the toolkit does works from the command line. In VS Code, its three
extensions add:

- **M Language Tools**: lint findings as you type, and your tests run from
  the Testing view;
- **VistA Compass**: what each routine in your VistA calls, and what calls it;
- **VistA Atlas**: the VA's VistA manuals, to search and read.

<details>
<summary><b>Mac</b></summary>

Installing the toolkit added the extensions. If you installed VS Code later,
run [the install script](#install-the-toolkit) again. If VS Code was open,
run **Developer: Reload Window** from its command palette.

1. Open the folder you work in. If VS Code says **Restricted Mode**, which
   keeps these extensions off, choose **Manage**, then **Trust**.
2. From the command palette (Cmd+Shift+P), run **VistA Compass: Choose the
   VistA…** and pick `myvista`, or your remote VistA. The first time, Compass
   reads that VistA's routines, which takes a few minutes.
3. Run **VistA Atlas: Open Navigator**. The first time, it downloads the
   manuals' index, about 112 MB.

M Language Tools uses `myvista` unless you choose another VistA. For a
remote one, run **M: Choose Instance** and pick it, once in each folder.

</details>

<details>
<summary><b>Windows</b></summary>

**For a local VistA,** the extensions go into Ubuntu, where your code is.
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

**For a remote VistA,** installing the toolkit in PowerShell added the
extensions. If you installed VS Code later, run
[the install script](#install-the-toolkit) again. Open VS Code from the Start
menu.

In either window:

1. Open the folder you work in. If VS Code says **Restricted Mode**, which
   keeps these extensions off, choose **Manage**, then **Trust**.
2. From the command palette (Ctrl+Shift+P), run **VistA Compass: Choose the
   VistA…** and pick `myvista`, or your remote VistA. The first time, Compass
   reads that VistA's routines, which takes a few minutes.
3. Run **VistA Atlas: Open Navigator**. The first time, it downloads the
   manuals' index, about 112 MB.

M Language Tools uses `myvista` unless you choose another VistA. For a
remote one, run **M: Choose Instance** and pick it, once in each folder.

More on working in Ubuntu from VS Code, and what to do if it cannot find `m`:
[VistA development on Windows](WINDOWS-VISTA-DEV.md#working-in-vs-code).

</details>

<details>
<summary><b>Linux</b></summary>

Installing the toolkit added the extensions. If you installed VS Code later,
run [the install script](#install-the-toolkit) again. If VS Code was open,
run **Developer: Reload Window** from its command palette.

1. Open the folder you work in. If VS Code says **Restricted Mode**, which
   keeps these extensions off, choose **Manage**, then **Trust**.
2. From the command palette (Ctrl+Shift+P), run **VistA Compass: Choose the
   VistA…** and pick `myvista`, or your remote VistA. The first time, Compass
   reads that VistA's routines, which takes a few minutes.
3. Run **VistA Atlas: Open Navigator**. The first time, it downloads the
   manuals' index, about 112 MB.

M Language Tools uses `myvista` unless you choose another VistA. For a
remote one, run **M: Choose Instance** and pick it, once in each folder.

</details>

## Your first app

With a VistA in place, follow **[Your first app](FIRST-APP.md)**: run an
example application's tests, ship it as a KIDS build and back it out, then
write a module of your own, test-first.

The page works on `myvista`, with the same commands on every system; on
Windows, type them in Ubuntu, which you open from Terminal. On a remote VistA,
type its `<name>` in place of `myvista`.

On Windows, a remote VistA is worked on from PowerShell: open Terminal and stay
out of Ubuntu. End a line that continues with a backtick, where the page has
`\`. Copy the example with these lines:

```powershell
$T = Split-Path (Get-Command m.exe).Path
Copy-Item -Recurse "$T\toolkit\examples\user-card" $HOME
Set-Location $HOME\user-card
```

## License and source

The programs and M Language Tools are licensed under the GNU Affero General
Public License, version 3 or later, or a commercial license: see
[LICENSE](LICENSE) and [NOTICE](NOTICE). VistA Compass and VistA Atlas are
under the MIT license. Each one's license is in the download's `licenses/`
folder. The source is available on request: open an issue.

## Questions and issues

Open an issue in this repository.
