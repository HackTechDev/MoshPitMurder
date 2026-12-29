#!/usr/bin/env bash
# Met à jour le site web du jeu : versions web, Linux et Windows, empreintes et tailles affichées.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/export_common.sh"

usage() {
	cat <<'AIDE'
Usage : tools/build_website.sh [--no-export] [--serve [port]] [--help]

  --no-export      reprend les exports déjà présents dans build/
  --serve [port]   sert ensuite le site en local (port 8000 par défaut)

Le site est cherché dans la variable MOSHPIT_WEBSITE, sinon dans
../MoshPitMurder_website à côté du projet.

Remplace dans le site jeu/ et les archives de telechargements/, refait SHA256SUMS et corrige
les tailles dans index.html. Les textes et les images ne changent pas, et rien n'est mis
en ligne.
AIDE
}

# Taille en Mo (millions d'octets), arrondie.
megabytes() {
	echo "$((($1 + 500000) / 1000000))"
}

# Dossier contenu dans une archive : l'exécutable $1 et ses chansons, côte à côte.
prepare_folder() {
	local bands
	bands="$(dirname "$1")/bands"
	rm -rf -- "${work:?}/MoshPitMurder"
	mkdir "$work/MoshPitMurder"
	cp -- "$1" "$work/MoshPitMurder/"
	if [[ -d "$bands" ]]; then
		cp -r -- "$bands" "$work/MoshPitMurder/"
	fi
}

export_game=1
serve=""
port=8000
while (($#)); do
	case "$1" in
		--no-export) export_game="" ;;
		--serve)
			serve=1
			if [[ "${2:-}" =~ ^[0-9]+$ ]]; then
				port="$2"
				shift
			fi
			;;
		-h | --help) usage; exit 0 ;;
		*) usage >&2; fail "option inconnue « $1 »" ;;
	esac
	shift
done

site="${MOSHPIT_WEBSITE:-$PROJECT_DIR/../MoshPitMurder_website}"
web="$PROJECT_DIR/build/web"
linux="$PROJECT_DIR/build/linux/MoshPitMurder.x86_64"
windows="$PROJECT_DIR/build/windows/MoshPitMurder.exe"
archive="MoshPitMurder-linux-x86_64.tar.gz"
windows_archive="MoshPitMurder-windows-x86_64.zip"

command -v zip >/dev/null || fail "commande « zip » introuvable"
# Le site est vérifié avant l'export, qui est long.
[[ -f "$site/index.html" ]] || fail "site introuvable : $site (définir MOSHPIT_WEBSITE)"
site="$(cd "$site" && pwd)"
page="$site/index.html"
# Sans ces repères, la page garderait en silence d'anciennes tailles.
for pattern in "telechargements/$archive" "telechargements/$windows_archive" \
	'data-taille="web">' 'data-taille="linux">' 'data-taille="windows">'; do
	grep -qF -- "$pattern" "$page" || fail "repère absent de $page : $pattern"
done

if [[ -n "$export_game" ]]; then
	"$PROJECT_DIR/tools/export_web.sh"
	"$PROJECT_DIR/tools/export_linux.sh"
	"$PROJECT_DIR/tools/export_windows.sh"
fi
for file in "$web"/index.{html,js,wasm,pck} "$linux" "$windows"; do
	[[ -s "$file" ]] || fail "export absent : $file (relancer sans --no-export)"
done

# Tout est préparé à part : un échec laisse l'ancienne version du site intacte.
work="$(mktemp -d "$site/.maj.XXXXXX")"
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/jeu"
cp -- "$web"/index.* "$work/jeu/"
prepare_folder "$linux"
tar -czf "$work/$archive" --owner=0 --group=0 -C "$work" MoshPitMurder
prepare_folder "$windows"
(cd "$work" && zip -qrX "$windows_archive" MoshPitMurder)
(cd "$work" && sha256sum "$archive" "$windows_archive" >SHA256SUMS)
web_size="$(megabytes "$(cat -- "$web"/index.{wasm,pck,js} | wc -c)")"
linux_size="$(megabytes "$(stat -c %s -- "$work/$archive")")"
windows_size="$(megabytes "$(stat -c %s -- "$work/$windows_archive")")"
sed -E \
	-e "s/(data-taille=\"web\">)[^<]*/\1$web_size/g" \
	-e "s/(data-taille=\"linux\">)[^<]*/\1$linux_size/g" \
	-e "s/(data-taille=\"windows\">)[^<]*/\1$windows_size/g" \
	"$page" >"$work/index.html"

mkdir -p "$site/telechargements"
rm -rf -- "${site:?}/jeu"
mv -- "$work/jeu" "$site/jeu"
mv -f -- "$work/$archive" "$work/$windows_archive" "$work/SHA256SUMS" "$site/telechargements/"
# Copie dans le fichier d'origine, pour garder ses droits.
cat -- "$work/index.html" >"$page"
rm -rf -- "$work"

echo "Site mis à jour : $site"
echo "  Web : $web_size Mo ; Linux : $linux_size Mo ; Windows : $windows_size Mo"

if [[ -n "$serve" ]]; then
	echo "Site disponible sur http://localhost:$port (Ctrl+C pour arrêter)"
	exec python3 -m http.server "$port" --bind 127.0.0.1 --directory "$site"
fi
echo "Pour l'essayer : tools/build_website.sh --no-export --serve"
