# Referencia de API REST — CineHUB (`/api/v1`)

URL base local: `http://localhost:3333/api/v1` (Emulador Android: `http://10.0.2.2:3333/api/v1`)

---

## 1. Autenticación y Perfil

### `POST /api/v1/auth/login`
**Request:**
```json
{
  "email": "usuario@moviesapp.com",
  "password": "Movies2026!"
}
```
**Response `200 OK`:**
```json
{
  "message": "Inicio de sesión exitoso.",
  "type": "bearer",
  "token": "oat_...",
  "user": {
    "id": 2,
    "fullName": "Usuario CineHUB",
    "email": "usuario@moviesapp.com",
    "role": "user",
    "preferredGenres": []
  }
}
```

### `POST /api/v1/auth/register`
Registra un usuario con rol `user` y devuelve su Access Token (`201 Created`).

### `POST /api/v1/auth/logout` *(Bearer)*
Revoca el Access Token actual (`200 OK`).

### `GET /api/v1/users/me` | `PATCH /api/v1/users/me` *(Bearer)*
Consulta o actualiza `fullName`, `phone`, `avatarUrl` y `preferredGenres`.

---

## 2. Catálogo de Películas y Géneros

### `GET /api/v1/genres`
Lista todos los géneros disponibles ordenados alfabéticamente.

### `GET /api/v1/movies`
Soporta query params combinables:
- `search` o `q` (búsqueda parcial por título)
- `year` (año de estreno)
- `genre_id` (ID de género)
- `status` (`now_playing` | `upcoming` | `archived`)
- `featured` (`true`)
- `sort` (`release` | `rating` | `popularity`)

### `GET /api/v1/movies/upcoming`
Devuelve los próximos estrenos ordenados por `releaseDate` ascendente.

### `GET /api/v1/movies/:id`
Devuelve detalle completo: géneros, duración formateada (`formattedDuration`), tráiler, clasificación, reseñas con promedio (`avgRating`, `reviewsCount`), `isFavorite` y `showtimes`.

### `GET /api/v1/recommendations` *(PLUS)*
Devuelve recomendaciones personalizadas según favoritos y géneros preferidos del usuario.

---

## 3. Eventos, Cines, Horarios y Reservaciones

- `GET /api/v1/events` (`?type=festival|premiere|marathon|special`)
- `GET /api/v1/cinemas` (sucursales con sus salas)
- `GET /api/v1/showtimes` (`?movie_id=&cinema_id=&date=YYYY-MM-DD`)
- `GET /api/v1/showtimes/:id` (devuelve `seats` con `isOccupied: true|false`)
- `POST /api/v1/reservations` *(Bearer)*:
  ```json
  {
    "showtimeId": 1,
    "seatIds": [12, 13]
  }
  ```
  - Ejecutado en transacción ACID con índice único `UNIQUE(showtime_id, seat_id)`.
  - Si un asiento ya fue tomado, responde `409 Conflict`.
- `GET /api/v1/reservations/me` *(Bearer)* y `PATCH /api/v1/reservations/:id/cancel` *(Bearer)*.

---

## 4. Favoritos, Reseñas y Notificaciones

- `GET /api/v1/favorites`, `POST /api/v1/favorites` (`{ "movieId": 1 }`), `DELETE /api/v1/favorites/:id` *(Bearer)*
- `GET /api/v1/reviews?movie_id=1`, `POST /api/v1/reviews` (`{ "movieId": 1, "rating": 5, "comment": "..." }`), `DELETE /api/v1/reviews/:id`
- `GET /api/v1/notifications`, `PATCH /api/v1/notifications/:id/read` *(Bearer)*

---

## 5. Administración (`Bearer` + rol `admin`)

- `GET /api/v1/admin/stats`
- `GET /api/v1/admin/tmdb/search?q=batman`
- `POST /api/v1/admin/movies/import-tmdb` (`{ "tmdbId": 155, "status": "now_playing", "isFeatured": true }`)
- `POST /api/v1/admin/movies`, `PUT /api/v1/admin/movies/:id`, `DELETE /api/v1/admin/movies/:id`
- `POST /api/v1/events` / `POST /api/v1/admin/events`, `PUT /api/v1/admin/events/:id`, `DELETE /api/v1/admin/events/:id`
- `POST /api/v1/admin/cinemas`, `POST /api/v1/admin/rooms`, `POST /api/v1/admin/showtimes`

---

## 6. Manejo Estándar de Errores

| Código | Significado |
|---|---|
| `400` | Parámetros inválidos o asientos fuera de la sala |
| `401` | Token faltante, expirado o credenciales incorrectas |
| `403` | Usuario autenticado sin rol `admin` en ruta protegida |
| `404` | Recurso no encontrado |
| `409` | Correo duplicado, película ya importada o asiento ocupado |
| `422` | Error de validación VineJS (`errors[]`) |

