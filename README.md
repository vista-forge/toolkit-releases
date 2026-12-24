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

One script sets up the toolkit and `myvista`, a disposable VistA on your
own Mac, Windows or Linux machine. Everything here runs on it.

## Contents

- [Prerequisites](#prerequisites)
- [The first hour](#the-first-hour)
- [Install the toolkit](#install-the-toolkit)
- [Install the VistA development machine](#install-the-vista-development-machine)
- [Develop on a remote IRIS VistA (optional)](#develop-on-a-remote-iris-vista-optional)
- [License and source](#license-and-source)
- [Questions and issues](#questions-and-issues)

## Prerequisites

These are for the toolkit and `myvista` together. The toolkit by itself needs
little disk space, and no Docker when your VistA is an IRIS one.

<details>
<summary><b>Mac (Apple Silicon)</b></summary>

- An M1 or later. Intel Macs are not supported.
- 8 GB of memory and 40 GB of free disk.
- [Docker Desktop](https://www.docker.com/products/docker-desktop/),
  installed and running.
- Optional: [VS Code](https://code.visualstudio.com).

</details>

<details>
<summary><b>Windows 11 (WSL)</b></summary>

- A 64-bit Intel or AMD processor, with virtualization turned on.
- 16 GB of memory and 30 GB of free disk on drive C.
- WSL with Ubuntu 24.04. In PowerShell, run as administrator:

  ```powershell
  wsl --install -d Ubuntu-24.04
  ```

- Optional: [VS Code](https://code.visualstudio.com) on Windows, with its
  WSL extension.

The setup script installs Docker in Ubuntu.

</details>

<details>
<summary><b>Linux (Intel or AMD)</b></summary>

- A 64-bit Intel or AMD processor. ARM is not supported.
- 8 GB of memory and 30 GB of free disk.
- Ubuntu or Debian, where the setup script installs Docker with `sudo`; or
  another distribution with Docker installed and running.
- Optional: [VS Code](https://code.visualstudio.com).

</details>

## The first hour

[Set up `myvista`](#install-the-vista-development-machine), then follow
**[The first hour](FIRST-HOUR.md)**. It takes you from a new VistA to code
of your own: run an example's tests, ship it as a KIDS build and back it
out, then write a module test-first.

## Install the toolkit

Want `myvista` too? Go to
[Install the VistA development machine](#install-the-vista-development-machine):
its script installs the toolkit for you.

Install the toolkit by itself to work on a VistA you already have. When it
is done, open a new terminal and check it with `m --version`. The
[start page](https://vista-forge.github.io/forge-docs/start/) then takes you
from naming your VistA to running tests on it. To update, run the same
script again. That removes the older release, with anything you saved in its
folder: keep your own work somewhere else.

<details>
<summary><b>Mac (Apple Silicon)</b></summary>

In Terminal:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-mac.sh | sh
```

It installs into `~/vista-toolkit`, puts the toolkit on your `PATH`, and
adds the extensions to VS Code if you have it.

<details>
<summary>Install by hand</summary>

Set `V` to the newest version on the
[Releases page](https://github.com/vista-forge/toolkit-releases/releases):

```
V=0.1.26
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

</details>

<details>
<summary><b>Windows (Intel or AMD)</b></summary>

This is for working in PowerShell on an IRIS VistA. For `myvista`, use
the Windows 11 setup under
[Install the VistA development machine](#install-the-vista-development-machine),
which puts the toolkit in Ubuntu.

In Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-windows.ps1 | iex
```

It installs into `%LOCALAPPDATA%\vista-toolkit`, puts the toolkit on your
`Path`, and adds the extensions to VS Code if you have it. Check it in a new
PowerShell window:

```powershell
m --version
```

<details>
<summary>Install by hand</summary>

Set `$V` to the newest version on the
[Releases page](https://github.com/vista-forge/toolkit-releases/releases):

```powershell
$V = '0.1.26'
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

</details>

<details>
<summary><b>Linux (Intel or AMD)</b></summary>

In a terminal:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh
```

It installs into `~/vista-toolkit`, puts the toolkit on your `PATH`, and
adds the extensions to VS Code if you have it.

<details>
<summary>Install by hand</summary>

Set `V` to the newest version on the
[Releases page](https://github.com/vista-forge/toolkit-releases/releases):

```
V=0.1.26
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

</details>

<details>
<summary><b>Script options</b></summary>

| Mac and Linux | Windows | What it does |
|---|---|---|
| `--version V` | `-Version V` | installs release `V` instead of the newest |
| `--dir DIR` | `-Dir DIR` | installs under `DIR` |
| `--from DIR` | `-From DIR` | installs from files you already downloaded: the archive and `SHA256SUMS` |
| `--no-modify-path` | `-NoModifyPath` | leaves your `PATH` alone and prints what to add |
| `--no-vscode` | `-NoVSCode` | leaves VS Code alone |

On a Mac or Linux, options go after `sh -s --`:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh -s -- --no-vscode
```

On Windows, they go after the script block:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-windows.ps1))) -NoVSCode
```

</details>

## Install the VistA development machine

One script installs the toolkit and `myvista`, a VistA of your own in
Docker. It is made from the public `worldvista/vehu` image, with MSL and VSL
already installed. Break it as you like: `vista-fresh` replaces it with a
clean one in seconds.

When it is done, follow [the first hour](FIRST-HOUR.md).

<details>
<summary><b>Mac (Apple Silicon)</b></summary>

Install Docker Desktop and start it. Then, in Terminal:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-mac-vista-dev.sh | bash
```

Details: [VistA development on a Mac](MAC-VISTA-DEV.md).

</details>

<details>
<summary><b>Windows 11 (WSL)</b></summary>

Install WSL with Ubuntu. Then, in Ubuntu:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

Details, with the WSL steps:
[VistA development on Windows](WINDOWS-VISTA-DEV.md).

</details>

<details>
<summary><b>Linux (Intel or AMD)</b></summary>

In a terminal:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-linux-vista-dev.sh | bash
```

Details: [VistA development on Linux](LINUX-VISTA-DEV.md).

</details>

## Develop on a remote IRIS VistA (optional)

If your organization provides an IRIS VistA you may develop on, the same
commands reach it through the IRIS web interface. You name it once, then
type that name after `--instance` in place of `myvista`. Use a VistA you may
change, never production.

Ask whoever manages it for:

- `<server>`, its web server and port, such as `vista.example.org:52773`;
- `<namespace>`, the IRIS namespace VistA is in;
- `<account>`, an IRIS account whose roles grant use of `%Development` and
  read and write on VistA's database.

`<name>` is the name you choose for it.

### On a Mac or Linux

Name the VistA:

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

Now follow [the first hour](FIRST-HOUR.md), with `<name>` in place of
`myvista`.

### On Windows

Work in PowerShell, with
[the toolkit for Windows](#install-the-toolkit). PowerShell
continues a line with a backtick, so name the VistA like this:

```powershell
m instance create <name> --engine iris `
    --url http://<server>/api/atelier/v1/ `
    --login <name> --set namespace=<namespace>
```

The other steps above are the same in PowerShell. Then follow
[the first hour](FIRST-HOUR.md), with `<name>` in place of `myvista`, and a
backtick wherever a line ends with `\`. Copy the example with these lines
instead:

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
