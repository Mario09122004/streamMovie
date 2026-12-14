# CineHUB — Plataforma Integral de Cartelera, Reservas 3D y Gestión Cinematográfica

---

## 1. Portada y Ficha Técnica del Proyecto

| Campo | Detalle |
|---|---|
| **Nombre Oficial del Sistema** | **CineHUB** (`streamMovie`) |
| **Integrantes del Equipo** | `[Completar: Nombre(s) completo(s) de los integrantes]` |
| **Materia / Proyecto** | `[Completar: Nombre de la asignatura / Proyecto integrador]` |
| **Docente** | `[Completar: Nombre del docente]` |
| **Fecha de Entrega** | `[Completar: DD de Mes de YYYY]` |
| **Repositorio Base (GitHub)** | `https://github.com/Mario09122004/streamMovie.git` (`git@github.com:Mario09122004/streamMovie.git` · rama: `dv`) |

### 1.1 Descripción Ejecutiva

**CineHUB** es una plataforma multiplataforma (Web, Móvil y Escritorio) diseñada para ofrecer una experiencia cinematográfica completa de extremo a extremo. Permite a los clientes consultar la cartelera vigente con búsqueda difusa tolerante a errores y acentos, explorar próximos estrenos con cuenta regresiva, reproducir tráilers oficiales integrados, consultar sucursales y eventos especiales, marcar favoritos, publicar reseñas únicas, recibir recomendaciones personalizadas mediante un motor de afinidad (**PLUS**) y reservar butacas dentro de un auditorio interactivo con **vista 3D y 2D**, generando **Pases Digitales con códigos QR escaneables**.

Adicionalmente, incorpora un sistema de **Notificaciones Internas en tiempo real** con campana interactiva y recordatorios programados, así como un **Panel Administrativo** con importación y sincronización desde TMDB, creación de eventos con fecha/hora, gestión de sucursales/salas/funciones y un **Escáner Validador de QR con protección anti-reuso**.

### 1.2 Identidad Visual (Tokens Extraídos de `core/theme/`)

Todos los colores, tipografías y espaciados están centralizados en `frontend/lib/core/theme/` (`AppColors`, `AppTypography`, `AppSpacing`, `AppTheme`) sin estilos hardcodeados en vistas ni componentes:

| Token en `AppColors` | Código Hex / ARGB | Uso Principal en la Interfaz |
|---|---|---|
| `primary` | `#E50914` | Acento carmesí principal, insignia `HUB` del logotipo, botones primarios y alertas activas |
| `accentWarm` | `#F47521` | Indicadores cálidos, precios y etiquetas de cuenta regresiva |
| `secondary` | `#F5C518` | Acento dorado secundario y recordatorios activos |
| `darkBackground` | `#0A0A0C` | Fondo principal oscuro de toda la aplicación |
| `darkSurface` | `#141418` | Superficie de tarjetas, modales y menú móvil (`Drawer`) |
| `darkSurfaceElevated` | `#1D1D24` | Campos de entrada, chips, popover de notificaciones y tarjetas no leídas |
| `headerBackground` | `#0A0A0C` (92% opacidad) | Encabezado global superior (`CinemaTopBar`) |
| `textPrimary` | `#FFFFFF` | Títulos, encabezados y texto principal |
| `textSecondary` | `#A0A0A0` | Textos descriptivos, sinopsis y subtítulos |
| `textMuted` | `#70707A` | Metadatos secundarios, fechas y estados vistos |
| `success` | `#22C55E` | Validación exitosa de QR, confirmación y botón "Marcar vista" |
| `error` | `#EF4444` | Mensajes de error y validaciones fallidas |
| `info` | `#38BDF8` | Etiquetas informativas y categoría de maratones |

**Escala Tipográfica (`AppTypography` — `darkTextTheme`):**
- `heroTitle` (`displaySmall`): `26 px`, peso `800` (`letterSpacing: -0.4`)
- `headline` (`headlineMedium`): `20 px`, peso `700` (`letterSpacing: -0.3`)
- `title` (`titleLarge`): `16 px`, peso `600`
- `cardTitle` (`titleMedium`): `13 px`, peso `600`
- `body` (`bodyLarge`): `13.5 px`, alto de línea `1.45`
- `bodyMuted` (`bodyMedium`): `12 px`, alto de línea `1.4`
- `caption` (`bodySmall`): `11 px`
- `badge` (`labelSmall`): `10 px`, peso `700`

### 1.3 Stack Tecnológico Real

| Capa | Tecnologías y Paquetes del Proyecto |
|---|---|
| **Frontend Cliente** | **Flutter** (SDK Dart `^3.13.5`), patrón `ChangeNotifier` + `AppScope` (`InheritedWidget`), `http ^1.6.0`, `shared_preferences ^2.5.6`, `qr_flutter ^4.1.0`, `mobile_scanner ^7.5.0`, `url_launcher ^6.3.3`, `pointer_interceptor ^0.10.1+3`, `web ^1.1.2` |
| **Backend API** | **AdonisJS 6** (`@adonisjs/core ^6.18.0`), **TypeScript** `~5.8`, **Lucid ORM** (`@adonisjs/lucid ^21.6.1`), **VineJS** (`@vinejs/vine ^3.0.1`), **Access Tokens Bearer** (`@adonisjs/auth ^9.4.0`), `@adonisjs/cors ^2.2.1`, `luxon` |
| **Base de Datos** | **MySQL 8.4** (`utf8mb4_unicode_ci`) con **17 tablas** y **26 migraciones incrementales** |
| **Infraestructura** | **Docker & Docker Compose** (`compose.yml` para la instancia MySQL `8.4` `cinehub_mysql`) |
| **Proveedores Externos** | **TMDB API v3** (`es-MX`, opcional) encapsulada tras `ResilientCatalogAdapter` + catálogo interno de respaldo (`FallbackCatalogAdapter`, 26 películas pre-establecidas) |

---

## 2. Arquitectura del Sistema y Diagramas Técnicos

### 2.1 Arquitectura Hexagonal del Backend (`backend/`)

El servidor API sigue estrictamente la **Arquitectura Hexagonal (Puertos y Adaptadores)** dividida en tres anillos concéntricos con flujo de dependencias hacia el núcleo:

1. **Núcleo de Dominio (`app/core/domain/`):**
   - `entities/`: Entidades de negocio puras (`user_entity.ts`, `movie_entity.ts`, `cinema_entity.ts`, `booking_entity.ts`, `social_entity.ts`, `membership_entity.ts`) libres de dependencias ORM o HTTP.
   - `errors/`: Errores semánticos de dominio (`DomainError`, `ConflictError` `409`, `ResourceNotFoundError` `404`, `SeatAlreadyReservedError` `409`, `UnauthorizedActionError` `401/403`) capturados de forma centralizada por `app/exceptions/handler.ts`.
2. **Núcleo de Aplicación (`app/core/application/`):**
   - `ports/repositories/` y `ports/services/`: Interfaces TypeScript (`MovieRepositoryPort`, `ReservationRepositoryPort`, `SocialRepositoryPort`, `EventRepositoryPort`, `ShowtimeRepositoryPort`, `UserRepositoryPort`, `MovieCatalogProviderPort`, `MembershipRepositoryPort`, `PasswordHasherPort`, `TokenIssuerPort`).
   - `use_cases/` y `services/`: Casos de uso independientes (`RegisterUserUseCase`, `ListMoviesUseCase`, `GetMovieDetailsUseCase`, `ListRecommendationsUseCase`, `CreateReservationUseCase`, `ValidateTicketUseCase`, `NotificationsUseCases`, `EventsUseCases`, `ManageAdminCatalogUseCase`, `ImportTmdbMovieUseCase`, `SubscribeToMembershipUseCase`, `ExtendMembershipUseCase`, `ListMembershipsUseCase`, `ListMyMembershipsUseCase`, `CancelMyMembershipUseCase`) y motor de búsqueda difusa (`fuzzy_movie_search.ts`).
3. **Capa de Infraestructura (`app/infrastructure/`):**
   - `http/`: Controladores delgados, validadores **VineJS** (`auth_validator.ts`, `booking_validator.ts`, `event_validator.ts`, `movie_validator.ts`, `notification_validator.ts`, `user_validator.ts`, `validate_ticket_validator.ts`, `membership_validator.ts`) y middlewares (`auth_middleware.ts`, `admin_middleware.ts`, `force_json_response_middleware.ts`).
   - `database/lucid/`: Modelos Lucid ORM, mapeadores y repositorios concretos con transacciones ACID (`db.transaction()`).
   - `external/tmdb/`: `TmdbCatalogAdapter`, `FallbackCatalogAdapter` y `ResilientCatalogAdapter`.
   - `security/`, `container/` y `bootstrap/`: `AdonisPasswordHasher` (`scrypt`), `AdonisTokenIssuer`, `AppContainer` (inyección de dependencias) y `AutoBootstrapService` + `OperationsSeeder`.

### 2.2 Arquitectura Desacoplada por Capas en Flutter (`frontend/lib/`)

1. **`core/theme/` y `core/network/`:** Configuración visual (`AppTheme`), constantes REST (`ApiConstants`) y cliente HTTP centralizado (`ApiClient` con manejo automático de token Bearer y parseo de errores).
2. **`models/`:** Modelos inmutables con constructores `fromJson` defensivos y helpers de presentación (`MovieModel`, `ReservationModel`, `NotificationModel`, `EventModel`, `ShowtimeModel`, `SeatModel`, `UserModel`, `TicketValidationResult`).
3. **`services/`:** Capa única autorizada para realizar peticiones HTTP a través de `ApiClient` (`AuthService`, `MoviesService`, `BookingsService`, `EventsService`, `AdminService`, `MembershipService`).
4. **`controllers/`:** Clases `ChangeNotifier` registradas mediante `AppScope` (`AuthController`, `MoviesController`, `BookingController`, `NotificationsController`, `FavoritesController`, `EventsController`, `MovieDetailController`, `ProfileController`, `AdminController`, `NavigationController`, `MembershipController`). Contienen toda la lógica de estado, debouncing, validación de formularios y actualización optimista.
5. **`views/` y `components/`:** Widgets declarativos puros sin llamadas HTTP ni lógica de negocio; consumen únicamente controladores y tokens de `core/theme/`.

### 2.3 Diagrama 1 — Arquitectura General del Sistema

```mermaid
flowchart TB
    subgraph Frontend["Cliente Flutter (Web / Android / Desktop)"]
        Theme["core/theme (AppColors, AppTypography, AppTheme)"]
        Views["views/ (Pantallas Declarativas + AuthenticatedPageScaffold)"]
        Components["components/ (Auditorio 3D, Pase QR, Muro 3D, Campana)"]
        Controllers["controllers/ (ChangeNotifier + AppScope)"]
        Services["services/ (Auth, Movies, Bookings, Events, Admin)"]
        ApiClient["core/network/ApiClient (HTTP JSON + Bearer Token)"]

        Theme --> Views
        Theme --> Components
        Views --> Components
        Views --> Controllers
        Controllers --> Services --> ApiClient
    end

    subgraph Backend["Backend AdonisJS 6 (/api/v1)"]
        subgraph InfraIn["Infraestructura Entrada"]
            Routes["start/routes.ts + Middlewares (auth, admin, cors)"]
            Validators["VineJS Validators"]
            ControllersHTTP["HTTP Controllers (Delgados)"]
            Bootstrap["AutoBootstrapService + OperationsSeeder"]
        end

        subgraph Core["Núcleo Hexagonal"]
            UseCases["application/use_cases + fuzzy_movie_search"]
            Ports["application/ports (Repositories & Services)"]
            Domain["domain/ (Entities + DomainErrors)"]
        end

        subgraph InfraOut["Infraestructura Salida"]
            LucidRepos["Lucid Repositories + Transacciones ACID"]
            Tmdb["ResilientCatalogAdapter (TMDB v3 + Fallback)"]
            Security["AdonisPasswordHasher (scrypt) + AdonisTokenIssuer"]
        end

        Routes --> Validators --> ControllersHTTP --> UseCases
        Bootstrap --> UseCases
        UseCases --> Domain
        UseCases --> Ports
        LucidRepos -. implementa .-> Ports
        Tmdb -. implementa .-> Ports
        Security -. implementa .-> Ports
    end

    MySQL[("MySQL 8.4 Docker\n(cinehub_mysql / movies_app)")]
    TMDB["TMDB API v3 (es-MX, opcional)"]

    ApiClient -->|"HTTP REST JSON\nCORS + Bearer"| Routes
    LucidRepos -->|"Lucid ORM"| MySQL
    Tmdb -->|"HTTPS"| TMDB
```

> **Nota para Google Docs:** Renderiza este diagrama en [mermaid.live](https://mermaid.live), expórtalo como PNG de alta resolución y pégalo aquí como imagen en el documento final.

### 2.4 Diagrama 2 — Secuencia de Reserva 3D y Validación QR Anti-Reuso

```mermaid
sequenceDiagram
    actor Cliente as Usuario CineHUB
    actor Admin as Administrador CineHUB
    participant UI as Flutter App (SeatSelectionView / AdminScanner)
    participant API as AdonisJS Controller + VineJS
    participant UC as Use Cases (CreateReservation / ValidateTicket)
    participant DB as MySQL 8.4 (Transacción ACID)

    Cliente->>UI: Selecciona asientos en Auditorio 3D y confirma
    UI->>API: POST /api/v1/reservations { showtimeId, seatIds }
    API->>UC: CreateReservationUseCase.execute()
    UC->>DB: BEGIN TRANSACTION
    DB-->>DB: INSERT reservations (codigo MOV-XXXXXX, confirmed)
    DB-->>DB: INSERT reservation_seats (UNIQUE showtime_id, seat_id)
    alt Asiento ya ocupado por otro usuario
        DB-->>UC: ER_DUP_ENTRY
        UC-->>API: SeatAlreadyReservedError (409 Conflict)
        API-->>UI: 409 Conflict (asientos no disponibles)
    else Asientos libres
        DB-->>DB: INSERT notifications (Reservación confirmada)
        UC->>DB: COMMIT
        API-->>UI: 201 Created + ReservationEntity
        UI-->>Cliente: Muestra Pase Digital con QR real (qr_flutter)
    end

    Note over Admin,DB: Validación en entrada de sala mediante Panel Admin
    Admin->>UI: Escanea QR o ingresa código MOV-XXXXXX
    UI->>API: POST /api/v1/admin/tickets/validate { reservationCode }
    API->>UC: ValidateTicketUseCase.execute(code, adminId)
    UC->>DB: SELECT / UPDATE reservations WHERE reservation_code = ?
    alt Primer escaneo (status = confirmed)
        DB-->>UC: UPDATE status = 'validated', validated_at = NOW(), validated_by = adminId
        API-->>UI: 200 OK (Acceso autorizado + detalles de función y asientos)
    else Segundo escaneo o boleto ya validado (status = validated)
        UC-->>API: ConflictError ("Acceso denegado: ya fue utilizado el ...")
        API-->>UI: 409 Conflict (Bloqueo anti-reuso)
    else Boleto cancelado (status = cancelled)
        UC-->>API: ConflictError ("Este boleto fue cancelado")
        API-->>UI: 409 Conflict
    end
```

> **Nota para Google Docs:** Renderiza este diagrama en [mermaid.live](https://mermaid.live), expórtalo como PNG y sustituye este bloque en Google Docs para conservar la legibilidad de la secuencia.

---

## 3. Diseño y Diccionario de Base de Datos

El esquema `movies_app` se construye mediante **26 migraciones incrementales** en `backend/database/migrations/` y opera sobre **17 tablas relacionales**.

### 3.1 Diagrama 3 — Modelo Entidad-Relación (ER)

```mermaid
erDiagram
    users ||--o{ auth_access_tokens : "genera"
    users ||--o{ favorites : "marca"
    movies ||--o{ favorites : "recibe"
    users ||--o{ reviews : "publica (UNIQUE user_id, movie_id)"
    movies ||--o{ reviews : "tiene"
    movies ||--o{ movie_genres : "clasifica"
    genres ||--o{ movie_genres : "agrupa"
    cinemas ||--o{ rooms : "administra"
    rooms ||--o{ seats : "contiene"
    movies ||--o{ showtimes : "proyecta"
    rooms ||--o{ showtimes : "aloja"
    cinemas ||--o{ events : "sede"
    movies ||--o{ events : "vincula"
    users ||--o{ reservations : "reserva"
    users ||--o{ reservations : "valida (admin)"
    showtimes ||--o{ reservations : "asigna"
    reservations ||--o{ reservation_seats : "ocupa"
    showtimes ||--o{ reservation_seats : "bloquea"
    seats ||--o{ reservation_seats : "asigna"
    users ||--o{ notifications : "recibe"
    movies ||--o{ notifications : "relaciona"
    users ||--o{ memberships : "tiene"
    memberships ||--o{ user_memberships : "genera"
    users ||--o{ user_memberships : "adquiere"

    users {
        int id PK
        string full_name
        string email UK
        string password
        enum role
        string phone
        string avatar_url
        json preferred_genres
        timestamp created_at
        timestamp updated_at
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
        enum status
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
        enum room_type
        int total_rows
        int seats_per_row
    }
    seats {
        int id PK
        int room_id FK
        string row_label
        int seat_number
        string seat_code
        enum seat_type
    }
    showtimes {
        int id PK
        int movie_id FK
        int room_id FK
        datetime starts_at
        enum language
        enum format
        decimal price
        boolean is_active
    }
    events {
        int id PK
        string title
        text description
        enum event_type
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
        int showtime_id FK
        string reservation_code UK
        decimal total_amount
        enum status
        timestamp validated_at
        int validated_by FK
    }
    reservation_seats {
        int id PK
        int reservation_id FK
        int showtime_id FK
        int seat_id FK
        decimal price
    }
    notifications {
        int id PK
        int user_id FK
        string title
        text message
        enum type
        int related_movie_id FK
        boolean is_read
        timestamp scheduled_for
        boolean is_delivered
    }
    memberships {
        int id PK
        string name UK
        text description
        decimal price
        int duration_months
        decimal discount_percentage
        json benefits
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }
    user_memberships {
        int id PK
        int user_id FK
        int membership_id FK
        datetime starts_at
        datetime expires_at
        enum status "active | expired | cancelled"
        boolean auto_renew
        timestamp created_at
        timestamp updated_at
    }
```

> **Nota para Google Docs:** Renderiza este diagrama ER en [mermaid.live](https://mermaid.live) e insértalo como imagen antes del Diccionario de Datos.

### 3.2 Diccionario de Datos

#### Tabla `users`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador único del usuario |
| `full_name` | `VARCHAR(255)` | `NULL` | Nombre visible del usuario |
| `email` | `VARCHAR(254)` | `UNIQUE`, `NOT NULL` | Correo electrónico de acceso |
| `password` | `VARCHAR(255)` | `NOT NULL` | Hash seguro con algoritmo `scrypt` |
| `role` | `ENUM('user', 'admin')` | `NOT NULL`, `DEFAULT 'user'` | Rol del usuario en la plataforma |
| `phone` | `VARCHAR(30)` | `NULL` | Teléfono de contacto opcional |
| `avatar_url` | `VARCHAR(500)` | `NULL` | URL del avatar del perfil |
| `preferred_genres` | `JSON` | `NULL` | Arreglo de IDs de géneros favoritos para PLUS |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación del registro |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de última actualización |

#### Tabla `auth_access_tokens`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador del token |
| `tokenable_id` | `INT UNSIGNED` | `FK -> users.id (CASCADE)`, `NOT NULL` | Usuario propietario del token |
| `type` | `VARCHAR(255)` | `NOT NULL` | Tipo de token (`auth_token`) |
| `name` | `VARCHAR(255)` | `NULL` | Nombre descriptivo opcional |
| `hash` | `VARCHAR(255)` | `NOT NULL` | Hash SHA del token Bearer emitido |
| `abilities` | `TEXT` | `NOT NULL` | Permisos serializados |
| `created_at` | `TIMESTAMP` | `NULL` | Fecha de emisión |
| `updated_at` | `TIMESTAMP` | `NULL` | Última modificación |
| `last_used_at` | `TIMESTAMP` | `NULL` | Último acceso registrado |
| `expires_at` | `TIMESTAMP` | `NULL` | Fecha de expiración del token |

#### Tabla `genres`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador interno del género |
| `tmdb_id` | `INT UNSIGNED` | `UNIQUE`, `NULL` | ID equivalente en TMDB |
| `name` | `VARCHAR(100)` | `UNIQUE`, `NOT NULL` | Nombre del género (Acción, Drama, etc.) |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `movies`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de la película |
| `tmdb_id` | `INT UNSIGNED` | `UNIQUE`, `NULL` | Identificador único en TMDB |
| `title` | `VARCHAR(255)` | `NOT NULL` | Título visible en español |
| `synopsis` | `TEXT` | `NOT NULL` | Sinopsis de la obra |
| `poster_url` | `VARCHAR(500)` | `NULL` | URL del póster vertical |
| `backdrop_url` | `VARCHAR(500)` | `NULL` | URL del fondo horizontal |
| `classification` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'B'` | Clasificación por edad (`AA`, `A`, `B`, `B15`, `C`) |
| `duration_minutes` | `INT UNSIGNED` | `NOT NULL`, `DEFAULT 120` | Duración en minutos |
| `release_date` | `DATE` | `NOT NULL` | Fecha de estreno |
| `release_year` | `INT UNSIGNED` | `NOT NULL`, `INDEX` | Año de estreno para filtrado rápido |
| `trailer_url` | `VARCHAR(500)` | `NULL` | URL del tráiler oficial en YouTube |
| `tmdb_rating` | `DECIMAL(3,1)` | `NOT NULL`, `DEFAULT 0` | Calificación de referencia (`0.0` a `10.0`) |
| `status` | `ENUM('now_playing', 'upcoming', 'archived')` | `NOT NULL`, `DEFAULT 'now_playing'`, `INDEX` | Estado comercial en plataforma |
| `is_featured` | `BOOLEAN` | `NOT NULL`, `DEFAULT false`, `INDEX` | Destacada en carrusel principal |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de alta |
| `updated_at` | `TIMESTAMP` | `NULL` | Última actualización |

#### Tabla `movie_genres`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de relación |
| `movie_id` | `INT UNSIGNED` | `FK -> movies.id (CASCADE)`, `UNIQUE(movie_id, genre_id)` | Película asociada |
| `genre_id` | `INT UNSIGNED` | `FK -> genres.id (CASCADE)`, `UNIQUE(movie_id, genre_id)` | Género asociado |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `favorites`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador del favorito |
| `user_id` | `INT UNSIGNED` | `FK -> users.id (CASCADE)`, `UNIQUE(user_id, movie_id)` | Cliente propietario |
| `movie_id` | `INT UNSIGNED` | `FK -> movies.id (CASCADE)`, `UNIQUE(user_id, movie_id)` | Película marcada como favorita |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha en que se guardó |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `reviews`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de reseña |
| `user_id` | `INT UNSIGNED` | `FK -> users.id (CASCADE)`, `UNIQUE(user_id, movie_id)` | Autor de la reseña |
| `movie_id` | `INT UNSIGNED` | `FK -> movies.id (CASCADE)`, `UNIQUE(user_id, movie_id)`, `INDEX` | Película reseñada |
| `rating` | `INT UNSIGNED` | `NOT NULL` | Puntuación (`1` a `5` estrellas) |
| `comment` | `TEXT` | `NOT NULL` | Opinión escrita del usuario |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de publicación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de edición |

#### Tabla `cinemas`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de sucursal |
| `name` | `VARCHAR(150)` | `NOT NULL` | Nombre de sucursal (`CineHUB Paseo Durango`, etc.) |
| `address` | `VARCHAR(255)` | `NOT NULL` | Dirección física |
| `city` | `VARCHAR(100)` | `NOT NULL` | Ciudad sede |
| `latitude` | `DECIMAL(10,7)` | `NULL` | Latitud geográfica |
| `longitude` | `DECIMAL(10,7)` | `NULL` | Longitud geográfica |
| `phone` | `VARCHAR(30)` | `NULL` | Teléfono de atención |
| `image_url` | `VARCHAR(500)` | `NULL` | Imagen descriptiva del complejo |
| `is_active` | `BOOLEAN` | `NOT NULL`, `DEFAULT true` | Disponibilidad operativa |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de alta |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `rooms`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de sala |
| `cinema_id` | `INT UNSIGNED` | `FK -> cinemas.id (CASCADE)`, `NOT NULL` | Sucursal a la que pertenece |
| `name` | `VARCHAR(100)` | `NOT NULL` | Nombre de sala (ej. `Sala 1 IMAX`) |
| `room_type` | `ENUM('standard', 'vip', 'imax', '3d')` | `NOT NULL`, `DEFAULT 'standard'` | Categoría técnica de proyección |
| `total_rows` | `INT UNSIGNED` | `NOT NULL`, `DEFAULT 6` | Cantidad de filas (`A`–`F`) |
| `seats_per_row` | `INT UNSIGNED` | `NOT NULL`, `DEFAULT 8` | Asientos por fila (`1`–`8`) |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `seats`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador físico de butaca |
| `room_id` | `INT UNSIGNED` | `FK -> rooms.id (CASCADE)`, `UNIQUE(room_id, seat_code)` | Sala propietaria |
| `row_label` | `VARCHAR(5)` | `NOT NULL` | Letra de fila (`A`..`F`) |
| `seat_number` | `INT UNSIGNED` | `NOT NULL` | Número dentro de la fila |
| `seat_code` | `VARCHAR(10)` | `NOT NULL`, `UNIQUE(room_id, seat_code)` | Código legible de asiento (ej. `F8`) |
| `seat_type` | `ENUM('standard', 'vip', 'accessible')` | `NOT NULL`, `DEFAULT 'standard'` | Tipo de butaca |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `showtimes`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de función |
| `movie_id` | `INT UNSIGNED` | `FK -> movies.id (CASCADE)`, `NOT NULL`, `INDEX` | Película proyectada |
| `room_id` | `INT UNSIGNED` | `FK -> rooms.id (CASCADE)`, `NOT NULL` | Sala asignada |
| `starts_at` | `DATETIME` | `NOT NULL`, `INDEX` | Fecha y hora programada en UTC |
| `language` | `ENUM('SUB', 'DOB')` | `NOT NULL`, `DEFAULT 'SUB'` | Subtitulada o doblada |
| `format` | `ENUM('2D', '3D', 'IMAX', 'VIP')` | `NOT NULL`, `DEFAULT '2D'` | Formato de exhibición |
| `price` | `DECIMAL(8,2)` | `NOT NULL`, `DEFAULT 85.00` | Precio unitario por boleto (MXN) |
| `is_active` | `BOOLEAN` | `NOT NULL`, `DEFAULT true` | Estado de la función |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `events`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador del evento |
| `title` | `VARCHAR(200)` | `NOT NULL` | Título del evento especial |
| `description` | `TEXT` | `NOT NULL` | Descripción del evento |
| `event_type` | `ENUM('festival', 'premiere', 'marathon', 'special')` | `NOT NULL`, `DEFAULT 'special'` | Categoría del evento |
| `cinema_id` | `INT UNSIGNED` | `FK -> cinemas.id (SET NULL)`, `NULL` | Sucursal anfitriona |
| `movie_id` | `INT UNSIGNED` | `FK -> movies.id (SET NULL)`, `NULL` | Película vinculada opcional |
| `event_date` | `DATETIME` | `NOT NULL`, `INDEX` | Fecha y hora del evento (UTC) |
| `image_url` | `VARCHAR(500)` | `NULL` | Banner promocional |
| `price` | `DECIMAL(8,2)` | `NOT NULL`, `DEFAULT 0` | Costo del pase especial |
| `is_active` | `BOOLEAN` | `NOT NULL`, `DEFAULT true` | Vigencia del evento |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `reservations`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de reservación |
| `user_id` | `INT UNSIGNED` | `FK -> users.id (CASCADE)`, `NOT NULL`, `INDEX` | Comprador propietario del boleto |
| `showtime_id` | `INT UNSIGNED` | `FK -> showtimes.id (CASCADE)`, `NOT NULL` | Función reservada |
| `reservation_code` | `VARCHAR(32)` | `UNIQUE`, `NOT NULL` | Código único QR (`MOV-XXXXXX`) |
| `total_amount` | `DECIMAL(10,2)` | `NOT NULL` | Monto total pagado (MXN) |
| `status` | `ENUM('confirmed', 'cancelled', 'validated')` | `NOT NULL`, `DEFAULT 'confirmed'` | Estado del pase (confirmado, cancelado o validado) |
| `validated_at` | `TIMESTAMP` | `NULL` | Fecha y hora exacta de ingreso validado |
| `validated_by` | `INT UNSIGNED` | `FK -> users.id (SET NULL)`, `NULL` | Administrador que escaneó el boleto |
| `created_at` | `TIMESTAMP` | `NOT NULL`, `INDEX` | Fecha de emisión |
| `updated_at` | `TIMESTAMP` | `NULL` | Última modificación |

#### Tabla `reservation_seats`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de asiento ocupado |
| `reservation_id` | `INT UNSIGNED` | `FK -> reservations.id (CASCADE)`, `NOT NULL` | Reservación asociada |
| `showtime_id` | `INT UNSIGNED` | `FK -> showtimes.id (CASCADE)`, `UNIQUE(showtime_id, seat_id)` | Función asociada |
| `seat_id` | `INT UNSIGNED` | `FK -> seats.id (CASCADE)`, `UNIQUE(showtime_id, seat_id)` | Asiento bloqueado (evita doble venta) |
| `price` | `DECIMAL(8,2)` | `NOT NULL` | Precio aplicado al asiento |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de bloqueo |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `notifications`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de notificación |
| `user_id` | `INT UNSIGNED` | `FK -> users.id (CASCADE)`, `NULL`, `INDEX` | Destinatario específico (`NULL` = notificación global) |
| `title` | `VARCHAR(200)` | `NOT NULL` | Título breve de la alerta |
| `message` | `TEXT` | `NOT NULL` | Cuerpo detallado del aviso |
| `type` | `ENUM('release', 'event', 'reservation', 'promo', 'premiere', 'reminder')` | `NOT NULL`, `DEFAULT 'release'` | Categoría de notificación |
| `related_movie_id` | `INT UNSIGNED` | `FK -> movies.id (SET NULL)`, `NULL` | Película vinculada opcional |
| `is_read` | `BOOLEAN` | `NOT NULL`, `DEFAULT false`, `INDEX` | Estado leído / pendiente |
| `scheduled_for` | `TIMESTAMP` | `NULL`, `INDEX` | Hora programada para entrega diferida de recordatorios |
| `is_delivered` | `BOOLEAN` | `NOT NULL`, `DEFAULT true`, `INDEX` | Indica si ya se alcanzó `scheduled_for` |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación / activación |
| `updated_at` | `TIMESTAMP` | `NULL` | Fecha de actualización |

#### Tabla `memberships`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador del plan de membresía |
| `name` | `VARCHAR(80)` | `UNIQUE`, `NOT NULL` | Nombre del plan (`CineHUB Plata`, `CineHUB Oro`, `CineHUB Diamante`) |
| `description` | `TEXT` | `NOT NULL` | Descripción del plan y sus beneficios |
| `price` | `DECIMAL(8,2)` | `NOT NULL` | Precio de suscripción en MXN |
| `duration_months` | `INT` | `NOT NULL`, `DEFAULT 1` | Vigencia del plan en meses |
| `discount_percentage` | `DECIMAL(5,2)` | `NOT NULL`, `DEFAULT 0` | Descuento aplicado en boletos y dulcería |
| `benefits` | `JSON` | `NOT NULL` | Lista de beneficios del plan (ej. `descuento_boletos`, `descuento_dulceria`, `prelacion_estrenos`) |
| `is_active` | `BOOLEAN` | `NOT NULL`, `DEFAULT true` | Plan disponible para suscripción |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de alta |
| `updated_at` | `TIMESTAMP` | `NULL` | Última actualización |

#### Tabla `user_memberships`
| Campo | Tipo de dato | Restricciones | Descripción funcional |
|---|---|---|---|
| `id` | `INT UNSIGNED AUTO_INCREMENT` | `PK`, `NOT NULL` | Identificador de la suscripción del usuario |
| `user_id` | `INT UNSIGNED` | `FK -> users.id (CASCADE)`, `NOT NULL` | Cliente propietario de la membresía |
| `membership_id` | `INT UNSIGNED` | `FK -> memberships.id`, `NOT NULL` | Plan de membresía contratado |
| `starts_at` | `DATETIME` | `NOT NULL` | Fecha y hora de inicio de vigencia |
| `expires_at` | `DATETIME` | `NOT NULL` | Fecha y hora de expiración |
| `status` | `ENUM('active', 'expired', 'cancelled')` | `NOT NULL`, `DEFAULT 'active'` | Estado de la suscripción |
| `auto_renew` | `BOOLEAN` | `NOT NULL`, `DEFAULT false` | Renovación automática al expirar |
| `created_at` | `TIMESTAMP` | `NOT NULL` | Fecha de creación |
| `updated_at` | `TIMESTAMP` | `NULL` | Última actualización |

### 3.3 Datos Iniciales Sembrados por `AutoBootstrapService`

Al iniciar AdonisJS (`backend/providers/app_provider.ts` → `AutoBootstrapService.run()`), el sistema verifica si la base cuenta con menos de `25` películas y ejecuta una sincronización incremental no destructiva:

- **Cuentas demo:** `Administrador CineHUB` (`admin@moviesapp.com` / rol `admin`) y `Usuario CineHUB` (`usuario@moviesapp.com` / rol `user`), ambas con contraseña `Movies2026!` hasheada mediante `scrypt`.
- **Catálogo cinematográfico:** Descarga páginas 1 y 2 en `es-MX` desde TMDB (`now_playing`, `upcoming` y `popular`) hasta reunir **~28 películas** únicas (o **26 registros pre-establecidos** desde `FallbackCatalogAdapter` si `TMDB_API_KEY` está vacío), preservando usuarios, boletos, reseñas y favoritos previos.
- **Sucursales, salas y butacas (`OperationsSeeder`):** Crea `CineHUB Paseo Durango` (Salas Tradicional, VIP, IMAX), `CineHUB Centro Histórico` (Salas Clásica, 3D) y `CineHUB Galerías Norte` (Salas Tradicional, VIP Lounge), generando automáticamente **48 asientos** (`A1`–`F8`) por sala.
- **Funciones, eventos y actividad social:** Genera funciones repartidas entre **Hoy y Mañana** (`2D`, `3D`, `IMAX`, `VIP`) para toda película en cartelera activa, **4 categorías de eventos** (`festival`, `premiere`, `marathon`, `special`), una reseña inicial y notificaciones de bienvenida.
- **Catálogo de membresías:** Siembra los planes `CineHUB Plata` ($99 MXN, 10 %), `CineHUB Oro` ($149 MXN, 15 %) y `CineHUB Diamante` ($199 MXN, 20 %), todos con vigencia de 1 mes y descuento aplicado automáticamente en boletos y dulcería.

---

## 4. Documentación de la API REST (`/api/v1`)

Todas las rutas se sirven bajo `http://localhost:3333/api/v1` (y devuelven formato JSON forzado).

### 4.1 Autenticación, Salud y Perfil

| Método | Endpoint (`/api/v1/...`) | Acceso / Rol | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|---|
| `GET` | `/api/v1/health` | Pública | Ninguno | `200 OK` (`{ status: 'ok', service: 'cinehub-api', timestamp }`) |
| `POST` | `/api/v1/auth/register` | Pública | `{ fullName (2..120), email (email <=254), password (6..100), phone? (nullable <=30) }` | `201 Created` (`token`, `user` con rol `user`), `409` correo duplicado, `422` validación |
| `POST` | `/api/v1/auth/login` | Pública | `{ email (email), password (min 1) }` | `200 OK` (`token`, `user`), `401` credenciales inválidas, `422` validación |
| `POST` | `/api/v1/auth/logout` | `Bearer` | Encabezado `Authorization: Bearer <token>` | `200 OK` revocando token, `401` sin sesión |
| `GET` | `/api/v1/users/me` | `Bearer` | Encabezado `Authorization` | `200 OK` (`{ user }`), `401` |
| `PATCH` / `PUT` | `/api/v1/users/me` | `Bearer` | `{ fullName? (2..120), phone? (nullable <=30), avatarUrl? (url <=500), preferredGenres? (number[] >0) }` | `200 OK` perfil actualizado, `401`, `422` |

### 4.2 Catálogo, Búsqueda Difusa y Estrenos

| Método | Endpoint (`/api/v1/...`) | Acceso / Rol | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|---|
| `GET` | `/api/v1/genres` | Pública | Ninguno | `200 OK` (`{ data: GenreEntity[] }`) |
| `GET` | `/api/v1/movies` | Pública | Query: `search`/`q` (búsqueda difusa), `year`, `genre_id`, `status`, `featured`, `sort`, `page`, `limit` | `200 OK` (`{ data, meta }`) |
| `GET` | `/api/v1/movies/upcoming` | Pública | Ninguno | `200 OK` próximos estrenos ordenados por fecha |
| `GET` | `/api/v1/movies/search` | Pública | Alias de `GET /movies` (query `q` o `search`) | `200 OK` (`{ data, meta }`) |
| `GET` | `/api/v1/movies/:id` | Opcional (`auth.check`) | Param `id` (película) | `200 OK` detalle completo, tráiler, `isFavorite`, reseñas y horarios; `404` |

### 4.3 Eventos y Sucursales

| Método | Endpoint (`/api/v1/...`) | Acceso / Rol | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|---|
| `GET` | `/api/v1/events` | Pública | Query opcional `type` (`festival`, `premiere`, `marathon`, `special`) | `200 OK` (`{ data: CinemaEventEntity[] }`) |
| `GET` | `/api/v1/events/:id` | Pública | Param `id` | `200 OK` detalle de evento; `404` |
| `POST` | `/api/v1/events` | `Bearer + admin` | `{ title (3..200), description (min 5), eventType, cinemaId?, movieId?, eventDate (ISO min 10), imageUrl?, price?, isActive? }` | `201 Created` + notificación global; `401`, `403`, `422` |
| `GET` | `/api/v1/cinemas` | Pública | Ninguno | `200 OK` sucursales activas con salas |
| `GET` | `/api/v1/cinemas/:id` | Pública | Param `id` | `200 OK` sucursal y salas; `404` |

### 4.4 Funciones, Asientos y Reservaciones

| Método | Endpoint (`/api/v1/...`) | Acceso / Rol | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|---|
| `GET` | `/api/v1/showtimes` | Pública | Query opcional: `movie_id`, `cinema_id`, `date` (`YYYY-MM-DD`) | `200 OK` (`{ data: ShowtimeEntity[] }`) |
| `GET` | `/api/v1/showtimes/:id` | Pública | Param `id` (función) | `200 OK` función con mapa de asientos (`isOccupied`); `404` |
| `POST` | `/api/v1/reservations` | `Bearer` | `{ showtimeId (>0), seatIds (array 1..10 de IDs >0) }` | `201 Created` boleto + código `MOV-XXXXXX`; `409` asientos ocupados; `422` |
| `GET` | `/api/v1/reservations/me` | `Bearer` | Encabezado `Authorization` | `200 OK` boletos enriquecidos (`posterUrl`, `showtimeDate`, `showtimeTime`, `format`, `seats`) |
| `PATCH` | `/api/v1/reservations/:id/cancel` | `Bearer` | Param `id` (reservación propia) | `200 OK` estado `cancelled` y liberación de asientos; `404`, `409` |

### 4.5 Favoritos y Reseñas

| Método | Endpoint (`/api/v1/...`) | Acceso / Rol | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|---|
| `GET` | `/api/v1/favorites` | `Bearer` | Encabezado `Authorization` | `200 OK` lista de películas favoritas |
| `POST` | `/api/v1/favorites` | `Bearer` | `{ movieId (>0) }` | `201 Created`, `401`, `422` |
| `DELETE` | `/api/v1/favorites/:id` | `Bearer` | Param `id` (registro favorito o `movieId`) | `200 OK`, `401` |
| `GET` | `/api/v1/reviews` | Pública | Query opcional `movie_id` | `200 OK` lista de reseñas |
| `POST` | `/api/v1/reviews` | `Bearer` | `{ movieId (>0), rating (1..5), comment (3..1000) }` | `201 Created`; `409 Conflict` si ya reseñó la película; `422` |
| `PUT` / `PATCH` | `/api/v1/reviews/:id` | `Bearer` | `{ rating (1..5), comment (3..1000) }` | `200 OK` reseña actualizada; `403`, `404`, `422` |
| `DELETE` | `/api/v1/reviews/:id` | `Bearer` | Param `id` (autor o `admin`) | `200 OK`, `403`, `404` |

### 4.6 Notificaciones Internas y Recomendaciones Inteligentes (PLUS)

| Método | Endpoint (`/api/v1/...`) | Acceso / Rol | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|---|
| `GET` | `/api/v1/notifications` | `Bearer` | Encabezado `Authorization` | `200 OK` (`{ data, unreadCount }`, activa alertas vencidas al vuelo) |
| `PATCH` | `/api/v1/notifications/read-all` | `Bearer` | Encabezado `Authorization` | `200 OK` (`{ data: { updatedCount } }`) |
| `PATCH` | `/api/v1/notifications/:id/read` | `Bearer` | Param `id` | `200 OK` notificación con `isRead: true`; `404` |
| `POST` | `/api/v1/notifications/reminders` | `Bearer` | `{ title (2..200), message (2..500), relatedMovieId?, scheduledFor?, scheduledTitle?, scheduledMessage? }` | `201 Created` o `200 OK` si ya existía (`created`, `scheduled`); `422` |
| `GET` | `/api/v1/recommendations` | Opcional (`auth.check`) | Token Bearer opcional | `200 OK` Top 5 con `matchPercentage`, `recommendationReason` e `isColdStart` |

### 4.7 Panel Administrativo y Escáner QR (`/api/v1/admin`)

Todos los endpoints bajo `/api/v1/admin` requieren `Bearer Token` + rol `admin` (`401` sin token, `403` si es `user`).

| Método | Endpoint (`/api/v1/admin/...`) | Acceso / Rol | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|---|
| `GET` | `/api/v1/admin/stats` | `Bearer + admin` | Ninguno | `200 OK` métricas (`totalMovies`, `nowPlaying`, `upcoming`, `totalReservations`) |
| `GET` | `/api/v1/admin/tmdb/search` | `Bearer + admin` | Query `q` | `200 OK` resultados TMDB o respaldo local |
| `POST` | `/api/v1/admin/movies/import-tmdb` | `Bearer + admin` | `{ tmdbId (>0), status?, isFeatured?, classification? }` | `201 Created` + notificación global; `409` si ya existe |
| `POST` | `/api/v1/admin/catalog/sync` | `Bearer + admin` | Sin body obligatorio | `200 OK` sincronización incremental (~28 películas y funciones) |
| `POST` | `/api/v1/admin/movies` | `Bearer + admin` | `{ tmdbId?, title, synopsis, posterUrl?, backdropUrl?, classification?, durationMinutes (1..600), releaseDate (YYYY-MM-DD), releaseYear?, trailerUrl?, tmdbRating?, status?, isFeatured?, genreIds? }` | `201 Created`, `409`, `422` |
| `PUT` | `/api/v1/admin/movies/:id` | `Bearer + admin` | Campos opcionales de película | `200 OK`, `404`, `422` |
| `DELETE` | `/api/v1/admin/movies/:id` | `Bearer + admin` | Param `id` | `200 OK`, `404` |
| `POST` | `/api/v1/admin/events` | `Bearer + admin` | Validación `createEventValidator` | `201 Created` + notificación global |
| `PUT` | `/api/v1/admin/events/:id` | `Bearer + admin` | Validación `updateEventValidator` | `200 OK`, `404` |
| `DELETE` | `/api/v1/admin/events/:id` | `Bearer + admin` | Param `id` | `200 OK`, `404` |
| `POST` | `/api/v1/admin/cinemas` | `Bearer + admin` | `{ name, address, city, phone? }` | `201 Created`, `422` |
| `POST` | `/api/v1/admin/rooms` | `Bearer + admin` | `{ cinemaId, name, roomType, totalRows?, seatsPerRow? }` | `201 Created` sala + 48 asientos autogenerados |
| `POST` | `/api/v1/admin/showtimes` | `Bearer + admin` | `{ movieId, roomId, startsAt, language, format, price }` | `201 Created`, `422` |
| `POST` | `/api/v1/admin/tickets/validate` | `Bearer + admin` | `{ reservationCode (4..64) }` | `200 OK` primer ingreso (`validated`); `404` inexistente; `409` cancelado o ya usado |

### 4.8 Membresías (`/api/v1/memberships`)

Todos los endpoints de esta sección requieren `Bearer Token` (`401` sin sesión).

| Método | Endpoint (`/api/v1/...`) | Parámetros o Body (Validación VineJS) | Respuesta / Códigos HTTP |
|---|---|---|---|
| `GET` | `/api/v1/memberships` | Ninguno | `200 OK` (`{ data: MembershipEntity[] }`) — catálogo de planes activos (Plata, Oro, Diamante) |
| `GET` | `/api/v1/memberships/me` | Encabezado `Authorization` | `200 OK` (`{ data: UserMembershipEntity[] }`) — membresías del usuario logueado |
| `POST` | `/api/v1/memberships/subscribe` | `{ membershipId (>0) }` | `201 Created` membresía activada (`startsAt` = ahora, `expiresAt` = ahora + duración); `409 Conflict` si ya tiene una activa; `422` validación |
| `POST` | `/api/v1/memberships/extend` | `{ membershipId (>0) }` | `200 OK` membresía ampliada al plan seleccionado (cancela la activa y crea una nueva); `404` si no hay membresía activa; `422` validación |
| `PATCH` | `/api/v1/memberships/me/cancel` | Encabezado `Authorization` | `200 OK` membresía cancelada; `404` si no hay activa; `422` |

**Reglas de negocio:**
- Un usuario solo puede tener una membresía activa a la vez; al suscribirse o ampliar se exige pago simulado previo desde la app (sin guardar datos de tarjeta).
- Al ampliar (`extend`) se cancela la membresía vigente y se crea la nueva con el plan elegido, partiendo desde el momento de la ampliación.
- No se permite suscribirse ni ampliar al mismo plan que ya se tiene activo; la app bloquea el botón con el aviso "Ya tienes este plan".
- Mientras la membresía esté activa, su `discount_percentage` se aplica automáticamente al total de boletos y dulcería.

---

## 5. Evidencia Real de Peticiones HTTP, Middlewares y Validadores VineJS

Las siguientes pruebas fueron ejecutadas directamente contra el servidor AdonisJS 6 en `http://localhost:3333/api/v1` conectado a MySQL 8.4. Los tokens reales se enmascaran como `<TOKEN_JWT>`.

**Capas de seguridad y validación verificadas:**
- **Middleware `auth`** (`backend/app/infrastructure/http/middleware/auth_middleware.ts`): Protege rutas privadas exigiendo `Bearer Token` válido (`401 Unauthorized`).
- **Middleware `admin`** (`backend/app/infrastructure/http/middleware/admin_middleware.ts`): Restringe `/api/v1/admin/*` y creación de eventos exclusivamente a cuentas con `role === 'admin'` (`403 Forbidden`).
- **Validadores VineJS** (`backend/app/infrastructure/http/validators/`): `auth_validator.ts`, `booking_validator.ts`, `event_validator.ts`, `movie_validator.ts`, `notification_validator.ts`, `user_validator.ts` y `validate_ticket_validator.ts` (`422 Unprocessable Entity`).

### Flujo 1: Autenticación (`POST /api/v1/auth/login`)

#### 1.1 Inicio de sesión — Usuario Cliente (`user`)
- **Endpoint y Descripción:** `POST /api/v1/auth/login` — Autentica al usuario estándar y devuelve Bearer Token + datos de perfil.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"usuario@moviesapp.com","password":"Movies2026!"}'
```
- **Request Body (JSON):**
```json
{
  "email": "usuario@moviesapp.com",
  "password": "Movies2026!"
}
```
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "message": "Inicio de sesión exitoso.",
  "type": "bearer",
  "token": "<TOKEN_JWT>",
  "user": {
    "id": 2,
    "fullName": "Usuario CineHUB",
    "email": "usuario@moviesapp.com",
    "role": "user",
    "phone": "618-100-0002",
    "avatarUrl": null,
    "preferredGenres": []
  }
}
```

#### 1.2 Inicio de sesión — Administrador (`admin`)
- **Endpoint y Descripción:** `POST /api/v1/auth/login` — Autentica al administrador para habilitar operaciones en `/api/v1/admin/*`.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@moviesapp.com","password":"Movies2026!"}'
```
- **Request Body (JSON):**
```json
{
  "email": "admin@moviesapp.com",
  "password": "Movies2026!"
}
```
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "message": "Inicio de sesión exitoso.",
  "type": "bearer",
  "token": "<TOKEN_JWT>",
  "user": {
    "id": 1,
    "fullName": "Administrador CineHUB",
    "email": "admin@moviesapp.com",
    "role": "admin",
    "phone": "618-100-0001",
    "avatarUrl": null,
    "preferredGenres": []
  }
}
```

---

### Flujo 2: Middleware `auth` — Acceso sin Token (`GET /api/v1/reservations/me`)

- **Endpoint y Descripción:** `GET /api/v1/reservations/me` — Petición a ruta protegida sin encabezado `Authorization`, bloqueada por `AuthMiddleware`.
- **Comando `curl`:**
```bash
curl -s -i http://localhost:3333/api/v1/reservations/me
```
- **Request Body (JSON):** *No aplica (`GET` sin token).*
- **Status HTTP:** `401 Unauthorized`
- **Response Body (JSON):**
```json
{
  "errors": [
    {
      "message": "Unauthorized access"
    }
  ]
}
```

---

### Flujo 3: Middleware `admin` — Protección por Rol (`POST /api/v1/admin/tickets/validate`)

- **Endpoint y Descripción:** `POST /api/v1/admin/tickets/validate` — Petición autenticada con cuenta `user` estándar hacia endpoint administrativo, rechazada por `AdminMiddleware`.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/admin/tickets/validate \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"reservationCode":"MOV-000001"}'
```
- **Request Body (JSON):**
```json
{
  "reservationCode": "MOV-000001"
}
```
- **Status HTTP:** `403 Forbidden`
- **Response Body (JSON):**
```json
{
  "message": "Acceso denegado. Se requiere rol de administrador."
}
```

---

### Flujo 4: Validación de Entradas con VineJS (`POST /api/v1/reviews`)

- **Endpoint y Descripción:** `POST /api/v1/reviews` — Envío de `rating: 9` (fuera de `1..5`) y `comment: "ok"` (`< 3` caracteres) para demostrar el rechazo de `createReviewValidator` (`booking_validator.ts`).
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/reviews \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"movieId":0,"rating":9,"comment":"ok"}'
```
- **Request Body (JSON):**
```json
{
  "movieId": 0,
  "rating": 9,
  "comment": "ok"
}
```
- **Status HTTP:** `422 Unprocessable Entity`
- **Response Body (JSON):**
```json
{
  "errors": [
    {
      "message": "The rating field must not be greater than 5",
      "rule": "max",
      "field": "rating",
      "meta": {
        "max": 5
      }
    },
    {
      "message": "The comment field must have at least 3 characters",
      "rule": "minLength",
      "field": "comment",
      "meta": {
        "min": 3
      }
    }
  ]
}
```

---

### Flujo 5: Consulta de Cartelera y Eventos (`GET /api/v1/movies` y `GET /api/v1/events`)

#### 5.1 Catálogo Público de Películas
- **Endpoint y Descripción:** `GET /api/v1/movies?limit=50` — Consulta pública sin token del catálogo completo (`28` películas en BD; se muestran los 2 primeros objetos completos).
- **Comando `curl`:**
```bash
curl -s "http://localhost:3333/api/v1/movies?limit=50"
```
- **Request Body (JSON):** *No aplica (`GET` con parámetro query `limit=50`).*
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "meta": {
    "total": 28,
    "perPage": 50,
    "currentPage": 1,
    "lastPage": 1
  },
  "data": [
    {
      "id": 1,
      "tmdbId": 1300968,
      "title": "Los Juegos del Hambre: Amanecer en la cosecha",
      "synopsis": "Ambientada décadas antes de los eventos liderados por Katniss y Peeta, la historia sigue a Haymitch Abernathy, el enigmático ganador del 50° Torneo de Los juegos del hambre, en una versión más brutal y decisiva de la competencia. La película también mostrará la primera aparición televisiva de Caesar Flickerman, cuya cobertura transformará para siempre la forma en que Panem vive los Juegos.",
      "posterUrl": "https://image.tmdb.org/t/p/w500/8K4lZ5oepk3kArMWfQuqSegxSRe.jpg",
      "backdropUrl": "https://image.tmdb.org/t/p/original/aqFZcr2dxSZ2UwWSo1WC6C0rwDf.jpg",
      "classification": "B",
      "durationMinutes": 159,
      "formattedDuration": "2h 39m",
      "releaseDate": "2026-11-18",
      "releaseYear": 2026,
      "trailerUrl": "https://www.youtube.com/watch?v=Dr060OLTodE",
      "tmdbRating": 7.7,
      "status": "now_playing",
      "isFeatured": true,
      "genres": [
        { "id": 1, "tmdbId": 878, "name": "Ciencia ficción" },
        { "id": 2, "tmdbId": 28, "name": "Acción" },
        { "id": 3, "tmdbId": 12, "name": "Aventura" }
      ]
    },
    {
      "id": 13,
      "tmdbId": 1567605,
      "title": "Ebenezer: Los fantasmas de Navidad",
      "synopsis": "Una emocionante historia de fantasmas ambientada en el Londres de Dickens, que sigue el viaje sobrenatural de un hombre para enfrentar su pasado, presente y futuro mientras lucha por una segunda oportunidad de redención.",
      "posterUrl": "https://image.tmdb.org/t/p/w500/ekfB30eDEJAHHEW7yI4gLcq0k3A.jpg",
      "backdropUrl": "https://image.tmdb.org/t/p/original/274ahmbkJSzdmcWrWSTu9DFv5rp.jpg",
      "classification": "B",
      "durationMinutes": 115,
      "formattedDuration": "1h 55m",
      "releaseDate": "2026-11-11",
      "releaseYear": 2026,
      "trailerUrl": "https://www.youtube.com/watch?v=D-n-lqKVr78",
      "tmdbRating": 7.5,
      "status": "now_playing",
      "isFeatured": true,
      "genres": [
        { "id": 6, "tmdbId": 14, "name": "Fantasía" },
        { "id": 8, "tmdbId": 35, "name": "Comedia" }
      ]
    }
  ],
  "_summary": "Total devuelto en catalogo: 28 peliculas"
}
```

#### 5.2 Eventos Especiales
- **Endpoint y Descripción:** `GET /api/v1/events` — Lista eventos activos cubriendo las 4 categorías (`festival`, `marathon`, `premiere`, `special`; `10` registros en total).
- **Comando `curl`:**
```bash
curl -s http://localhost:3333/api/v1/events
```
- **Request Body (JSON):** *No aplica (`GET`).*
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "data": [
    {
      "id": 1,
      "title": "Festival de Cine Fantástico y Sci-Fi 2026",
      "description": "Tres días de proyecciones especiales, charlas y funciones nocturnas IMAX.",
      "eventType": "festival",
      "cinemaId": 1,
      "movieId": 1,
      "eventDate": "2026-12-10T19:00:01.000+00:00",
      "imageUrl": "https://image.tmdb.org/t/p/original/aqFZcr2dxSZ2UwWSo1WC6C0rwDf.jpg",
      "price": 220,
      "cinemaName": "CineHUB Paseo Durango",
      "movieTitle": "Los Juegos del Hambre: Amanecer en la cosecha"
    },
    {
      "id": 7,
      "title": "Mazinkaiser",
      "description": "Revive la gran aventura de Koji con Mazinkaiser",
      "eventType": "festival",
      "cinemaId": 2,
      "movieId": null,
      "eventDate": "2026-12-10T19:30:00.000+00:00",
      "imageUrl": "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTG9iEjo6swC3yg9OfJQ_GpU6Qua_LcmPLn5RUIHzuYhQ&s=10",
      "price": 2000,
      "cinemaName": "CineHUB Centro Histórico",
      "movieTitle": null
    }
  ],
  "_categories_present": ["festival", "marathon", "premiere", "special"],
  "_total_events": 10
}
```

---

### Flujo 6: Reseña Única y Protección contra Duplicados (`POST /api/v1/reviews`)

#### 6.1 Publicación Válida de Reseña
- **Endpoint y Descripción:** `POST /api/v1/reviews` — Crea la reseña única del usuario para la película `13`.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/reviews \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"movieId":13,"rating":5,"comment":"Excelente fotografia, sonido envolvente y gran ritmo."}'
```
- **Request Body (JSON):**
```json
{
  "movieId": 13,
  "rating": 5,
  "comment": "Excelente fotografia, sonido envolvente y gran ritmo."
}
```
- **Status HTTP:** `201 Created`
- **Response Body (JSON):**
```json
{
  "message": "Reseña publicada correctamente.",
  "data": {
    "id": 10,
    "userId": 2,
    "movieId": 13,
    "rating": 5,
    "comment": "Excelente fotografia, sonido envolvente y gran ritmo.",
    "authorName": "Usuario CineHUB",
    "createdAt": "2026-12-06T17:34:46.223+00:00"
  }
}
```

#### 6.2 Bloqueo ante Segundo Intento de Reseña
- **Endpoint y Descripción:** `POST /api/v1/reviews` — Al enviar una segunda reseña para la misma película y usuario, se bloquea por unicidad (`409 Conflict`).
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/reviews \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"movieId":13,"rating":5,"comment":"Excelente fotografia, sonido envolvente y gran ritmo."}'
```
- **Request Body (JSON):**
```json
{
  "movieId": 13,
  "rating": 5,
  "comment": "Excelente fotografia, sonido envolvente y gran ritmo."
}
```
- **Status HTTP:** `409 Conflict`
- **Response Body (JSON):**
```json
{
  "code": "CONFLICT",
  "message": "Ya has publicado una reseña para esta película"
}
```

---

### Flujo 7: Reserva de Asientos y Bloqueo de Lugares Ocupados (`POST /api/v1/reservations`)

#### 7.1 Confirmación de Reservación en Transacción ACID
- **Endpoint y Descripción:** `POST /api/v1/reservations` — Reserva los asientos `[49, 50]` (`A1`, `A2`) en la función `7` (`Sala 2 VIP`, `CineHUB Paseo Durango`), generando el código `MOV-9FE513`.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/reservations \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"showtimeId":7,"seatIds":[49,50]}'
```
- **Request Body (JSON):**
```json
{
  "showtimeId": 7,
  "seatIds": [49, 50]
}
```
- **Status HTTP:** `201 Created`
- **Response Body (JSON):**
```json
{
  "message": "Reservación confirmada exitosamente.",
  "data": {
    "id": 11,
    "userId": 2,
    "showtimeId": 7,
    "reservationCode": "MOV-9FE513",
    "totalAmount": 370,
    "status": "confirmed",
    "createdAt": "2026-12-06T17:34:46.296+00:00",
    "validatedAt": null,
    "validatedBy": null,
    "showtime": {
      "id": 7,
      "movieId": 1,
      "roomId": 2,
      "startsAt": "2026-12-06T17:15:00.000+00:00",
      "date": "2026-12-06",
      "time": "17:15",
      "language": "SUB",
      "format": "VIP",
      "price": 185,
      "movieTitle": "Los Juegos del Hambre: Amanecer en la cosecha",
      "moviePosterUrl": "https://image.tmdb.org/t/p/w500/8K4lZ5oepk3kArMWfQuqSegxSRe.jpg",
      "movieClassification": "B",
      "movieDuration": "2h 39m",
      "cinemaName": "CineHUB Paseo Durango",
      "roomName": "Sala 2 VIP"
    },
    "seats": [
      { "id": 19, "seatId": 49, "seatCode": "A1", "price": 185 },
      { "id": 20, "seatId": 50, "seatCode": "A2", "price": 185 }
    ]
  }
}
```

#### 7.2 Bloqueo ante Reserva de Asientos ya Ocupados
- **Endpoint y Descripción:** `POST /api/v1/reservations` — Rechazo inmediato con `409 Conflict` cuando se intenta reservar nuevamente `[49, 50]` en la función `7`.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/reservations \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"showtimeId":7,"seatIds":[49,50]}'
```
- **Request Body (JSON):**
```json
{
  "showtimeId": 7,
  "seatIds": [49, 50]
}
```
- **Status HTTP:** `409 Conflict`
- **Response Body (JSON):**
```json
{
  "code": "SEAT_ALREADY_RESERVED",
  "message": "Uno o más asientos seleccionados ya fueron reservados."
}
```

---

### Flujo 8: Validación QR por Administrador y Anti-Reuso (`POST /api/v1/admin/tickets/validate`)

#### 8.1 Primer Escaneo Válido
- **Endpoint y Descripción:** `POST /api/v1/admin/tickets/validate` — El administrador valida por primera vez el código `MOV-9FE513`; cambia el boleto a `validated`.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/admin/tickets/validate \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"reservationCode":"MOV-9FE513"}'
```
- **Request Body (JSON):**
```json
{
  "reservationCode": "MOV-9FE513"
}
```
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "message": "Acceso autorizado.",
  "data": {
    "reservationId": 11,
    "reservationCode": "MOV-9FE513",
    "status": "validated",
    "validatedAt": "2026-12-06T17:34:46.368+00:00",
    "totalAmount": 370,
    "holderName": "Usuario CineHUB",
    "movieTitle": "Los Juegos del Hambre: Amanecer en la cosecha",
    "posterUrl": "https://image.tmdb.org/t/p/w500/8K4lZ5oepk3kArMWfQuqSegxSRe.jpg",
    "classification": "B",
    "cinemaName": "CineHUB Paseo Durango",
    "roomName": "Sala 2 VIP",
    "format": "VIP",
    "date": "2026-12-06",
    "time": "17:15",
    "seats": ["A1", "A2"]
  }
}
```

#### 8.2 Segundo Escaneo Bloqueado (Protección Anti-Reuso)
- **Endpoint y Descripción:** `POST /api/v1/admin/tickets/validate` — Reintento con el mismo código QR `MOV-9FE513`, bloqueado con `409 Conflict`.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/admin/tickets/validate \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"reservationCode":"MOV-9FE513"}'
```
- **Request Body (JSON):**
```json
{
  "reservationCode": "MOV-9FE513"
}
```
- **Status HTTP:** `409 Conflict`
- **Response Body (JSON):**
```json
{
  "code": "CONFLICT",
  "message": "Acceso denegado: este boleto ya fue utilizado el 06/12/2026 17:34"
}
```

---

### Flujo 9: Notificaciones Internas (`GET /api/v1/notifications` y `PATCH /api/v1/notifications/:id/read`)

#### 9.1 Consulta de Bandeja de Notificaciones
- **Endpoint y Descripción:** `GET /api/v1/notifications` — Lista notificaciones recientes del usuario y globales, devolviendo `unreadCount`.
- **Comando `curl`:**
```bash
curl -s http://localhost:3333/api/v1/notifications \
  -H "Authorization: Bearer <TOKEN_JWT>"
```
- **Request Body (JSON):** *No aplica (`GET`).*
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "unreadCount": 2,
  "data": [
    {
      "id": 28,
      "userId": 2,
      "title": "Reservación confirmada",
      "message": "Código MOV-9FE513 para Los Juegos del Hambre: Amanecer en la cosecha (A1, A2).",
      "type": "reservation",
      "relatedMovieId": 1,
      "isRead": false,
      "isDelivered": true,
      "scheduledFor": null,
      "createdAt": "2026-12-06T17:34:46.000+00:00"
    },
    {
      "id": 23,
      "userId": null,
      "title": "Nuevo evento especial: Ultima prueba de noti",
      "message": "vghbjk en CineHUB Centro Histórico",
      "type": "event",
      "relatedMovieId": null,
      "isRead": true,
      "isDelivered": true,
      "scheduledFor": null,
      "createdAt": "2026-12-05T21:12:53.000+00:00"
    }
  ]
}
```

#### 9.2 Marcar Notificación como Vista
- **Endpoint y Descripción:** `PATCH /api/v1/notifications/28/read` — Cambia `isRead` a `true` y reduce `unreadCount` de `2` a `1`.
- **Comando `curl`:**
```bash
curl -s -X PATCH http://localhost:3333/api/v1/notifications/28/read \
  -H "Authorization: Bearer <TOKEN_JWT>"
```
- **Request Body (JSON):** *No aplica (`PATCH` por ID de ruta).*
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "message": "Notificación marcada como vista.",
  "data": {
    "id": 28,
    "userId": 2,
    "title": "Reservación confirmada",
    "message": "Código MOV-9FE513 para Los Juegos del Hambre: Amanecer en la cosecha (A1, A2).",
    "type": "reservation",
    "relatedMovieId": 1,
    "isRead": true,
    "isDelivered": true,
    "scheduledFor": null,
    "createdAt": "2026-12-06T17:34:46.000+00:00"
  }
}
```
*(Consulta posterior a `GET /api/v1/notifications`: `"unreadCount": 1`).*

---

### Flujo 10: Membresías — Suscripción, Ampliación y Cancelación (`/api/v1/memberships`)

#### 10.1 Suscripción a un plan (`POST /api/v1/memberships/subscribe`)
- **Endpoint y Descripción:** Suscribe al usuario logueado al plan `CineHUB Oro` (`membershipId: 2`). Se requiere pago simulado previo desde la app.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/memberships/subscribe \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"membershipId":2}'
```
- **Request Body (JSON):**
```json
{
  "membershipId": 2
}
```
- **Status HTTP:** `201 Created`
- **Response Body (JSON):**
```json
{
  "message": "Membresía activada correctamente.",
  "data": {
    "id": 5,
    "userId": 2,
    "membershipId": 2,
    "membership": {
      "id": 2,
      "name": "CineHUB Oro",
      "description": "Descuento del 15 % en boletos, dulcería 2×1 en estrenos.",
      "price": 149,
      "durationMonths": 1,
      "discountPercentage": 15,
      "benefits": ["descuento_boletos", "descuento_dulceria", "prelacion_estrenos"],
      "isActive": true
    },
    "startsAt": "2026-12-13T10:00:00.000Z",
    "expiresAt": "2027-01-13T10:00:00.000Z",
    "status": "active",
    "autoRenew": false
  }
}
```

#### 10.2 Bloqueo ante segunda suscripción (`POST /api/v1/memberships/subscribe`)
- **Endpoint y Descripción:** Al tener una membresía activa, cualquier nuevo intento de `subscribe` devuelve `409 Conflict`.
- **Status HTTP:** `409 Conflict`
- **Response Body (JSON):**
```json
{
  "code": "MEMBERSHIP_ALREADY_ACTIVE",
  "message": "Ya tienes una membresía activa."
}
```

#### 10.3 Ampliación a otro plan (`POST /api/v1/memberships/extend`)
- **Endpoint y Descripción:** Cambia la membresía activa al plan `CineHUB Diamante` (`membershipId: 3`); cancela la vigente y crea la nueva con vencimiento desde hoy.
- **Comando `curl`:**
```bash
curl -s -X POST http://localhost:3333/api/v1/memberships/extend \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"membershipId":3}'
```
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "message": "Membresía ampliada correctamente.",
  "data": {
    "id": 6,
    "userId": 2,
    "membershipId": 3,
    "membership": {
      "id": 3,
      "name": "CineHUB Diamante",
      "discountPercentage": 20
    },
    "status": "active"
  }
}
```

#### 10.4 Cancelación de la membresía (`PATCH /api/v1/memberships/me/cancel`)
- **Endpoint y Descripción:** Cancela la membresía activa del usuario logueado.
- **Comando `curl`:**
```bash
curl -s -X PATCH http://localhost:3333/api/v1/memberships/me/cancel \
  -H "Authorization: Bearer <TOKEN_JWT>"
```
- **Status HTTP:** `200 OK`
- **Response Body (JSON):**
```json
{
  "message": "Membresía cancelada."
}
```

---

## 6. Resultados de Pruebas Funcionales del Módulo PLUS (`GET /api/v1/recommendations`)

El caso de uso `ListRecommendationsUseCase` (`backend/app/core/application/use_cases/get_movie_details_use_case.ts`) calcula el Top 5 combinando pesos por **favoritos (`+3.0`)**, **reseñas positivas ≥ 4★ (`+2.0`)**, **géneros preferidos (`+2.5`)** y **calificación TMDB (`× 0.6`)**, excluyendo de los resultados las películas ya marcadas como favoritas. Si la cuenta no tiene historial ni géneros seleccionados, activa `coldStartFallback`.

### 6.1 Prueba Comparativa Antes vs. Después de Agregar un Favorito

Se ejecutó `GET /api/v1/recommendations` antes y después de marcar la recomendación #1 (`id: 2`, *Spider-Man: Un nuevo día*) como favorita mediante `POST /api/v1/favorites`:

| Posición | Antes de agregar favorito (`200 OK`) | Después de agregar `id: 2` como favorito (`200 OK`) |
|---|---|---|
| **#1** | `id: 2` — *Spider-Man: Un nuevo día* (`99%` · Reseñas positivas) | `id: 1` — *Los Juegos del Hambre: Amanecer en la cosecha* (`99%` · Coincide con tus favoritos) |
| **#2** | `id: 1` — *Los Juegos del Hambre: Amanecer en la cosecha* (`98%`) | `id: 9` — *Avengers: Doomsday* (`93%` · **ingresa al Top 5**) |
| **#3** | `id: 7` — *Godzilla Minus Zero* (`92%`) | `id: 7` — *Godzilla Minus Zero* (`92%`) |
| **#4** | `id: 5` — *Ramayana: El Nacimiento de una Leyenda* (`92%`) | `id: 5` — *Ramayana: El Nacimiento de una Leyenda* (`91%`) |
| **#5** | `id: 23` — *Ray Gunn* (`89%`) | `id: 23` — *Ray Gunn* (`85%`) |

**Resultado verificado:** Al agregar `movieId: 2` (`201 Created`), la segunda consulta excluyó por completo a *Spider-Man: Un nuevo día*, promovió a *Los Juegos del Hambre* al #1 con `99%`, incorporó *Avengers: Doomsday* en #2 con `93%` y actualizó dinámicamente cada `recommendationReason` con el origen del favorito.

### 6.2 Captura HTTP Real de `POST /api/v1/favorites` y `GET /api/v1/recommendations`

- **Alta en favoritos (`POST /api/v1/favorites` → `201 Created`):**
```bash
curl -s -X POST http://localhost:3333/api/v1/favorites \
  -H "Authorization: Bearer <TOKEN_JWT>" \
  -H "Content-Type: application/json" \
  -d '{"movieId":2}'
```
```json
{
  "message": "Película agregada a favoritos.",
  "data": {
    "id": 6,
    "userId": 2,
    "movieId": 2
  }
}
```

- **Consulta posterior de recomendaciones (`GET /api/v1/recommendations` → `200 OK`):**
```bash
curl -s http://localhost:3333/api/v1/recommendations \
  -H "Authorization: Bearer <TOKEN_JWT>"
```
```json
{
  "data": [
    {
      "id": 1,
      "tmdbId": 1300968,
      "title": "Los Juegos del Hambre: Amanecer en la cosecha",
      "classification": "B",
      "durationMinutes": 159,
      "formattedDuration": "2h 39m",
      "releaseDate": "2026-11-18",
      "releaseYear": 2026,
      "tmdbRating": 7.7,
      "status": "now_playing",
      "isFeatured": true,
      "genres": [
        { "id": 1, "tmdbId": 878, "name": "Ciencia ficción" },
        { "id": 2, "tmdbId": 28, "name": "Acción" },
        { "id": 3, "tmdbId": 12, "name": "Aventura" }
      ],
      "matchScore": 19.62,
      "matchPercentage": 99,
      "recommendationReason": "99% de afinidad · Coincide con tus favoritos de Ciencia ficción y Acción",
      "isColdStart": false
    },
    {
      "id": 9,
      "tmdbId": 1003596,
      "title": "Avengers: Doomsday",
      "classification": "B",
      "durationMinutes": 165,
      "formattedDuration": "2h 45m",
      "releaseDate": "2026-12-16",
      "releaseYear": 2026,
      "tmdbRating": 0,
      "status": "upcoming",
      "isFeatured": false,
      "genres": [
        { "id": 1, "tmdbId": 878, "name": "Ciencia ficción" },
        { "id": 2, "tmdbId": 28, "name": "Acción" },
        { "id": 3, "tmdbId": 12, "name": "Aventura" }
      ],
      "matchScore": 15,
      "matchPercentage": 93,
      "recommendationReason": "93% de afinidad · Coincide con tus favoritos de Ciencia ficción y Acción",
      "isColdStart": false
    }
  ],
  "_total": 5
}
```

---

## 7. Guía de Instalación, Matriz de Requisitos y Manual de Usuario / Administrador

### 7.1 Matriz de Cumplimiento de los 21 Requisitos

| # | Requisito | Implementación en CineHUB | Módulo en Flutter (`frontend/`) | Endpoint / Servicio AdonisJS (`backend/`) |
|---|---|---|---|---|
| **01** | Identidad visual, rebranding a CineHUB y tema centralizado | Logotipo `CineHubLogo`, eliminación total de marcas previas y tokens en `AppTheme`/`AppColors`/`AppTypography` | `core/theme/`, `cinehub_logo.dart`, `web/index.html`, `AndroidManifest.xml`, `Info.plist` | `AutoBootstrapService` (`Administrador CineHUB`, `Usuario CineHUB`), `/api/v1/health` (`cinehub-api`) |
| **02** | Arquitectura limpia (Hexagonal en backend y capas en frontend) | Dominio puro separado de Lucid/HTTP en backend; vistas/componentes sin lógica ni HTTP en frontend | `core/app_scope.dart`, `controllers/`, `services/`, `views/`, `components/` | `app/core/domain/`, `app/core/application/`, `app/infrastructure/`, `app_container.ts` |
| **03** | API REST segura con validación, Bearer Auth y roles | Tokens `oat_` con `scrypt`, middlewares `auth` / `admin`, CORS con `PATCH` y validadores VineJS | `ApiClient`, `AuthService`, `AuthController` | `auth_middleware.ts`, `admin_middleware.ts`, `validators/*.ts`, `routes.ts` |
| **04** | Acceso, Registro y Muro 3D sin duplicados | Fondo 3D animado con `ClipRect` + `OverflowBox` (28 celdas sin repetir portadas), registro con rol `user` automático | `LoginView`, `RegisterView`, `MoviePosterWallBackground` | `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `RegisterUserUseCase` |
| **05** | Cartelera ampliada y búsqueda difusa + filtros | Catálogo de 28 películas (`now_playing` + `upcoming`), carrusel hero, filtros por género/año y búsqueda difusa Levenshtein/acentos | `HomeView`, `HeroBannerCarousel`, `MoviePosterCard`, `GenreFilterBar`, `MoviesController` | `GET /api/v1/movies`, `GET /api/v1/genres`, `ListMoviesUseCase`, `fuzzy_movie_search.ts` |
| **06** | Próximos estrenos y cuenta regresiva | Grid de estrenos con contador dinámico en días/horas y botón "Recordarme" | `UpcomingView`, `UpcomingCountdownCard` | `GET /api/v1/movies/upcoming`, `ListUpcomingMoviesUseCase` |
| **07** | Detalle de película y tráiler sin solapamiento de modales | Sinopsis, clasificación, duración, tráiler YouTube integrado y `PointerInterceptor` bloqueando eventos de iframe al abrir modales | `MovieDetailView`, `TrailerSectionCard`, `MovieDetailController` | `GET /api/v1/movies/:id`, `GetMovieDetailsUseCase` |
| **08** | Eventos especiales | 4 categorías (`festival`, `premiere`, `marathon`, `special`), alta admin con selector de fecha/hora y notificación | `EventsView`, `EventBannerCard`, `CreateEventDialog` | `GET /api/v1/events`, `POST /api/v1/events`, `POST /api/v1/admin/events` |
| **09** | Sucursales, salas y horarios por fecha | Complejos `CineHUB Paseo Durango`, `Centro Histórico`, `Galerías Norte` y selector por `Hoy` / `Mañana` | `CinemasView`, `ShowtimesView`, `DateSelectorBar`, `CinemaBranchCard` | `GET /api/v1/cinemas`, `GET /api/v1/showtimes` |
| **10** | Selección interactiva de asientos 3D y transacción ACID | Alternancia entre auditorio 3D perspectivado y vista 2D, bloqueo por índice único en BD (`409` ante concurrencia) | `SeatSelectionView`, `CinemaAuditorium3D`, `Cinema3dSeatWidget`, `BookingController` | `GET /api/v1/showtimes/:id`, `POST /api/v1/reservations`, `CreateReservationUseCase` |
| **11** | Pase digital con código QR real y Mis Boletos | Boletos con póster, fecha/hora, sala, QR real (`qr_flutter`), modal ampliado y cancelación de reserva | `MyReservationsView`, `DigitalTicketCard`, `DeterministicQrCode`, `EnlargedPassDialog` | `GET /api/v1/reservations/me`, `PATCH /api/v1/reservations/:id/cancel` |
| **12** | Gestión de Favoritos | Botón corazón sincronizado en tarjetas, detalle y perfil | `FavoritesController`, `FavoriteMovieCompactCard`, `ProfileView` | `GET/POST/DELETE /api/v1/favorites` |
| **13** | Reseñas con unicidad por usuario y película | 1 reseña por `(userId, movieId)`, edición/eliminación y bloqueo `409` en duplicados | `WriteReviewDialog`, `ReviewCard`, `MovieDetailView` | `GET/POST/PUT/PATCH/DELETE /api/v1/reviews` (`reviews_user_movie_unique`) |
| **14** | Motor PLUS de recomendaciones personalizadas | Ponderación por favoritos (`+3`), reseñas ≥ 4★ (`+2`), géneros de interés (`+2.5`), exclusión de favoritos y `cold start` | `PlusScreen`, `TopMatchBanner`, `RecommendedMovieCard`, `InterestGenreBar` | `GET /api/v1/recommendations`, `ListRecommendationsUseCase` |
| **15** | Modelo de BD relacional en MySQL 8.4 y migraciones | 15 tablas integradas con llaves foráneas, cascadas e índices mediante 19 migraciones Lucid | `models/*.dart` mapeando cada entidad | `backend/database/migrations/*`, `Lucid*Repository` |
| **16** | Notificaciones internas en vivo y recordatorios programados | Campana reactiva en Header global, optimismo leído/no leído, alerta puntual al llegar la hora del evento y botón "Recordarme" | `NotificationsController`, `NotificationBellButton`, `NotificationItemCard`, `MainShellView` | `GET /api/v1/notifications`, `PATCH /read`, `PATCH /read-all`, `POST /reminders` |
| **17** | Panel Administrativo y Escáner QR anti-reuso | KPIs, búsqueda/importación TMDB, sync catálogo, CRUD de cartelera/eventos/salas/funciones y lector QR (`mobile_scanner`) | `AdminView`, `AdminQrScannerDialog`, `TicketValidationResultCard`, `AdminOpsDialogs` | `/api/v1/admin/*`, `POST /api/v1/admin/tickets/validate`, `ValidateTicketUseCase` |
| **18** | Sembrado automático e integración TMDB resiliente | Al arrancar con `< 25` películas carga ~28 de TMDB (2 páginas) o 26 de respaldo local, más funciones hoy/mañana y cuentas demo | `AuthController` (muro fallback), `MoviesController` | `AutoBootstrapService`, `OperationsSeeder`, `ResilientCatalogAdapter` |
| **19** | Control de versiones estructurado en Git/GitHub | Ramas organizadas (`main`, `dv`) y commits atómicos siguiendo Conventional Commits | Repositorio completo versionado | `.gitignore`, `README.md`, `DOCUMENTACION_CINEHUB.md` |
| **20** | Despliegue reproducible, pruebas y documentación técnica | `compose.yml` MySQL 8.4, `.env.example`, `npm run typecheck`, `flutter analyze`, `flutter test` y pruebas E2E API | `test/widget_test.dart`, `web/manifest.json` | `compose.yml`, `README.md`, `documentation/*`, `DOCUMENTACION_CINEHUB.md` |
| **21** | Membresías (Plata / Oro / Diamante) con descuento automático | Catálogo de planes, suscripción, ampliación y cancelación desde **Mi Perfil → Mi membresía**; descuento aplicado en boletos y dulcería mientras esté activa | `MembershipsView`, `MyMembershipView`, `MembershipController`, `MembershipService`, `PaymentDialog` | `GET/POST/PATCH /api/v1/memberships*`, `SubscribeToMembershipUseCase`, `ExtendMembershipUseCase`, `CancelMyMembershipUseCase`, tablas `memberships` y `user_memberships` |

---

### 7.2 Guía de Despliegue Rápido

> **Nota técnica sobre Docker en este repositorio:** El archivo `compose.yml` levanta el contenedor oficial de **MySQL 8.4 (`cinehub_mysql`)**, mientras que el backend (`AdonisJS 6`) y el frontend (`Flutter`) se ejecutan localmente sobre Node.js y Flutter SDK. Si se dispone de una arquitectura con Dockerfiles propios, `docker compose up -d --build` construye y levanta los servicios declarados en `compose.yml`.

1. **Clonar y preparar variables de entorno:**
   ```bash
   git clone https://github.com/Mario09122004/streamMovie.git
   cd streamMovie
   cp backend/.env.example backend/.env
   ```
   *(En `backend/.env`, `TMDB_API_KEY` es opcional: si se deja vacío, el sistema carga automáticamente 26 registros pre-establecidos sin errores).*
2. **Levantar base de datos MySQL con Docker Compose:**
   ```bash
   docker compose up -d --build
   docker compose ps
   ```
3. **Instalar, generar clave, migrar e iniciar el Backend (`http://localhost:3333/api/v1`):**
   ```bash
   cd backend
   npm install
   node ace generate:key
   node ace migration:run
   npm run dev
   ```
4. **Iniciar el Frontend Web (`http://localhost:8080`):**
   ```bash
   cd frontend
   flutter pub get
   flutter run -d chrome --web-port 8080
   ```

**Credenciales de Evaluación Generadas Automáticamente (`AutoBootstrapService`):**

| Rol | Correo | Contraseña |
|---|---|---|
| **Administrador CineHUB** | `admin@moviesapp.com` | `Movies2026!` |
| **Usuario CineHUB** | `usuario@moviesapp.com` | `Movies2026!` |

---

### 7.3 Manual del Usuario Cliente

#### Paso 1: Registro e Inicio de Sesión
1. Al abrir `http://localhost:8080`, visualizarás la pantalla de **Inicio de Sesión** sobre el muro 3D animado de 28 pósters reales.
2. Ingresa tu correo y contraseña y haz clic en **"Iniciar sesión"**, o presiona **"¿No tienes cuenta? Regístrate"** para abrir la pantalla de registro.
3. En **Crear cuenta**, completa tu nombre completo, correo electrónico válido, teléfono opcional y contraseña (mínimo 6 caracteres). Todas las cuentas nuevas reciben automáticamente el rol **Usuario CineHUB**.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Pantalla de Inicio de Sesión y Registro con el muro 3D de pósters y logo CineHUB]`**

#### Paso 2: Cartelera, Búsqueda Difusa, Filtros y Detalle con Tráiler
1. En la pestaña **Cartelera**, navega por el carrusel superior destacado (`HeroBannerCarousel`) o explora la cuadrícula multifila inferior.
2. Utiliza la barra **"Buscar película por título..."**: admite errores tipográficos, ausencia de acentos o abreviaturas (por ejemplo, escribir `"spder mn"` o `"juegs hanbre"`).
3. Combina filtros por **Año** y barra de **Géneros** (`GenreFilterBar`).
4. Haz clic en cualquier póster para abrir el **Detalle de Película**, donde puedes ver sinopsis, duración, clasificación, reproducir el **Tráiler Oficial** integrado y explorar horarios disponibles.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Vista Home Cartelera con buscador, chips de género y cuadrícula de películas]`**

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Vista Detalle de Película mostrando póster, información y reproductor de tráiler]`**

#### Paso 3: Próximos Estrenos, Eventos Especiales y Sucursales
1. En la pestaña **Estrenos**, revisa lanzamientos futuros con su insignia de cuenta regresiva (`Faltan Xd`), botón de **Tráiler** y campana **"Recordarme"**.
2. En la pestaña **Eventos**, filtra entre `Festival`, `Preestreno`, `Maratón` o `Especial`, o cambia al modo **Nuestras Sucursales** para inspeccionar complejos (`CineHUB Paseo Durango`, `CineHUB Centro Histórico`, `CineHUB Galerías Norte`) y sus salas.
3. Pulsa **"Recordarme"** en un evento para programar un recordatorio real que avisará cuando llegue la hora programada.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Sección de Eventos Especiales con tarjetas, botón Recordarme y selector de Sucursales]`**

#### Paso 4: Favoritos, Reseña Única y Módulo PLUS de Recomendaciones
1. Pulsa el ícono de corazón (`♥`) en cualquier película para añadirla o quitarla de **Mis Favoritos**.
2. En el detalle de película, presiona **"Escribir reseña"** para otorgar de `1` a `5` estrellas y un comentario (limitado a **1 reseña por película**, con opción de editarla posteriormente).
3. Entra a **Recomendaciones** (`Para ti`), marca tus géneros de interés en la barra superior y observa cómo **CineHUB PLUS** recalcula en tiempo real el Top 5 con porcentaje de afinidad y motivo personalizado.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Pantalla Recomendaciones (PLUS) mostrando Top Match Banner y tarjetas con porcentaje de afinidad]`**

#### Paso 5: Reserva de Asientos 3D, Pase Digital QR y Campana de Notificaciones
1. Desde el detalle o cartelera, selecciona una función por día (`Hoy`, `Mañana`) y horario.
2. En **Selección de Asientos**, alterna entre **Vista 3D** y **Vista 2D**, elige tus butacas disponibles (las ocupadas aparecen bloqueadas) y pulsa **"Continuar al pago"**. Sigue el paso de **dulcería** (opcional). También puedes comprar sin boleto desde la sección **Dulcería** del menú. El pago es **simulado**: se muestra el total con una tarjeta de prueba, no se cobra ni se guarda ningún dato, y al pulsar **"Pagar"** se crea la reservación.
3. Abre el diálogo de confirmación y dirígete a **Mi Perfil → Mis Boletos** para visualizar tu **Pase Digital** con código único (`MOV-XXXXXX`) y **código QR escaneable** (haz clic sobre el QR para ampliarlo o copiar el código).
4. Haz clic en la **campana de notificaciones** del encabezado global (con contador rojo en vivo) para abrir el desplegable, marcar alertas individuales con **"Marcar vista"** o usar **"Marcar todas como vistas"**.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Auditorio 3D de selección de asientos con butacas seleccionadas y resumen de compra]`**

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Pantalla Mis Boletos mostrando el Pase Digital de Cine con código QR real]`**

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Desplegable de la campana de notificaciones en el Header mostrando alertas leídas y no leídas]`**

#### Paso 6: Membresías (Plata, Oro y Diamante)
1. Desde **Mi Perfil**, pulsa **"Mi membresía"** para ver tu suscripción actual: plan, descuento, fecha de inicio y fecha de expiración.
2. Si no tienes una membresía activa, pulsa **"Ver planes de membresía"** para abrir el catálogo:
   - **CineHUB Plata** — $99 MXN, 1 mes, **10 %** de descuento en boletos y dulcería.
   - **CineHUB Oro** — $149 MXN, 1 mes, **15 %** de descuento en boletos y dulcería 2×1 en estrenos.
   - **CineHUB Diamante** — $199 MXN, 1 mes, **20 %** de descuento, dulcería gratis los martes y prelación en estrenos.
3. Al elegir un plan se muestra el **pago simulado** (misma experiencia que al reservar asientos): se muestra el total, no se pide ni guarda ningún dato de tarjeta y el servidor no verifica pagos. Al aceptar, la membresía queda activa y su descuento se aplica automáticamente en cada reservación y pedido de dulcería.
4. Si ya tienes una membresía activa:
   - **"Cancelar membresía"** desactiva la suscripción.
   - **"Ampliar"** abre el catálogo para cambiar a otro plan. El botón del plan que ya tienes aparece como **"Ya tienes este plan"** y está bloqueado para evitar duplicar la misma suscripción.
5. Al ampliar, la membresía vigente se cancela y la nueva comienza inmediatamente con su propia fecha de expiración.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Pantalla Mi membresía con plan activo, botones Cancelar y Ampliar]`**

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Catálogo de planes de membresía con precios y porcentajes de descuento]`**

---

### 7.4 Manual del Administrador

#### Paso 1: Acceso al Panel Administrativo
1. Inicia sesión con la cuenta administradora (`admin@moviesapp.com` / `Movies2026!`).
2. En el encabezado global aparecerá el botón **`Admin`**; presiónalo para visualizar las tarjetas KPI (`Películas`, `Cartelera`, `Estrenos`, `Reservas`).

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Panel Administrativo con tarjetas KPI y acciones superiores]`**

#### Paso 2: Gestión de Catálogo, Eventos, Salas y Horarios
1. **Importar desde TMDB o Sincronizar:** Usa el buscador superior del panel para importar películas desde TMDB a `Cartelera` o `Estrenos`, o utiliza los botones superiores para crear eventos especiales (`+ Crear Evento` con selector de fecha y hora), salas (`+ Nueva Sala`, autogenerando 48 asientos) y horarios (`+ Nueva Función`).
2. Cada nueva película o evento publicado emite automáticamente una notificación visible para los clientes.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Modal + Crear Evento / gestión de catálogo TMDB en Panel Admin]`**

#### Paso 3: Validación de Boletos mediante Escáner QR Anti-Reuso
1. Dentro del **Panel Administrativo**, haz clic en **"Escanear / Validar QR"**.
2. Permite el uso de cámara para leer el código QR del Pase Digital del cliente, o escribe/pega el código `MOV-XXXXXX` en el campo manual y presiona **"Validar"**.
3. **Acceso autorizado (primer uso):** El card de resultado se muestra en verde (`ACCESO AUTORIZADO · BOLETO VALIDADO`) con nombre del titular, película, sucursal, sala, fecha/hora y butacas.
4. **Bloqueo anti-reuso (segundo uso):** Si se intenta escanear nuevamente el mismo boleto, el sistema responde con bloqueo en rojo (`Acceso denegado: este boleto ya fue utilizado el ...`), impidiendo el reingreso fraudulento.

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Escáner QR mostrando resultado de Acceso Autorizado en el primer escaneo]`**

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Escáner QR mostrando alerta de bloqueo anti-reuso en un segundo intento]`**

---

## 8. Historial Individual de Commits y Colaboración en GitHub

### 8.1 Repositorio Remoto y Ramas (`git remote -v` / `git branch -a`)

```text
origin  git@github.com:Mario09122004/streamMovie.git (fetch)
origin  git@github.com:Mario09122004/streamMovie.git (push)

* dv
  main
  remotes/origin/dv
  remotes/origin/main
```

### 8.2 Contribuciones por Integrante (`git shortlog -sn --all`)

| Commits | Autor |
|---|---|
| `12` | `Mario Lira` |

### 8.3 Historial Completo de Commits (`git log --oneline -n 25`)

| Hash | Tipo / Mensaje del Commit |
|---|---|
| `c5410e7` | `feat(search): busqueda difusa de peliculas tolerante a errores y acentos` |
| `4440b5a` | `docs: guia completa de instalacion, arquitectura hexagonal y diagrama ER` |
| `f6b6915` | `feat(admin-notifications): lector QR anti-reuso, notificaciones en vivo y pruebas` |
| `2e9084f` | `feat(booking-qr): auditorio 3D, pase digital con QR real y eventos` |
| `28769c6` | `feat(catalog): cartelera ampliada, detalles con trailer y recomendaciones Plus` |
| `2449df4` | `feat(auth): muro 3D sin duplicados, logo CineHUB y navegacion global` |
| `f0dd5c1` | `feat(frontend-core): tema CineHUB, cliente REST, modelos, servicios y controladores` |
| `42829f1` | `feat(api): controladores HTTP, validadores VineJS y rutas /api/v1` |
| `83e0cf0` | `feat(backend): arquitectura hexagonal, casos de uso, Lucid y adaptador TMDB` |
| `6d1fe29` | `feat(db): migraciones incrementales de esquema y AutoBootstrapService` |
| `d16ba85` | `chore(config): configuracion base, MySQL Docker y metadatos CineHUB` |
| `5e060a9` | `first commit` |

**`[PEGAR AQUÍ CAPTURA DE PANTALLA: Ramas y commits en GitHub]`**

