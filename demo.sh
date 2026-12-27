#!/usr/bin/env bash
# Inicia os três serviços apenas na interface local.
set -euo pipefail
cd "$(dirname "$0")"
for ferramenta in dotnet npm flutter python3; do
  command -v "$ferramenta" >/dev/null || { echo "Instale $ferramenta para continuar." >&2; exit 1; }
done
python3 - <<'PY'
import socket
for port in [5196, 4297, 8098]:
    with socket.socket() as sock:
        if sock.connect_ex(('127.0.0.1', port)) == 0:
            raise SystemExit(f'Porta {port} já está em uso. Confira os serviços em execução.')
PY
if [[ -n "${Firebase__ProjectId:-}" ]]; then
  echo "Use os comandos individuais do README para o modo Firebase." >&2
  exit 1
fi

dotnet build api/Todo.sln
(cd web && npm ci --no-fund --no-audit && npm run build)
(cd mobile && flutter pub get && flutter build web --no-web-resources-cdn)

pids=()
encerrar() {
  for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done
  wait || true
}
trap encerrar EXIT
trap 'exit 130' INT TERM
(
  cd api/Todo.Domain.Api
  export ASPNETCORE_ENVIRONMENT=Development ASPNETCORE_URLS=http://127.0.0.1:5196
  exec dotnet bin/Debug/net10.0/Todo.Domain.Api.dll
) &
pids+=("$!")
python3 -m http.server 4297 --bind 127.0.0.1 --directory web/dist/web/browser &
pids+=("$!")
python3 -m http.server 8098 --bind 127.0.0.1 --directory mobile/build/web &
pids+=("$!")
echo 'Angular em http://127.0.0.1:4297 e Flutter em http://127.0.0.1:8098'
echo 'Use Ctrl+C para encerrar.'
wait -n
