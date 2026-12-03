# Nerd Fonts — AI Icons

<!-- generated:upstream -->

[Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) **v3.5.1** (CaskaydiaCove, JetBrainsMono, FiraCode, MesloLG, Hack) extended with AI tool icons that Nerd Fonts does not ship yet, taken from [devicons](https://github.com/vorillaz/devicons) **v2.4.0**.

<!-- /generated:upstream -->

Two ways to get them:

- **[Patched fonts](#patched-fonts)** (`CaskaydiaCove Nerd Font AI`, `JetBrainsMono Nerd Font AI`, `FiraCode Nerd Font AI`, `MesloLGS Nerd Font AI`, `Hack Nerd Font AI`…): the icons are added to the font, monochrome like every Nerd Fonts icon.
- **[AI Symbols](#ai-symbols-color-icons-as-a-fallback-font)**: a small icon-only fallback font that works with **any** font, patched or not. Brand logos come in color.

Both install with one command on Windows, Linux and macOS: see [Installing](#installing).

![Every icon in the patched font (monochrome) and in AI Symbols (color), plus the color variants next to the official Nerd Fonts icons](preview.png)

## Included glyphs

<!-- generated:glyphs -->

| Codepoint | Icon | devicons glyph |
|-----------|------|----------------|
| `U+E00B` | Claude Code (robot) | `claude-code` |
| `U+E00C` | Anthropic | `anthropic-icon` |
| `U+E00D` | Google Gemini | `google-gemini-icon` |
| `U+E00E` | Ollama | `ollama-icon` |
| `U+E00F` | Cursor (editor) | `cursor-icon` |
| `U+E010` | Microsoft Copilot | `microsoft-copilot` |
| `U+E011` | Google Antigravity | `google-antigravity-icon` |
| `U+E012` | Kiro | `kiro-icon` |
| **Models and providers** | | |
| `U+E013` | AWS Bedrock | `aws-bedrock-icon` |
| `U+E014` | DeepSeek | `deepseek` |
| `U+E015` | Mistral AI | `mistral-ai-icon` |
| `U+E016` | Meta (Llama) | `meta-icon` |
| `U+E017` | Qwen | `qwen-icon` |
| `U+E018` | Google Gemma | `google-gemma-icon` |
| `U+E019` | Hugging Face | `hugging-face-icon` |
| `U+E01A` | Grok (xAI) | `grok-icon` |
| **Platforms and local inference** | | |
| `U+E01B` | OpenRouter | `openrouter-icon` |
| `U+E01C` | Google Vertex AI | `google-vertex-ai-icon` |
| `U+E01D` | Google AI Studio | `google-ai-studio-icon` |
| `U+E01E` | Azure AI Foundry | `microsoft-azure-ai` |
| `U+E01F` | LM Studio | `lm-studio-icon` |
| `U+E020` | Groq | `groq` |
| **Coding agents and editors** | | |
| `U+E021` | OpenAI Codex | `codex-icon` |
| `U+E022` | Windsurf | `windsurf-icon` |
| `U+E023` | Cline | `cline` |
| `U+E024` | Zed | `zed` |
| `U+E025` | Warp | `warp` |
| `U+E026` | Devin | `devin-icon` |
| `U+E027` | Lovable | `lovable-icon` |
| `U+E028` | NotebookLM | `google-notebooklm-icon` |
| **Frameworks** | | |
| `U+E029` | LangChain | `langchain` |
| `U+E02A` | LlamaIndex | `llamaindex-icon` |
| `U+E02B` | CrewAI | `crewai-icon` |
| `U+E02C` | Dify | `dify-icon` |

<!-- /generated:glyphs -->

### Already in Nerd Fonts — use the official codepoints

Since v3.5.1, Nerd Fonts includes these through Codicons, so this patch does not duplicate them:

| Codepoint | Nerd Fonts name |
|-----------|-----------------|
| `U+EC82` | `nf-cod-claude` |
| `U+EC81` | `nf-cod-openai` |
| `U+EC47` | `nf-cod-mcp` |
| `U+EC1E` | `nf-cod-copilot` (GitHub Copilot) |

### Why `U+E00B`?

Nerd Fonts appends new icons to the end of each icon set's block (Devicons `U+E700…`, Codicons `U+EA60…`), and those blocks grow with every release. `U+E00B–E09F` is the unused gap after Pomicons (`U+E000–E00A`), which has not changed in years, so it is the least likely place to collide with a future Nerd Fonts release. If Nerd Fonts adds any of these icons officially, they will be removed from this patch in favor of the official codepoint.

### Which devicons?

Two different projects are called devicons, and this repo and Nerd Fonts use different ones:

| Project | Used by | For |
|---------|---------|-----|
| [vorillaz/devicons](https://github.com/vorillaz/devicons) (npm `devicons`) | This repo | Every icon in `U+E00B–E09F` and in AI Symbols |
| [devicons/devicon](https://github.com/devicons/devicon) | Nerd Fonts | The `nf-dev-*` icons (Devicons block, `U+E700…`) |

vorillaz/devicons is used because it has the AI logos; devicon has only a few of them, and only in releases newer than the one Nerd Fonts ships. When Nerd Fonts updates devicon, some of these tools (Claude Code, Cursor, Ollama, Hugging Face…) may appear twice, as an `nf-dev-*` icon and as the icon here, drawn differently. Until this patch drops the duplicate or turns it into a color variant, both codepoints work. The weekly [upstream check](#ci) follows Nerd Fonts releases, not devicon.

## Patched fonts

<!-- generated:fonts -->

| Nerd Font | Installs as (each also in `Mono` and `Propo`) | Font license | Zip |
|-----------|------------------------------------------------|--------------|-----|
| [CaskaydiaCove Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/CascadiaCode.tar.xz) | `CaskaydiaCove Nerd Font AI` | OFL-1.1 | `CaskaydiaCove-NerdFont-AI-<version>.zip` |
| [JetBrainsMono Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz) | `JetBrainsMono Nerd Font AI`, `JetBrainsMonoNL Nerd Font AI` | OFL-1.1 | `JetBrainsMono-NerdFont-AI-<version>.zip` |
| [FiraCode Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/FiraCode.tar.xz) | `FiraCode Nerd Font AI` | OFL-1.1 | `FiraCode-NerdFont-AI-<version>.zip` |
| [MesloLG Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/Meslo.tar.xz) | `MesloLGS Nerd Font AI`, `MesloLGM Nerd Font AI`, `MesloLGL Nerd Font AI`, `MesloLGSDZ Nerd Font AI`, `MesloLGMDZ Nerd Font AI`, `MesloLGLDZ Nerd Font AI` | Apache-2.0 | `MesloLG-NerdFont-AI-<version>.zip` |
| [Hack Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/Hack.tar.xz) | `Hack Nerd Font AI` | MIT + Bitstream Vera | `Hack-NerdFont-AI-<version>.zip` |

<!-- /generated:fonts -->

Each family is its own zip and keeps the license of the original font, which is included in the zip.

To patch another Nerd Fonts family, add a `[[font]]` to [`icons.toml`](icons.toml) with the name of its `.tar.xz` in the Nerd Fonts release (and `subfamilies` if the archive has more than one family, like Meslo), and run `python icons.py readme`. CI downloads, patches and verifies it.

## Installing

The install scripts download the fonts from [Releases](../../releases) and let you pick the patched fonts, AI Symbols or both. With no options they open a menu.

**Windows** (PowerShell 5.1 or 7; installs for your user, no admin needed):

```powershell
irm https://raw.githubusercontent.com/hjmeneses/IAPatchedNerdFonts/main/install.ps1 | iex
```

**Linux and macOS** (needs `curl` and `unzip`):

```sh
curl -fsSL https://raw.githubusercontent.com/hjmeneses/IAPatchedNerdFonts/main/install.sh | bash
```

To skip the menu, pass options. On Windows, run the script as a scriptblock to pass them, or download `install.ps1` and run it (if PowerShell refuses because of the execution policy, run `Unblock-File .\install.ps1` first, or `powershell -ExecutionPolicy Bypass -File .\install.ps1 …`):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/hjmeneses/IAPatchedNerdFonts/main/install.ps1))) -Install CaskaydiaCove,AISymbols -Variant Mono
```

```sh
curl -fsSL https://raw.githubusercontent.com/hjmeneses/IAPatchedNerdFonts/main/install.sh | bash -s -- -i CaskaydiaCove,AISymbols -v mono
```

| `install.ps1` | `install.sh` | What it does |
|---------------|--------------|--------------|
| `-Install <names>` | `-i <names>` | Install fonts, e.g. `Hack,FiraCode,AISymbols` (case-insensitive) |
| `-Uninstall <names>` | `-u <names>` | Uninstall fonts |
| `-Update` | `-U` | Update every installed font to the latest release, keeping its variant |
| `-List` | `-l` | List the fonts in the release |
| `-ListInstalled` | `-L` | List installed fonts |
| `-Variant All\|NF\|Mono\|Propo` | `-v all\|nf\|mono\|propo` | Which variant of the patched fonts (see the table below) to install (default: all). AI Symbols always installs both of its families |
| `-Version v3.4` | `-t v3.4` | Use this release instead of the latest |
| `-AllUsers` | `-g` | Install for all users (elevated PowerShell / `sudo`) |
| `-Proxy <url>` | `HTTPS_PROXY` | Proxy, if the system one is not picked up |
| `-Quiet` | `-q` | Print only errors and warnings |
| `Get-Help .\install.ps1 -Full` | `-h` | Show the help |

| System | Fonts go to |
|--------|-------------|
| Windows | `%LOCALAPPDATA%\Microsoft\Windows\Fonts` (all users: `C:\Windows\Fonts`), registered in `HKCU` (`HKLM`) |
| Linux | `~/.local/share/fonts` (all users: `/usr/local/share/fonts`), then `fc-cache` |
| macOS | `~/Library/Fonts` (all users: `/Library/Fonts`) |

The scripts keep a small manifest of the files they installed (`%LOCALAPPDATA%\NerdFontsAI`, or `.nerd-fonts-ai` in the fonts folder), so uninstalling and updating only touch those files. Set `GITHUB_TOKEN` if you hit the GitHub API rate limit, and `NFAI_REPO=<owner>/<repo>` to install from the releases of a fork.

**If you already installed the fonts by hand**, just run the script: when it installs a family, it replaces the copies of the same family and variant that it did not install, so you do not end up with two fonts with the same name. It recognizes them by the file name: the same prefix as the files in the zip (`CaskaydiaCoveNerdFontMono-…`) and `-AI` in the name (for AI Symbols, any `AISymbols-…` or `AISymbolsMono-…` file). The upstream Nerd Font (`CaskaydiaCoveNerdFontMono-Bold.ttf`, without `-AI`) and other variants you did not ask for are not touched. On Linux it also looks in subfolders of the fonts folder.

On Windows, the installed files carry the release in their name (`CaskaydiaCoveNerdFont-Bold-AI-v3.4.ttf`). Windows keeps every registered font open until you sign out, so an update cannot overwrite the old file. Instead it installs the new one next to it and unregisters the old one, which apps stop seeing after you restart them. If the old file is still locked, it is deleted the next time you run the script after signing out.

To install by hand instead, download the zip of your font from [Releases](../../releases), extract it, select the `.ttf` files, and choose **Install** (or **Install for all users**). To update a hand install, uninstall the old files first (Settings → Personalization → Fonts), or Windows ends up with two copies of each font.

The fonts install as a separate family with ` AI` after the Nerd Fonts name (`CaskaydiaCove Nerd Font Mono AI`, `FiraCode Nerd Font AI`, `MesloLGS Nerd Font Propo AI`…), so they can live side by side with the upstream Nerd Font.

Older apps that only read the legacy family name (limited to 31 characters) may show a shorter name. CaskaydiaCove and JetBrainsMono already use `NF`/`NFM`/`NFP` there upstream (`CaskaydiaCove NFM AI`). If any weight of a family would not fit with ` AI`, every weight of that family uses the short form, so the family is not split between long and short names (`FiraCode NFM AI`, `FiraCode NFM AI Light`). If a weight still does not fit, the weight is abbreviated (`JetBrainsMonoNL NFM AI ExtLt`).

| Variant | Use it when |
|---------|-------------|
| **NFM** (Mono) | Your terminal requires strict monospacing. Icons fit in one cell. |
| **NF** | Most terminals. Icons are larger and overflow to about 1.6–1.7 cells (depending on the font), like the official Nerd Fonts icons. |
| **NFP** (Propo) | Proportional contexts: GUI elements and presentations. |

To check the glyphs in your terminal:

<!-- generated:check -->

```powershell
0xE00B..0xE02C | ForEach-Object { "$([char]$_)  U+{0:X4}" -f $_ }
```

<!-- /generated:check -->

In an Oh My Posh theme, use the escape sequence, e.g. `"\ue00b"` for the Claude Code robot.

## AI Symbols: color icons as a fallback font

**AI Symbols** is a small font with *only* these icons, at the same codepoints. Instead of patching your font, you list it after your regular Nerd Font, and the terminal takes the icons from it. Nerd Fonts stays untouched and monochrome; the AI icons come in color.

<!-- generated:symbols -->

| Icon | In AI Symbols |
|------|---------------|
| Claude Code (robot), Google Gemini, Microsoft Copilot, Google Antigravity, AWS Bedrock, DeepSeek, Mistral AI, Meta (Llama), Qwen, Google Gemma, OpenRouter, Google Vertex AI, Google AI Studio, Azure AI Foundry, OpenAI Codex, Lovable, NotebookLM, LangChain, Dify | **Color** (brand colors from the devicons SVGs) |
| Anthropic, Ollama, Cursor (editor), Kiro, Hugging Face, Grok (xAI), LM Studio, Groq, Windsurf, Cline, Zed, Warp, Devin, LlamaIndex, CrewAI | Monochrome: they take your theme's color, like any Nerd Fonts icon. Black logos, or logos whose monochrome outline does not match the color artwork |

<!-- /generated:symbols -->

### Color variants of icons Nerd Fonts already has

AI Symbols also has **color versions** of some icons that Nerd Fonts ships in monochrome. Use the Nerd Fonts codepoint when you want the icon in your theme's color, and the AI Symbols one when you want the brand colors. These are only in AI Symbols, not in the patched fonts.

<!-- generated:variants -->

| Color (AI Symbols) | Monochrome (Nerd Fonts) | Icon |
|--------------------|-------------------------|------|
| `U+E060` | `U+EC82` `nf-cod-claude` | Claude |
| `U+E061` | `U+E87B` `nf-dev-pytorch` | PyTorch |
| `U+E062` | `U+E8BC` `nf-dev-tensorflow` | TensorFlow |
| `U+E063` | `U+E88E` `nf-dev-replit` | Replit |
| `U+E064` | `U+E754` `nf-dev-azure` | Azure |
| `U+E065` | `U+E80F` `nf-dev-jupyter` | Jupyter (dark lettering, for light backgrounds) |
| `U+E066` | `U+E7AD` `nf-dev-aws` | AWS (dark lettering, for light backgrounds) |
| `U+E067` | `U+E7AD` `nf-dev-aws` | AWS (white lettering, for dark backgrounds) |
| `U+E068` | `U+E80F` `nf-dev-jupyter` | Jupyter (white lettering and moons, for dark backgrounds) |

<!-- /generated:variants -->

OpenAI and GitHub Copilot have no color variant: they are black in devicons too.

Two families, like the official *Symbols Nerd Font*:

| Family | Use it with |
|--------|-------------|
| `AI Symbols` | NF fonts: icons are UPM-sized and overflow to about 1.6–1.7 cells |
| `AI Symbols Mono` | NFM fonts: icons fit in one cell |

Windows Terminal (`settings.json`, per profile or in `profiles.defaults`):

```json
"font": { "face": "CaskaydiaCove Nerd Font, AI Symbols" }
```

Put it after an **unpatched** Nerd Font (or any other font, such as `JetBrainsMono Nerd Font`, `FiraCode Nerd Font` or `MesloLGS Nerd Font`). The patched `… AI` fonts already have monochrome glyphs at these codepoints, and the first font in the list wins.

How the color works:

- The glyph outline is the same one used in the patched fonts, so apps without color font support show the monochrome icon.
- Colors are stored as **COLR v0 + CPAL** layers, the color font format Windows Terminal renders. Windows Terminal ignores COLR v1 gradients, so gradients and blurred meshes (Gemini, Copilot, Antigravity) are approximated with a 32×32 grid of solid-color tiles, each with the average color of that area of the rendered SVG. Each icon is reduced to at most 48 colors, and all tiles of the same color are merged into one layer, so the font stays small (about 130 KB). At terminal sizes each tile is about one pixel. Single-color logos (Claude Code, DeepSeek) are one exact layer.
- Color icons ignore the text color set by your theme.

## Showing the AI tool of a project in your prompt

A common use: show which AI tool a folder is set up for (`.claude/`, `.kiro/`, `.agents/`…).

![Oh My Posh prompt showing the Claude, Kiro, Copilot and Antigravity segments](prompt-example.png)

### Oh My Posh

Use the `glob` template function, which checks the current folder, so no shell setup is needed:

```json
{
  "type": "text",
  "style": "diamond",
  "background": "#1a1a2e",
  "foreground": "#cc785c",
  "leading_diamond": "\ue0b6",
  "trailing_diamond": "\ue0b4",
  "template": "{{ if glob \".claude\" }} \ue00b Claude{{ end }}"
}
```

Combine checks with `or`, e.g. for Antigravity: `{{ if or (glob \".agents\") (glob \".agent\") }}`.

Repeat the segment with `\ue012` for Kiro, `\ue011` for Antigravity, or `\uec1e` (`nf-cod-copilot`) for GitHub Copilot. An empty template hides the segment.

A complete theme is in [`examples/friday.omp.json`](examples/friday.omp.json). On the right it shows segments for Claude, Kiro, Antigravity, Grok, Copilot and Codex, and the active AWS profile with `\ue067`, the AWS logo with white lettering. `U+E067` is only in AI Symbols: with the patched `… AI` fonts, change it to `\ue7ad` (`nf-dev-aws`). To try it:

```powershell
oh-my-posh init pwsh --config examples/friday.omp.json | Invoke-Expression
```

### Starship

Starship detects folders natively with a `custom` module:

```toml
[custom.claude]
detect_folders = [".claude"]
symbol = "\ue00b "
format = "[$symbol]($style)"
style = "#cc785c"

[custom.kiro]
detect_folders = [".kiro"]
symbol = "\ue012 "
format = "[$symbol]($style)"
style = "#ff9900"
```

## Adding an icon

Icons, the patched font families and the upstream versions live in [`icons.toml`](icons.toml), the only place to edit. The scripts, CI and the tables in this README read it.

1. Find the glyph name in devicons (`dist/devicons.ttf`).
2. Add an `[[icon]]` with the next free codepoint, which `python icons.py check` prints. Add `color = true` if the brand colors of the SVG should be used in AI Symbols.
3. Run `python icons.py readme` to update the tables, and open a pull request.

If a logo is hard to see on dark backgrounds, add a `[[variant]]` with `recolor = { "#old" = "#new" }`. The colors are replaced in the SVG before the color layers are built, and the same devicons glyph can be reused with different colors (this is how `U+E067`, AWS with white lettering, and `U+E068`, Jupyter with white lettering and moons, are made).

A recolor must reproduce an official version of the logo, not a new one. Add `brand_colors`, the palette of that version, and `brand_ref`, where it comes from:

```toml
recolor = { "#4E4E4E" = "#FFFFFF", "#767677" = "#FFFFFF", "#9E9E9E" = "#FFFFFF", "#616262" = "#FFFFFF" }
brand_colors = ["#FFFFFF", "#F37726"]
brand_ref = "https://raw.githubusercontent.com/jupyter/design/<commit>/logos/.../rectanglelogo-whitetext-orangebody-whitemoons.svg"
```

`verify_brand.py` checks that the recolored SVG uses exactly `brand_colors`, so the brand color is never changed and a half recolor (white text, grey moons) fails. If `brand_ref` is an `.svg` pinned to a commit, it also downloads it and compares the palettes. If the brand does not publish an SVG (AWS), `brand_ref` points to its brand guidelines.

`icons.py` rejects repeated codepoints or glyph names, codepoints outside `U+E00B–E09F`, missing fields, a `recolor` without `brand_colors` and `brand_ref`, and a `[[font]]` without `archive`, `family` or `license`, or with a repeated `archive` or `family`.

## CI

| Workflow | When | What it does |
|----------|------|--------------|
| [`build.yml`](.github/workflows/build.yml) | Every push and pull request | Validates `icons.toml` and that the README is up to date, builds every patched family and AI Symbols, runs `verify.py`, `verify_symbols.py`, `verify_brand.py` and OpenType Sanitizer, and attaches the fonts to the run (`NerdFonts-AI` and `AISymbols`) |
| [`upstream.yml`](.github/workflows/upstream.yml) | Mondays, or by hand | If Nerd Fonts or devicons has a new version, updates `icons.toml`, builds, and opens a pull request. If the build fails, the pull request is a draft |
| [`installer.yml`](.github/workflows/installer.yml) | Changes to the install scripts, and every published release | Runs `install.sh` on Linux and macOS (with macOS's bash 3.2) and `install.ps1` on Windows PowerShell 5.1 and PowerShell 7 against the latest release: installs, checks the files, updates, replaces hand-installed copies (and, on Windows, one that is locked), and uninstalls |
| [`release.yml`](.github/workflows/release.yml) | Pushing a `v*` tag | Builds and creates a draft release with one zip per patched family plus AI Symbols |

## Building the fonts yourself

Download the versions in `icons.toml`:

<!-- generated:sources -->

```text
CaskaydiaCove Nerd Font v3.5.1  https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/CascadiaCode.tar.xz
JetBrainsMono Nerd Font v3.5.1  https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz
FiraCode Nerd Font v3.5.1       https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/FiraCode.tar.xz
MesloLG Nerd Font v3.5.1        https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/Meslo.tar.xz
Hack Nerd Font v3.5.1           https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/Hack.tar.xz
devicons v2.4.0                 https://registry.npmjs.org/devicons/-/devicons-2.4.0.tgz
```

<!-- /generated:sources -->

```powershell
pip install -r requirements.txt

# Once per family: <folder-with-ttf> is the extracted .tar.xz, <Family> the family in icons.toml
python patch_all.py <folder-with-ttf> --devicons <devicons\package\dist\devicons.ttf> -o Patched\<Family>
python verify.py <folder-with-ttf> Patched\<Family>

# AI Symbols and the preview use CaskaydiaCove (<cascadia-folder> is the extracted CascadiaCode.tar.xz)
python build_symbols.py --devicons-pkg <devicons\package> --reference <cascadia-folder>\CaskaydiaCoveNerdFont-Regular.ttf -o Symbols
python verify_symbols.py Symbols
python verify_brand.py --devicons-pkg <devicons\package>

python preview.py --nerd-font <cascadia-folder>\CaskaydiaCoveNerdFont-Regular.ttf --patched Patched\CaskaydiaCove\CaskaydiaCoveNerdFont-Regular-AI.ttf --symbols Symbols\AISymbols-Regular.ttf
```

`preview.py` regenerates `preview.png`, the image at the top of this README, from `icons.toml` and the built fonts.

AI Symbols needs the whole devicons package (`dist/devicons.ttf` and `dist/sprite-symbol.svg`).

`patch_all.py`:

- Scales each icon by the devicons em (like Nerd Fonts' `font-patcher`), so icons keep their relative sizes. Glyphs that overflow the em are shrunk to fit.
- **Mono**: fits the icon in one cell, centered, with a one-cell advance, so the font stays monospaced.
- **NF**: UPM-sized icon, one-cell advance, overflowing to the right like `nf-cod-*`.
- **Propo**: UPM-sized icon, with an advance equal to the icon width.
- Centers icons vertically on `(sTypoAscender + sTypoDescender) / 2`.
- Adds the glyphs to every Unicode `cmap` subtable (formats 4 and 12).
- Renames the family to `… AI` (e.g. `CaskaydiaCove NFM AI SemiBold`) and the PostScript name to `…AI-Style`, and appends a note to the version string. If the legacy family name (nameID 1) of any weight would exceed the 31-character limit older apps use, the whole family uses Nerd Fonts' short form there (`Nerd Font Mono` → `NFM`), keeping the full name as the typographic family (nameID 16). If a weight still does not fit, it is abbreviated with entries from the tables of Nerd Fonts' `font-patcher` (`ExtraLight` → `ExtLt`); this is not `font-patcher`'s own algorithm, so the result can differ from what it would produce.
- Refuses to patch a font that already has glyphs in `U+E00B–E09F`, for example a font that was already patched, or a future Nerd Fonts release that started using the range.

`build_symbols.py` builds both AI Symbols families with the same geometry as `patch_all.py` (shared `icon_transform`), reading the vertical metrics and cell width from the `--reference` font. `verify_symbols.py` checks codepoints, advances, the cell and vertical boxes, and that every COLR layer exists, stays inside its icon, and uses a valid palette index.

`verify.py` compares each output font with its source and checks codepoints, advances, the cell box, vertical centering, a duplicate-free glyph order, unchanged original metrics, names (the family must be one of the `subfamilies` in `icons.toml` plus ` AI`, and all the weights of a family must use the same legacy family), and that the Nerd Fonts icons of the color variants still exist. The release fonts also pass [OpenType Sanitizer](https://github.com/khaledhosny/ots-python) (`python -m ots`).

## Licenses

- **Fonts**: each patched family keeps the license of its original font, and its zip includes that license file:
  - CaskaydiaCove (Cascadia Code, © Microsoft, Reserved Font Name *Cascadia Code*; see [`OFL.txt`](OFL.txt)), JetBrainsMono (© The JetBrains Mono Project Authors) and FiraCode (© The Fira Code Project Authors): SIL Open Font License 1.1. These modified versions must remain under the OFL.
  - MesloLG: Apache License 2.0.
  - Hack: MIT License (© Source Foundry Authors), plus the Bitstream Vera License for the Bitstream Vera Sans Mono glyphs it derives from (Reserved Font Names *Bitstream* and *Vera*).
  - The icons that Nerd Fonts adds to every font come from several projects under their own licenses: see the Nerd Fonts [LICENSE](https://github.com/ryanoasis/nerd-fonts/blob/master/LICENSE) and its [license audit](https://github.com/ryanoasis/nerd-fonts/blob/-/license-audit.md).
  - This is a summary, not legal advice: the license file in each zip is what applies.
- **Icons**: from [devicons](https://github.com/vorillaz/devicons) (MIT). The logos are trademarks of their respective owners and are included only to identify those tools.
- **AI Symbols**: built only from devicons glyphs and SVGs (MIT).
- **Scripts** (`icons.py`, `patch_all.py`, `verify.py`, `build_symbols.py`, `verify_symbols.py`, `verify_brand.py`, `preview.py`, `install.sh`, `install.ps1`): GNU GPL v3 — see [`LICENSE`](LICENSE).
