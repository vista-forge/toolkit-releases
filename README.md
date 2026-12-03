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
- from 0.1.6, two VS Code extensions as `.vsix` files in `vscode/`: M
  Language Tools and VistA Compass;
- `AGENTS.md`, a page written for an AI assistant working with you.

## Download

Each release on the [Releases page](https://github.com/vista-forge/toolkit-releases/releases)
has one archive per platform and a `SHA256SUMS` file. From 0.1.8 there are
two platforms: Linux on Intel or AMD (`linux_amd64`), and a Mac with Apple
Silicon (`darwin_arm64`). Releases 0.1.4 and earlier are for Linux alone.

Download the newest release's archive for your platform and `SHA256SUMS`
into a new folder, then check and unpack it there (on a Mac, write
`darwin_arm64` for `linux_amd64`):

```
sha256sum -c --ignore-missing SHA256SUMS
tar xzf vista-forge-toolkit_*_linux_amd64.tar.gz
```

With the GitHub CLI, this fetches both files:

```
gh release download --repo vista-forge/toolkit-releases --pattern '*_linux_amd64.tar.gz' --pattern SHA256SUMS
```

**On a Mac, download with `curl` or the GitHub CLI, not a web browser.**
The programs are not signed by Apple: macOS marks a file a browser
downloads, `tar` passes the mark to every file it unpacks, and macOS then
stops each program as it starts. With `curl`, setting `V` to the newest
release's version:

```
V=0.1.8
U=https://github.com/vista-forge/toolkit-releases/releases/download/v$V
curl -fLO $U/vista-forge-toolkit_${V}_darwin_arm64.tar.gz
curl -fLO $U/SHA256SUMS
```

The unpacked folder's `README.md` says how to remove the mark from an
archive that came through a browser. The Mac archive was tested on macOS 26,
which has `sha256sum`.

Put the unpacked folder on your `PATH` and read its `README.md`, which
also says how to install the two VS Code extensions.

## What you need

A VistA to work on: the download does not include one. The start page's
YottaDB route runs one in Docker from the public `worldvista/vehu` image;
its IRIS route reaches an IRIS VistA you already have at its web address,
and needs no Docker to do it. From 0.1.3, each release is tested on both
before it is published.

**With 0.1.8, if Docker is installed on your machine, it must be running,
even for IRIS.** With Docker installed and stopped, every command on an
IRIS VistA refuses with `RUN_LOCK_UNRESOLVED` (measured on a Mac with
Docker Desktop not started). Start Docker and run the command again. A
machine with no Docker installed is not affected.

The `worldvista/vehu` image is built for Linux on Intel or AMD alone. On a
Mac, the tools were tested against VistAs on another machine: a YottaDB
VistA in Docker there, reached with `DOCKER_HOST=ssh://…`, and an IRIS
VistA at its web address. Running that image in Docker on the Mac itself
has not been tested.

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
the MIT licence, in the download's `licenses/vista-compass/`.

## Questions and problems

Open an issue in this repository.
