#!/usr/bin/env bash
# Exporte le jeu pour Linux x86_64, en un seul exécutable, dans build/linux/.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/export_common.sh"

parse_export_args "$@"
output="$PROJECT_DIR/build/linux/MoshPitMurder.x86_64"

# Retire l'ancien export pour ne pas le confondre avec le nouveau en cas d'échec.
rm -f "$output"
run_export "Linux" "$output"

echo "Terminé : $output ($(du -h "$output" | cut -f1))"
