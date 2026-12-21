#!/usr/bin/env bash
# RoR Command Center — levanta una app Rails legacy EXISTENTE dentro de Docker,
# sin compilar Ruby desde fuente.
#
# Uso:
#   legacy-up.sh [opciones] <ruta-app> <acción> [args...]
#
# Acciones:
#   setup     construye la imagen, instala gemas, crea y migra la BD (por defecto)
#   bundle    solo bundle install
#   db        solo crear y migrar la BD (development y test)
#   server    levanta la BD y rails server en segundo plano
#   test      corre las pruebas (por defecto: bundle exec rake; o el comando dado)
#   run       corre un comando dentro del contenedor: run bundle exec rails c
#   shell     abre bash dentro del contenedor
#   logs      muestra logs de la app
#   stop      detiene los contenedores (conserva datos)
#   down      elimina contenedores y red (conserva volúmenes)
#   destroy   elimina contenedores, red y volúmenes (BORRA la BD y las gemas)
#
# Opciones:
#   --ruby <2.4|2.5|2.7>   versión de Ruby (si no, se detecta)
#   --db <postgres|mysql>  servicio de base de datos (si no, se detecta de Gemfile.lock)
#   --port <puerto>        puerto del host para la app (3000)
#   --db-port <puerto>     puerto del host para la BD (5433 / 3307)
#   --db-name <nombre>     prefijo de las bases (nombre del directorio de la app)
#   --project <nombre>     nombre del proyecto compose
#   --keep-db-config       monta el config/database.yml de la app tal cual
#   --no-build             no reconstruye la imagen
#   -h | --help
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPOSE_FILE="$HERE/docker-compose.yml"

die() { echo "ERROR: $*" >&2; exit 1; }
info() { echo "==> $*"; }

usage() { sed -n '2,31p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

DOCKER=(docker)
if ! docker info >/dev/null 2>&1; then
  if sudo -n docker info >/dev/null 2>&1; then DOCKER=(sudo -n docker)
  else die "Docker no responde. Arranca el servicio (p. ej. sudo service docker start) o da acceso al socket."; fi
fi
"${DOCKER[@]}" compose version >/dev/null 2>&1 || die "Se necesita Docker Compose v2 (docker compose)."

RUBY_MINOR=""; DB_SERVICE=""; RAILS_PORT_OPT=""; DB_PORT_OPT=""; DB_NAME_OPT=""; PROJECT_OPT=""
KEEP_DB_CONFIG=0; NO_BUILD=0
POS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --ruby) RUBY_MINOR="${2:-}"; shift 2 ;;
    --db) DB_SERVICE="${2:-}"; shift 2 ;;
    --port) RAILS_PORT_OPT="${2:-}"; shift 2 ;;
    --db-port) DB_PORT_OPT="${2:-}"; shift 2 ;;
    --db-name) DB_NAME_OPT="${2:-}"; shift 2 ;;
    --project) PROJECT_OPT="${2:-}"; shift 2 ;;
    --keep-db-config) KEEP_DB_CONFIG=1; shift ;;
    --no-build) NO_BUILD=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; POS+=("$@"); break ;;
    -*) die "opción desconocida: $1" ;;
    *) POS+=("$1"); shift ;;
  esac
done

[[ ${#POS[@]} -ge 1 ]] || { usage; exit 2; }
APP="$(cd "${POS[0]}" 2>/dev/null && pwd)" || die "no existe el directorio ${POS[0]}"
[[ -f "$APP/Gemfile" ]] || die "$APP no tiene Gemfile; no parece una app Rails"
ACTION="${POS[1]:-setup}"
ARGS=("${POS[@]:2}")

STATE="$APP/tmp/rorcc-docker-legacy"
mkdir -p "$STATE"

# ---------- detección de Ruby ----------
detect_ruby() {
  local v=""
  if [[ -f "$APP/.ruby-version" ]]; then
    v="$(tr -d '[:space:]' < "$APP/.ruby-version")"; v="${v#ruby-}"
  fi
  if [[ -z "$v" && -f "$APP/.tool-versions" ]]; then
    v="$(awk '$1=="ruby"{print $2; exit}' "$APP/.tool-versions")"
  fi
  if [[ -z "$v" ]]; then
    v="$(sed -nE "s/^[[:space:]]*ruby[[:space:]]+['\"](=?[[:space:]]*)?([0-9]+\.[0-9]+(\.[0-9]+)?).*/\2/p" "$APP/Gemfile" | head -n1)"
  fi
  if [[ -z "$v" && -f "$APP/Gemfile.lock" ]]; then
    v="$(awk '/^RUBY VERSION/{getline; gsub(/ruby /,""); gsub(/p[0-9]+.*/,""); gsub(/ /,""); print; exit}' "$APP/Gemfile.lock")"
  fi
  echo "$v"
}

if [[ -z "$RUBY_MINOR" ]]; then
  detected="$(detect_ruby)"
  if [[ -n "$detected" ]]; then
    case "$detected" in
      2.4|2.4.*) RUBY_MINOR=2.4 ;;
      2.5|2.5.*) RUBY_MINOR=2.5 ;;
      2.6|2.6.*|2.7|2.7.*) RUBY_MINOR=2.7 ;;
      *) die "Ruby detectado $detected no tiene plantilla (hay 2.4, 2.5 y 2.7). Indica --ruby." ;;
    esac
    info "Ruby detectado: $detected -> imagen Ruby $RUBY_MINOR"
    [[ "$detected" == 2.6* ]] && echo "AVISO: la app pide Ruby 2.6; se usa la imagen 2.7 (no hay plantilla 2.6)."
  else
    die "no se pudo detectar la versión de Ruby (.ruby-version, Gemfile, Gemfile.lock). Indica --ruby 2.4|2.5|2.7."
  fi
fi
case "$RUBY_MINOR" in 2.4|2.5|2.7) ;; *) die "--ruby debe ser 2.4, 2.5 o 2.7 (recibido: $RUBY_MINOR)";; esac

# ---------- detección de base de datos ----------
if [[ -z "$DB_SERVICE" ]]; then
  if [[ -f "$APP/Gemfile.lock" ]] && grep -qE '^    mysql2 \(' "$APP/Gemfile.lock" && ! grep -qE '^    pg \(' "$APP/Gemfile.lock"; then
    DB_SERVICE=mysql
  elif grep -qE "^[[:space:]]*gem ['\"]mysql2['\"]" "$APP/Gemfile" && ! grep -qE "^[[:space:]]*gem ['\"]pg['\"]" "$APP/Gemfile"; then
    DB_SERVICE=mysql
  else
    DB_SERVICE=postgres
  fi
  info "Base de datos detectada: $DB_SERVICE"
fi
case "$DB_SERVICE" in postgres|mysql) ;; *) die "--db debe ser postgres o mysql";; esac

slug="$(basename "$APP" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/_/g')"
PROJECT="${PROJECT_OPT:-rorcc-legacy-$slug}"
DB_NAME="${DB_NAME_OPT:-$slug}"
RAILS_PORT="${RAILS_PORT_OPT:-3000}"
if [[ -n "$DB_PORT_OPT" ]]; then DB_PORT="$DB_PORT_OPT"
elif [[ "$DB_SERVICE" == mysql ]]; then DB_PORT=3307; else DB_PORT=5433; fi
if [[ "$DB_SERVICE" == mysql ]]; then DB_INTERNAL_PORT=3306; DB_USER=root; DB_TMPL="$HERE/templates/database.mysql.yml"
else DB_INTERNAL_PORT=5432; DB_USER=legacy; DB_TMPL="$HERE/templates/database.postgres.yml"; fi

if [[ "$KEEP_DB_CONFIG" == 1 ]]; then
  [[ -f "$APP/config/database.yml" ]] || die "--keep-db-config pero $APP/config/database.yml no existe"
  DB_CONFIG_FILE="$APP/config/database.yml"
else
  DB_CONFIG_FILE="$DB_TMPL"
fi

ENV_FILE="$STATE/.env"
cat > "$ENV_FILE" <<EOF
COMPOSE_PROJECT_NAME=$PROJECT
COMPOSE_PROFILES=$DB_SERVICE
APP_PATH=$APP
RUBY_MINOR=$RUBY_MINOR
DB_SERVICE=$DB_SERVICE
RAILS_PORT=$RAILS_PORT
DB_PORT=$DB_PORT
DB_INTERNAL_PORT=$DB_INTERNAL_PORT
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=legacy
DB_CONFIG_FILE=$DB_CONFIG_FILE
HOST_UID=$(id -u)
HOST_GID=$(id -g)
EOF

compose() { "${DOCKER[@]}" compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" -p "$PROJECT" "$@"; }

# El .env se reescribe en cada invocación, así que se vuelve a fijar la IP de la BD
# si su contenedor ya existe; si no, extra_hosts usaría 127.0.0.1.
refresh_db_ip() {
  local id
  id="$(db_container_id 2>/dev/null || true)"
  [[ -n "$id" ]] && record_db_ip || true
}

build() {
  if [[ "$NO_BUILD" == 1 ]]; then return; fi
  info "Construyendo imagen rorcc-legacy-ruby:$RUBY_MINOR..."
  compose build web
}

db_container_id() {
  if [[ "$DB_SERVICE" == mysql ]]; then compose ps -q db-mysql; else compose ps -q db; fi
}

# Fija la IP actual del contenedor de BD en el .env (extra_hosts "db:<ip>").
record_db_ip() {
  local id ip
  id="$(db_container_id)"
  [[ -n "$id" ]] || die "no se encontró el contenedor de base de datos"
  ip="$("${DOCKER[@]}" inspect -f '{{.NetworkSettings.IPAddress}}' "$id")"
  [[ -n "$ip" ]] || die "el contenedor de base de datos no tiene IP en docker0"
  if grep -q '^DB_CONTAINER_IP=' "$ENV_FILE"; then
    sed -i "s/^DB_CONTAINER_IP=.*/DB_CONTAINER_IP=$ip/" "$ENV_FILE"
  else
    echo "DB_CONTAINER_IP=$ip" >> "$ENV_FILE"
  fi
}

up_db() {
  info "Levantando base de datos ($DB_SERVICE)..."
  if [[ "$DB_SERVICE" == mysql ]]; then compose up -d --wait db-mysql; else compose up -d --wait db; fi
  record_db_ip
}

# web depende de la BD; para comandos puntuales se usa --no-deps y la BD se levanta antes si hace falta.
run_in() { compose run --rm --no-deps -T web "$@"; }

bundle_install() {
  info "bundle install dentro del contenedor..."
  run_in true
}

prepare_db() {
  up_db
  info "Creando y migrando la base de datos..."
  run_in bash -c 'B=${RORCC_LEGACY_BUNDLER:-bundle}; RAILS_ENV=development $B exec rake db:create db:migrate && { RAILS_ENV=test $B exec rake db:create db:test:prepare || RAILS_ENV=test $B exec rake db:schema:load; }'
}

refresh_db_ip

case "$ACTION" in
  setup)
    build; bundle_install; prepare_db
    info "Listo. Para levantar el servidor: $0 $APP server"
    ;;
  bundle) build; bundle_install ;;
  db) prepare_db ;;
  server)
    up_db
    info "Levantando rails server en http://localhost:$RAILS_PORT ..."
    compose run -d --no-deps --name "${PROJECT}-server" --service-ports web bash -c 'rm -f tmp/pids/server.pid; exec ${RORCC_LEGACY_BUNDLER:-bundle} exec rails server -b 0.0.0.0 -p 3000'
    ;;
  test)
    up_db
    if [[ ${#ARGS[@]} -gt 0 ]]; then
      run_in bash -c 'B=${RORCC_LEGACY_BUNDLER:-bundle}; exec $B exec "$@"' _ "${ARGS[@]}"
    else
      run_in bash -c 'B=${RORCC_LEGACY_BUNDLER:-bundle}; RAILS_ENV=test exec $B exec rake'
    fi
    ;;
  run)
    [[ ${#ARGS[@]} -gt 0 ]] || die "run necesita un comando"
    run_in "${ARGS[@]}"
    ;;
  shell) compose run --rm --no-deps web bash ;;
  logs) compose logs -f web ;;
  stop) compose stop ;;
  down) compose down --remove-orphans ;;
  destroy) compose down -v --remove-orphans ;;
  *) die "acción desconocida: $ACTION (usa --help)" ;;
esac
