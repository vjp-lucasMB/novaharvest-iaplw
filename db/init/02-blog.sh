#!/bin/bash

# Detiene el script si se produce algún error.
set -e

# Crea la base de datos y el usuario exclusivo de WordPress.
mariadb -uroot -p"${MARIADB_ROOT_PASSWORD}" <<SQL

# Base de datos del diario.
CREATE DATABASE IF NOT EXISTS \`${WP_DB_NAME}\`
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

# Usuario exclusivo del diario.
CREATE USER IF NOT EXISTS '${WP_DB_USER}'@'%'
IDENTIFIED BY '${WP_DB_PASS}';

# Permisos exclusivos sobre la base de datos del diario.
GRANT ALL PRIVILEGES ON \`${WP_DB_NAME}\`.*
TO '${WP_DB_USER}'@'%';

SQL