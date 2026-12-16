#!/usr/bin/env bash
# Destruye la infraestructura de TODOS los temas.
# Nunca toca las carpetas 00-* (bootstrap: bucket del state y budget).
# Uso: ./scripts/destroy-all.sh
set -euo pipefail

# Ubicarse en la raíz del repo, sin importar desde dónde se ejecute
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# 1) Buscar carpetas de temas con archivos .tf (excepto 00-*)
shopt -s nullglob
TARGETS=()
for dir in [0-9][0-9]-*/; do
  dir="${dir%/}"
  [[ "$dir" == 00-* ]] && continue                 # proteger bootstrap
  compgen -G "$dir/*.tf" >/dev/null || continue    # saltar si no hay .tf
  TARGETS+=("$dir")
done

if [[ ${#TARGETS[@]} -eq 0 ]]; then
  echo "✅ No hay temas con infraestructura para destruir."
  exit 0
fi

# 2) Mostrar la lista y pedir confirmación
echo "Se va a ejecutar 'terraform destroy' en:"
printf '  - %s\n' "${TARGETS[@]}"
echo "🔒 00-bootstrap (bucket del state y budget) NO se toca."
read -r -p "Escribe DESTRUIR para confirmar: " CONFIRM
if [[ "$CONFIRM" != "DESTRUIR" ]]; then
  echo "Cancelado. No se destruyó nada."
  exit 1
fi

# 3) Destruir cada tema; si uno falla, seguir con los demás
FAILED=()
for dir in "${TARGETS[@]}"; do
  echo ""
  echo "=== 💣 Destruyendo $dir ==="
  if terraform -chdir="$dir" init -input=false >/dev/null \
     && terraform -chdir="$dir" destroy -auto-approve -input=false; then
    echo "✅ $dir destruido"
  else
    echo "❌ Falló $dir"
    FAILED+=("$dir")
  fi
done

# 4) Resumen final
echo ""
if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo "⚠️  Fallaron: ${FAILED[*]}. Revísalos a mano y vuelve a correr el script."
  exit 1
fi
echo "🎉 Todos los temas fueron destruidos."