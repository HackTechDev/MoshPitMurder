#!/usr/bin/env bash
# Exporte le jeu pour Linux x86_64, dans build/linux/ : un exécutable et le dossier bands/.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/export_common.sh"

parse_export_args "$@"
output="$PROJECT_DIR/build/linux/MoshPitMurder.x86_64"

# Retire l'ancien export pour ne pas le confondre avec le nouveau en cas d'échec.
rm -f "$output"
run_export "Linux" "$output"
add_bands "$(dirname "$output")"

echo "Terminé : $output ($(du -h "$output" | cut -f1))"
