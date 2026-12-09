-- Motor utilizado: SQL Server (SSMS)
-- Pre-entrega 4: Consultas SQL de negocio
-- Autor: Jean Pierre Segil Collahuacho
-- Base de datos: Ventas_Tech_DB (creada en el Módulo 3 con ventas_tech_db.sql)
-- Se trabaja solo sobre la tabla ventas. Total de cada venta = cantidad * precio_unitario

USE Ventas_Tech_DB;
GO

-- ============================================================
-- Consulta 1: Resumen ejecutivo mensual
-- Total facturado, cantidad de pedidos y ticket promedio por mes
-- (con los datos de M3 todas las ventas son de marzo 2024: 1 sola fila)
-- ============================================================
SELECT
    YEAR(fecha_venta)                 AS anio,
    MONTH(fecha_venta)                AS mes,
    SUM(cantidad * precio_unitario)   AS total_facturado,
    COUNT(*)                          AS cantidad_pedidos,
    AVG(cantidad * precio_unitario)   AS ticket_promedio
FROM ventas
GROUP BY YEAR(fecha_venta), MONTH(fecha_venta)
ORDER BY anio, mes;

-- ============================================================
-- Consulta 2: Ranking de productos
-- Top 5 de productos por total facturado, con unidades vendidas
-- ============================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad)                     AS unidades_vendidas,
    SUM(cantidad * precio_unitario)   AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- ============================================================
-- Consulta 3: Clientes recurrentes
-- Clientes con más de un pedido, con cantidad de pedidos y total gastado
-- ============================================================
SELECT
    id_cliente,
    COUNT(*)                          AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)   AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- ============================================================
-- Consulta 4: Productos por encima / por debajo del promedio
-- Paso 1 (WITH): total facturado por producto
-- Paso 2: comparar cada total con el promedio de los totales por producto
-- ============================================================
WITH totales_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado >= (SELECT AVG(total_facturado) FROM totales_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS evaluacion_promedio
FROM totales_producto
ORDER BY total_facturado DESC;

-- ============================================================
-- HALLAZGOS
-- ============================================================
-- 1. En marzo 2024 se facturaron $6.444 en 10 pedidos (ticket promedio de $644,40).
--    El producto 1 (Laptop Pro 15) concentra $3.600, el 55,9% de la facturación;
--    junto con el producto 3 (Monitor 4K 27) llegan al 76,8%. La venta depende mucho de Computación.
-- 2. Solo 2 de los 6 productos (1 y 3) están por encima del promedio de facturación por producto ($1.074).
--    Los otros 4 facturan entre $360 y $390, muy por debajo de ese promedio.
-- 3. Los 5 clientes son recurrentes (2 pedidos cada uno), pero los clientes 1 y 5 concentran
--    $4.740 (73,6% del total). El producto 2 es el que más unidades vende (13) y aun así es el
--    que menos factura del top 5 ($364): más volumen no significa más ingresos.
