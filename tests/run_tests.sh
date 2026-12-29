#!/usr/bin/env bash
# Lance les tests automatiques en parallèle. Code de sortie 1 si l'un d'eux échoue.
set -uo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$TESTS_DIR")"
GODOT_BIN="${GODOT_BIN:-/home/util01/JEUX/GODOT/Godot_v4.7.2-stable_linux.x86_64}"
ALL_TESTS=(audio band bands bodies bot carry close comfort concert cop crowd_life debug_overlay ear fuel hazards hide intro kill levels nooks patrol police pool quit_dialog routes session settings sprites trail tricks ui weapons)
export TEST_OUTPUT="$PROJECT_DIR/build/tests"

usage() {
	echo "Usage : $(basename "$0") [--pack fichier] [--window] [test...]"
	echo "  --pack     teste un export (.pck ou exécutable Linux) au lieu du projet"
	echo "  --window   affiche le jeu et enregistre des captures dans build/tests/"
	echo "Tests : ${ALL_TESTS[*]}"
}

source_args=(--path "$PROJECT_DIR")
display_args=(--headless)
tests=()
while (($#)); do
	case "$1" in
		--pack)
			[[ -f "${2:-}" ]] || { echo "Erreur : fichier absent après --pack" >&2; exit 1; }
			source_args=(--main-pack "$(realpath "$2")")
			shift
			;;
		--window) display_args=(--disable-vsync) ;;
		-h | --help) usage; exit 0 ;;
		-*) usage >&2; exit 1 ;;
		*)
			[[ -f "$TESTS_DIR/$1.gd" ]] || { echo "Erreur : test inconnu « $1 »" >&2; exit 1; }
			tests+=("$1")
			;;
	esac
	shift
done
((${#tests[@]})) || tests=("${ALL_TESTS[@]}")
[[ -x "$GODOT_BIN" ]] || { echo "Erreur : Godot introuvable : $GODOT_BIN" >&2; exit 1; }
mkdir -p "$TEST_OUTPUT"
touch "$PROJECT_DIR/build/.gdignore"

if [[ "${source_args[0]}" == --path ]]; then
	# Au tout premier import, des erreurs de ressources pas encore importées sont normales.
	"$GODOT_BIN" --headless --path "$PROJECT_DIR" --import >/dev/null 2>&1
fi

run_test() {
	local test="$1" speed=(--fixed-fps 60) log="$TEST_OUTPUT/$1.log"
	# La fermeture du jeu se vérifie en temps réel, les autres tests en accéléré.
	[[ "$test" == close ]] && speed=()
	(cd "$TEST_OUTPUT" && timeout 60 "$GODOT_BIN" "${display_args[@]}" "${source_args[@]}" \
		"${speed[@]}" --script "$TESTS_DIR/boot.gd" -- "$test") >"$log" 2>&1
	echo "exit $?" >>"$log"
}

for test in "${tests[@]}"; do
	while (($(jobs -rp | wc -l) >= $(nproc))); do wait -n; done
	run_test "$test" &
done
wait

failed=0
for test in "${tests[@]}"; do
	log="$TEST_OUTPUT/$test.log"
	# « resources still in use » : effet du mode accéléré à la fermeture, vérifié par « close ».
	problems="$(grep -E '^KO|ERROR|^exit [1-9]' "$log" | grep -v 'resources still in use')"
	if [[ -n "$problems" ]]; then
		failed=1
		echo "ÉCHEC $test (voir $log)"
		sed 's/^/    /' <<<"$problems"
	else
		echo "ok    $test : $(grep -c '^OK' "$log") contrôles"
	fi
done
exit "$failed"
