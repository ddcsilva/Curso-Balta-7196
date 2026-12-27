#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
dotnet build api/Todo.sln
dotnet test api/Todo.sln --no-build
(cd web && npm ci --no-fund --no-audit && npm test -- --watch=false && npm run build)
(cd mobile && flutter pub get && flutter analyze && flutter test && flutter build web --no-web-resources-cdn)
