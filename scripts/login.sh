#!/usr/bin/env bash
# Inicia sesión en AWS solo si hace falta y verifica identidad y región.
# Uso: ./scripts/login.sh
set -euo pipefail

EXPECTED_REGION="us-east-2"

# 1) ¿La sesión sigue activa? Si no, iniciar login
if aws sts get-caller-identity >/dev/null 2>&1; then
  echo "✅ Ya tienes una sesión activa en AWS."
else
  echo "🔐 Sesión expirada o inexistente. Iniciando aws login..."
  aws login --remote
fi

# 2) Verificar que la región sea la correcta
REGION="$(aws configure get region || true)"
if [[ "$REGION" != "$EXPECTED_REGION" ]]; then
  echo "⚠️  Región configurada: '${REGION}'. Cambiando a ${EXPECTED_REGION}..."
  aws configure set region "$EXPECTED_REGION"
fi

# 3) Mostrar con quién y dónde estás trabajando
echo "👤 Identidad actual:"
aws sts get-caller-identity --query '{Cuenta:Account, Arn:Arn}' --output table
echo "🌎 Región: $(aws configure get region)"