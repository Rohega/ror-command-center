# Levantar una aplicación Rails legacy existente con Docker

Este runbook explica cómo correr una aplicación Rails legacy **que ya existe** dentro de Docker, sin compilar Ruby desde fuente. Es distinto del arranque de proyectos nuevos (`new-project-docker-bootstrap.md`), que usa Ruby 3.3.

Los archivos están en `lib/rorcc/docker-legacy/`:

| Archivo | Para qué sirve |
|---|---|
| `templates/Dockerfile.ruby-2.4` | Imagen base para Ruby 2.4 |
| `templates/Dockerfile.ruby-2.5` | Imagen base para Ruby 2.5 |
| `templates/Dockerfile.ruby-2.7` | Imagen base para Ruby 2.7 |
| `templates/database.postgres.yml` | `config/database.yml` para PostgreSQL dentro de Docker |
| `templates/database.mysql.yml` | `config/database.yml` para MySQL dentro de Docker |
| `docker-compose.yml` | Servicios de la app y de la base de datos |
| `legacy-up.sh` | Script que levanta la app |
| `legacy-entrypoint.sh` | Corre dentro del contenedor: instala el Bundler de `Gemfile.lock` y las gemas |

## 1. Qué imagen usar

Las imágenes parten de las oficiales `ruby:2.4`, `ruby:2.5.9-buster` y `ruby:2.7`, que ya traen Ruby compilado con OpenSSL 1.1 y zlib. No se compila Ruby.

Elige la versión según `.ruby-version` o la versión de Ruby que declare el `Gemfile`. Si no indicas nada, `legacy-up.sh` la detecta y usa 2.4, 2.5 o 2.7.

## 2. Requisitos

- Docker Engine y Docker Compose v2 (`docker compose`).
- Una copia de la aplicación legacy con su `Gemfile`. Trabaja sobre una copia, no sobre el repositorio original.

## 3. Uso del script

```bash
lib/rorcc/docker-legacy/legacy-up.sh [opciones] <ruta-app> <acción> [args...]
```

| Acción | Qué hace |
|---|---|
| `setup` | Construye la imagen, instala gemas, crea y migra la base de datos (por defecto) |
| `bundle` | Solo `bundle install` |
| `db` | Crea y migra las bases de desarrollo y de pruebas |
| `server` | Levanta la base de datos y `rails server` en segundo plano |
| `test` | Corre las pruebas (`bundle exec rake`, o el comando que se indique) |
| `run` | Corre un comando dentro del contenedor. Usa `--` antes del comando si lleva opciones, por ejemplo `-- run bash -c '...'` |
| `shell` | Abre bash dentro del contenedor |
| `logs` | Muestra los logs |
| `stop` | Detiene los contenedores y conserva los datos |
| `down` | Elimina contenedores y conserva los volúmenes |
| `destroy` | Elimina contenedores y volúmenes. Borra la base de datos y las gemas |

Opciones: `--ruby`, `--db`, `--port`, `--db-port`, `--db-name`, `--project`, `--keep-db-config`, `--no-build`.

Ejemplo con Fat Free CRM 0.18.0 (Rails 5.1.6, Ruby 2.5, PostgreSQL):

```bash
lib/rorcc/docker-legacy/legacy-up.sh --ruby 2.5 --db postgres /ruta/a/fat_free_crm setup
lib/rorcc/docker-legacy/legacy-up.sh --ruby 2.5 /ruta/a/fat_free_crm server
lib/rorcc/docker-legacy/legacy-up.sh --ruby 2.5 /ruta/a/fat_free_crm test
```

## 4. Variables del docker-compose

`legacy-up.sh` escribe estas variables en `<app>/tmp/rorcc-docker-legacy/.env`.

| Variable | Valor por defecto | Significado |
|---|---|---|
| `RUBY_MINOR` | `2.5` | `2.4`, `2.5` o `2.7`; elige el Dockerfile |
| `RAILS_PORT` | `3000` | Puerto del host para la app |
| `DB_SERVICE` | `postgres` | `postgres` o `mysql`; activa el perfil correspondiente |
| `DB_PORT` | `5433` (PostgreSQL) o `3307` (MySQL) | Puerto del host para la base de datos |
| `APP_PATH` | obligatorio | Ruta absoluta de la app en el host |
| `DB_NAME` | nombre del directorio | Prefijo de las bases `<DB_NAME>_development` y `<DB_NAME>_test` |
| `DB_PASSWORD` | `legacy` | Contraseña de la base de datos |

## 5. Conexión a la base de datos

- La app se conecta al host `db`, sea PostgreSQL o MySQL.
- Los servicios usan la red bridge por defecto de Docker (`network_mode: bridge`). En esa red no existe el DNS interno de Compose, así que `legacy-up.sh` obtiene la IP del contenedor de base de datos y la fija como `db` mediante `extra_hosts`.
- Por defecto se monta la plantilla `database.postgres.yml` o `database.mysql.yml` encima de `config/database.yml`, solo dentro del contenedor. Con `--keep-db-config` se usa el `config/database.yml` de la app tal cual.
- Desde el host, la base queda disponible en `localhost:5433` (PostgreSQL) o `localhost:3307` (MySQL).

## 6. Resultado de la prueba con Fat Free CRM 0.18.0 (21 dic 2026)

- Bundler 1.16.1 y las gemas se instalaron dentro del contenedor de Ruby 2.5.
- Las 69 migraciones quedaron aplicadas en desarrollo y en pruebas.
- El servidor respondió 302 hacia `/login`.
- Las pruebas dieron 1699 ejemplos y 34 fallas. Las 34 son de `spec/features` y fallan porque la imagen no incluye Firefox.
- En ese entorno, la red propia de Compose no tenía salida a internet por reglas locales del firewall. Por eso los servicios usan la red bridge por defecto. Es un ajuste del entorno, no de la aplicación.
