# Diagrama de Base de Datos — `accommodations_tourism`

## Descripción General

Base de datos PostgreSQL para la gestión de alojamientos turísticos. Cubre el ciclo completo: propietarios, alojamientos, habitaciones, amenidades, huéspedes, reservas, pagos y reseñas.

---

## Diagrama Entidad-Relación

```mermaid
erDiagram

    %% ── CATÁLOGOS ──────────────────────────────────────────────────

    accommodation_types {
        int  accommodation_type_id  PK
        varchar(50) type_name
        text description
    }

    booking_statuses {
        int  booking_status_id  PK
        varchar(50) status_name
        text description
    }

    amenities {
        int  amenity_id  PK
        varchar(100) amenity_name
        text description
    }

    %% ── ENTIDADES PRINCIPALES ────────────────────────────────────

    owners {
        bigint  owner_id  PK
        varchar(100) first_name
        varchar(100) last_name
        varchar(150) company_name
        varchar(150) email
        varchar(30)  phone
        varchar(50)  tax_id
        varchar(150) address_line1
        varchar(150) address_line2
        varchar(100) city
        varchar(100) state
        varchar(100) country
        varchar(20)  postal_code
        timestamp created_at
        timestamp updated_at
    }

    locations {
        bigint  location_id  PK
        varchar(100) country
        varchar(100) state
        varchar(100) city
        varchar(100) district
        varchar(150) address_line1
        varchar(150) address_line2
        varchar(20)  postal_code
        numeric(9_6) latitude
        numeric(9_6) longitude
        timestamp created_at
    }

    accommodations {
        bigint  accommodation_id  PK
        bigint  owner_id          FK
        int     accommodation_type_id  FK
        bigint  location_id       FK
        varchar(150) name
        text    description
        int     max_guests
        int     bedroom_count
        int     bathroom_count
        numeric(10_2) base_price_per_night
        char(3) currency_code
        time    check_in_time
        time    check_out_time
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    rooms {
        bigint  room_id          PK
        bigint  accommodation_id FK
        varchar(100) room_name
        varchar(50)  room_code
        int     floor_number
        int     capacity
        int     bed_count
        numeric(10_2) room_price_per_night
        boolean is_available
        timestamp created_at
        timestamp updated_at
    }

    accommodation_amenities {
        bigint accommodation_id  PK_FK
        int    amenity_id        PK_FK
    }

    %% ── HUÉSPEDES ────────────────────────────────────────────────

    guests {
        bigint  guest_id  PK
        varchar(100) first_name
        varchar(100) last_name
        varchar(150) email
        varchar(30)  phone
        date    date_of_birth
        varchar(100) nationality
        varchar(50)  passport_number
        varchar(150) emergency_contact_name
        varchar(30)  emergency_contact_phone
        timestamp created_at
        timestamp updated_at
    }

    %% ── RESERVAS ─────────────────────────────────────────────────

    bookings {
        bigint  booking_id        PK
        bigint  guest_id          FK
        bigint  accommodation_id  FK
        bigint  room_id           FK
        int     booking_status_id FK
        date    check_in_date
        date    check_out_date
        int     adult_count
        int     child_count
        int     total_nights
        numeric(10_2) subtotal_amount
        numeric(10_2) tax_amount
        numeric(10_2) discount_amount
        numeric(10_2) total_amount
        text    special_requests
        varchar(50) booking_reference
        timestamp booked_at
        timestamp created_at
        timestamp updated_at
    }

    booking_guests {
        bigint  booking_guest_id  PK
        bigint  booking_id        FK
        varchar(100) first_name
        varchar(100) last_name
        int     age
        varchar(50) document_number
        timestamp created_at
    }

    %% ── PAGOS Y RESEÑAS ──────────────────────────────────────────

    payments {
        bigint  payment_id  PK
        bigint  booking_id  FK
        timestamp payment_date
        numeric(10_2) amount
        varchar(50) payment_method
        varchar(50) payment_status
        varchar(100) transaction_reference
        text    notes
        timestamp created_at
    }

    reviews {
        bigint  review_id        PK
        bigint  booking_id       FK
        bigint  guest_id         FK
        bigint  accommodation_id FK
        int     rating
        varchar(150) review_title
        text    review_text
        timestamp review_date
        timestamp created_at
    }

    %% ── STAFF ────────────────────────────────────────────────────

    staff_users {
        bigint  staff_user_id  PK
        varchar(100) first_name
        varchar(100) last_name
        varchar(150) email
        text    password_hash
        varchar(50) role_name
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    %% ── RELACIONES ───────────────────────────────────────────────

    owners                 ||--o{ accommodations          : "posee"
    accommodation_types    ||--o{ accommodations          : "clasifica"
    locations              ||--o{ accommodations          : "ubicada en"

    accommodations         ||--o{ rooms                   : "contiene"
    accommodations         ||--o{ accommodation_amenities : "tiene"
    amenities              ||--o{ accommodation_amenities : "incluida en"

    guests                 ||--o{ bookings                : "realiza"
    accommodations         ||--o{ bookings                : "recibe"
    rooms                  |o--o{ bookings                : "asignada a"
    booking_statuses       ||--o{ bookings                : "define estado"

    bookings               ||--o{ booking_guests          : "incluye"
    bookings               ||--o{ payments                : "genera"
    bookings               ||--o{ reviews                 : "origina"
    guests                 ||--o{ reviews                 : "escribe"
    accommodations         ||--o{ reviews                 : "recibe"
```

---

## Descripción de Tablas

### Catálogos

| Tabla | Descripción |
|-------|-------------|
| `accommodation_types` | Tipos de alojamiento (Hotel, Hostal, Apartamento, Casa, Villa, Cabaña, Resort, Casa de huéspedes) |
| `booking_statuses` | Estados posibles de una reserva |
| `amenities` | Catálogo de amenidades disponibles (WiFi, Piscina, Parking, etc.) |

### Entidades Principales

| Tabla | Descripción |
|-------|-------------|
| `owners` | Propietarios de los alojamientos (personas físicas o empresas) |
| `locations` | Información geográfica detallada con coordenadas GPS |
| `accommodations` | Alojamientos disponibles con precio base, capacidad y horarios |
| `rooms` | Habitaciones individuales dentro de un alojamiento |
| `accommodation_amenities` | Tabla pivot N:M entre alojamientos y amenidades |

### Huéspedes y Reservas

| Tabla | Descripción |
|-------|-------------|
| `guests` | Huéspedes registrados con datos de contacto y documento |
| `bookings` | Reservas con fechas, montos, impuestos y descuentos |
| `booking_guests` | Acompañantes adicionales asociados a una reserva |

### Transacciones y Retroalimentación

| Tabla | Descripción |
|-------|-------------|
| `payments` | Pagos realizados por reserva (método, estado, referencia) |
| `reviews` | Reseñas con calificación del 1 al 5 vinculadas a reserva, huésped y alojamiento |

### Administración

| Tabla | Descripción |
|-------|-------------|
| `staff_users` | Usuarios internos del sistema con rol y hash de contraseña |

---

## Relaciones Clave

| Relación | Tipo | Detalle |
|----------|------|---------|
| `owners` → `accommodations` | 1 : N | Un propietario puede tener múltiples alojamientos |
| `accommodations` → `rooms` | 1 : N | Un alojamiento puede tener múltiples habitaciones (cascade delete) |
| `accommodations` ↔ `amenities` | N : M | A través de `accommodation_amenities` (cascade delete) |
| `guests` → `bookings` | 1 : N | Un huésped puede hacer múltiples reservas |
| `bookings` → `booking_guests` | 1 : N | Una reserva puede tener varios acompañantes (cascade delete) |
| `bookings` → `payments` | 1 : N | Una reserva puede tener múltiples pagos (cascade delete) |
| `bookings` → `reviews` | 1 : 1 | Cada reserva puede generar una reseña (cascade delete) |

---

## Restricciones de Negocio Destacadas

- `accommodations.base_price_per_night >= 0`
- `bookings.check_out_date > check_in_date`
- `bookings.adult_count >= 1`, `child_count >= 0`
- `reviews.rating` entre **1** y **5**
- `rooms.capacity > 0`, `bed_count >= 0`
- `bookings.total_nights` es columna **generada** (`check_out_date - check_in_date`)
