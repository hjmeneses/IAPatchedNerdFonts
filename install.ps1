<#
.SYNOPSIS
    Installs Nerd Fonts AI (patched fonts) or AI Symbols from the GitHub releases of
    hjmeneses/IAPatchedNerdFonts, on Windows. On Linux and macOS, use install.sh.

.DESCRIPTION
    By default the fonts are installed for the current user only
    (%LOCALAPPDATA%\Microsoft\Windows\Fonts + HKCU), which needs no admin rights.
    -AllUsers installs to C:\Windows\Fonts and needs an elevated PowerShell.

    With no parameters, an interactive menu opens.

    Files carry the release in their name (HackNerdFontMono-Bold-AI-v3.4.ttf), because
    Windows keeps registered fonts open until you sign out. Copies of the same family and
    variant installed by hand are replaced; locked old files are unregistered and deleted
    the next time the script runs.

.EXAMPLE
    irm https://raw.githubusercontent.com/hjmeneses/IAPatchedNerdFonts/main/install.ps1 | iex

.EXAMPLE
    & ([scriptblock]::Create((irm https://raw.githubusercontent.com/hjmeneses/IAPatchedNerdFonts/main/install.ps1))) -Install CaskaydiaCove,AISymbols -Variant Mono

.EXAMPLE
    .\install.ps1 -Update
#>
param(
    # Fonts to install (e.g. Hack, FiraCode, AISymbols). Case-insensitive.
    [string[]] $Install,

    # Fonts to uninstall.
    [string[]] $Uninstall,

    # Update every installed font to the latest release.
    [switch] $Update,

    # List the fonts available in the release.
    [switch] $List,

    # List installed fonts.
    [switch] $ListInstalled,

    # Patched font variant: All, NF, Mono or Propo.
    [ValidateSet('All', 'NF', 'Mono', 'Propo')]
    [string] $Variant = 'All',

    # Release tag (e.g. v3.4). Default: the latest release.
    [string] $Version,

    # Install for all users (needs an elevated PowerShell).
    [switch] $AllUsers,

    # Proxy URL, if the system proxy is not picked up automatically.
    [string] $Proxy,

    [switch] $Quiet
)

# Todo corre en un scope hijo: con `irm | iex`, StrictMode, $ErrorActionPreference y las
# funciones no se quedan en la sesion del usuario.
& {
Set-StrictMode -Version 3
$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 descarga muchisimo mas lento con la barra de progreso.
$ProgressPreference = 'SilentlyContinue'

$Repo = if ($env:NFAI_REPO) { $env:NFAI_REPO } else { 'hjmeneses/IAPatchedNerdFonts' }
$Api = "https://api.github.com/repos/$Repo"
$Symbols = 'AISymbols'

if ($PSVersionTable.PSVersion.Major -ge 6 -and -not $IsWindows) {
    throw 'On Linux and macOS, use install.sh (see the README).'
}

# --- Red: TLS 1.2 y proxy corporativo -------------------------------------------------

[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
# Windows PowerShell usa el proxy del sistema, pero sin credenciales; con Zscaler u otro
# proxy con autenticacion integrada hacen falta las de la sesion.
try { [Net.WebRequest]::DefaultWebProxy.Credentials = [Net.CredentialCache]::DefaultNetworkCredentials }
catch { Write-Verbose "No system proxy: $($_.Exception.Message)" }

function Get-WebArgs {
    $a = @{ UseBasicParsing = $true; Headers = @{ 'User-Agent' = 'nerd-fonts-ai-installer' } }
    if ($Proxy) { $a.Proxy = $Proxy; $a.ProxyUseDefaultCredentials = $true }
    $a
}

function Write-Info([string] $Message) { if (-not $Quiet) { Write-Host $Message } }

# --- Rutas ----------------------------------------------------------------------------

if ($AllUsers) {
    $principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw '-AllUsers needs an elevated PowerShell. Without it, fonts are installed for your user only.'
    }
    $FontDir = Join-Path $env:WINDIR 'Fonts'
    $RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
    $ManifestDir = Join-Path $env:ProgramData 'NerdFontsAI'
} else {
    $FontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $RegPath = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    $ManifestDir = Join-Path $env:LOCALAPPDATA 'NerdFontsAI'
}

# --- GDI: avisar a las apps abiertas sin cerrar sesion --------------------------------

if (-not ('NerdFontsAI.Gdi' -as [type])) {
    Add-Type -Namespace NerdFontsAI -Name Gdi -MemberDefinition @'
[DllImport("gdi32.dll", CharSet = CharSet.Unicode)] public static extern int AddFontResourceW(string file);
[DllImport("gdi32.dll", CharSet = CharSet.Unicode)] public static extern int RemoveFontResourceW(string file);
[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessageTimeoutW(IntPtr hWnd, uint msg, UIntPtr wParam, IntPtr lParam, uint flags, uint timeout, out UIntPtr result);
'@
}

function Send-FontChange {
    $r = [UIntPtr]::Zero
    # HWND_BROADCAST, WM_FONTCHANGE, SMTO_ABORTIFHUNG
    [void][NerdFontsAI.Gdi]::SendMessageTimeoutW([IntPtr]0xffff, 0x001D, [UIntPtr]::Zero, [IntPtr]::Zero, 2, 1000, [ref]$r)
}

# --- Release --------------------------------------------------------------------------

$state = @{ Release = $null; Pending = $false }

function Get-Release {
    if ($state.Release) { return $state.Release }
    $url = if ($Version) { "$Api/releases/tags/$Version" } else { "$Api/releases/latest" }
    $a = Get-WebArgs
    if ($env:GITHUB_TOKEN) { $a.Headers.Authorization = "Bearer $env:GITHUB_TOKEN" }
    try { $json = Invoke-RestMethod -Uri $url @a } catch { throw "Could not read the release from ${url}: $($_.Exception.Message)" }
    $assets = @()
    foreach ($asset in $json.assets) {
        $name = $null
        if ($asset.name -like "$Symbols-*.zip") { $name = $Symbols }
        elseif ($asset.name -match '^(.+)-NerdFont-AI-.+\.zip$') { $name = $Matches[1] }
        if ($name) { $assets += [pscustomobject]@{ Name = $name; File = $asset.name; Url = $asset.browser_download_url } }
    }
    if (-not $assets) { throw "Release $($json.tag_name) has no font zips." }
    $state.Release = [pscustomobject]@{ Tag = $json.tag_name; Assets = $assets }
    $state.Release
}

function Resolve-FontName([string] $Name) {
    $want = $Name
    if ($want -in 'symbols', 'ai-symbols', 'ai_symbols') { $want = $Symbols }
    $match = (Get-Release).Assets | Where-Object { $_.Name -eq $want } | Select-Object -First 1
    if (-not $match) { throw "'$Name' is not in release $((Get-Release).Tag) (see -List)." }
    $match
}

# --- Manifiestos ----------------------------------------------------------------------
# Un JSON por fuente instalada: release, variante y archivos copiados.

function Get-Manifest([string] $Name) {
    $p = Join-Path $ManifestDir "$Name.json"
    if (Test-Path -LiteralPath $p) { Get-Content -LiteralPath $p -Raw | ConvertFrom-Json }
}

function Get-InstalledNames {
    if (Test-Path -LiteralPath $ManifestDir) {
        Get-ChildItem -LiteralPath $ManifestDir -Filter *.json | ForEach-Object { $_.BaseName }
    }
}

function Set-Manifest([string] $Name, [string] $Tag, [string] $Variant, [string[]] $Files) {
    New-Item -ItemType Directory -Path $ManifestDir -Force | Out-Null
    [pscustomobject]@{ tag = $Tag; variant = $Variant; files = @($Files) } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $ManifestDir "$Name.json") -Encoding UTF8
}

# Archivos de todas las fuentes instaladas con este script, menos $Except.
function Get-OwnedFiles([string] $Except) {
    foreach ($n in @(Get-InstalledNames)) {
        if ($n -ne $Except) { (Get-Manifest $n).files }
    }
}

# --- Archivos bloqueados --------------------------------------------------------------
# Windows mantiene abierta toda fuente registrada hasta cerrar sesion, asi que a veces no se
# puede borrar. Se da de baja del registro, se anota en pending.txt y se borra en la
# siguiente corrida.

$PendingFile = Join-Path $ManifestDir 'pending.txt'

function Add-Pending([string] $File) {
    New-Item -ItemType Directory -Path $ManifestDir -Force | Out-Null
    Add-Content -LiteralPath $PendingFile -Value $File -Encoding UTF8
    $state.Pending = $true
}

function Clear-Pending {
    if (-not (Test-Path -LiteralPath $PendingFile)) { return }
    $owned = @(Get-OwnedFiles)
    $left = @(Get-Content -LiteralPath $PendingFile | Where-Object { $_ } | Select-Object -Unique | Where-Object {
            $path = Join-Path $FontDir $_
            # Una reinstalacion de la misma version pudo volver a usar el archivo.
            if ($owned -contains $_ -or -not (Test-Path -LiteralPath $path)) { return $false }
            try { Remove-Item -LiteralPath $path -Force -ErrorAction Stop; $false } catch { $true }
        })
    if ($left) { Set-Content -LiteralPath $PendingFile -Value $left -Encoding UTF8 }
    else { Remove-Item -LiteralPath $PendingFile -Force }
}

# --- Instalar / desinstalar -----------------------------------------------------------

function Test-WantedFile([string] $File, [string] $Variant) {
    $kind = 'NF'
    if ($File -like '*NerdFontMono-*' -or $File -like "${Symbols}Mono-*") { $kind = 'Mono' }
    elseif ($File -like '*NerdFontPropo-*') { $kind = 'Propo' }
    $Variant -eq 'All' -or $Variant -eq $kind
}

# Valores del registro que apuntan al archivo, se llamen como se llamen: al instalar a mano,
# Windows los nombra por la familia ("CaskaydiaCove NF AI Bold (TrueType)").
function Get-FontRegValue([string] $Path) {
    $props = Get-ItemProperty -Path $RegPath -ErrorAction SilentlyContinue
    if (-not $props) { return }
    $file = Split-Path $Path -Leaf
    $props.PSObject.Properties | Where-Object { $_.Name -notlike 'PS*' -and ($_.Value -eq $Path -or $_.Value -eq $file) } |
        ForEach-Object { $_.Name }
}

function Remove-FontFile([string] $File) {
    $path = Join-Path $FontDir $File
    foreach ($v in @(Get-FontRegValue $path)) { Remove-ItemProperty -Path $RegPath -Name $v -ErrorAction SilentlyContinue }
    if (-not (Test-Path -LiteralPath $path)) { return }
    # Puede estar cargada mas de una vez (al iniciar sesion y con AddFontResource).
    for ($i = 0; $i -lt 8 -and [NerdFontsAI.Gdi]::RemoveFontResourceW($path); $i++) { }
    try { Remove-Item -LiteralPath $path -Force -ErrorAction Stop }
    catch { Add-Pending $File }
}

function Remove-InstalledFont([string] $Name) {
    $m = Get-Manifest $Name
    if (-not $m) { return $false }
    foreach ($f in $m.files) { Remove-FontFile $f }
    Remove-Item -LiteralPath (Join-Path $ManifestDir "$Name.json") -Force
    $true
}

# Copias de los mismos estilos que no son de este script: instaladas a mano o con otro
# nombre. Mismo prefijo (familia y variante, p. ej. CaskaydiaCoveNerdFontMono-) y la marca
# -AI; AI Symbols no la lleva. Asi no se toca la Nerd Font original (CaskaydiaCoveNerdFont-Bold.ttf).
function Get-StrayCopy([string[]] $Files, [string] $Name) {
    if (-not (Test-Path -LiteralPath $FontDir)) { return }
    $owned = @(Get-OwnedFiles -Except $Name)
    $stems = @($Files | ForEach-Object { ($_ -split '-')[0] } | Select-Object -Unique)
    Get-ChildItem -LiteralPath $FontDir -File | Where-Object {
        $file = $_.Name
        $_.Extension -in '.ttf', '.otf' -and $owned -notcontains $file -and
        @($stems | Where-Object { $file -like "$_-*" -and ($_ -like "$Symbols*" -or $file -like '*-AI*') }).Count
    } | ForEach-Object { $_.Name }
}

function Install-Font([string] $Name, [string] $Variant) {
    $asset = Resolve-FontName $Name
    $tag = (Get-Release).Tag
    # AI Symbols es pequeno: siempre se instalan sus dos familias.
    if ($asset.Name -eq $Symbols) { $Variant = 'All' }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("nerd-fonts-ai-" + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $zip = Join-Path $tmp $asset.File
        Write-Info "Downloading $($asset.File)..."
        $a = Get-WebArgs
        Invoke-WebRequest -Uri $asset.Url -OutFile $zip @a

        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $archive = [IO.Compression.ZipFile]::OpenRead($zip)
        $files = @()
        try {
            foreach ($entry in $archive.Entries) {
                if ($entry.Name -like '*.ttf' -and (Test-WantedFile $entry.Name $Variant)) {
                    [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $tmp $entry.Name), $true)
                    $files += $entry.Name
                }
            }
        } finally { $archive.Dispose() }
        if (-not $files) { throw "$($asset.Name) has no fonts for variant '$Variant'." }

        # La version va en el nombre del archivo: la copia anterior suele estar bloqueada
        # hasta cerrar sesion, y asi la nueva nunca necesita sobrescribirla.
        $plan = @($files | ForEach-Object {
                [pscustomobject]@{ Src = Join-Path $tmp $_; File = "$([IO.Path]::GetFileNameWithoutExtension($_))-$tag.ttf" } })
        $new = @($plan | ForEach-Object { $_.File })

        $m = Get-Manifest $asset.Name
        $previous = @(if ($m) { $m.files })
        $strays = @(Get-StrayCopy $files $asset.Name | Where-Object { $previous -notcontains $_ })
        if ($strays) {
            Write-Info "Replacing copies of $($asset.Name) installed without this script:"
            $strays | ForEach-Object { Write-Info "  $_" }
        }

        # El manifiesto va antes de copiar: si algo falla a la mitad, -Uninstall y -Update
        # encuentran lo copiado, y el tag 'incomplete' hace que -Update lo reinstale.
        Set-Manifest $asset.Name 'incomplete' $Variant (@($previous) + $strays + $new | Select-Object -Unique)

        foreach ($f in (@($previous) + $strays | Select-Object -Unique)) {
            if ($new -notcontains $f) { Remove-FontFile $f }
        }

        New-Item -ItemType Directory -Path $FontDir -Force | Out-Null
        if (-not (Test-Path $RegPath)) { New-Item -Path $RegPath -Force | Out-Null }
        foreach ($p in $plan) {
            $dest = Join-Path $FontDir $p.File
            $same = (Test-Path -LiteralPath $dest) -and (Get-FileHash -LiteralPath $dest).Hash -eq (Get-FileHash -LiteralPath $p.Src).Hash
            if (-not $same) {
                try { Copy-Item -LiteralPath $p.Src -Destination $dest -Force }
                catch { throw "Could not copy $($p.File) (an app may be using it; close it and try again): $($_.Exception.Message)" }
            }
            foreach ($v in @(Get-FontRegValue $dest)) { Remove-ItemProperty -Path $RegPath -Name $v -ErrorAction SilentlyContinue }
            # Por usuario, el registro guarda la ruta completa; para todos, solo el nombre.
            $value = if ($AllUsers) { $p.File } else { $dest }
            New-ItemProperty -Path $RegPath -Name "$([IO.Path]::GetFileNameWithoutExtension($p.File)) (TrueType)" -Value $value -PropertyType String -Force | Out-Null
            [void][NerdFontsAI.Gdi]::AddFontResourceW($dest)
        }

        Set-Manifest $asset.Name $tag $Variant $new
        Write-Info "Installed $($asset.Name) $tag ($($new.Count) fonts) in $FontDir"
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Show-Hints([string[]] $Names) {
    if ($Quiet) { return }
    Write-Host ''
    if ($Names | Where-Object { $_ -ne $Symbols }) {
        Write-Host "Patched fonts install as '<Family> Nerd Font AI' (e.g. 'CaskaydiaCove Nerd Font Mono AI'). Restart your terminal and pick it."
    }
    if ($Names -contains $Symbols) {
        Write-Host 'AI Symbols is a fallback font. Windows Terminal (settings.json):'
        Write-Host '  "font": { "face": "CaskaydiaCove Nerd Font, AI Symbols" }'
        Write-Host "Use 'AI Symbols Mono' after an NFM (Mono) font."
    }
}

function Invoke-Install([string[]] $Names, [string] $Variant) {
    $resolved = @($Names | ForEach-Object { (Resolve-FontName $_).Name } | Select-Object -Unique)
    foreach ($n in $resolved) { Install-Font $n $Variant }
    Send-FontChange
    Show-Hints $resolved
}

function Invoke-Uninstall([string[]] $Names) {
    $installed = @(Get-InstalledNames)
    foreach ($n in $Names) {
        $want = $n
        if ($want -in 'symbols', 'ai-symbols', 'ai_symbols') { $want = $Symbols }
        $match = $installed | Where-Object { $_ -eq $want } | Select-Object -First 1
        if ($match -and (Remove-InstalledFont $match)) { Write-Info "Uninstalled $match" }
        else { Write-Info "$n is not installed (in $FontDir)" }
    }
    Send-FontChange
}

function Invoke-Update {
    $installed = @(Get-InstalledNames)
    if (-not $installed) { Write-Info "No fonts installed in $FontDir"; return }
    $rel = Get-Release
    $changed = $false
    foreach ($n in $installed) {
        $m = Get-Manifest $n
        if (-not ($rel.Assets | Where-Object { $_.Name -eq $n })) { Write-Info "$n is not in $($rel.Tag), skipping" }
        elseif ($m.tag -eq $rel.Tag) { Write-Info "$n is up to date ($($m.tag))" }
        else {
            Write-Info "${n}: $($m.tag) -> $($rel.Tag)"
            Install-Font $n $m.variant
            $changed = $true
        }
    }
    if ($changed) { Send-FontChange }
}

function Show-List {
    $rel = Get-Release
    Write-Host "Release $($rel.Tag):"
    foreach ($a in $rel.Assets) {
        $line = "  $($a.Name)"
        if ($a.Name -eq $Symbols) { $line += ' (icons only, color)' }
        $m = Get-Manifest $a.Name
        if ($m) { $line += "  [installed $($m.tag), $($m.variant)]" }
        Write-Host $line
    }
}

function Show-Installed {
    $installed = @(Get-InstalledNames)
    if (-not $installed) { Write-Host "No fonts installed in $FontDir"; return }
    Write-Host "Installed in ${FontDir}:"
    foreach ($n in $installed) { $m = Get-Manifest $n; Write-Host "  $n $($m.tag) ($($m.variant))" }
}

# --- Menu -----------------------------------------------------------------------------

function Read-Selection([string[]] $Items, [string] $Prompt) {
    for ($i = 0; $i -lt $Items.Count; $i++) { Write-Host ("  {0}) {1}" -f ($i + 1), $Items[$i]) }
    $answer = Read-Host "$Prompt (numbers separated by spaces, a = all)"
    if ($answer -eq 'a') { return $Items }
    $picked = @()
    foreach ($tok in ($answer -split '[\s,]+' | Where-Object { $_ })) {
        $n = 0
        if (-not [int]::TryParse($tok, [ref]$n) -or $n -lt 1 -or $n -gt $Items.Count) { throw "Invalid choice: $tok" }
        $picked += $Items[$n - 1]
    }
    if (-not $picked) { throw 'Nothing selected.' }
    $picked
}

function Read-Variant {
    Write-Host ''
    Write-Host 'Which variant?'
    Write-Host '  1) All (NF, Mono and Propo)'
    Write-Host '  2) NF     - most terminals, icons overflow to ~1.6 cells'
    Write-Host '  3) Mono   - strict monospace, icons fit in one cell'
    Write-Host '  4) Propo  - proportional, for GUI and presentations'
    switch (Read-Host 'Variant [1]') {
        { $_ -in '', '1' } { return 'All' }
        '2' { return 'NF' }
        '3' { return 'Mono' }
        '4' { return 'Propo' }
        default { throw 'Invalid choice.' }
    }
}

function Show-Menu {
    $rel = Get-Release
    $patched = @($rel.Assets | Where-Object { $_.Name -ne $Symbols } | ForEach-Object { $_.Name })
    Write-Host "Nerd Fonts AI $($rel.Tag)  ($FontDir)"
    Write-Host ''
    Write-Host 'What do you want to install?'
    Write-Host '  1) Patched fonts  - Nerd Font + AI icons, monochrome'
    Write-Host '  2) AI Symbols     - only the AI icons, in color, as a fallback for any font'
    Write-Host '  3) Both'
    Write-Host '  4) Uninstall'
    Write-Host '  5) Update installed fonts'
    Write-Host '  q) Quit'
    switch (Read-Host 'Choice') {
        '1' { Write-Host ''; $f = Read-Selection $patched 'Fonts'; $v = Read-Variant; Invoke-Install $f $v }
        '2' { Invoke-Install @($Symbols) 'All' }
        '3' { Write-Host ''; $f = Read-Selection $patched 'Fonts'; $v = Read-Variant; Invoke-Install (@($f) + $Symbols) $v }
        '4' {
            $installed = @(Get-InstalledNames)
            if (-not $installed) { Write-Host "No fonts installed in $FontDir"; return }
            Write-Host ''
            Invoke-Uninstall (Read-Selection $installed 'Uninstall')
        }
        '5' { Invoke-Update }
        { $_ -in '', 'q', 'Q' } { }
        default { throw 'Invalid choice.' }
    }
}

# --- Main -----------------------------------------------------------------------------

# -Install a,b llega como un elemento si viene de cmd.exe o de un scriptblock con comas.
function Split-Names([string[]] $Names) { @($Names | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

$actions = @(
    @('Install', [bool]$Install), @('Uninstall', [bool]$Uninstall), @('Update', [bool]$Update),
    @('List', [bool]$List), @('ListInstalled', [bool]$ListInstalled)
) | Where-Object { $_[1] } | ForEach-Object { $_[0] }
if (@($actions).Count -gt 1) { throw 'Use only one of -Install, -Uninstall, -Update, -List, -ListInstalled.' }

$action = if (@($actions).Count) { @($actions)[0] } else { 'Menu' }
Clear-Pending
switch ($action) {
    'Install' { Invoke-Install (Split-Names $Install) $Variant }
    'Uninstall' { Invoke-Uninstall (Split-Names $Uninstall) }
    'Update' { Invoke-Update }
    'List' { Show-List }
    'ListInstalled' { Show-Installed }
    default { Show-Menu }
}
if ($state.Pending) {
    Write-Warning ("Some old font files are still in use. They are no longer registered and will be deleted " +
        "the next time you run this script after signing out (or closing the apps that use them).")
}
}
