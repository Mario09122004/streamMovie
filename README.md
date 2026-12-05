# Movies App (`movies-app`)

Repositorio monorepo para la plataforma móvil de cartelera, eventos, cines, reseñas y reservaciones **Movies App**, compuesto por un backend REST en **AdonisJS 6** y una aplicación móvil en **Flutter**.

---

## Estructura del Repositorio

```text
.
├── backend/                  # API REST (AdonisJS 6 + Lucid ORM + MySQL/MariaDB)
├── frontend/                 # Aplicación móvil multiplataforma (Flutter)
├── documentation/            # Documentación del proyecto
│   ├── diagrams/             # Diagramas de arquitectura y base de datos
│   ├── endpoints/            # Especificación y colecciones de endpoints
│   ├── evidence/             # Evidencias de pruebas y capturas
│   └── user-manual/          # Manual de usuario
├── .gitignore
└── README.md
```

---

## Requisitos Previos

- **Node.js** (v20+ recomendado) y **npm**
- **MySQL** o **MariaDB**
- **Flutter SDK** (3.x+) y **Dart SDK**
- Emulador Android / simulador iOS / Chrome / Desktop Linux según el entorno destino

---

## 1. Backend (`backend/`)

### Instalación y Configuración

1. Ingresa al directorio del backend:
   ```bash
   cd backend
   ```
2. Instala las dependencias:
   ```bash
   npm install
   ```
3. Copia el archivo de variables de entorno de ejemplo y configura tus credenciales locales:
   ```bash
   cp .env.example .env
   ```
4. Genera la clave de aplicación (`APP_KEY`) si es necesario:
   ```bash
   node ace generate:key
   ```
5. Configura en `backend/.env` los datos de conexión a MySQL/MariaDB (`DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_DATABASE`) y tu `TMDB_API_KEY`.
6. Ejecuta las migraciones (cuando estén definidas):
   ```bash
   node ace migration:run
   ```

### Ejecución

- Modo desarrollo (con recarga automática):
  ```bash
  npm run dev
  ```
- Verificar comandos disponibles de Ace:
  ```bash
  node ace list
  ```
- Endpoint de verificación de salud:
  `GET http://localhost:3333/api/v1/health`

---

## 2. Frontend (`frontend/`)

### Instalación y Configuración

1. Ingresa al directorio del frontend:
   ```bash
   cd frontend
   ```
2. Descarga las dependencias de Flutter:
   ```bash
   flutter pub get
   ```
3. Verifica que no existan problemas de análisis estático:
   ```bash
   flutter analyze
   ```

### Ejecución

- Para emulador Android (apunta automáticamente a `http://10.0.2.2:3333/api/v1`):
  ```bash
  flutter run
  ```
- Para Web / Desktop (apunta automáticamente a `http://localhost:3333/api/v1`):
  ```bash
  flutter run -d chrome
  ```

