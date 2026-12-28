# Fonctions communes aux scripts d'export. À inclure avec « source », pas à lancer.

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Surchargeable : GODOT_BIN=/autre/godot tools/export_linux.sh
GODOT_BIN="${GODOT_BIN:-/home/util01/JEUX/GODOT/Godot_v4.7.2-stable_linux.x86_64}"

fail() {
	echo "Erreur : $*" >&2
	exit 1
}

# Lit les options, définit EXPORT_MODE et vérifie que Godot est disponible.
parse_export_args() {
	EXPORT_MODE="release"
	while (($#)); do
		case "$1" in
			--debug) EXPORT_MODE="debug" ;;
			-h | --help)
				echo "Usage : $(basename "$0") [--debug]"
				echo "  --debug   exporte une version de débogage (release par défaut)"
				exit 0
				;;
			*) fail "option inconnue « $1 » (voir --help)" ;;
		esac
		shift
	done
	# Contrôlé ici, avant que les scripts ne retirent l'ancien export.
	[[ -x "$GODOT_BIN" ]] || fail "Godot introuvable : $GODOT_BIN (définir GODOT_BIN)"
}

# Joint les chansons du projet au jeu exporté, à côté de l'exécutable. $1 : dossier du jeu.
# Tout ce qui est dans bands/ sera distribué avec le jeu.
add_bands() {
	rm -rf -- "${1:?}/bands"
	[[ -s "$PROJECT_DIR/bands/bands.json" ]] || return 0
	mkdir -p "$1/bands"
	(cd "$PROJECT_DIR/bands" && find . -type f ! -path '*/.*' -print0 \
		| xargs -0 cp --parents -t "$1/bands")
	echo "Chansons jointes au jeu :"
	(cd "$1/bands" && find . -type f -printf '  %P\n' | sort)
}

# run_export <préréglage> <fichier de sortie>
run_export() {
	local preset="$1" output="$2" log status=0
	mkdir -p "$(dirname "$output")"
	# Empêche Godot d'importer les fichiers exportés comme des ressources du projet.
	touch "$PROJECT_DIR/build/.gdignore"

	# Godot garde en cache les ressources converties, même quand leur script a changé :
	# on vide ce cache pour ne pas exporter de valeurs périmées.
	rm -rf "$PROJECT_DIR/.godot/exported"

	# Import préalable : sur une copie neuve du projet, le premier passage signale des
	# ressources pas encore importées. Ces erreurs-là sont normales, l'export est contrôlé après.
	"$GODOT_BIN" --headless --path "$PROJECT_DIR" --import >/dev/null 2>&1 || true

	log="$(mktemp)"
	echo "Export « $preset » ($EXPORT_MODE)…"
	"$GODOT_BIN" --headless --path "$PROJECT_DIR" "--export-$EXPORT_MODE" "$preset" "$output" \
		>"$log" 2>&1 || status=$?

	# Godot peut signaler une erreur tout en renvoyant 0 : on contrôle aussi le journal.
	if ((status != 0)) || [[ ! -s "$output" ]] || grep -qE '(^|[^A-Z])(SCRIPT )?ERROR:' "$log"; then
		cat "$log" >&2
		rm -f "$log"
		fail "l'export « $preset » a échoué (code $status)"
	fi
	rm -f "$log"
}
