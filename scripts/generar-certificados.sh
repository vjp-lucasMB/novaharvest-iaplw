#!/bin/bash

# Detiene el script ante cualquier error.
set -e

# Crea el directorio de certificados.
mkdir -p nginx/certs

# Genera el certificado autofirmado con los tres nombres DNS.
openssl req -x509 -nodes -days 400 -newkey rsa:2048 \
    -keyout nginx/certs/novaharvest.key \
    -out nginx/certs/novaharvest.crt \
    -subj "/CN=novaharvest.test" \
    -addext "subjectAltName=DNS:novaharvest.test,DNS:blog.novaharvest.test,DNS:localhost"