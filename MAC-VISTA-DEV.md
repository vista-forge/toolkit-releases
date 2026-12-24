# The vista-forge toolkit on a Mac

A Mac with Apple Silicon, a VistA of your own in Docker, the toolkit and VS
Code. The page has three parts: [Installation](#installation), done
once and in order; [Manage VistA instances](#manage-vista-instances), for every
day after; and [Remote VistA on IRIS](#remote-vista-on-iris-optional), the
special case. Select a step to open it.

Other systems: [Windows](WINDOWS-VISTA-DEV.md), [Linux](LINUX-VISTA-DEV.md).

## Contents

- [Installation](#installation)
  - 1. Prerequisites
  - 2. Install VistA
    - Setup script steps
  - 3. Set up VS Code
  - 4. First application tutorial
  - Install the toolkit only, without VistA
- [Manage VistA instances](#manage-vista-instances)
  - Reset, add and remove instances
  - The RPC Broker
  - Docker Desktop disk and memory limits
  - Update
    - Update VistA instances
  - Troubleshooting
  - Uninstall
- [Remote VistA on IRIS (optional)](#remote-vista-on-iris-optional)

## Installation

Do these once, in order.

<details>
<summary><b>1. Prerequisites</b></summary>

- **A Mac with Apple Silicon,** M1 or later. Intel Macs are not supported.
- **8 GB of memory and 40 GB of free disk.**
- **[iTerm](https://iterm2.com),** where you type every command on this page.
- **[Docker Desktop](https://www.docker.com/products/docker-desktop/)** for
  Apple Silicon, installed and running. Installing it takes administrator
  rights.
- **[VS Code](https://code.visualstudio.com)** 1.125 or later, in Applications,
  started once before you install the toolkit, which adds its extensions to
  it. It is where you work: lint as you type, tests, Compass and Atlas.

If you will use only a remote VistA, you need neither Docker Desktop nor much
disk space.

Docker Desktop is free for personal use, education, non-commercial open
source projects and small businesses (fewer than 250 employees and less
than $10 million a year in revenue). Other organizations need a paid
Docker subscription for it.

To have your VistA copies start whenever you sign in to the Mac, turn on
**Start Docker Desktop when you sign in to your computer** in Docker
Desktop's **Settings → General**.

</details>

<details>
<summary><b>2. Install VistA</b></summary>

The setup script downloads the public `worldvista/vehu` VistA, installs MSL and
VSL on it, and starts it in Docker as `myvista`. It also installs the toolkit
if it is not there, and updates it if a newer release is out.

With Docker Desktop running, open iTerm and run this, as your own user:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-mac-vista-dev.sh | bash
```

It downloads about 1.7 GB. Keep the Mac on power with its lid open until it
finishes. Then open a new iTerm window, so that the toolkit is on your `PATH`,
and check your VistA:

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

The script, [`setup-mac-vista-dev.sh`](setup-mac-vista-dev.sh), checks your
Mac first, VS Code included, and changes nothing if something is missing.
Then it:

1. installs the toolkit into `~/vista-toolkit`, puts it on your `PATH`, and
   adds its extensions to VS Code;
2. builds `vehu-dev:arm`, vehu's VistA on YottaDB for Apple Silicon;
3. installs MSL and VSL on it, and saves it as the image `vehu-dev:ready`;
4. starts your copy, `myvista`, and adds the `vista-fresh` command to
   `~/.zshrc`.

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
<summary><b>3. Set up VS Code</b></summary>

VS Code is where you work on your code. The toolkit's three extensions add:

- **M Language Tools**: lint findings as you type, and your tests run from
  the Testing view;
- **VistA Compass**: what each routine in your VistA calls, and what calls it;
- **VistA Atlas**: the VA's VistA manuals, to search and read.

Installing the toolkit added the extensions. If you installed VS Code later,
run the install script (Install the toolkit only, under
[Installation](#installation)) again. If VS Code was open,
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
<summary><b>4. First application tutorial</b></summary>

Follow **[First application tutorial](FIRST-APP.md)**: run an example application's tests,
ship it as a KIDS build and back it out, then write a module of your own,
test-first.

The page works on `myvista`. On a remote VistA, type its `<name>` in place of
`myvista`.

</details>

<details>
<summary><b>Install the toolkit only, without VistA</b></summary>

If you will install VistA, go straight to
step 2, Install VistA: its script installs the toolkit too.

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

Download with `curl`, not a web browser:
macOS stops a program (Troubleshooting, under
[Manage VistA instances](#manage-vista-instances)) that came through a browser.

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

## Manage VistA instances

Day-to-day work after installation.

<details>
<summary><b>Reset, add and remove instances</b></summary>

`myvista` is yours to break. Clean copies come from `vehu-dev:ready`, which
nothing you do changes.

| To | Type in iTerm |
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

</details>

<details>
<summary><b>The RPC Broker</b></summary>

`myvista` answers the RPC Broker at `127.0.0.1`, port `9430`, on this
machine alone. CPRS is not part of this setup.

The profile the setup made names one demonstration person, `ten`, who is
VEHU,TEN. To sign on as that person with `v rpc call`, set
`VISTA_TEN_ACCESS` and `VISTA_TEN_VERIFY` in your shell to VEHU,TEN's access
and verify codes. The sign-on greeting lists them:

```
v db get 8989.3 1 --fields 240 --instance myvista
```

</details>

<details>
<summary><b>Docker Desktop disk and memory limits</b></summary>

Docker Desktop's **Settings → Resources** sets how much memory and disk it
may use. After the setup, this frees Docker's build cache, 11 GB or more. It
empties all of it, not only this setup's part:

```bash
docker builder prune -a
```

</details>

<details>
<summary><b>Update</b></summary>

Open iTerm and run the setup script again:

```
curl -fsSL https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/setup-mac-vista-dev.sh | bash
```

A run with a newer release updates the toolkit, and `vehu-dev:ready` is made
again with its MSL and VSL. The older release is removed, with anything you
saved in its folder: keep your own work somewhere else.

If you have not installed VistA, run
the install script (Install the toolkit only, under
[Installation](#installation)) again instead.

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

**A command cannot connect to Docker.** Start Docker Desktop.

**Your VistA does not answer.** A new copy takes a little while. Ask whether it
is up:

```bash
m instance check myvista
```

**A program stops with only the word `killed`.** The toolkit was downloaded with
a web browser. The programs are not signed by Apple, and macOS stops them. Run
this in the unpacked folder:

```sh
xattr -dr com.apple.quarantine .
```

</details>

<details>
<summary><b>Uninstall</b></summary>

Open iTerm and run:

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

</details>

## Remote VistA on IRIS (optional)

If your organization provides an IRIS VistA you may develop on, the same
commands reach it through the IRIS web interface. Use a VistA you may change,
never production.

Ask whoever manages it for:

- `<server>`, its web server and port, such as `vista.example.org:52773`;
- `<namespace>`, the IRIS namespace VistA is in;
- `<account>`, an IRIS account whose roles grant use of `%Development` and
  read and write on VistA's database.

`<name>` is the name you choose for it.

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
