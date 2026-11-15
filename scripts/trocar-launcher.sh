#!/usr/bin/env bash
# Troca o launcher padrão (tela inicial) entre os instalados.
# Uso: TV_IP=... ./scripts/trocar-launcher.sh [ltv|plume|arc|vibe]
#   Sem argumento, mostra qual está em uso e os disponíveis.
source "$(dirname "$0")/comum.sh"

declare -A LAUNCHERS=(
  [ltv]=com.leanbitlab.ltvL/.MainActivity
  [plume]=dev.plume/.MainActivity
  [arc]=com.omeda.arc/.MainActivity
  [vibe]=com.maydings.vibelauncher/.MainActivity
)

if [ -z "${1:-}" ]; then
  echo "Em uso: $(tv cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -1 | tr -d '\r')"
  echo "Disponíveis: ${!LAUNCHERS[*]}"
  exit 0
fi

ALVO="${LAUNCHERS[$1]:-}"
[ -n "$ALVO" ] || { echo "Launcher desconhecido: $1 (use: ${!LAUNCHERS[*]})" >&2; exit 1; }

tv cmd package set-home-activity --user 0 "$ALVO"
tv input keyevent KEYCODE_HOME
echo "Launcher padrão: $ALVO"
