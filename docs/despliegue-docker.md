# Despliegue con Docker

La raíz del proyecto incluye `compose.yml` para levantar MySQL, el backend AdonisJS y el frontend Flutter Web.

## Inicio local

```bash
cp .env.example .env
# Edita .env y define APP_KEY, contraseñas y MAIL_API_KEY si usarás Resend.
docker compose -f compose.yml up -d --build
```

Aplicaciones:

- Frontend: http://localhost:8080
- API: http://localhost:3333/api/v1/health
- MySQL: localhost:3306, solo accesible desde el host local

El backend espera a que MySQL esté saludable, ejecuta las migraciones y después inicia AdonisJS. Los datos de MySQL se conservan en el volumen `mysql_data`.

## Detener y revisar

```bash
docker compose -f compose.yml ps
docker compose -f compose.yml logs -f backend
docker compose -f compose.yml down
```

Para eliminar también la base persistida, usa `docker compose down -v`; esto borra el volumen de MySQL.

## Producción

Define `FRONTEND_API_URL` con la URL pública de la API antes de construir el frontend, por ejemplo `https://api.example.com/api/v1`. Flutter Web incorpora esta URL durante el build, por lo que hay que reconstruir la imagen después de cambiarla.
