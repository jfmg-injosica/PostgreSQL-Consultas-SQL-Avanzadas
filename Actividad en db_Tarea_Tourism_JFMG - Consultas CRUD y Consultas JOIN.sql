-------------------------------------------------------
-- Nombre: Juan Francisco Martínez González
-- Institución: Instituto Nacional "José Simeón Cañas"
-- Distrito: Zacatecoluca
-- Municipio: La Paz Este
-------------------------------------------------------
-----------------------------------------------------------------------
-- Título de la actividad:
-- Script SQL con consultas CRUD y consultas JOIN funcionales sobre la 
-- base de datos existente: db_Tarea_Tourism_JFMG
-----------------------------------------------------------------------
--------------------------------------------------------------------------
-- 📝 Indicaciones
-- Utilizando la base de datos de gestión de alojamientos turísticos 
-- proporcionada, se debe escribir y ejecutar las 20 consultas SQL guiadas
-- de esta práctica, guardar todas las consultas en un único archivo .sql
-- y documentar los resultados obtenidos con capturas de pantalla.
--------------------------------------------------------------------------

-- Base de Datos: db_Tarea_Tourism_JFMG
-- TABLAS de la Base de Datos:
-- accommodation_amenities --> Servicios de Alojamiento
-- accommodation_types ------> Tipos de Alojamiento
-- accommodations -----------> Alojamientos
-- amenities ----------------> Servicios/Comodidades/Amenidades/Instalaciones
-- booking_guests -----------> Huéspedes de la reserva/Pasajeros de la reserva
--                             Número de huéspedes/Cantidad de personas
-- booking_statuses ---------> Estados de la reserva: Pending → Pendiente,
--                             Confirmed → Confirmada, Cancelled → Cancelada,
--                             Completed → Completada
-- bookings -----------------> Reservas o Reservaciones: My bookings: Mis reservas.
--                             Manage bookings: Gestionar reservaciones; 
--                             No bookings found: No se encontraron reservas
-- guests -------------------> Huéspedes, Invitados o Clientes
-- locations ----------------> Ubicaciones, Localizaciones o Lugares
-- owners -------------------> Propietarios, Dueños o Titulares
-- payments -----------------> Pagos
-- reviews ------------------> Reseñas, Opiniones o Comentarios
-- rooms --------------------> Habitaciones, Cuartos o Salas
-- staff_users --------------> son las cuentas del equipo de trabajo que gestiona
--                             el día a día: recepcionistas, personal de limpieza,
--                             mantenimiento o administradores del hotel.




-- 01. Agregar un nuevo propietario (owners)
INSERT INTO owners (owner_id, first_name, last_name, company_name, email, phone,
    tax_id, created_at, updated_at
) 
VALUES (111, 'Juan Francisco', 'Martínez González', 'Hotel Puesta del Sol S.A.', 
    'juan.martinez@email.com', '+503 7501 123 456', 'ESA-12345', NOW(), NOW()
);




-- 02. Insertar alojamiento (Crear alojamiento vinculado)
INSERT INTO accommodations (accommodation_id, owner_id, accommodation_type_id, 
    location_id, name,  description, max_guests, bedroom_count, bathroom_count, 
    base_price_per_night, currency_code, check_in_time, check_out_time, 
    is_active, created_at, updated_at) 
VALUES (333, 111, -- Propietario: Juan Francisco Martínez González
    1, 19, 'Ventana con Vistas al Aeropuerto', 
    'Espectacular ático con terraza privada, wifi de alta velocidad y piscina comunitaria.', 
    4, 2, 2, 120.50, 'USD', '15:00:00', '11:00:00', TRUE, NOW(), NOW() 
);

SELECT * FROM accommodations;

SELECT * FROM guests;




-- 3. Agregando un nuevo huésped y reserva

INSERT INTO guests (
    guest_id, first_name, last_name, email, phone, date_of_birth, nationality,
	passport_number, emergency_contact_name, emergency_contact_phone,
	created_at, updated_at
) 
VALUES (
    101, 'Juan', 'Martínez', 'juan.martinez@gmail.com', '503 7111 4590', 
	'24-06-1971', 'Salvadoreña', '1212-240671-101-3', 'José Simeón Cañas', 
	'503 7521 1277', now(), now()
);

SELECT * FROM guests;

INSERT INTO bookings (
    booking_id, guest_id, accommodation_id, room_id, booking_status_id,
    check_in_date, check_out_date, adult_count, child_count, subtotal_amount,
    tax_amount, discount_amount, total_amount, special_requests,
    booking_reference, booked_at, created_at, updated_at
)
VALUES (
    101, 101, 1, NULL, 2, '2026-07-01', '2026-07-05', 2, 0, 480.00,                       -- subtotal_amount (4 noches × $120)
    57.60, 0.00, 537.60, 'Habitación tranquila preferiblemente', 'BK-JM2026A1',                -- booking_reference: único
    now(), now(), now()
);




-- 04. Registrar pago (Insertar pago)
INSERT INTO payments (
    payment_id, booking_id, payment_date, amount, payment_method,
    payment_status, transaction_reference, notes, created_at
)
VALUES (
    91, 101, now(), 250.25, 'Efectivo', 'Completedo', 'txn-jm2026-',
	'Pago completo por reserva BK-JM2026A1', now()  
);

SELECT * FROM payments;




-- 05. Alojamientos activos (Filtrar activos)
SELECT accommodation_id, name, max_guests, bedroom_count, bathroom_count,
	base_price_per_night, currency_code, check_in_time, check_out_time
FROM accommodations
WHERE is_active = TRUE
ORDER BY accommodation_id;




-- 06. Huéspedes por país (Filtrar por nacionalidad)
SELECT nationality, COUNT(*) AS total_huespedes,
       STRING_AGG(first_name || ' ' || last_name, ', ' ORDER BY guest_id) AS huespedes
FROM guests
GROUP BY nationality
ORDER BY nationality;




-- 07. Reservas por fechas (Uso de BETWEEN)
SELECT 
    b.booking_id, b.booking_reference, b.guest_id, b.accommodation_id,
    b.check_in_date, b.check_out_date, bs.status_name AS estado,
    b.total_amount
FROM bookings b
JOIN booking_statuses bs ON b.booking_status_id = bs.booking_status_id
WHERE b.check_in_date BETWEEN '2025-06-01' AND '2026-06-07'
ORDER BY b.check_in_date;




-- 08. Actualizar precio (Modificar precio)
UPDATE accommodations
SET 
    base_price_per_night = 500.00,
    updated_at = now()
WHERE accommodation_id = 5;

SELECT accommodation_id, base_price_per_night FROM accommodations
WHERE accommodation_id = 5;




-- 09. Estado reserva (Actualizar estado)
-- El huésped se presenta al alojamiento y realiza el chequeo de ingreso
UPDATE bookings
SET 
    booking_status_id = 3,       
    updated_at = now()
WHERE booking_id = 8;

SELECT * FROM bookings WHERE booking_id = 8;




-- 10. Eliminar reseña (DELETE WHERE)
DELETE FROM reviews
WHERE booking_id = 39;

SELECT * FROM reviews;




-- 11. Mostrar Reservas + huésped (INNER JOIN)
SELECT 
    b.booking_id, b.booking_reference, 
	g.first_name || ' ' || g.last_name   AS huesped, g.email, g.phone, 
	b.check_in_date, b.check_out_date, bs.status_name AS estado, b.total_amount 
FROM bookings b
INNER JOIN guests g  ON b.guest_id = g.guest_id
INNER JOIN booking_statuses bs ON b.booking_status_id = bs.booking_status_id
ORDER BY b.check_in_date;




-- 12. Uso de Join - Alojamiento completo (INNER JOIN múltiple)
SELECT 
    a.accommodation_id AS id, a.name AS nombre, at.type_name AS tipo,
    a.is_active AS activo, o.first_name || ' ' || o.last_name AS propietario,
    o.email AS email_propietario, l.city AS ciudad, l.country AS pais,
    a.max_guests, a.bedroom_count, a.bathroom_count, a.base_price_per_night, 
	a.currency_code, a.check_in_time, a.check_out_time, STRING_AGG(am.amenity_name, ', ')           AS amenidades

FROM accommodations a
INNER JOIN accommodation_types  at ON a.accommodation_type_id = at.accommodation_type_id
INNER JOIN owners                o ON a.owner_id               = o.owner_id
INNER JOIN locations             l ON a.location_id            = l.location_id
INNER JOIN accommodation_amenities aa ON a.accommodation_id   = aa.accommodation_id
INNER JOIN amenities            am ON aa.amenity_id            = am.amenity_id

GROUP BY a.accommodation_id, at.type_name, o.first_name, o.last_name,
         o.email, l.city, l.country
ORDER BY a.accommodation_id;




-- 13. Uso de Join. Muestra todos los Pagos + reservas (JOIN combinado)
SELECT
    p.payment_id, p.booking_id, b.booking_reference AS referencia,
    g.first_name || ' ' || g.last_name AS huesped, b.accommodation_id AS aloj_id,
    b.check_in_date, b.check_out_date, bs.status_name AS estado_reserva,
    p.payment_method AS metodo_pago, p.payment_status AS estado_pago,
    p.amount AS monto, p.transaction_reference
FROM payments p
INNER JOIN bookings         b  ON p.booking_id        = b.booking_id
INNER JOIN guests           g  ON b.guest_id          = g.guest_id
INNER JOIN booking_statuses bs ON b.booking_status_id = bs.booking_status_id
ORDER BY p.payment_date;




-- 14. Muestra todos los registros sin reseñas (Incluye nulls)
SELECT
    b.booking_id, b.booking_reference, g.first_name || ' ' || g.last_name AS huesped,
    b.accommodation_id, b.check_in_date, b.check_out_date,
    bs.status_name AS estado_reserva, b.total_amount, r.review_id,
    r.rating, r.review_title
FROM bookings b
INNER JOIN guests          g  ON b.guest_id          = g.guest_id
INNER JOIN booking_statuses bs ON b.booking_status_id = bs.booking_status_id
LEFT  JOIN reviews          r  ON b.booking_id         = r.booking_id
ORDER BY b.check_in_date;





-- 15. Muestra todos los huespedes sin reservas. Filtrar NULL en booking_id
SELECT
    g.guest_id, g.first_name || ' ' || g.last_name AS huesped, g.email, g.phone,
    g.nationality, b.booking_id, b.booking_reference, b.check_in_date,
    b.check_out_date
FROM guests g
LEFT JOIN bookings b ON g.guest_id = b.guest_id
ORDER BY g.guest_id;




-- 16. Haciendo uso de la Función de Agregación (AGG) SUM, muestra el total de ingresos
SELECT SUM(total_amount) AS total_ingresos_brutos
FROM bookings;




-- 17. Haciendo uso de la Función de Agregación (AGG) AVG, muestre el rating promedio
SELECT AVG(rating) AS rating_promedio_general
FROM reviews;




-- 18. Haciendo uso de la Función de Agregación COUNT + LIMIT muestre el Top alojamientos
SELECT 
    b.accommodation_id,
    COUNT(b.booking_id) AS total_reservas
FROM bookings b
GROUP BY b.accommodation_id
ORDER BY total_reservas DESC
LIMIT 3; -- 👈 Aquí defines el tamaño del "Top".




-- 19. Haciendo uso de GROUP BY + HAVING, mostrar más de 3 reservas.
SELECT 
    g.guest_id, 
    g.first_name || ' ' || g.last_name AS huesped,
    COUNT(b.booking_id) AS total_reservas
FROM guests g
INNER JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.first_name, g.last_name
HAVING COUNT(b.booking_id) > 3 -- 👈 Filtra para mostrar solo los que tienen más de 3
ORDER BY total_reservas DESC;




-- 20. Haciendo uso de una subconsulta (subquery), que muestre el alojamiento más caro.
SELECT 
    b.accommodation_id,
    b.booking_id,
    b.booking_reference,
    b.total_amount AS precio_maximo
FROM bookings b
WHERE b.total_amount = (
    -- 👇 Esta es la subconsulta
    SELECT MAX(total_amount) 
    FROM bookings
);

