# Arquitectura del Sistema — CineHUB (`streamHUB`)

## 1. Arquitectura Hexagonal del Backend (AdonisJS 6)

```mermaid
flowchart TB
    subgraph Infrastructure_In["Adaptadores de Entrada (HTTP / Bootstrap)"]
        Routes["start/routes.ts + Middlewares (Auth, Admin)"]
        Validators["VineJS Validators"]
        Controllers["HTTP Controllers (Delgados)"]
        Bootstrap["AutoBootstrapService (AppProvider.ready)"]
    end

    subgraph Core_Application["Núcleo de Aplicación (app/core/application)"]
        UseCases["Use Cases (execute)"]
        RepoPorts["Repository Ports (Interfaces)"]
        ServicePorts["Service Ports (TMDB, Hasher, Tokens)"]
    end

    subgraph Core_Domain["Núcleo de Dominio Puro (app/core/domain)"]
        Entities["Pure Entities (User, Movie, Showtime, Reservation...)"]
        Errors["Domain Errors (SeatAlreadyReservedError, ConflictError...)"]
    end

    subgraph Infrastructure_Out["Adaptadores de Salida (DB / External / Security)"]
        LucidRepos["Lucid Repositories + db.transaction()"]
        LucidModels["14 Lucid ORM Models"]
        TmdbAdapter["ResilientCatalogAdapter (TMDB + Fallback)"]
        Security["AdonisPasswordHasher + AdonisTokenIssuer"]
        MySQL[("MySQL 8.4 Docker (movies_app)")]
        TMDB["TMDB API v3 (es-MX)"]
    end

    Routes --> Validators --> Controllers --> UseCases
    Bootstrap --> UseCases
    Bootstrap --> RepoPorts
    UseCases --> Entities
    UseCases --> Errors
    UseCases --> RepoPorts
    UseCases --> ServicePorts
    LucidRepos -. implements .-> RepoPorts
    TmdbAdapter -. implements .-> ServicePorts
    Security -. implements .-> ServicePorts
    LucidRepos --> LucidModels --> MySQL
    TmdbAdapter --> TMDB
```

---

## 2. Flujo de Capas del Frontend (Flutter)

```mermaid
flowchart LR
    Theme["core/theme (AppColors, AppTypography, AppTheme)"] -. estilos .-> Components
    Theme -. estilos .-> Views
    Views["views/ (Pantallas declarativas sin lógica)"] --> Components["components/ (Piezas atómicas <100 líneas)"]
    Views -->|escucha ChangeNotifier| Controllers["controllers/ (Estado y lógica de presentación)"]
    Controllers --> Services["services/ (Comunicación pura con API)"]
    Services --> Models["models/ (Modelos inmutables fromJson)"]
    Services --> Net["core/network/ApiClient (http + Bearer Token)"]
    Net -->|HTTP JSON /api/v1| API["Backend AdonisJS 6"]
```

