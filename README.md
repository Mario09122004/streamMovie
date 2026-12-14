# CineHUB (`streamMovie`)

**CineHUB** es una plataforma multiplataforma (Web, Móvil y Escritorio) para explorar cartelera y próximos estrenos, descubrir eventos especiales, consultar sucursales y salas, recibir recomendaciones personalizadas (`Para ti`), reservar asientos en un auditorio interactivo **3D/2D** con generación de **pases digitales QR reales**, gestionar notificaciones internas en tiempo real y operar el catálogo y escáner validador anti-reuso desde el **Panel Administrativo**.

### Stack Tecnológico

| Capa | Tecnologías reales |
|---|---|
| **Frontend** | Flutter (SDK Dart `^3.13.5`), arquitectura desacoplada por capas, `ChangeNotifier` + `InheritedWidget` (`AppScope`), `http`, `shared_preferences`, `qr_flutter`, `mobile_scanner`, `url_launcher`, `pointer_interceptor` |
| **Backend** | AdonisJS 6 (`@adonisjs/core ^6.18.0`), TypeScript `~5.8`, Arquitectura Hexagonal, Lucid ORM (`@adonisjs/lucid ^21.6.1`), VineJS (`@vinejs/vine`), Access Tokens Bearer (`@adonisjs/auth`), `@adonisjs/cors`, `@adonisjs/limiter` |
| **Base de Datos** | MySQL `8.4` (`utf8mb4_unicode_ci`) |
| **Contenedores** | Docker & Docker Compose (`compose.yml` para la instancia MySQL `8.4`) |
| **Catálogo Externo** | TMDB API v3 (`es-MX`, opcional) con adaptador resiliente y respaldo local de 26 películas |

---

## Novedades y cómo actualizar tu copia

### Si ya tenías el proyecto funcionando

Desde la raíz del proyecto, con el backend y el frontend detenidos. **No uses `docker compose down -v`**: borra tus datos.

1. Baja los cambios:

   ```bash
   git pull
   ```

2. Levanta MySQL:

   ```bash
   docker compose up -d
   ```

3. Instala dependencias y corre **las migraciones pendientes** (es seguro repetirlo: solo aplica las que te faltan):

   ```bash
   cd backend && npm ci && node ace migration:run && cd ..
   ```

4. Actualiza el frontend:

   ```bash
   cd frontend && flutter pub get && cd ..
   ```

5. Arranca como siempre ([sección 2](#2-instalación-y-puesta-en-marcha-de-cero-a-corriendo), pasos 3 y 4).

Las migraciones de dulcería son `1796430248413_create_snacks_tables` (crea las tablas y carga el catálogo) y `1796430248414_allow_snack_only_reservations` (permite pedidos sin función).

**Solo si tu copia es anterior a la versión de seguridad y pago simulado**, haz además esto una vez:

- En `backend/.env` cambia `TZ=UTC` por `TZ=America/Monterrey` (el archivo no está en git). Las fechas ya guardadas pueden verse desfasadas; corrígelas desde el panel Admin.
- Crea la base de pruebas, después del paso 2:

  ```bash
  docker exec -i cinehub_mysql mysql -uroot -pcinehub_root_123 < docker/mysql-init/test-db.sql
  ```

### Funciones nuevas

| Función | Dónde está | Cómo funciona |
|---|---|---|
| **Dulcería en la compra** | Selección de asientos → *Continuar al pago* | Paso 2 de la compra, se puede saltar. Hasta 10 unidades por producto; el servidor calcula el total. |
| **Sección Dulcería** | Menú → *Dulcería* | Compra para llevar sin boleto: eliges sucursal, pagas (simulado) y recoges con el QR, que el admin valida una sola vez. Se puede cancelar mientras no se haya entregado. |
| **Pago simulado** | Selección de asientos → *Continuar al pago* | Muestra el total y una tarjeta de prueba. No pide ni guarda datos de tarjeta y **el servidor no verifica ningún pago**. |
| **Mejores asientos** | Selección de asientos | Elige de 1 a 6 butacas juntas y centradas, o una accesible. |
| **¿Me da tiempo?** | Eventos → Sucursales → Explorar Cartelera | Filtra funciones por hora de llegada, hora de salida y precio. |
| **Plan con amigos** | Ficha de una película → *Armar plan con amigos* | Eliges de 2 a 5 horarios, compartes el enlace o código y cada quien vota. |
| **Mis planes** | Perfil → *Mis planes* | Los planes que creaste o en los que votaste (los 20 más recientes). |
| **Borrar mi reseña** | Ficha de una película → *Borrar* | |
| **Membresías** | Perfil → *Mi membresía* | Plata ($99 MXN, 10%), Oro ($149 MXN, 15%) o Diamante ($199 MXN, 20%). Aplica descuento automático en boletos y dulcería mientras esté activa. Se puede cancelar o ampliar (cambiar a otro plan) con pago simulado. |
| **Editar y borrar eventos** | Panel Admin → *Eventos* | |

### Reglas que cambiaron

- Login y registro: máximo **10 intentos por minuto** por IP.
- La sesión dura **7 días**.
- Máximo **10 asientos** por persona en cada función.
- No se puede reservar una función que ya empezó. Solo se cancelan boletos confirmados de funciones futuras.
- El boleto se valida desde **1 hora antes** de la función hasta que termina.
- Una película con reservas no se borra: se archiva. Importarla de nuevo la recupera.
- Con `NODE_ENV=production` no se crean cuentas demo.
- MySQL solo acepta conexiones desde la misma computadora (`127.0.0.1:3306`).

### Otros cambios

- Se corrigieron el manejo de sesión vencida, las horas de funciones y eventos, los favoritos y las notificaciones leídas por usuario.
- El menú superior aparece a partir de 1150 px de ancho; por debajo se usan el menú lateral y la barra inferior.
- Se quitó el pase de evento, que era simulado, y la pantalla `CinemasView`, que no se usaba.
- Android ya pide permiso de internet e iOS el de cámara.

### Antes de subir tus propios cambios

`npm test` usa el puerto 3333: **detén el backend** antes de correrlo.

```bash
cd backend && npm test && npm run typecheck && cd ..
```

```bash
cd frontend && flutter analyze && flutter test && cd ..
```

`npm run lint` todavía reporta errores de formato en archivos antiguos.

### Pendiente

- No se ha probado en Android ni iOS.
- Falta una pasarela de pago real, recuperar contraseña y fotos de las sucursales.
- `npm` reporta vulnerabilidades en dependencias que no se han revisado.

---

## 1. Requisitos Previos

El archivo [`compose.yml`](./compose.yml) orquesta el contenedor de base de datos **MySQL 8.4** (`cinehub_mysql`), mientras que el servidor API (`backend/`) y la aplicación cliente (`frontend/`) se ejecutan en Node.js y Flutter.

- **Opción A (Recomendada — Base de datos en Docker + apps locales):**
  - **Docker** y **Docker Compose** (`docker compose`)
  - **Node.js v20+** y `npm`
  - **Flutter SDK 3.x+** (con soporte web/Chrome o emulador Android)
- **Opción B (Todo local sin Docker):**
  - **Node.js v20+** y `npm`
  - **Flutter SDK 3.x+**
  - **MySQL 8.x** instalado y corriendo localmente en el puerto `3306`

---

## 2. Instalación y Puesta en Marcha ("De Cero a Corriendo")

### Paso 1: Clonar el repositorio

```bash
git clone https://github.com/Mario09122004/streamMovie.git
cd streamMovie
```

### Paso 2: Configurar variables de entorno

Copia la plantilla oficial del backend:

```bash
cp backend/.env.example backend/.env
```

`backend/.env.example` ya incluye los valores listos para desarrollo local y compatibles con `compose.yml`:
- `PORT=3333`, `HOST=0.0.0.0`, `NODE_ENV=development`
- `TZ=America/Monterrey`: zona horaria del cine. Las fechas se guardan y se leen en esta zona; cambiarla con datos ya guardados los desfasa.
- `DB_HOST=127.0.0.1`, `DB_PORT=3306`, `DB_USER=cinehub_user`, `DB_PASSWORD=cinehub_pass_123`, `DB_DATABASE=movies_app`
- **`TMDB_API_KEY` (opcional):** Si tienes una API Key v3 de TMDB colócala aquí para consultar y buscar estrenos en vivo desde TMDB. **Si no se agrega (se deja vacío)**, la aplicación funciona igual utilizando automáticamente **registros de películas pre-establecidas** (`26` títulos cargados desde `FallbackCatalogAdapter` en MySQL); únicamente la búsqueda en vivo de nuevos títulos externos en el Panel Admin quedará limitada a ese catálogo pre-establecido.
- **`frontend/` no requiere `.env`:** la URL del backend está centralizada en [`frontend/lib/core/constants/api_constants.dart`](./frontend/lib/core/constants/api_constants.dart) (`http://localhost:3333/api/v1` en Web/Desktop y `http://10.0.2.2:3333/api/v1` en Emulador Android). Para apuntar a otro servidor, sin tocar el código:

  ```bash
  flutter build web --dart-define=API_URL=https://mi-api.com/api/v1
  ```

  En un teléfono real usa HTTPS: Android (release) e iOS bloquean HTTP sin cifrar.

### Paso 3: Levantar MySQL con Docker, migrar e iniciar el Backend

1. Levanta el contenedor de MySQL y verifica que aparezca como `healthy`:

```bash
docker compose up -d
docker compose ps
```

2. `compose.yml` crea automáticamente la base `movies_app` y el usuario `cinehub_user` dentro del contenedor `cinehub_mysql` al iniciar por primera vez (puedes asegurarlo manualmente con):

```bash
docker exec cinehub_mysql mysql -uroot -pcinehub_root_123 -e \
  "CREATE DATABASE IF NOT EXISTS movies_app CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; \
   GRANT ALL PRIVILEGES ON movies_app.* TO 'cinehub_user'@'%'; FLUSH PRIVILEGES;"
```

3. Instala dependencias del backend, genera la clave de aplicación (`APP_KEY`), ejecuta las migraciones e inicia el servidor API:

```bash
cd backend
npm ci
node ace generate:key
node ace migration:run
npm run dev
```

> **¿Qué hace automáticamente `AutoBootstrapService` al arrancar el backend?**
> Si detecta menos de 25 películas (o base vacía), realiza una sincronización incremental no destructiva:
> - Importa hasta **~28 películas** desde TMDB (páginas 1 y 2 en `es-MX`), o **26 registros de películas pre-establecidas** (`FallbackCatalogAdapter`) si `TMDB_API_KEY` está vacío.
> - Crea **3 sucursales** en Durango (`CineHUB Paseo Durango`, `CineHUB Centro Histórico` y `CineHUB Galerías Norte`), sus salas (`2D`, `3D`, `IMAX`, `VIP`) y mapas completos de **48 asientos** (`A1`–`F8`).
> - Genera funciones para **hoy y mañana** en cartelera activa.
> - Crea eventos de prueba en las 4 categorías (`festival`, `premiere`, `marathon`, `special`), reseña inicial, notificaciones de bienvenida y las 2 cuentas demo (salvo con `NODE_ENV=production`).

### Paso 4: Levantar el Frontend Web (`frontend/`)

En una nueva terminal desde la raíz del proyecto:

```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port 8080
```

#### URLs de Acceso

| Servicio | URL / Dirección |
|---|---|
| **Frontend Web (CineHUB)** | `http://localhost:8080` |
| **API REST (`/api/v1`)** | `http://localhost:3333/api/v1` |
| **Healthcheck API** | `http://localhost:3333/api/v1/health` |
| **Base de Datos MySQL 8.4** | `127.0.0.1:3306` · BD: `movies_app` · Usuario: `cinehub_user` |

### Paso 5 (Alternativo — 100% Local sin Docker)

Si prefieres usar tu propia instalación local de MySQL 8 en lugar de Docker:

1. Crea el esquema en tu servidor MySQL local:
   ```sql
   CREATE DATABASE IF NOT EXISTS movies_app CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
2. Edita `DB_USER` y `DB_PASSWORD` en `backend/.env` con tus credenciales locales.
3. Ejecuta el backend y el frontend por separado:
   ```bash
   # Terminal 1 (Backend)
   cd backend && npm ci && node ace generate:key && node ace migration:run && npm run dev

   # Terminal 2 (Frontend)
   cd frontend && flutter pub get && flutter run -d chrome --web-port 8080
   ```

---

## 3. Credenciales de Acceso para Pruebas

`AutoBootstrapService` crea dos cuentas de prueba **solo fuera de producción**.

> Con `NODE_ENV=production` no se crea ninguna cuenta y el registro siempre da rol `user`. Para tener un administrador, registra la cuenta y cambia su rol en MySQL: `UPDATE users SET role = 'admin' WHERE email = 'tu@correo.com';`
>
> Una base que ya haya arrancado en desarrollo conserva las cuentas demo: bórralas o cambia su contraseña antes de publicarla.

| Rol | Correo | Contraseña | Capacidades |
|---|---|---|---|
| **Administrador CineHUB** | `admin@moviesapp.com` | `Movies2026!` | Acceso completo + **Panel Admin**: métricas KPI, importar desde TMDB, sincronizar catálogo, CRUD de películas/eventos/salas/funciones y **Escáner Validador de QR**. |
| **Usuario CineHUB** | `usuario@moviesapp.com` | `Movies2026!` | Cartelera, próximos estrenos, recordatorios, favoritos, reseñas, recomendaciones (`Para ti`), notificaciones en vivo, reserva 3D de asientos y **Pases Digitales QR**. |

---

## 4. Arquitectura del Proyecto y Estructura de Carpetas

- **Backend (`backend/`) — Arquitectura Hexagonal (Puertos y Adaptadores):**
  - `app/core/domain/`: Entidades puras (`entities/`) y errores de dominio (`errors/`). Independiente del framework HTTP y ORM.
  - `app/core/application/`: Casos de uso (`use_cases/`) y contratos/puertos (`ports/repositories`, `ports/services`).
  - `app/infrastructure/`: Adaptadores concretos — controladores HTTP delgados, validadores VineJS y middlewares (`http/`), repositorios y modelos Lucid ORM (`database/lucid/`), cliente TMDB + fallback (`external/tmdb/`), hashing/tokens (`security/`), contenedor DI (`container/`) y sembrado automático (`bootstrap/`).
- **Frontend (`frontend/`) — Arquitectura Desacoplada por Capas:**
  - `core/theme/`: Única fuente de estilos (`AppColors`, `AppTypography`, `AppSpacing`, `AppTheme`). Ninguna vista ni componente hardcodea colores o tamaños de fuente.
  - `views/` y `components/`: UI declarativa pura sin lógica de negocio ni llamadas HTTP directas.
  - `controllers/`: `ChangeNotifier` que gestionan estado, filtros, optimismo de UI y validaciones.
  - `services/` y `core/network/`: Comunicación REST mediante `ApiClient` con Bearer Token persistido.
  - `models/`: Modelos inmutables y parseo seguro (`fromJson`).

```text
streamMovie/
├── compose.yml                         # Servicio MySQL 8.4 (cinehub_mysql)
├── backend/
│   ├── .env.example                    # Plantilla de variables de entorno
│   ├── start/
│   │   ├── env.ts                      # Validación estricta de variables de entorno
│   │   └── routes.ts                   # Definición de rutas /api/v1
│   ├── database/migrations/            # 23 migraciones incrementales de MySQL
│   └── app/
│       ├── core/
│       │   ├── domain/                 # Entidades y DomainErrors
│       │   └── application/            # Casos de uso y puertos (interfaces)
│       └── infrastructure/
│           ├── bootstrap/              # AutoBootstrapService y OperationsSeeder
│           ├── container/              # AppContainer (inyección de dependencias)
│           ├── database/lucid/         # Modelos y repositorios Lucid ORM
│           ├── external/tmdb/          # TmdbCatalogAdapter + FallbackCatalogAdapter
│           ├── http/                   # Controllers, Validators (VineJS) y Middlewares
│           └── security/               # Scrypt hasher y Access Token issuer
└── frontend/
    ├── web/                            # Metadatos Web / PWA (CineHUB)
    ├── android/ & ios/                 # Configuración móvil (CineHUB)
    ├── test/                           # Pruebas de widgets, sesión y reservas
    └── lib/
        ├── main.dart                   # Entrada CineHUB y manejo global de sesión
        ├── core/                       # AppScope, ApiClient, ApiConstants y core/theme/
        ├── models/                     # Movie, Showtime, Reservation, Notification, Event, User...
        ├── services/                   # Auth, Movies, Bookings, Events, Admin
        ├── controllers/                # Auth, Movies, Booking, Notifications, Favorites, Events, Profile, Admin
        ├── components/                 # CineHubLogo, Header/Bell, Auditorio 3D, Pase QR, Tarjetas...
        └── views/                      # Auth, Home, Estrenos, Eventos, Plus, Perfil, Boletos, Admin
```

---

## 5. Modelo de Base de Datos (Mermaid ER)

El esquema `movies_app` consta de **23 tablas** generadas mediante las migraciones en `backend/database/migrations/`:

```mermaid
erDiagram
    users ||--o{ auth_access_tokens : "emite"
    users ||--o{ favorites : "guarda"
    movies ||--o{ favorites : "recibe"
    users ||--o{ reviews : "escribe (1 por película)"
    movies ||--o{ reviews : "tiene"
    movies ||--o{ movie_genres : "pertenece"
    genres ||--o{ movie_genres : "clasifica"
    cinemas ||--o{ rooms : "administra"
    rooms ||--o{ seats : "contiene"
    movies ||--o{ showtimes : "proyecta"
    rooms ||--o{ showtimes : "aloja"
    cinemas ||--o{ events : "sede"
    movies ||--o{ events : "relaciona"
    users ||--o{ reservations : "compra"
    users ||--o{ reservations : "valida (admin)"
    showtimes ||--o{ reservations : "asigna"
    reservations ||--o{ reservation_seats : "incluye"
    showtimes ||--o{ reservation_seats : "bloquea"
    seats ||--o{ reservation_seats : "ocupa"
    users ||--o{ notifications : "recibe"
    users ||--o{ notification_reads : "lee"
    users ||--o{ plans : "arma"
    movies ||--o{ plans : "se planea"
    plans ||--o{ plan_showtimes : "propone"
    showtimes ||--o{ plan_showtimes : "opción"
    plans ||--o{ plan_votes : "recibe"
    users ||--o{ plan_votes : "vota"
    showtimes ||--o{ plan_votes : "elegida"
    cinemas ||--o{ reservations : "recoge dulceria"
    reservations ||--o{ reservation_snacks : "incluye"
    snacks ||--o{ reservation_snacks : "se vende"
    notifications ||--o{ notification_reads : "marcada en"
    movies ||--o{ notifications : "vincula"
    users ||--o{ memberships : "tiene"
    memberships ||--o{ user_memberships : "genera"
    users ||--o{ user_memberships : "adquiere"

    users {
        int id PK
        string full_name
        string email UK
        string password
        enum role "user | admin"
        string phone
        string avatar_url
        json preferred_genres
    }
    auth_access_tokens {
        int id PK
        int tokenable_id FK
        string type
        string name
        string hash
        text abilities
        timestamp expires_at
    }
    genres {
        int id PK
        int tmdb_id UK
        string name UK
    }
    movies {
        int id PK
        int tmdb_id UK
        string title
        text synopsis
        string poster_url
        string backdrop_url
        string classification
        int duration_minutes
        date release_date
        int release_year
        string trailer_url
        decimal tmdb_rating
        enum status "now_playing | upcoming | archived"
        boolean is_featured
    }
    movie_genres {
        int id PK
        int movie_id FK
        int genre_id FK
    }
    favorites {
        int id PK
        int user_id FK
        int movie_id FK
    }
    reviews {
        int id PK
        int user_id FK
        int movie_id FK
        int rating
        text comment
    }
    cinemas {
        int id PK
        string name
        string address
        string city
        decimal latitude
        decimal longitude
        string phone
        string image_url
        boolean is_active
    }
    rooms {
        int id PK
        int cinema_id FK
        string name
        enum room_type "standard | vip | imax | 3d"
        int total_rows
        int seats_per_row
    }
    seats {
        int id PK
        int room_id FK
        string row_label
        int seat_number
        string seat_code
        enum seat_type "standard | vip | accessible"
    }
    showtimes {
        int id PK
        int movie_id FK
        int room_id FK
        datetime starts_at
        enum language "SUB | DOB"
        enum format "2D | 3D | IMAX | VIP"
        decimal price
        boolean is_active
    }
    events {
        int id PK
        string title
        text description
        enum event_type "festival | premiere | marathon | special"
        int cinema_id FK
        int movie_id FK
        datetime event_date
        string image_url
        decimal price
        boolean is_active
    }
    reservations {
        int id PK
        int user_id FK
        int showtime_id FK "nulo en pedidos de dulceria"
        string reservation_code UK
        decimal total_amount
        enum status "confirmed | cancelled | validated"
        timestamp validated_at
        int validated_by FK
        int cinema_id FK "solo pedidos de dulceria"
    }
    reservation_seats {
        int id PK
        int reservation_id FK
        int showtime_id FK
        int seat_id FK
        decimal price
    }
    plans {
        int id PK
        string code UK
        int owner_id FK
        int movie_id FK
        timestamp created_at
    }
    plan_showtimes {
        int plan_id PK
        int showtime_id PK
    }
    plan_votes {
        int plan_id PK
        int user_id PK
        int showtime_id FK
    }
    snacks {
        int id PK
        string name UK
        string description
        decimal price
        boolean is_active
    }
    reservation_snacks {
        int id PK
        int reservation_id FK
        int snack_id FK
        int quantity
        decimal unit_price
    }
    notification_reads {
        int id PK
        int notification_id FK
        int user_id FK
    }
    notifications {
        int id PK
        int user_id FK
        string title
        text message
        enum type "release | event | reservation | promo | premiere | reminder"
        int related_movie_id FK
        boolean is_read
        timestamp scheduled_for
        boolean is_delivered
    }
    memberships {
        int id PK
        string name
        text description
        decimal price
        int duration_months
        decimal discount_percentage
        json benefits
        boolean is_active
    }
    user_memberships {
        int id PK
        int user_id FK
        int membership_id FK
        datetime starts_at
        datetime expires_at
        enum status "active | cancelled | expired"
        boolean auto_renew
    }
```

---

## 6. Documentación de Endpoints REST (`/api/v1`)

Todas las rutas parten de `http://localhost:3333/api/v1`.

### Salud, Autenticación y Perfil

| Método | Ruta | Auth / Rol | Descripción |
|---|---|---|---|
| `GET` | `/api/v1/health` | Pública | Verifica disponibilidad del servicio (`cinehub-api`). |
| `POST` | `/api/v1/auth/register` | Pública | Registra un cliente nuevo y emite Bearer Token (caduca en 7 días). |
| `POST` | `/api/v1/auth/login` | Pública | Valida credenciales (`scrypt`) y devuelve token + perfil. |
| `POST` | `/api/v1/auth/logout` | `Bearer` | Revoca el Access Token activo. |
| `GET` | `/api/v1/users/me` | `Bearer` | Obtiene perfil y géneros preferidos del usuario. |
| `PATCH` / `PUT` | `/api/v1/users/me` | `Bearer` | Actualiza `fullName`, `phone`, `avatarUrl` y `preferredGenres`. |

Registro y login comparten un límite de 10 intentos por minuto por IP (`429`).

### Películas, Estrenos, Géneros y Recomendaciones PLUS

| Método | Ruta | Auth / Rol | Descripción |
|---|---|---|---|
| `GET` | `/api/v1/genres` | Pública | Lista todos los géneros de películas registrados. |
| `GET` | `/api/v1/movies` | Pública | Lista cartelera/estrenos con filtros `search`/`q`, `year`, `genre_id`, `status`, `featured`, `limit` y `sort`. |
| `GET` | `/api/v1/movies/upcoming` | Pública | Devuelve próximos estrenos ordenados por fecha de lanzamiento. |
| `GET` | `/api/v1/movies/search` | Pública | Alias de búsqueda directa de catálogo. |
| `GET` | `/api/v1/movies/:id` | Opcional | Detalle completo de película, tráiler, reseñas, promedio y horarios. |
| `GET` | `/api/v1/recommendations` | Opcional | Motor PLUS de afinidad (favoritos + reseñas `>= 4` + preferencias; cold start inteligente si no hay historial). |

### Eventos, Sucursales y Funciones

| Método | Ruta | Auth / Rol | Descripción |
|---|---|---|---|
| `GET` | `/api/v1/events` | Pública | Lista eventos filtrables por `?type=festival\|premiere\|marathon\|special`. |
| `GET` | `/api/v1/events/:id` | Pública | Detalle completo de un evento. |
| `POST` | `/api/v1/events` | `Bearer + admin` | Crea evento especial y emite notificación global. |
| `GET` | `/api/v1/cinemas` | Pública | Lista sucursales activas con sus salas. |
| `GET` | `/api/v1/cinemas/:id` | Pública | Detalle de sucursal y salas asociadas. |
| `GET` | `/api/v1/showtimes` | Pública | Horarios filtrables por `movie_id`, `cinema_id` y `date`. |
| `GET` | `/api/v1/showtimes/:id` | Pública | Detalle de función junto con el mapa de asientos (`isOccupied`). |

### Reservaciones, Favoritos, Reseñas y Notificaciones

| Método | Ruta | Auth / Rol | Descripción |
|---|---|---|---|
| `POST` | `/api/v1/reservations` | `Bearer` | Crea reserva en transacción ACID (máximo 10 asientos por usuario y función; no admite funciones ya iniciadas), bloquea asientos (`UNIQUE(showtime_id, seat_id)`) y genera notificación. |
| `POST` | `/api/v1/reservations/snacks` | `Bearer` | Pedido solo de dulcería (`{ cinemaId, snacks }`). |
| `GET` | `/api/v1/snacks` | `Bearer` | Catálogo de dulcería. Se compra con `snacks: [{ snackId, quantity }]` en `POST /reservations`. |
| `GET` | `/api/v1/reservations/me` | `Bearer` | Devuelve los boletos del usuario enriquecidos con película, sucursal, sala, fecha/hora y código QR. |
| `PATCH` | `/api/v1/reservations/:id/cancel` | `Bearer` | Cancela una reservación confirmada, antes de que inicie la función, y libera los asientos. Un pedido solo de dulcería se puede cancelar mientras no se haya entregado. |
| `GET` | `/api/v1/favorites` | `Bearer` | Lista películas marcadas en favoritos. |
| `POST` | `/api/v1/favorites` | `Bearer` | Agrega película a favoritos (`{ movieId }`). |
| `DELETE` | `/api/v1/favorites/:id` | `Bearer` | Elimina un favorito por ID de registro o película. |
| `GET` | `/api/v1/reviews` | Pública | Consulta reseñas de una película (`?movie_id=`). |
| `POST` | `/api/v1/reviews` | `Bearer` | Publica 1 reseña única por `(userId, movieId)` (`409` si ya existe). |
| `PUT` / `PATCH` | `/api/v1/reviews/:id` | `Bearer` | Edita una reseña propia. |
| `DELETE` | `/api/v1/reviews/:id` | `Bearer` | Elimina una reseña propia (o cualquiera como `admin`). |
| `GET` | `/api/v1/notifications` | `Bearer` | Lista notificaciones recientes del usuario y globales junto con `unreadCount`. |
| `PATCH` | `/api/v1/notifications/read-all` | `Bearer` | Marca todas las notificaciones pendientes como vistas (`is_read = true`). |
| `PATCH` | `/api/v1/notifications/:id/read` | `Bearer` | Marca una notificación específica como vista. |
| `POST` | `/api/v1/notifications/reminders` | `Bearer` | Guarda un recordatorio real para eventos/estrenos evitando duplicados. |

### Plan con amigos

| Método | Ruta | Auth / Rol | Descripción |
|---|---|---|---|
| `POST` | `/api/v1/plans` | `Bearer` | Crea un plan con 2 a 5 funciones futuras de la misma película (`{ showtimeIds }`). Devuelve el código. |
| `GET` | `/api/v1/plans` | `Bearer` | Mis planes: los que creaste o en los que votaste (los 20 más recientes). |
| `GET` | `/api/v1/plans/:code` | `Bearer` | Opciones, precio por persona y nombres de pila de quienes votaron. Cualquiera con el código puede verlo. |
| `PUT` | `/api/v1/plans/:code/vote` | `Bearer` | Vota o cambia el voto (`{ showtimeId }`). El primer voto avisa al creador. |

### Membresías

| Método | Ruta | Auth / Rol | Descripción |
|---|---|---|---|
| `GET` | `/api/v1/memberships` | `Bearer` | Catálogo de planes disponibles (Plata, Oro, Diamante). |
| `GET` | `/api/v1/memberships/me` | `Bearer` | Membresías del usuario logueado. |
| `POST` | `/api/v1/memberships/subscribe` | `Bearer` | Suscribe al usuario a un plan (`{ membershipId }`). Pago simulado previo. `409` si ya hay una activa. |
| `POST` | `/api/v1/memberships/extend` | `Bearer` | Amplía/cambia a otro plan desde una membresía activa (`{ membershipId }`). Pago simulado previo. `404` si no hay activa. |
| `PATCH` | `/api/v1/memberships/me/cancel` | `Bearer` | Cancela la membresía activa del usuario. |

### Administración y Validación QR (`/api/v1/admin`)

Todos los endpoints bajo `/api/v1/admin` requieren `Bearer Token` con rol `admin`.

| Método | Ruta | Descripción |
|---|---|---|
| `GET` | `/api/v1/admin/stats` | Métricas KPI (películas, en cartelera, estrenos y reservas). |
| `GET` | `/api/v1/admin/tmdb/search` | Busca títulos directamente en TMDB para importar. |
| `POST` | `/api/v1/admin/movies/import-tmdb` | Importa película desde TMDB por `tmdbId` y emite notificación. |
| `POST` | `/api/v1/admin/catalog/sync` | Ejecuta sincronización incremental del catálogo (~28 títulos) y funciones. |
| `POST` / `PUT` / `DELETE` | `/api/v1/admin/movies(/:id)` | CRUD manual de películas. Borrar una con reservas la archiva. |
| `POST` / `PUT` / `DELETE` | `/api/v1/admin/events(/:id)` | CRUD de eventos especiales. |
| `POST` | `/api/v1/admin/cinemas` | Crea una nueva sucursal. |
| `POST` | `/api/v1/admin/rooms` | Crea una sala y autogenera sus 48 asientos (`A1`–`F8`). |
| `POST` | `/api/v1/admin/showtimes` | Programa una nueva función para película y sala (`409` si se solapa con otra). |
| `POST` | `/api/v1/admin/tickets/validate` | Valida un código QR (`MOV-XXXXXX`) con protección anti-reuso, desde 60 min antes de la función hasta que termina (`200` primer ingreso, `409` si ya fue validado o cancelado). |

---

## 7. Guía Rápida de Flujos Principales y Troubleshooting

### Flujo Completo de Boleto Digital, Escáner QR y Notificaciones

1. **Reserva en Auditorio 3D/2D (`usuario@moviesapp.com`):**
   - Entra a cualquier película en **Cartelera**, selecciona día (`Hoy`, `Mañana`) y horario, y elige tus butacas en la vista **2D** o **Vista 3D**.
   - Pulsa **Continuar al pago**, agrega dulcería si quieres y después **Pagar** (es simulado): verás tu código (`MOV-XXXXXX`) y subirán tus notificaciones en la campana del Header.
   - Abre **Mi Perfil → Mis Boletos** para visualizar tu **Pase Digital** con su código **QR escaneable**.
2. **Validación QR Anti-Reuso (`admin@moviesapp.com`):**
   - Inicia sesión como administrador, entra a **Admin → Escanear / Validar QR**.
   - Escanea el QR con la cámara o pega el código `MOV-XXXXXX`:
     - **Primer escaneo:** marca el boleto como `validated`, registra `validated_at` y `validated_by`, y muestra acceso aprobado (`200 OK`).
     - **Segundo escaneo del mismo QR:** el backend rechaza el ingreso con `409 Conflict` indicando la hora exacta en que ya fue utilizado.
3. **Recordatorios y Campana de Notificaciones:**
   - Pulsa **"Recordarme"** en cualquier tarjeta de **Eventos** o el icono de campana en **Estrenos**.
   - El badge rojo en la barra superior aumenta al instante; abre la campana para leer, marcar vista individualmente o pulsar **"Marcar todas como vistas"**.

### Comandos Útiles de Mantenimiento

```bash
# Ver logs en vivo del contenedor MySQL
docker compose logs -f

# Verificar estado de las 23 migraciones en backend/
cd backend && node ace migration:status

# Verificación estática de TypeScript y Flutter
cd backend && npm run typecheck
cd frontend && flutter analyze && flutter test

# Tests del backend (necesitan MySQL arriba; usan la base movies_app_test)
cd backend && npm test
```

Con un volumen de Docker nuevo la base de pruebas se crea sola. En uno que ya existía, créala una vez:

```bash
docker exec -i cinehub_mysql mysql -uroot -pcinehub_root_123 < docker/mysql-init/test-db.sql
```

### Reiniciar Base de Datos desde Cero

Si necesitas borrar todos los datos y volver a ejecutar las migraciones y el sembrado inicial automático:

```bash
docker compose down -v
docker compose up -d
# Espera unos segundos a que MySQL quede healthy (docker compose ps)
cd backend && node ace migration:run && npm run dev
```

### Solución de Problemas (Puertos ocupados)

- **Puerto `3306` (MySQL) ocupado:** Detén otro servidor MySQL local (`sudo systemctl stop mysql`) o cambia el mapeo en [`compose.yml`](./compose.yml) (por ejemplo `"3307:3306"`) y actualiza `DB_PORT=3307` en `backend/.env`.
- **Puerto `3333` (Backend API) ocupado:** Revisa qué proceso lo usa (`lsof -i :3333`) y detén la instancia previa o ajusta `PORT` en `backend/.env` (si cambias el puerto del backend, actualiza `localBaseUrl` en [`frontend/lib/core/constants/api_constants.dart`](./frontend/lib/core/constants/api_constants.dart)).
- **Puerto `8080` (Frontend Web) ocupado:** Libera el puerto (`lsof -i :8080`) o ejecuta Flutter en otro puerto disponible:
  ```bash
  cd frontend && flutter run -d chrome --web-port 8081
  ```
