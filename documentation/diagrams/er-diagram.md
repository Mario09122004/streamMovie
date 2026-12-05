# Diagrama Entidad-Relación y Arquitectura — CineHUB

## 1. Arquitectura Cliente-Servidor

```mermaid
flowchart LR
    F["Flutter App (Android / Web / Desktop)"] -->|HTTP REST + Bearer Token| A["AdonisJS 6 API (/api/v1)"]
    A -->|Lucid ORM| M[("MySQL 8.4 Docker (movies_app)")]
    A -->|TMDB_API_KEY (Backend only)| T["TMDB API v3 (es-MX)"]
```

## 2. Diagrama Entidad-Relación (14 Tablas + Access Tokens)

```mermaid
erDiagram
    users {
        int id PK
        string full_name
        string email UK
        string password
        enum role
        string phone
        string avatar_url
        json preferred_genres
    }
    auth_access_tokens {
        int id PK
        int tokenable_id FK
        string type
        string hash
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
    }

    users ||--o{ auth_access_tokens : "tokens"
    users ||--o{ favorites : "marca"
    movies ||--o{ favorites : "recibe"
    users ||--o{ reviews : "escribe"
    movies ||--o{ reviews : "tiene"
    movies ||--o{ movie_genres : "clasificada"
    genres ||--o{ movie_genres : "agrupa"
    cinemas ||--o{ rooms : "contiene"
    rooms ||--o{ seats : "tiene"
    movies ||--o{ showtimes : "se proyecta en"
    rooms ||--o{ showtimes : "aloja"
    cinemas ||--o{ events : "sede de"
    movies ||--o{ events : "destacada en"
    users ||--o{ reservations : "realiza"
    showtimes ||--o{ reservations : "recibe"
    reservations ||--o{ reservation_seats : "incluye"
    showtimes ||--o{ reservation_seats : "bloquea"
    seats ||--o{ reservation_seats : "ocupado en"
    users ||--o{ notifications : "recibe"
    movies ||--o{ notifications : "origina"
```

