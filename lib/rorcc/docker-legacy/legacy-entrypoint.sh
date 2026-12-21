#!/usr/bin/env bash
# Corre DENTRO del contenedor web. Instala el Bundler que pide Gemfile.lock,
# ejecuta bundle install si hace falta y luego corre el comando pedido.
set -euo pipefail
cd /app

if [[ -f Gemfile ]]; then
  bundler_version=""
  if [[ -f Gemfile.lock ]]; then
    bundler_version="$(awk '/^BUNDLED WITH/{getline; gsub(/ /,""); print; exit}' Gemfile.lock)"
  fi
  if [[ -n "$bundler_version" ]]; then
    if ! gem list -i bundler -v "$bundler_version" >/dev/null 2>&1; then
      echo "==> Instalando bundler $bundler_version (según Gemfile.lock)..."
      gem install bundler -v "$bundler_version" --no-document \
        || gem install bundler -v "$bundler_version" --no-document --force
    fi
    B=(bundler "_${bundler_version}_")
  else
    B=(bundle)
  fi

  if [[ "${RORCC_LEGACY_SKIP_BUNDLE:-0}" != "1" ]]; then
    if ! "${B[@]}" check >/dev/null 2>&1; then
      echo "==> bundle install..."
      "${B[@]}" install
    fi
  fi
  export RORCC_LEGACY_BUNDLER="${B[*]}"
fi

# Devuelve al usuario del host los archivos que el contenedor (root) haya creado
# dentro de la app: logs, tmp, Gemfile.lock, etc.
restore_owner() {
  if [[ -n "${HOST_UID:-}" && -n "${HOST_GID:-}" ]]; then
    find /app -xdev \( ! -uid "$HOST_UID" -o ! -gid "$HOST_GID" \) -exec chown "$HOST_UID:$HOST_GID" {} + 2>/dev/null || true
  fi
}
trap restore_owner EXIT

exec "$@"
