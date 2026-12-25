# Installs the vista-forge toolkit on Windows (Intel or AMD, 64-bit), in
# Windows PowerShell:
#
#   irm https://raw.githubusercontent.com/vista-forge/toolkit-releases/main/scripts/install-windows.ps1 | iex
#
# It downloads the newest release's Windows zip and SHA256SUMS, checks the
# zip against its checksum, unpacks it into
# %LOCALAPPDATA%\vista-toolkit\<version>, and puts that folder on your
# Path, in this window and in every new one. When VS Code is installed, it
# then installs the toolkit's VS Code extensions, M Language Tools, VistA
# Compass and (from 0.1.14) VistA Atlas, into it. Last, it removes the
# toolkit's earlier releases from %LOCALAPPDATA%\vista-toolkit, unless it was
# told to leave Path alone. -Help lists the options. Linux and the Mac have their own scripts, install-linux.sh and install-mac.sh.
#
# Run with iex, it runs in your own session: it stops with an error, never
# by ending the session, and changes nothing there but Path: its options
# are those of the script block below, which @args hands on to.
& {
    [CmdletBinding(PositionalBinding = $false)]
    param(
        [string]$Version,
        [string]$Dir,
        [switch]$NoModifyPath,
        [string]$From,
        [switch]$NoVSCode,
        [switch]$Help
    )
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    $repo = 'https://github.com/vista-forge/toolkit-releases'
    $platform = 'windows_amd64'
    $me = 'install-windows.ps1'

    $usage = @'
Installs the vista-forge toolkit on Windows (Intel or AMD, 64-bit).

Options, given after the script block when the script comes from the web:
  & ([scriptblock]::Create((irm <the script's address>))) -Version 0.1.10

  -Version V      install release V, such as 0.1.10, instead of the newest
  -Dir DIR        install under DIR instead of
                  %LOCALAPPDATA%\vista-toolkit
  -NoModifyPath   leave Path alone and print the folder to put on it
  -From WHERE     install from WHERE, a folder holding a release's Windows
                  zip and its SHA256SUMS, or a web address serving them,
                  instead of downloading from GitHub
  -NoVSCode       leave VS Code alone: do not install the toolkit's
                  VS Code extensions into it
  -Help           print this and stop
'@

    function Fail([string]$why) { throw "${me}: $why" }
    function Say([string]$what) { Write-Host $what }

    if ($Help) { Say $usage; return }
    if ($Version -and $From) { Fail 'give -Version or -From, not both' }
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
        Fail 'this is not Windows: on Linux or a Mac, install with install-linux.sh or install-mac.sh'
    }
    $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    if ($arch -ne 'AMD64') { Fail "the Windows toolkit is built for Intel or AMD (64-bit); this machine is $arch" }
    if ($PSVersionTable.PSVersion.Major -lt 5) {
        Fail "this needs PowerShell 5.1 or later; this is $($PSVersionTable.PSVersion)"
    }

    $fromWeb = $From -match '^https?://'
    if ($From -and -not $fromWeb) {
        if (-not (Test-Path -LiteralPath $From -PathType Container)) { Fail "no folder $From" }
        $From = (Resolve-Path -LiteralPath $From).ProviderPath
    }
    if ($From) { $base = $From.TrimEnd('/') }
    elseif ($Version) { $base = "$repo/releases/download/v$($Version.TrimStart('v'))" }
    else { $base = "$repo/releases/latest/download" }

    # GitHub accepts TLS 1.2 or later; older Windows PowerShell may offer
    # only earlier versions unless told.
    $tls = [Net.ServicePointManager]::SecurityProtocol
    if ($tls -ne [Net.SecurityProtocolType]::SystemDefault -and -not ($tls -band [Net.SecurityProtocolType]::Tls12)) {
        [Net.ServicePointManager]::SecurityProtocol = $tls -bor [Net.SecurityProtocolType]::Tls12
    }

    if (-not $Dir) { $Dir = Join-Path $env:LOCALAPPDATA 'vista-toolkit' }
    $dirExisted = Test-Path -LiteralPath $Dir
    New-Item -ItemType Directory -Force -Path $Dir | Out-Null
    $Dir = (Resolve-Path -LiteralPath $Dir).ProviderPath

    # All work is done in a folder beside the install, so the finished folder
    # is moved into place in one step; on any failure it goes, and so does
    # the install folder if this run made it and left it empty.
    $tmp = Join-Path $Dir ('.install.' + [IO.Path]::GetRandomFileName())
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        function Get-ReleaseFile([string]$name) {
            $to = Join-Path $tmp $name
            if ($From -and -not $fromWeb) {
                $src = Join-Path $From $name
                if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { Fail "no $name in $From" }
                Copy-Item -LiteralPath $src -Destination $to
            } else {
                try { Invoke-WebRequest -UseBasicParsing -Uri "$base/$name" -OutFile $to }
                catch { Fail "could not download $base/${name}: $($_.Exception.Message)" }
            }
            $to
        }

        $sums = Get-ReleaseFile 'SHA256SUMS'
        $line = Get-Content -LiteralPath $sums | Where-Object { $_ -match "_${platform}\.zip$" } | Select-Object -First 1
        if (-not $line) { Fail "that release has no Windows zip ($platform) in its SHA256SUMS" }
        if ($line -notmatch '^([0-9A-Fa-f]{64}) [ *](vista-forge-toolkit_([A-Za-z0-9._-]+)_windows_amd64\.zip)$') {
            Fail "SHA256SUMS names a zip this script will not unpack: $line"
        }
        $sum = $Matches[1].ToLower()
        $zipName = $Matches[2]
        $release = $Matches[3]

        $zip = Get-ReleaseFile $zipName
        $got = (Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash.ToLower()
        if ($got -ne $sum) { Fail "the checksum of $zipName is $got, but SHA256SUMS says ${sum}: nothing was installed" }
        Say "Checked $zipName against SHA256SUMS."

        $dest = Join-Path $Dir $release
        if (Test-Path -LiteralPath $dest) {
            Say "$dest is already there and was left as it is."
        } else {
            $unpacked = Join-Path $tmp 'unpacked'
            Expand-Archive -LiteralPath $zip -DestinationPath $unpacked
            $top = @(Get-ChildItem -LiteralPath $unpacked -Force)
            if ($top.Count -ne 1 -or -not $top[0].PSIsContainer) { Fail "$zipName does not hold one folder" }
            Move-Item -LiteralPath $top[0].FullName -Destination $dest
            Say "Unpacked it into $dest."
        }
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        if (-not $dirExisted -and -not (Get-ChildItem -LiteralPath $Dir -Force -ErrorAction SilentlyContinue)) {
            Remove-Item -LiteralPath $Dir -Force -ErrorAction SilentlyContinue
        }
    }

    foreach ($prog in 'm', 'v') {
        $exe = Join-Path $dest "$prog.exe"
        $out = & $exe --version -o text | Out-String
        if ($LASTEXITCODE -ne 0) { Fail "$exe does not run: $out" }
        $commit = if ($out -match '(?m)^commit\s+(\S+)') { $Matches[1] } else { '?' }
        Say "  $prog  commit $commit"
    }

    # Test-Under tells whether a Path entry is one of this install's folders.
    function Test-Under([string]$entry) {
        $full = [Environment]::ExpandEnvironmentVariables($entry).TrimEnd('\')
        $full.StartsWith("$Dir\", [StringComparison]::OrdinalIgnoreCase) -and
            -not $full.Substring($Dir.Length + 1).Contains('\')
    }

    if ($NoModifyPath) {
        Say "To put the toolkit on your Path, add this folder to it: $dest"
    } else {
        # The user's Path is read and written as Windows stores it, so names
        # such as %USERPROFILE% in it stay names.
        $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
        try {
            $kind = [Microsoft.Win32.RegistryValueKind]::ExpandString
            $raw = ''
            if ($key.GetValueNames() -contains 'Path') {
                $kind = $key.GetValueKind('Path')
                $raw = [string]$key.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            }
            $kept = @($raw -split ';' | Where-Object { $_ -and -not (Test-Under $_) })
            $new = (@($dest) + $kept) -join ';'
            if ($new -eq $raw) {
                Say "Your Path already starts with $dest."
            } else {
                $key.SetValue('Path', $new, $kind)
                Say "Put $dest first on your Path."
            }
        } finally { $key.Close() }
        # Setting a variable through .NET tells Windows the environment
        # changed, so windows opened from now on read the new Path.
        [Environment]::SetEnvironmentVariable('VISTA_FORGE_TOOLKIT_INSTALL', '1', 'User')
        [Environment]::SetEnvironmentVariable('VISTA_FORGE_TOOLKIT_INSTALL', $null, 'User')
        $env:Path = (@($dest) + @($env:Path -split ';' | Where-Object { $_ -and -not (Test-Under $_) })) -join ';'
    }

    $order = "The toolkit's folder comes before it."
    if ($NoModifyPath) { $order = 'The one whose folder comes first on your Path is the one that runs.' }
    foreach ($prog in 'm', 'v') {
        Get-Command "$prog.exe" -CommandType Application -All -ErrorAction SilentlyContinue |
            Where-Object { -not (Test-Under (Split-Path -Parent $_.Source)) } |
            ForEach-Object { Say "Note: another $prog is on your Path, at $($_.Source). $order" }
    }

    # The toolkit's VS Code extensions, from its vscode folder (two in releases
    # from 0.1.6, VistA Atlas the third from 0.1.14), installed with VS Code's own code.cmd, found where its
    # installers put it: the user installer under %LOCALAPPDATA%, the system
    # one under %ProgramFiles%. Never on Path, where a code may be another
    # editor's. M Language Tools goes first: VistA Compass depends on it;
    # VistA Atlas is third and, as the script is served for every release,
    # only when the release carries it. --force makes VS Code hold this release's extensions even when it had
    # newer ones. A failure here leaves the toolkit installed: it is said,
    # with the way to install by hand, and the script carries on.
    if (-not $NoVSCode) {
        $vsixDir = Join-Path $dest 'vscode'
        $required = @('m-language-tools.vsix', 'vista-compass.vsix')
        $exts = $required
        $filesWord = 'two'
        if (Test-Path -LiteralPath (Join-Path $vsixDir 'vista-atlas.vsix') -PathType Leaf) {
            $exts += 'vista-atlas.vsix'
            $filesWord = 'three'
        }
        $byHand = "in VS Code, use the Extensions view's ... menu, Install from VSIX..., on the $filesWord files in $vsixDir, m-language-tools.vsix first"
        $places = @()
        if ($env:LOCALAPPDATA) { $places += Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\bin\code.cmd' }
        if ($env:ProgramFiles) { $places += Join-Path $env:ProgramFiles 'Microsoft VS Code\bin\code.cmd' }
        $code = $places | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
        if (@($required | Where-Object { -not (Test-Path -LiteralPath (Join-Path $vsixDir $_) -PathType Leaf) }).Count -gt 0) {
            Say "Release $release carries no VS Code extensions (they are in releases from 0.1.6): VS Code was left alone."
        } elseif (-not $code) {
            Say 'VS Code was not found where its installers put it, so its extensions were not installed.'
            Say "Install VS Code, then run this script again; or, $byHand."
        } else {
            # code.cmd writes its refusals to stderr, which Windows
            # PowerShell would turn into an error that stops the script.
            function Install-Extension([string]$vsix) {
                $ErrorActionPreference = 'Continue'
                $said = & $code --install-extension $vsix --force 2>&1 | Out-String
                [pscustomobject]@{ Ok = ($LASTEXITCODE -eq 0); Said = $said.Trim() }
            }
            $failed = $false
            foreach ($ext in $exts) {
                $r = Install-Extension (Join-Path $vsixDir $ext)
                if (-not $r.Ok) {
                    Say "VS Code could not install ${ext}: $($r.Said)"
                    $failed = $true
                    break
                }
            }
            if ($failed) {
                Say "The toolkit is installed. To add the extensions, run this script again, or, $byHand."
            } elseif ($exts.Count -eq 3) {
                Say 'Installed M Language Tools, VistA Compass and VistA Atlas in VS Code. If VS Code is open, reload its window (Developer: Reload Window).'
            } else {
                Say 'Installed M Language Tools and VistA Compass in VS Code. If VS Code is open, reload its window (Developer: Reload Window).'
            }
        }
    }

    # The releases before this one go, now that it is in place and has run:
    # folders beside it named N.N.N, earlier than it, whose manifest says they
    # hold the toolkit. A later release stays, and so does everything else:
    # -Dir may name a folder that holds other things. With -NoModifyPath all
    # stay, as the user's own Path entry may name one of them. Each is moved
    # aside first, which Windows refuses while a program in it runs, so a
    # release in use is left whole.
    $numbered = '^[0-9]{1,9}\.[0-9]{1,9}\.[0-9]{1,9}$'
    if (-not $NoModifyPath -and $release -match $numbered) {
        $earlier = @(Get-ChildItem -LiteralPath $Dir -Directory | Where-Object {
                $_.Name -match $numbered -and [version]$_.Name -lt [version]$release -and
                -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -and
                (Test-Path -LiteralPath (Join-Path $_.FullName 'manifest.json') -PathType Leaf) -and
                (Get-Content -Raw -LiteralPath (Join-Path $_.FullName 'manifest.json')) -match '"bundle": "vista-forge-toolkit"'
            })
        foreach ($old in $earlier) {
            $aside = Join-Path $Dir ('.install.' + [IO.Path]::GetRandomFileName())
            $at = $old.FullName
            try {
                [IO.Directory]::Move($old.FullName, $aside)
                $at = $aside
                Remove-Item -LiteralPath $aside -Recurse -Force
                Say "Removed the earlier release $($old.Name)."
            } catch {
                Say "The earlier release $($old.Name) could not be removed; a program in it may be running. Delete $at yourself."
            }
        }
    }

    Say ''
    Say "The vista-forge toolkit $release is installed."
    $read = 'Read'
    if (-not $NoModifyPath) {
        Say 'm and v work in this window now, and in every new one.'
        $read = 'Then read'
    }
    Say "$read $dest\README.md: the prerequisites, and where to start."

    # A newer release can carry newer m-stdlib and v-stdlib than a VistA
    # holds, and v then refuses some commands there. So the last thing said is
    # how each VistA of this machine stands, with the commands that bring one
    # up to date. It changes nothing and signs nobody on. Its output goes
    # straight to the window, as PowerShell 5.1 would garble its signs.
    $instances = $env:M_INSTANCES_FILE
    if (-not $instances -and $env:APPDATA) { $instances = Join-Path $env:APPDATA 'm\instances.toml' }
    if ($instances -and (Test-Path -LiteralPath $instances -PathType Leaf)) {
        Say ''
        Say 'Your VistAs, checked against this release (nothing was changed):'
        & (Join-Path $dest 'v.exe') profile check --all --timeout 30s -o text | Out-Host
    }
} @args
