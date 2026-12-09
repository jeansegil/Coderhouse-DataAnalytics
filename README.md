# Proyecto RetailPro · Data Analytics (Coderhouse)

Proyecto integrador del curso **Data Analytics de Coderhouse**: base de datos de ventas en SQL Server, pipeline ETL y modelo analítico en Power BI para responder preguntas de negocio de **RetailPro / TechStore**, una distribuidora de tecnología.

**Autor:** Jean Pierre Segil Collahuacho

## Herramientas
- **SQL Server Express + SSMS 22:** base `Ventas_Tech_DB` (scripts `.sql`).
- **Power BI Desktop:** Power Query (lenguaje M), modelo en estrella y medidas DAX.
- **IA (Claude):** apoyo para revisar consultas, documentar y redactar. Todas las cifras fueron validadas ejecutando las consultas en SSMS.

## Estructura del repositorio

```
RetailPro/
├── ventas_tech_db.sql          # M3 · DROP, CREATE, INSERT y validación (repetible)
├── m4_consultas_negocio.sql    # M4 · métricas de negocio + hallazgos
├── m5_consultas_joins.sql      # M5 · INNER/LEFT JOIN y UNION ALL + hallazgos
└── PowerBI/
    ├── Pipeline_ETL_Segil_JeanPierre.pbix   # M6 · pipeline ETL
    └── Segil_JeanPierre_Checkpoint2.pbix    # M8 · relaciones, Dim_Fechas y medidas DAX
```

## Cómo ejecutar los scripts SQL
1. Abrir SSMS y conectarse al servidor local (`.\SQLEXPRESS`).
2. Abrir `RetailPro/ventas_tech_db.sql` y ejecutar todo con **F5**. Crea la base `Ventas_Tech_DB` si no existe. Es repetible: se puede correr varias veces sin errores.
3. Verificar que la sección de validación devuelva **4, 5, 6 y 10 filas**.
4. Ejecutar `m4_consultas_negocio.sql` y luego `m5_consultas_joins.sql`. Ambos empiezan con `USE Ventas_Tech_DB;`.

## Cómo abrir el modelo de Power BI
1. Descargar el `.pbix` de `RetailPro/PowerBI/`.
2. El origen es `RetailPro_Dataset.xlsx`. Si la ruta cambia: **Transformar datos → Configuración de origen de datos** y apuntar al nuevo archivo.
3. La página **Validación** muestra Total Ventas, Ventas YTD, Ventas LY y % Crecimiento Anual por mes y año.

## Modelo de datos
`Dim_Clientes`, `Dim_Productos`, `Dim_Categorias`, `Dim_Territorios` y `Dim_Fechas` filtran a `Fact_Ventas` con relaciones 1:N de dirección única.
