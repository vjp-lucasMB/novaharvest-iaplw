#!/bin/bash

# Detiene el script si se produce algún error.
set -e

# Accede a la raíz del repositorio.
cd "$(dirname "$0")/.."

# Crea la carpeta de certificados.
mkdir -p nginx/certs

# Define los archivos que se generarán.
CERT="nginx/certs/novaharvest.crt"
KEY="nginx/certs/novaharvest.key"
CONFIG="nginx/certs/novaharvest-openssl.cnf"

# Elimina los certificados anteriores.
rm -f "$CERT" "$KEY"

# Configuración temporal de OpenSSL.
cat > "$CONFIG" <<'CONFIG'
[req]
prompt = no
default_bits = 2048
default_md = sha256
distinguished_name = dn
x509_extensions = v3_req

[dn]
CN = novaharvest.test

[v3_req]
subjectAltName = @alt_names

[alt_names]
DNS.1 = novaharvest.test
DNS.2 = blog.novaharvest.test
DNS.3 = localhost
CONFIG

# Elimina el archivo temporal al terminar.
trap 'rm -f "$CONFIG"' EXIT

# Genera el certificado autofirmado con validez de 400 días.
openssl req -x509 -nodes -days 400 -newkey rsa:2048 \
    -keyout "$KEY" \
    -out "$CERT" \
    -config "$CONFIG"

# Comprueba los archivos generados.
test -s "$CERT"
test -s "$KEY"

echo "Certificado y clave generados correctamente."
