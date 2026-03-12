# Guías resueltas — Módulo SQL

Este repositorio reúne las **soluciones guía** del módulo, organizadas **por ejercicio** para que los estudiantes puedan revisar:

- la consulta o script solicitado en `solucion.sql`
- la explicación paso a paso en `explicacion.md`

La idea es que cada carpeta funcione como una mini unidad de aprendizaje: primero se puede intentar resolver el ejercicio, luego comparar con la solución propuesta y finalmente revisar la explicación.

---

## Estructura del repositorio

```bash
modulo-sql-guias/
├── README.md
├── ejercicios/
│   ├── ejercicio-01-clientes-filtros-patrones/
│   │   ├── solucion.sql
│   │   └── explicacion.md
│   ├── ejercicio-02-finanzas-personales-agregaciones/
│   │   ├── solucion.sql
│   │   └── explicacion.md
│   ├── ejercicio-03-series-netflix-consultas-basicas/
│   │   ├── solucion.sql
│   │   └── explicacion.md
│   ├── ejercicio-04-bandas-discos-joins-agrupaciones/
│   │   ├── solucion.sql
│   │   └── explicacion.md
│   └── ejercicio-05-clientes-cuentas-llaves-agrupaciones/
│       ├── solucion.sql
│       └── explicacion.md
└── plantilla-ejercicio/
    ├── solucion.sql
    └── explicacion.md
```

---

## Cómo usar este repositorio

1. Entrar a la carpeta del ejercicio.
2. Leer primero el enunciado de la actividad en la plataforma o material de clase.
3. Intentar resolver el ejercicio por cuenta propia.
4. Revisar `solucion.sql`.
5. Estudiar `explicacion.md` para entender la lógica de la solución.

---

## Convención de trabajo

Cada ejercicio tendrá esta estructura:

- `solucion.sql`: consultas o script de respuesta.
- `explicacion.md`: explicación didáctica, conceptos usados, errores comunes y observaciones.

Esto permite separar:

- **la respuesta técnica**
- **la explicación pedagógica**

Es como tener:

- el “resultado final”
- y además el “cómo llegamos a ese resultado”

---

## Ejercicios incluidos

### 1. Consultas SQL sobre tabla `clientes` (filtros y patrones)
Contenidos trabajados:

- `SELECT`
- `WHERE`
- operadores de comparación
- `LIKE` / `ILIKE`
- `AND`, `OR`, `NOT`
- `IN`
- `BETWEEN`

Ruta:

```bash
/ejercicios/ejercicio-01-clientes-filtros-patrones/
```

---


### 2. Finanzas personales (agregaciones, subconsultas, insert y update)
Contenidos trabajados:

- `SUM`
- `AVG`
- `MAX`
- subconsultas
- cálculos con columnas
- `INSERT`
- `UPDATE`

Ruta:

```bash
/ejercicios/ejercicio-02-finanzas-personales-agregaciones/
```

---


### 3. Series de Netflix (consultas básicas, filtros, agregaciones y borrado de datos)
Contenidos trabajados:

- `INSERT`
- `SELECT`
- `WHERE`
- `ORDER BY`
- `MIN`, `MAX`, `AVG`
- `IN` / `NOT IN`
- `BETWEEN`
- `DELETE`
- `LIKE`
- operaciones entre columnas

Ruta:

```bash
/ejercicios/ejercicio-03-series-netflix-consultas-basicas/
```

---

## Observación importante

En algunos materiales la columna aparece como `root` y en otros como `rut`.

En las soluciones de este repositorio se usa `rut`, pero si en tu base de datos la columna tiene otro nombre, solo debes reemplazarlo en las consultas.

---

## Próximos pasos

A medida que avancemos con nuevos ejercicios, iremos agregando más carpetas dentro de `ejercicios/` siguiendo el mismo formato.

---

## Sugerencia para docentes

Este formato también sirve para:

- preparar material de apoyo
- publicar guías en GitHub
- mostrar buenas prácticas de organización
- reutilizar ejemplos entre distintas generaciones de estudiantes



---

### 4. Bandas y discos (joins, filtros, subconsultas y agrupaciones)
Contenidos trabajados:

- `JOIN`
- `LEFT JOIN`
- `WHERE`
- `DISTINCT`
- `GROUP BY`
- `COUNT`
- subconsultas con `MAX`
- `LIKE` / `ILIKE`
- `ORDER BY`

Ruta:

```bash
/ejercicios/ejercicio-04-bandas-discos-joins-agrupaciones/
```


### 5. Clientes y cuentas (llaves, DDL/DML y agregaciones)
Contenidos trabajados:

- `CREATE TABLE`
- `PRIMARY KEY` y `FOREIGN KEY`
- `CHECK`
- `ON DELETE CASCADE` / `ON UPDATE CASCADE`
- `INSERT`, `UPDATE`, `DELETE`
- `JOIN`
- `GROUP BY` y `HAVING`
- `COUNT`, `SUM`, `AVG`, `MAX`
- subconsultas

Ruta:

```bash
/ejercicios/ejercicio-05-clientes-cuentas-llaves-agrupaciones/
```

---


### 6. Facturas, detalles, productos y existencias (DDL/DML, ALTER TABLE, joins y agregaciones)
Contenidos trabajados:

- `CREATE TABLE`
- `PRIMARY KEY` y `FOREIGN KEY`
- `CHECK`
- `INSERT`, `UPDATE`, `DELETE`
- `ALTER TABLE`
- `JOIN`
- `SUM`
- transacciones con `BEGIN` / `COMMIT`

Ruta:

```bash
/ejercicios/ejercicio-06-facturas-detalles-productos-existencias-ddl-dml-joins/
```


---

### 7. Modelado ER y normalización (envíos, retail y banca)
Contenidos trabajados:

- modelo entidad–relación
- cardinalidades 1:1, 1:N y N:M
- normalización hasta 3FN
- `CREATE TABLE`
- `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`
- `ON DELETE` / `ON UPDATE`
- índices básicos

Ruta:

```bash
/ejercicios/ejercicio-07-modelado-er-normalizacion-envios-retail-banca/
```


### 8. Portafolio e-commerce (ER, DDL, DML e informes)
Contenidos trabajados:

- modelado ER
- `CREATE TABLE`
- `PRIMARY KEY` y `FOREIGN KEY`
- `CHECK`, `UNIQUE`, `DEFAULT`
- índices
- `INSERT` y `UPDATE`
- `JOIN`
- `SUM`
- filtros por fecha
- CTE con `WITH`

Ruta:

```bash
/ejercicios/ejercicio-08-portafolio-ecommerce-er-ddl-dml-reportes/
```



### 9. Evaluación final (JOIN y modelo ER)
Contenidos trabajados:

- `INNER JOIN`
- `LEFT JOIN`
- `UNION ALL`
- filtros con `WHERE`
- `ORDER BY`
- modelo entidad–relación
- relaciones N:M
- `CREATE TABLE`
- `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`
- migración desde tablas separadas a un modelo normalizado

Ruta:

```bash
/ejercicios/ejercicio-09-evaluacion-final-joins-modelo-er/
```
