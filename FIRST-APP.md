# Your first app

Run an example application's tests, ship it as a KIDS build and back it out,
then write a module of your own, test-first.

You need the toolkit and a local VistA, `myvista`: set them up on
[a Mac](MAC-VISTA-DEV.md), [Windows](WINDOWS-VISTA-DEV.md) or
[Linux](LINUX-VISTA-DEV.md). The commands are the same on a Mac, on Linux, and
in Ubuntu on Windows. On a remote VistA, type its name in place of `myvista`;
on Windows, see also
[what differs in PowerShell](WINDOWS-VISTA-DEV.md#your-first-app).

## Check your VistA

Open a new window of the application you type commands in:

- on a Mac, iTerm;
- on Linux, Terminal;
- on Windows, Terminal, which starts in PowerShell. Then go into Ubuntu, where
  you type every command on this page:

```powershell
wsl -d Ubuntu-24.04 --cd '~'
```

See every VistA this machine knows, and whether it is ready:

```sh
v profile check --all
```

Ask your VistA what it is and what it holds:

```sh
m engine status --instance myvista
```

## Test an example

Copy the `user-card` example, a small VistA application, into your home
folder and go into it:

```sh
cp -R ~/vista-toolkit/current/toolkit/examples/user-card ~
cd ~/user-card
```

Lint it:

```sh
m lint --error-on=error src tests
```

Run its tests on your VistA. `m test` loads the routines, runs the tests and
takes everything off again:

```sh
m test --instance myvista tests
```

They pass, and say `tdd unproven`. That is not a failure: it means these
tests have not been seen to fail first, as you do with your own module
below.

Measure how much of the code the tests cover, at least 85 percent:

```sh
m coverage --instance myvista --min-percent=85 src tests
```

## Ship it as a KIDS build

Build the KIDS file:

```sh
v pkg build kids/ZZCARD.build.json --src src \
    --out ZZCARD.kids
```

Preview the install, which changes nothing:

```sh
v pkg install ZZCARD.kids --instance myvista
```

Install it, keeping a copy of anything it overwrites. This changes your
VistA:

```sh
v pkg install ZZCARD.kids --instance myvista \
    --commit --auto-snapshot
```

Check that every part of the build is there:

```sh
v pkg verify ZZCARD.kids --instance myvista
```

Back it out, and check that it is gone. This changes your VistA:

```sh
v pkg uninstall ZZCARD.kids --instance myvista \
    --commit --verify
```

## Write your own module

Make a folder for the module and go into it:

```sh
mkdir ~/zzloop
cd ~/zzloop
```

Create a routine and its test in it:

```sh
m new ZZLOOP
```

See its test fail first:

```sh
m test --expect-red --instance myvista tests
```

The test wants 1 and the new routine returns 0. In `src/ZZLOOP.m`, change
`quit 0` to `quit 1`, and run the tests again. They pass, and say
`tdd satisfied`:

```sh
m test --instance myvista tests
```

From here, write the next test, see it fail, and write its code.

**If the tests say ZZLOOP *is not on the engine*,** a `.m-cli.toml` in a
folder above this one, often your home folder, has made `m` take that folder
for the project. Move that file away, delete `~/zzloop`, and create the
module again.

## The same in VS Code

With VS Code set up, on [a Mac](MAC-VISTA-DEV.md#set-up-vs-code-optional),
[Windows](WINDOWS-VISTA-DEV.md#set-up-vs-code-optional) or
[Linux](LINUX-VISTA-DEV.md#set-up-vs-code-optional), open the `user-card`
folder in it. On Windows, open it from Ubuntu, with `code .` in that
folder.

- **Run the tests:** open the Testing view, the flask in the left bar, and
  choose **Run Tests**. The results show beside each test.
- **See what calls a routine:** open `src/ZZCARDV.m` and point at `DIQ` in
  `GETS^DIQ`. VistA Compass shows FileMan's routine DIQ: what calls it most,
  what it calls, and the globals it uses.
- **Find its manual:** right-click `GETS^DIQ` and choose **VistA Compass:
  Find in Docs (VistA Atlas)**. VistA Atlas lists the manuals that mention
  it.

## Where to go next

More examples are in `~/vista-toolkit/current`:

- `toolkit/examples/notes`: an application with a file, an option and a
  remote procedure;
- `toolkit/examples/patch`: a change to VistA's own routines, tested,
  installed and backed out;
- `m-devbox/examples`: ten small programs, from a first routine to JSON,
  CSV, HTTP and XML;
- `m-stdlib/examples/programs`: 34 short programs, one for each MSL module
  they show.

`m --help` and `v --help` list every command.
