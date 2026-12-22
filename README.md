# vista-forge toolkit

The tools for writing and testing M code on a VistA, test-first, in one
download:

- `m` and `v`, the commands you type, with `m-ydb` and `m-iris`, the
  YottaDB and IRIS drivers `m` calls;
- the M Standard Library (MSL), the library your code calls for JSON,
  dates, strings, tests and more, and VSL, the routines the `v` commands
  run on the VistA, both as KIDS builds;
- worked examples, from a first program written test-first to an
  application shipped as a KIDS build;
- from 0.1.6, VS Code extensions as `.vsix` files in `vscode/`: M Language
  Tools and VistA Compass, and from 0.1.14 VistA Atlas, which shows the
  VA's manuals in VS Code;
- `AGENTS.md`, a page written for an AI assistant working with you.

Install the toolkit alone, to work against a VistA you already have; or
set up a whole VistA development machine, the toolkit plus a VistA of
your own to develop on.

## Contents

- [The toolkit alone](#the-toolkit-alone)
  - [Toolkit on a Mac (Apple Silicon)](#toolkit-on-a-mac-apple-silicon)
  - [Toolkit on Windows (Intel or AMD)](#toolkit-on-windows-intel-or-amd)
    - [The first hour on Windows](#the-first-hour-on-windows)
  - [Toolkit on Linux (Intel or AMD)](#toolkit-on-linux-intel-or-amd)
  - [The scripts' options](#the-scripts-options)
- [A whole VistA development machine](#a-whole-vista-development-machine)
  - [Full VistA on a Mac (Apple Silicon)](#full-vista-on-a-mac-apple-silicon)
  - [Full VistA on Windows 11 (WSL)](#full-vista-on-windows-11-wsl)
  - [Full VistA on Linux (Intel or AMD)](#full-vista-on-linux-intel-or-amd)
- [What you need](#what-you-need)
- [Where to start](#where-to-start)
- [Licence and source](#licence-and-source)
- [Questions and problems](#questions-and-problems)

## The toolkit alone

Each release on the [Releases page](https://github.com/vista-forge/toolkit-releases/releases)
has one archive per platform and a `SHA256SUMS` file. From 0.1.10 there
are three platforms: Linux on Intel or AMD (`linux_amd64`), a Mac with
Apple Silicon (`darwin_arm64`), and Windows on Intel or AMD
(`windows_amd64`). Releases 0.1.8 and 0.1.9 are for Linux and the Mac,
and 0.1.4 and earlier for Linux alone.

Each platform has a one-line install and the same steps by hand. On
Linux and the Mac they put the toolkit in `~/vista-toolkit/<version>`,
point `~/vista-toolkit/current` at it, and put `current` on your
`PATH`. On Windows they put it in
`%LOCALAPPDATA%\vista-toolkit\<version>` and put that folder on your
`Path`. Then open a new terminal, run
`m --version` and `v --version`, and read the `README.md` in the folder
the toolkit was put in, which says what you need besides the download,
how to install the VS Code extensions, and where to start.

### Toolkit on a Mac (Apple Silicon)

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-mac.sh | sh
```

The script, [`install-mac.sh`](install-mac.sh), downloads the newest
release's Mac archive and `SHA256SUMS`, checks the archive against its
checksum, unpacks it, and adds a line to `~/.zshrc` that puts the toolkit
on your `PATH` (`~/.bash_profile` if your shell is bash; with another
shell it prints the line to add). When VS Code is installed, in
Applications or your own Applications folder, it then installs the VS Code
extensions into it, M Language Tools first; without VS Code it says so, and
running it again after installing VS Code adds them. If VS Code is
open, reload its window afterwards.

By hand, setting `V` to the newest release's version:

```
V=0.1.24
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

**On a Mac, download with `curl`, as both of these do, not in a web
browser.** The programs are not signed by Apple: macOS marks a file a
browser downloads, `tar` copies the mark onto every file it unpacks, and
macOS then stops each program as it starts, with no message but the
shell's `killed`. If the archive came through a browser, install it with
the script's `--from` option
([the scripts' options](#the-scripts-options)), which removes the mark, or run
`xattr -dr com.apple.quarantine .` once inside the unpacked folder.

### Toolkit on Windows (Intel or AMD)

In Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-windows.ps1 | iex
```

The script, [`install-windows.ps1`](install-windows.ps1), downloads the
newest release's Windows zip and `SHA256SUMS`, checks the zip against its
checksum, unpacks it, and puts its folder first on your `Path`, in the
window it ran in and in every window opened after. A later release takes
the earlier one's place on `Path`, and the earlier one is removed. It keeps names such as `%USERPROFILE%`
in your `Path` as they were. When VS Code is installed, for you or for
everyone on the machine, it then installs the VS Code extensions into it,
M Language Tools first; without VS Code it says so, and running it
again after installing VS Code adds them.

By hand, setting `$V` to the newest release's version. `curl.exe` is part
of Windows 10 from version 1803:

```powershell
$V = '0.1.24'
$U = "https://github.com/vista-forge/toolkit-releases/releases/download/v$V"
$Z = "vista-forge-toolkit_${V}_windows_amd64.zip"
$D = "$env:LOCALAPPDATA\vista-toolkit"
New-Item -ItemType Directory -Force $D | Out-Null; Set-Location $D
curl.exe -fLO "$U/$Z"
curl.exe -fLO "$U/SHA256SUMS"
Select-String -Quiet (Get-FileHash $Z).Hash SHA256SUMS
```

The last line must print `True`; if it prints `False`, the download is
not the one released: delete it and download it again. A zip downloaded in
a web browser instead, into this folder, works the same: the browser
marks it as from the internet, and `Expand-Archive` does not copy that
mark onto the programs. Then unpack it,
and put its folder on your `PATH`, for you alone, with no administrator:

```powershell
Expand-Archive $Z .
Rename-Item "vista-forge-toolkit-$V-windows-amd64" $V
Remove-Item $Z, SHA256SUMS
$p = [Environment]::GetEnvironmentVariable('Path', 'User')
[Environment]::SetEnvironmentVariable('Path', "$D\$V;$p", 'User')
```

Open a new PowerShell window and ask the toolkit its version:

```powershell
m --version
```

Installing a newer release the same way puts it beside this one and
first on your `PATH`. The programs keep their instances and logins in
`%AppData%\m\`. They are not signed. Release 0.1.23's were run on
Windows 11 before release, in Windows PowerShell 5.1, against an IRIS
VistA at its web address; 0.1.24's were not run on Windows.

#### The first hour on Windows

This takes you from the installed toolkit to the inner loop against an
IRIS VistA reached by its web address: lint, tests and coverage on the
VistA, then a KIDS build installed, verified and backed out, then a module
of your own begun test-first. It was written from a run of toolkit 0.1.19
on Windows 11, then followed as written by a person typing in PowerShell
on Windows 11, against an IRIS VistA by its web address, and every
command passed.

Before the first command, have an IRIS VistA you can reach at its web
address, and an account on it whose roles grant use of `%Development`
and read and write on the VistA's database: that grant was measured as
the smallest that carried the whole loop, the KIDS install and its
back-out included. The whole VistA development machine further down
gives you a VistA of your own on YottaDB, which this page does not
cover.

Type your own values in place of these:

- `<name>`, the name you give the VistA here, and type after
  `--instance` on every command that reaches it;
- `<server>`, the VistA's web server and port, such as
  `vista.example.org:52773`;
- `<namespace>`, the IRIS namespace the VistA is in;
- `<account>`, your IRIS account on that VistA.

Name the VistA, by its web address:

```powershell
m instance create <name> --engine iris `
    --url http://<server>/api/atelier/v1/ `
    --login <name> --set namespace=<namespace>
```

PowerShell continues a line after a backtick, as here; paste the three
lines as one command. Then store your account. It asks for the password,
which is never given on the command line:

```powershell
m instance login set <name> --user <account>
```

See every instance on this machine, one row each: whether its engine is
up, whether it is protected, whether m-stdlib and v-stdlib are on it,
and whether it is ready, with a note under the table on what to do about
a row that is not. It changes nothing and signs nobody on:

```powershell
v profile check --all
```

Give the VistA a `v` profile. This is what connects VistA Compass to it:
Compass offers an instance as a VistA only when a `v` profile names it,
and without one its **Choose the VistA…** says the instance file *names
no VistA*. The profile needs no sign-on for Compass:

```powershell
v profile create <name>
```

These two steps were added on 2026-12-16, after the run this page was
written from; they were not part of it.

Ask whether the VistA answers and what it holds:

```powershell
m engine status --instance <name>
```

Once per VistA, m-stdlib goes onto it as a KIDS build, because the tests
report through its assertions. When `m engine status` already shows
m-stdlib on the engine, as it did in the run, skip these two. Preview the
install, which changes nothing:

```powershell
v pkg install m-stdlib --instance <name>
```

Install it. This changes the VistA, and needs an account that may write
there:

```powershell
v pkg install m-stdlib --instance <name> --commit
```

Copy the `user-card` example out of the installed toolkit into a folder
of your own, and go into it. Its own `README.md` says what it does:

```powershell
$T = Split-Path (Get-Command m.exe).Path
Copy-Item -Recurse "$T\toolkit\examples\user-card" $HOME
Set-Location $HOME\user-card
```

Lint it, with no engine:

```powershell
m lint --error-on=error src tests
```

Run its tests on the VistA. `m test` puts the suites and the routines
under test on the engine, runs them, and takes them off again:

```powershell
m test --instance <name> tests
```

Each passing run of the example also says `tdd unproven`. That is not a
failure: it means these tests were never seen failing, because the
example comes with its code already written. A test is proven by running
it with `m test --expect-red` before its code exists, which the last step
here does.

Measure the tests' line coverage, at least 85 percent:

```powershell
m coverage --instance <name> --min-percent=85 src tests
```

`m test` and `m coverage` are not on the screen a bare `m` shows;
`m --help` lists every command.

Build the KIDS file, with no engine:

```powershell
v pkg build kids\ZZCARD.build.json --src src `
    --out ZZCARD.kids
```

Preview the install, which changes nothing:

```powershell
v pkg install ZZCARD.kids --instance <name>
```

Install it, keeping a copy of anything it overwrites. This changes the
VistA:

```powershell
v pkg install ZZCARD.kids --instance <name> `
    --commit --auto-snapshot
```

Check that every part of the build is there and matches:

```powershell
v pkg verify ZZCARD.kids --instance <name>
```

Back it out and read back that it is gone. This changes the VistA:

```powershell
v pkg uninstall ZZCARD.kids --instance <name> `
    --commit --verify
```

Last, a module of your own. `m new` writes into the folder it runs in, so
make the module's folder and go into it first:

```powershell
New-Item -ItemType Directory $HOME\zzloop | Out-Null
Set-Location $HOME\zzloop
```

Make the module, a routine and its test, with no engine:

```powershell
m new ZZLOOP
```

See its test fail, which is recorded as the proof that it can:

```powershell
m test --expect-red --instance <name> tests
```

Then write the code in `src\ZZLOOP.m` and run the tests again until
they pass:

```powershell
m test --instance <name> tests
```

The run used plain HTTP and the `_SYSTEM` account. It did not try HTTPS,
another account, `m watch` or `m sync pull`. It did not run the m-stdlib
install with `--commit`, because that VistA already held m-stdlib.

### Toolkit on Linux (Intel or AMD)

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh
```

On a machine with `wget` and no `curl`:

```
wget -qO- https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh
```

The script, [`install-linux.sh`](install-linux.sh), downloads the newest
release's Linux archive and `SHA256SUMS`, checks the archive against its
checksum, unpacks it, and adds a line to `~/.bashrc` that puts the toolkit
on your `PATH` (`~/.zshrc` if your shell is zsh; with another shell it
prints the line to add). When VS Code's `code` is on your `PATH`, as VS
Code's own packages put it, it then installs the VS Code extensions into
it, M Language Tools first; without it, it says so, and running it
again after installing VS Code adds them. In WSL it leaves VS Code alone
and says how to add them in VS Code's WSL window. If VS Code is open,
reload its window afterwards.

By hand, setting `V` to the newest release's version:

```
V=0.1.24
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

### The scripts' options

The Linux and Mac scripts take the same options, after `sh -s --` (on a Mac, write
`install-mac.sh`):

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-linux.sh | sh -s -- --version 0.1.24
```

- `--version V`: install release `V` instead of the newest.
- `--dir DIR`: install under `DIR` instead of `~/vista-toolkit`.
- `--no-modify-path`: leave your shell's start-up files alone, and print
  the line that puts the toolkit on your `PATH`.
- `--from DIR`: install from a folder holding a release's archive for your
  platform and its `SHA256SUMS`, already downloaded, instead of
  downloading them.
- `--no-vscode`: leave VS Code alone, without installing the extensions
  into it.

The Windows script takes them as `-Version`, `-Dir`, `-NoModifyPath`,
`-From` and `-NoVSCode`, after the script block:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/install-windows.ps1))) -Version 0.1.24
```

Its `-From` also takes a web address serving the two files.

Running a script again with a newer release installs it, points `current`
at it, or on Windows puts it on `Path` in the earlier one's place, and,
once its `m` and `v` have run, removes the earlier releases, with anything
you saved in their folders. It removes nothing else: not a later release,
nor any other file or folder there. With `-NoModifyPath` the Windows
script removes nothing. To go back to an earlier release, install it with
`--version`. A release already installed is left as it is. The Linux and Mac scripts also say when Docker is not
installed, or is installed and not running.

## A whole VistA development machine

One script installs the toolkit and a disposable VistA: the public
`worldvista/vehu`, with MSL and VSL already installed, saved once as an
image, and a copy of it to work on. When you break the copy, `vista-fresh`
replaces it with a clean one in seconds. On a Mac you install Docker
Desktop yourself first; on Windows and Linux the script installs Docker
if it is not there. The script installs the toolkit, so there is no need
to install it separately. All three scripts use the same build of
`worldvista/vehu`, named by its digest. Each page says what you need, what the script does,
how to take it all away, and what was and was not tried.

### Full VistA on a Mac (Apple Silicon)

The page: [VistA development on a Mac](MAC-VISTA-DEV.md). You need an M1
or later, 8 GB of memory, about 40 GB free, and Docker Desktop installed
and running. Then, in Terminal:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-mac-vista-dev.sh | bash
```

vehu is built for Intel and AMD alone, so the script builds it for the
Mac's own processor: its database and routines unchanged, on YottaDB for
Apple Silicon, with no emulation. It has been run from start to finish
on a Mac with an M1, 8 GB of memory and Docker Desktop.

### Full VistA on Windows 11 (WSL)

The page: [VistA development on Windows](WINDOWS-VISTA-DEV.md). You need
Windows 11, 16 GB of memory, about 30 GB free on drive C, and WSL with
Ubuntu, which you install yourself. Then, in Ubuntu:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-wsl-vista-dev.sh | bash
```

It installs Docker in Ubuntu as well. It has been run in WSL on a
Windows 11 laptop, with releases 0.1.18 and 0.1.19; the page says what
was checked there and what was not.

### Full VistA on Linux (Intel or AMD)

The page: [VistA development on Linux](LINUX-VISTA-DEV.md). You need
Linux on Intel or AMD, 8 GB of memory, about 30 GB free where Docker
keeps its images, and either Docker already running or Ubuntu or Debian,
for the script to install it. Then, in a terminal:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-linux-vista-dev.sh | bash
```

It has been run from start to finish on a new Ubuntu 24.04 virtual
machine with no Docker, but not yet on one where Docker was already
installed.

## What you need

For the toolkit alone, a VistA to work on: the download does not include
one; [a whole VistA development machine](#a-whole-vista-development-machine)
gives you one. The start page's
YottaDB route runs one in Docker from the public `worldvista/vehu` image;
its IRIS route reaches an IRIS VistA you already have at its web address,
and needs no Docker to do it. From 0.1.3, each release is tested on both
before it is published.

**With 0.1.8 and earlier, if Docker is installed on your machine, it must
be running, even for IRIS.** With Docker installed and stopped, every
command on an IRIS VistA refuses with `RUN_LOCK_UNRESOLVED` (measured on a
Mac with Docker Desktop not started, and on Linux with 0.1.4 and 0.1.8).
Start Docker and run the command again. A machine with no Docker installed
is not affected.

The `worldvista/vehu` image is built for Linux on Intel or AMD alone. On a
Mac, the tools were tested against VistAs on another machine: a YottaDB
VistA in Docker there, reached with `DOCKER_HOST=ssh://…`, and an IRIS
VistA at its web address. On the Mac itself, they were tested against
the Apple Silicon image that
[VistA development on a Mac](MAC-VISTA-DEV.md) builds from it.

On Windows, the tools were tested against an IRIS VistA at its web
address alone. The YottaDB route, which needs Docker, has not been tested
on Windows.

**Releases 0.1.2 and earlier have a problem on IRIS, fixed in 0.1.3.** Over
an IRIS VistA's web address, their `v pkg` steps that read routines already
on that VistA (`verify --drift`, `uninstall`, and installing over an
earlier install) take minutes, can answer wrongly, and write very large
journal files there. Use 0.1.3 or later on IRIS.

## Where to start

The start page, <https://vista-forge.github.io/forge-docs/start/>, walks
you from naming your VistA to installing MSL and running its tests.

## Licence and source

The programs are licensed under the GNU Affero General Public License,
version 3 or later, or a commercial licence: see [LICENSE](LICENSE) and
[NOTICE](NOTICE). Their source is available on request: open an issue.
M Language Tools is licensed as the programs are; VistA Compass is under
the MIT licence, in the download's `licenses/vista-compass/`, and so is
VistA Atlas (from 0.1.14), in `licenses/vista-atlas/`.

## Questions and problems

Open an issue in this repository.
