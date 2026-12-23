#!/bin/bash

# Detiene el script cuando se produce un error.
set -e

# Accede a la raíz del repositorio.
cd "$(dirname "$0")/.."

# Comprueba que existe el fichero de variables.
if [ ! -f .env ]; then
    echo "Error: falta el fichero .env"
    exit 1
fi

# Carga las variables de entorno.
set -a
. ./.env
set +a

# Comprueba que están definidas las variables necesarias.
: "${WP_URL:?Falta WP_URL}"
: "${WP_TITLE:?Falta WP_TITLE}"
: "${WP_ADMIN_USER:?Falta WP_ADMIN_USER}"
: "${WP_ADMIN_PASS:?Falta WP_ADMIN_PASS}"
: "${WP_ADMIN_EMAIL:?Falta WP_ADMIN_EMAIL}"
: "${WP_REVISOR_PASS:?Falta WP_REVISOR_PASS}"

# Función para ejecutar WP-CLI mediante Docker Compose.
wp() {
    docker compose run --rm -T wpcli wp "$@"
}

# Comprueba si WordPress ya está instalado.
INSTALACION_NUEVA=0

if ! wp core is-installed >/dev/null 2>&1; then

    echo "Instalando WordPress..."

    # Instala WordPress con los datos del fichero .env.
    wp core install \
        --url="$WP_URL" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASS" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email

    INSTALACION_NUEVA=1
fi

# Configura siempre el idioma español.
wp language core install es_ES --activate

# Configura la zona horaria.
wp option update timezone_string 'Europe/Madrid'

# Configura el formato de fecha.
wp option update date_format 'j \d\e F \d\e Y'

# Configura el formato de hora.
wp option update time_format 'H:i'

# La semana comienza el lunes.
wp option update start_of_week 1

# Configura el título y la descripción.
wp option update blogname "$WP_TITLE"
wp option update blogdescription 'Excedentes del Valle del Jerte, sin desperdicio'

# Configura los enlaces permanentes.
wp rewrite structure '/%postname%/'

# Oculta el sitio a los motores de búsqueda durante el desarrollo.
wp option update blog_public 0

# Configura la moderación manual de comentarios.
wp option update comment_moderation 1

# Desactiva los pingbacks y trackbacks en los dos sentidos.
wp option update default_pingback_flag 0
wp option update default_ping_status closed

# Cierra el registro de usuarios.
wp option update users_can_register 0

# Muestra siete entradas por página.
wp option update posts_per_page 7

# Activa el tema solicitado.
wp theme activate twentytwentyfive

# Elimina los demás temas.
for tema in $(wp theme list --field=name); do
    if [ "$tema" != "twentytwentyfive" ]; then
        wp theme delete "$tema"
    fi
done

# Elimina los plugins que no se utilizan.
if wp plugin is-installed akismet; then
    wp plugin delete akismet
fi

if wp plugin is-installed hello; then
    wp plugin delete hello
fi

# Crea el contenido solamente durante la primera instalación.
if [ "$INSTALACION_NUEVA" -eq 1 ]; then

    echo "Creando contenido del diario..."

    # Elimina las entradas y páginas de ejemplo.
    wp post delete 1 2 --force

    # Crea las categorías del diario.
    wp term create category Noticias --slug=noticias
    wp term create category Recetas --slug=recetas
    wp term create category Productores --slug=productores
    wp term create category Trueques --slug=trueques

    # Obtiene los identificadores de las categorías.
    NOTICIAS_ID=$(wp term get category noticias --field=term_id)
    RECETAS_ID=$(wp term get category recetas --field=term_id)
    PRODUCTORES_ID=$(wp term get category productores --field=term_id)

    # Crea la página Quiénes somos.
    wp post create \
        --post_type=page \
        --post_title='Quiénes somos' \
        --post_name=quienes-somos \
        --post_status=publish \
        --post_content='Somos una cooperativa de productores del Valle del Jerte comprometida con el aprovechamiento de los excedentes agrícolas. En NovaHarvest damos visibilidad a los productos de nuestra comarca y a las personas que los cultivan. Compartimos noticias, recetas e historias para aprovechar mejor la fruta y reducir el desperdicio.'

    # Publica la entrada de noticias.
    wp post create \
        --post_type=post \
        --post_title='Arranca la campaña de la cereza' \
        --post_name=arranca-la-campana-de-la-cereza \
        --post_status=publish \
        --post_category="$NOTICIAS_ID" \
        --post_content='La nueva campaña de la cereza ya está en marcha en el Valle del Jerte. La cooperativa reúne a sus productores para aprovechar la cosecha y dar salida a la fruta de temporada.'

    # Publica la entrada de recetas.
    wp post create \
        --post_type=post \
        --post_title='Mermelada de cereza para aprovechar la fruta madura' \
        --post_name=mermelada-de-cereza \
        --post_status=publish \
        --post_category="$RECETAS_ID" \
        --post_content='La fruta madura puede convertirse en una mermelada casera y deliciosa. Cocina las cerezas deshuesadas con azúcar y unas gotas de limón, removiendo hasta alcanzar la textura deseada.'

    # Publica la entrada de productores.
    wp post create \
        --post_type=post \
        --post_title='Huerta Los Castaños: tres generaciones en Cabezuela' \
        --post_name=huerta-los-castanos \
        --post_status=publish \
        --post_category="$PRODUCTORES_ID" \
        --post_content='Huerta Los Castaños mantiene el trabajo familiar de tres generaciones en Cabezuela. Su experiencia refleja el compromiso de los productores del Valle del Jerte con la fruta de calidad.'

    # Crea la cuenta del técnico revisor.
    wp user create revisor_valle revisor@novaharvest.test \
        --role=contributor \
        --user_pass="$WP_REVISOR_PASS"

fi

echo "WordPress instalado y configurado correctamente."