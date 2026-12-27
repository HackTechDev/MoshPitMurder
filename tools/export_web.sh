#!/usr/bin/env bash
# Exporte le jeu pour navigateur dans build/web/.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/export_common.sh"

parse_export_args "$@"
output_dir="$PROJECT_DIR/build/web"

# Retire l'ancien export pour ne pas le confondre avec le nouveau en cas d'échec.
rm -f "$output_dir"/index.*
run_export "Web" "$output_dir/index.html"
for ext in js wasm pck; do
	[[ -s "$output_dir/index.$ext" ]] || fail "fichier manquant : index.$ext"
done

echo "Terminé : $output_dir ($(du -sh "$output_dir" | cut -f1))"
echo "Un navigateur ne peut pas ouvrir index.html directement. Pour tester :"
echo "  python3 -m http.server 8000 --bind 127.0.0.1 --directory \"$output_dir\""
echo "  puis ouvrir http://localhost:8000"
