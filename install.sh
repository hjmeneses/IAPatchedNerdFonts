#!/usr/bin/env bash
# Instala las fuentes parcheadas (Nerd Font AI) o AI Symbols desde las GitHub Releases
# de este repo, en Linux y macOS. En Windows se usa install.ps1.
#
#   curl -fsSL https://raw.githubusercontent.com/hjmeneses/IAPatchedNerdFonts/main/install.sh | bash
#   curl -fsSL .../install.sh | bash -s -- -i Hack,AISymbols -v mono
#
# Compatible con bash 3.2 (el de macOS): nada de arrays asociativos, mapfile ni ${var,,}.

set -euo pipefail

REPO="${NFAI_REPO:-hjmeneses/IAPatchedNerdFonts}"
API="https://api.github.com/repos/$REPO"
SYMBOLS="AISymbols"

ACTION=""        # install | uninstall | update | list | installed | menu
TARGETS=""       # nombres separados por espacios
VARIANT="all"    # all | nf | mono | propo
TAG=""           # vacío = última release
GLOBAL=0
QUIET=0

usage() {
	cat <<EOF
Install Nerd Fonts AI (patched fonts) or AI Symbols from $REPO releases.

Usage: install.sh [options]

With no options, an interactive menu opens.

  -i NAMES    Install fonts (comma-separated, e.g. Hack,FiraCode,AISymbols)
  -u NAMES    Uninstall fonts
  -U          Update every installed font to the latest release
  -l          List the fonts available in the release
  -L          List installed fonts
  -v VARIANT  Patched font variant: all (default), nf, mono or propo
  -t TAG      Use this release (e.g. v3.4) instead of the latest
  -g          Install for all users (needs sudo)
  -q          Quiet
  -h          Show this help

Names are case-insensitive. "AISymbols" (or "symbols") is the icon-only fallback font.
EOF
}

die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }
info() { [ "$QUIET" = 1 ] || printf '%s\n' "$*"; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

set_action() {
	[ -z "$ACTION" ] || [ "$ACTION" = "$1" ] || die "use only one of -i, -u, -U, -l, -L"
	ACTION=$1
}

while getopts ":i:u:UlLv:t:gqh" opt; do
	case $opt in
		i) set_action install; TARGETS="$TARGETS $(printf '%s' "$OPTARG" | tr ',' ' ')" ;;
		u) set_action uninstall; TARGETS="$TARGETS $(printf '%s' "$OPTARG" | tr ',' ' ')" ;;
		U) set_action update ;;
		l) set_action list ;;
		L) set_action installed ;;
		v) VARIANT=$(lower "$OPTARG") ;;
		t) TAG=$OPTARG ;;
		g) GLOBAL=1 ;;
		q) QUIET=1 ;;
		h) usage; exit 0 ;;
		:) die "-$OPTARG needs a value" ;;
		*) die "unknown option -$OPTARG (see -h)" ;;
	esac
done
shift $((OPTIND - 1))
[ $# -eq 0 ] || die "unexpected argument: $1 (names go after -i or -u, comma-separated)"
[ -n "$ACTION" ] || ACTION=menu
case $VARIANT in all | nf | mono | propo) ;; *) die "variant must be all, nf, mono or propo" ;; esac

# --- Plataforma y rutas -------------------------------------------------------------

case "$(uname -s)" in
	Linux)
		if [ "$GLOBAL" = 1 ]; then FONT_DIR=/usr/local/share/fonts; else FONT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"; fi
		;;
	Darwin)
		if [ "$GLOBAL" = 1 ]; then FONT_DIR=/Library/Fonts; else FONT_DIR="$HOME/Library/Fonts"; fi
		;;
	MINGW* | MSYS* | CYGWIN*) die "on Windows, use install.ps1 (see the README)" ;;
	*) die "unsupported system: $(uname -s)" ;;
esac

# Un manifiesto por fuente instalada: la release, la variante y los archivos que copió,
# para poder desinstalar y actualizar sin adivinar qué .ttf son nuestros.
MANIFEST_DIR="$FONT_DIR/.nerd-fonts-ai"

SUDO=""
if [ "$GLOBAL" = 1 ] && [ "$(id -u)" != 0 ]; then
	command -v sudo >/dev/null 2>&1 || die "-g needs root or sudo"
	SUDO=sudo
fi

for cmd in curl unzip; do
	command -v "$cmd" >/dev/null 2>&1 || die "'$cmd' is required"
done

TMP=$(mktemp -d "${TMPDIR:-/tmp}/nerd-fonts-ai.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

# El menú lee de la terminal aunque el script llegue por `curl | bash`.
ask() {
	local answer
	printf '%s' "$1" >/dev/tty
	IFS= read -r answer </dev/tty || answer=""
	printf '%s' "$answer"
}

# --- Release -----------------------------------------------------------------------

RELEASE_TAG=""
ASSETS=""   # una URL de .zip por línea
NAMES=""    # un nombre por línea, en el orden de la release

curl_api() {
	if [ -n "${GITHUB_TOKEN:-}" ]; then
		curl -fsSL -H "Accept: application/vnd.github+json" -H "Authorization: Bearer $GITHUB_TOKEN" "$1"
	else
		curl -fsSL -H "Accept: application/vnd.github+json" "$1"
	fi
}

name_of_asset() {
	local base=${1##*/}
	case $base in
		"$SYMBOLS"-*.zip) printf '%s\n' "$SYMBOLS" ;;
		*-NerdFont-AI-*.zip) printf '%s\n' "${base%%-NerdFont-AI-*}" ;;
	esac
}

fetch_release() {
	[ -z "$RELEASE_TAG" ] || return 0
	local url json
	if [ -n "$TAG" ]; then url="$API/releases/tags/$TAG"; else url="$API/releases/latest"; fi
	json=$(curl_api "$url") || die "could not read the release from $url"
	RELEASE_TAG=$(printf '%s' "$json" | grep -o '"tag_name": *"[^"]*"' | head -n 1 | sed 's/.*"\([^"]*\)"$/\1/')
	ASSETS=$(printf '%s' "$json" | grep -o '"browser_download_url": *"[^"]*\.zip"' | sed 's/.*"\([^"]*\)"$/\1/')
	[ -n "$RELEASE_TAG" ] && [ -n "$ASSETS" ] || die "release ${TAG:-latest} has no font zips"
	local a
	NAMES=$(printf '%s\n' "$ASSETS" | while IFS= read -r a; do name_of_asset "$a"; done)
}

url_of() {
	local a
	printf '%s\n' "$ASSETS" | while IFS= read -r a; do
		if [ "$(name_of_asset "$a")" = "$1" ]; then printf '%s\n' "$a"; break; fi
	done
}

# Nombre como lo escribió el usuario -> nombre de la release (sin distinguir mayúsculas).
resolve() {
	local want n
	want=$(lower "$1")
	case $want in symbols | ai-symbols | ai_symbols) want=$(lower "$SYMBOLS") ;; esac
	while IFS= read -r n; do
		if [ "$(lower "$n")" = "$want" ]; then printf '%s\n' "$n"; return 0; fi
	done <<EOF
$NAMES
EOF
	return 1
}

patched_names() { printf '%s\n' "$NAMES" | grep -vx "$SYMBOLS" || true; }

# --- Manifiestos ---------------------------------------------------------------------

manifest() { printf '%s/%s' "$MANIFEST_DIR" "$1"; }
manifest_get() { sed -n "s/^$2=//p" "$(manifest "$1")" | head -n 1; }
manifest_files() { grep -v '=' "$(manifest "$1")" || true; }
installed_names() { if [ -d "$MANIFEST_DIR" ]; then ls "$MANIFEST_DIR"; fi; }
owned_files() { local n; for n in $(installed_names); do manifest_files "$n"; done; }
write_manifest() { # $1 = nombre, $2 = tag, $3 = variante, $4 = archivos (uno por línea)
	{ printf 'tag=%s\nvariant=%s\n' "$2" "$3"; printf '%s' "$4"; } | $SUDO tee "$(manifest "$1")" >/dev/null
}

# Copias de los mismos estilos que no son de este script (instaladas a mano, quizá en una
# subcarpeta): mismo prefijo (familia y variante, p. ej. HackNerdFontMono-) y la marca -AI;
# AI Symbols no la lleva. Así no se toca la Nerd Font original (HackNerdFontMono-Bold.ttf).
# $1 = .ttf nuevos (uno por línea). Imprime rutas completas.
find_strays() {
	local stems owned f base stem
	[ -d "$FONT_DIR" ] || return 0
	stems=$(printf '%s' "$1" | sed -n 's/-.*//p' | sort -u)
	owned=$(owned_files)
	find "$FONT_DIR" -path "$MANIFEST_DIR" -prune -o -type f \( -name '*.ttf' -o -name '*.otf' \) -print |
		while IFS= read -r f; do
			base=${f##*/}
			if [ "${f%/*}" = "$FONT_DIR" ]; then
				case "
$owned
" in *"
$base
"*) continue ;; esac
			fi
			for stem in $stems; do
				case $base in "$stem"-*) ;; *) continue ;; esac
				case $stem in "$SYMBOLS"*) ;; *) case $base in *-AI*) ;; *) continue ;; esac ;; esac
				printf '%s\n' "$f"
				break
			done
		done
}

# --- Instalar / desinstalar ----------------------------------------------------------

wants_file() { # $1 = basename del .ttf, $2 = variante
	local kind=nf
	case $1 in
		*NerdFontMono-* | "$SYMBOLS"Mono-*) kind=mono ;;
		*NerdFontPropo-*) kind=propo ;;
	esac
	[ "$2" = all ] || [ "$2" = "$kind" ]
}

remove_files() {
	local f
	manifest_files "$1" | while IFS= read -r f; do
		if [ -n "$f" ]; then $SUDO rm -f "$FONT_DIR/$f"; fi
	done
	$SUDO rm -f "$(manifest "$1")"
}

install_one() { # $1 = nombre de la release, $2 = variante
	local name=$1 variant=$2 url zip dir f list="" strays
	# AI Symbols es pequeño: siempre se instalan sus dos familias.
	if [ "$name" = "$SYMBOLS" ]; then variant=all; fi
	url=$(url_of "$name")
	zip="$TMP/${url##*/}"
	dir="$TMP/$name"
	info "Downloading ${url##*/}..."
	if [ "$QUIET" = 1 ]; then curl -fsSL -o "$zip" "$url"; else curl -fL --progress-bar -o "$zip" "$url"; fi
	mkdir -p "$dir"
	unzip -qo "$zip" '*.ttf' -d "$dir"
	for f in "$dir"/*.ttf; do
		if wants_file "${f##*/}" "$variant"; then
			list="$list${f##*/}
"
		fi
	done
	[ -n "$list" ] || die "$name has no fonts for variant '$variant'"

	if [ -f "$(manifest "$name")" ]; then remove_files "$name"; fi
	strays=$(find_strays "$list")
	if [ -n "$strays" ]; then
		info "Replacing copies of $name installed without this script:"
		printf '%s\n' "$strays" | while IFS= read -r f; do
			info "  $f"
			$SUDO rm -f "$f"
		done
	fi
	$SUDO mkdir -p "$FONT_DIR" "$MANIFEST_DIR"
	# El manifiesto va antes de copiar: si algo falla a la mitad, -u y -U encuentran lo
	# copiado, y el tag 'incomplete' hace que -U lo reinstale.
	write_manifest "$name" incomplete "$variant" "$list"
	printf '%s' "$list" | while IFS= read -r f; do
		if [ -n "$f" ]; then
			$SUDO cp "$dir/$f" "$FONT_DIR/$f"
			$SUDO chmod 644 "$FONT_DIR/$f"
		fi
	done
	write_manifest "$name" "$RELEASE_TAG" "$variant" "$list"
	rm -rf "$dir" "$zip"
	info "Installed $name $RELEASE_TAG ($(printf '%s' "$list" | grep -c .) fonts) in $FONT_DIR"
}

refresh_cache() {
	if [ "$(uname -s)" = Linux ] && command -v fc-cache >/dev/null 2>&1; then
		info "Updating the font cache..."
		$SUDO fc-cache -f "$FONT_DIR" >/dev/null 2>&1 || true
	fi
}

hints() { # $@ = nombres instalados
	local n has_patched=0 has_symbols=0
	for n in "$@"; do
		if [ "$n" = "$SYMBOLS" ]; then has_symbols=1; else has_patched=1; fi
	done
	if [ "$QUIET" = 1 ]; then return 0; fi
	echo
	if [ "$has_patched" = 1 ]; then echo "Patched fonts install as '<Family> Nerd Font AI' (e.g. 'Hack Nerd Font Mono AI'). Restart your terminal and pick it."; fi
	if [ "$has_symbols" = 1 ]; then echo "AI Symbols is a fallback font: list it after an unpatched Nerd Font, e.g. font-family: 'JetBrainsMono Nerd Font', 'AI Symbols' (use 'AI Symbols Mono' after an NFM font)."; fi
	return 0
}

do_install() { # $1 = variante, resto = nombres ya resueltos
	local variant=$1 n
	shift
	[ $# -gt 0 ] || die "nothing to install"
	for n in "$@"; do install_one "$n" "$variant"; done
	refresh_cache
	hints "$@"
}

do_uninstall() {
	local n
	[ $# -gt 0 ] || die "nothing to uninstall"
	for n in "$@"; do
		[ -f "$(manifest "$n")" ] || { info "$n is not installed (in $FONT_DIR)"; continue; }
		remove_files "$n"
		info "Uninstalled $n"
	done
	$SUDO rmdir "$MANIFEST_DIR" 2>/dev/null || true
	refresh_cache
}

do_update() {
	local n current updated=0
	[ -n "$(installed_names)" ] || { info "No fonts installed in $FONT_DIR"; return 0; }
	fetch_release
	for n in $(installed_names); do
		current=$(manifest_get "$n" tag)
		if ! resolve "$n" >/dev/null; then
			info "$n is not in $RELEASE_TAG, skipping"
		elif [ "$current" = "$RELEASE_TAG" ]; then
			info "$n is up to date ($current)"
		else
			info "$n: $current -> $RELEASE_TAG"
			install_one "$n" "$(manifest_get "$n" variant)"
			updated=1
		fi
	done
	[ "$updated" = 0 ] || refresh_cache
}

do_list() {
	local n mark
	fetch_release
	echo "Release $RELEASE_TAG:"
	while IFS= read -r n; do
		mark=""
		if [ -f "$(manifest "$n")" ]; then mark="  [installed $(manifest_get "$n" tag), $(manifest_get "$n" variant)]"; fi
		if [ "$n" = "$SYMBOLS" ]; then echo "  $n (icons only, color)$mark"; else echo "  $n$mark"; fi
	done <<EOF
$NAMES
EOF
}

do_installed() {
	local n
	[ -n "$(installed_names)" ] || { echo "No fonts installed in $FONT_DIR"; return 0; }
	echo "Installed in $FONT_DIR:"
	for n in $(installed_names); do
		echo "  $n $(manifest_get "$n" tag) ($(manifest_get "$n" variant))"
	done
}

resolve_all() { # nombres del usuario -> nombres de la release, en $RESOLVED
	local t r
	RESOLVED=""
	for t in "$@"; do
		r=$(resolve "$t") || die "'$t' is not in release $RELEASE_TAG (see -l)"
		RESOLVED="$RESOLVED $r"
	done
}

# --- Menú ---------------------------------------------------------------------------

pick_from() { # $1 = lista (una por línea), $2 = texto; deja la selección en $PICKED
	local list=$1 i=0 n answer
	PICKED=""
	while IFS= read -r n; do
		i=$((i + 1))
		printf '  %d) %s\n' "$i" "$n" >/dev/tty
	done <<EOF
$list
EOF
	answer=$(ask "$2 (numbers separated by spaces, a = all): ")
	if [ "$answer" = a ]; then answer=$(seq 1 "$i" | tr '\n' ' '); fi
	for n in $answer; do
		case $n in '' | *[!0-9]*) die "invalid choice: $n" ;; esac
		[ "$n" -ge 1 ] && [ "$n" -le "$i" ] || die "invalid choice: $n"
		PICKED="$PICKED $(printf '%s\n' "$list" | sed -n "${n}p")"
	done
	[ -n "$PICKED" ] || die "nothing selected"
}

pick_variant() {
	cat >/dev/tty <<EOF

Which variant?
  1) All (NF, Mono and Propo)
  2) NF     - most terminals, icons overflow to ~1.6 cells
  3) Mono   - strict monospace, icons fit in one cell
  4) Propo  - proportional, for GUI and presentations
EOF
	case $(ask "Variant [1]: ") in
		'' | 1) VARIANT=all ;;
		2) VARIANT=nf ;;
		3) VARIANT=mono ;;
		4) VARIANT=propo ;;
		*) die "invalid choice" ;;
	esac
}

menu() {
	{ : </dev/tty; } 2>/dev/null || die "no terminal for the menu; use -i, -u, -U, -l or -L (see -h)"
	fetch_release
	cat >/dev/tty <<EOF
Nerd Fonts AI $RELEASE_TAG  ($FONT_DIR)

What do you want to install?
  1) Patched fonts  - Nerd Font + AI icons, monochrome
  2) AI Symbols     - only the AI icons, in color, as a fallback for any font
  3) Both
  4) Uninstall
  5) Update installed fonts
  q) Quit
EOF
	case $(ask "Choice: ") in
		1)
			echo >/dev/tty
			pick_from "$(patched_names)" "Fonts"
			pick_variant
			# shellcheck disable=SC2086
			do_install "$VARIANT" $PICKED
			;;
		2) do_install all "$SYMBOLS" ;;
		3)
			echo >/dev/tty
			pick_from "$(patched_names)" "Fonts"
			pick_variant
			# shellcheck disable=SC2086
			do_install "$VARIANT" $PICKED "$SYMBOLS"
			;;
		4)
			[ -n "$(installed_names)" ] || { echo "No fonts installed in $FONT_DIR"; return 0; }
			echo >/dev/tty
			pick_from "$(installed_names)" "Uninstall"
			# shellcheck disable=SC2086
			do_uninstall $PICKED
			;;
		5) do_update ;;
		q | Q | '') ;;
		*) die "invalid choice" ;;
	esac
}

# --- Main ---------------------------------------------------------------------------

case $ACTION in
	menu) menu ;;
	list) do_list ;;
	installed) do_installed ;;
	update) do_update ;;
	install)
		fetch_release
		# shellcheck disable=SC2086
		resolve_all $TARGETS
		# shellcheck disable=SC2086
		do_install "$VARIANT" $RESOLVED
		;;
	uninstall)
		# Se desinstala por el nombre del manifiesto, sin consultar la release.
		names=""
		for t in $TARGETS; do
			found=""
			for n in $(installed_names); do
				if [ "$(lower "$n")" = "$(lower "$t")" ]; then found=$n; fi
				case $(lower "$t") in symbols | ai-symbols | ai_symbols) if [ "$n" = "$SYMBOLS" ]; then found=$n; fi ;; esac
			done
			if [ -n "$found" ]; then names="$names $found"; else info "$t is not installed (in $FONT_DIR)"; fi
		done
		# shellcheck disable=SC2086
		[ -z "$names" ] || do_uninstall $names
		;;
esac
