-- Motor utilizado: SQL Server (SSMS)
-- Pre-entrega 5: Consultas con JOINs para el proyecto
-- Autor: Jean Pierre Segil Collahuacho
-- Base de datos: Ventas_Tech_DB (creada en el Módulo 3 con ventas_tech_db.sql)
-- Dimensiones del esquema: clientes (con ciudad), productos y categorias

USE Ventas_Tech_DB;
GO

-- ============================================================
-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: una sola vista con cada venta enriquecida con cliente, ciudad,
-- producto y categoría. Es la fuente principal para el dashboard de Power BI
-- (ciudad y categoría sirven para agrupar y filtrar).
-- ============================================================
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre                              AS cliente,
    c.ciudad,
    p.nombre_producto                     AS producto,
    cat.nombre_categoria                  AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario        AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  AS p   ON v.id_producto  = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: las 10 ventas cruzan sin pérdidas con sus dimensiones. Computación (laptop y monitor)
-- suma $4.950 de $6.444 (76,8%), y Buenos Aires (cliente 1) es la ciudad que más compra ($2.640).

-- ============================================================
-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
-- ============================================================
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 de los 5 clientes registrados están sin compras. Para CRM, hoy no hace falta
-- una campaña de reactivación; el foco puede estar en aumentar el ticket de los clientes actuales.

-- ============================================================
-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área de producto
-- revise precio, stock o continuidad.
-- ============================================================
SELECT
    p.nombre_producto,
    cat.nombre_categoria                  AS categoria,
    p.precio
FROM productos AS p
LEFT JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas     AS v   ON p.id_producto  = v.id_producto
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 de los 6 productos del catálogo están sin ventas: todo el catálogo tiene movimiento.
-- Para producto, la prioridad no es depurar el catálogo sino potenciar los 4 artículos de menor facturación.

-- ============================================================
-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar la facturación de dos períodos de marzo 2024.
-- La columna canal no existe en las tablas: se crea como texto fijo en cada SELECT.
-- Criterio: ventas del 1 al 10 de marzo vs ventas del 11 al 31 de marzo.
-- ============================================================
SELECT
    canal,
    COUNT(*)        AS cantidad_ventas,
    SUM(total)      AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Periodo 01-10 marzo' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-01' AND '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Periodo 11-31 marzo' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-11' AND '2024-03-31'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;
-- Hallazgo: el primer período facturó $3.620 y el segundo $2.824 (5 ventas cada uno).
-- La facturación cayó 22% en la segunda parte del mes, sobre todo porque la venta más alta
-- (2 laptops por $2.400) ocurrió en el primer período.
