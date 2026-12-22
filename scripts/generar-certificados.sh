#!/bin/bash

# Detiene el script si se produce algún error.
set -e

# Crea el directorio de certificados si no existe.
mkdir -p nginx/certs

# Genera el certificado autofirmado y su clave privada.
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout nginx/certs/novaharvest.key \
    -out nginx/certs/novaharvest.crt \
    -subj "/CN=novaharvest.test"