# Ejercicio 5 — Clientes y Cuentas

## Objetivo

En este ejercicio se trabajan tres ideas muy importantes de SQL:

- **DDL**: crear tablas y restricciones.
- **DML**: insertar, actualizar y borrar datos.
- **Consultas de agregación**: resumir información con `AVG`, `SUM`, `COUNT` y `MAX`.

La gracia de este ejercicio es que no solo consultamos datos: primero armamos la estructura completa de la base.

---

## 1. Estructura de las tablas

Tenemos dos tablas:

- `Clientes`
- `Cuentas`

La relación es:

> un cliente puede tener muchas cuentas.

Es decir, es una relación **uno a muchos**.

### Tabla `Clientes`

```sql
CREATE TABLE Clientes (
    id_cliente INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    edad INT CHECK (edad BETWEEN 18 AND 85) NOT NULL
);
```

### Qué significa cada restricción

- `PRIMARY KEY`: identifica de manera única a cada cliente.
- `NOT NULL`: obliga a que el campo tenga valor.
- `CHECK (edad BETWEEN 18 AND 85)`: evita guardar edades fuera del rango permitido.

Piensa en `CHECK` como un guardia en la puerta:

> “si el dato no cumple la regla, no entra”.

---

### Tabla `Cuentas`

```sql
CREATE TABLE Cuentas (
    id_cuenta INT PRIMARY KEY,
    id_cliente INT NOT NULL,
    saldo NUMERIC(10, 2) CHECK (saldo BETWEEN -5000.00 AND 100000.00) NOT NULL,
    CONSTRAINT fk_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Clientes(id_cliente)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
```

### Conceptos clave

#### `FOREIGN KEY`

La columna `id_cliente` en `Cuentas` apunta a `Clientes(id_cliente)`.

Eso garantiza que:

> no puede existir una cuenta asociada a un cliente que no existe.

#### `ON DELETE CASCADE`

Si se borra un cliente, también se borran sus cuentas.

Analogía:

- `Clientes` es la carpeta principal.
- `Cuentas` son archivos dentro de esa carpeta.
- si se elimina la carpeta, también se eliminan los archivos que dependen de ella.

#### `ON UPDATE CASCADE`

Si cambia el `id_cliente` en la tabla padre, se actualiza automáticamente en `Cuentas`.

---

## 2. Inserción de datos

Se cargan:

- 5 clientes
- 15 cuentas

Esto permite practicar con datos reales y luego hacer resúmenes.

Un detalle importante: varios clientes tienen más de una cuenta, y algunos tienen cuentas con saldo negativo.

Eso no es casualidad: el ejercicio está diseñado así para que las consultas de agregación tengan sentido.

---

## 3. UPDATE y DELETE

### UPDATE

```sql
UPDATE Cuentas
SET saldo = saldo + 500.00
WHERE id_cuenta = 402;
```

Aquí no se reemplaza el saldo por un número fijo.
Se toma el valor actual y se le suma 500.

Si antes tenía 2000, después tendrá 2500.

### DELETE

```sql
DELETE FROM Cuentas
WHERE id_cuenta = 503;
```

Se elimina una cuenta específica.

Esto es útil para que el estudiante vea que las consultas posteriores trabajan con el estado **actual** de los datos, no con el estado original.

---

## 4. Consulta: saldo de cada cuenta del cliente de mayor edad

```sql
SELECT c.nombre,
       cu.id_cuenta,
       cu.saldo
FROM Clientes c
JOIN Cuentas cu
  ON c.id_cliente = cu.id_cliente
WHERE c.edad = (
    SELECT MAX(edad)
    FROM Clientes
);
```

### Cómo pensarla

Primero debemos encontrar quién tiene la mayor edad.
Eso lo resuelve la subconsulta:

```sql
SELECT MAX(edad) FROM Clientes
```

Luego, con ese resultado, buscamos las cuentas de ese cliente.

### Idea pedagógica

Una subconsulta funciona como una mini consulta auxiliar.

Es como decir:

> “primero averigua cuál es la edad máxima, y con eso filtra la consulta principal”.

---

## 5. Consulta: promedio de edad de clientes con saldo negativo

```sql
SELECT AVG(DISTINCT c.edad) AS promedio_edad_clientes_con_saldo_negativo
FROM Clientes c
JOIN Cuentas cu
  ON c.id_cliente = cu.id_cliente
WHERE cu.saldo < 0;
```

### Por qué usamos `DISTINCT`

Un mismo cliente podría tener más de una cuenta negativa.
Si no usamos `DISTINCT`, su edad podría repetirse y alterar el promedio.

Aquí queremos el promedio de edad de los **clientes**, no el promedio por cada fila de cuenta.

---

## 6. Consulta: nombre y cantidad de cuentas de quienes tienen más de una

```sql
SELECT c.nombre,
       COUNT(cu.id_cuenta) AS cantidad_cuentas
FROM Clientes c
JOIN Cuentas cu
  ON c.id_cliente = cu.id_cliente
GROUP BY c.id_cliente, c.nombre
HAVING COUNT(cu.id_cuenta) > 1;
```

### Diferencia entre `WHERE` y `HAVING`

- `WHERE` filtra filas antes de agrupar.
- `HAVING` filtra grupos después de agrupar.

Aquí no podemos escribir:

```sql
WHERE COUNT(cu.id_cuenta) > 1
```

porque `COUNT` existe recién después del agrupamiento.

---

## 7. Consulta: suma de saldos por cliente para quienes tienen más de una cuenta

```sql
SELECT c.nombre,
       SUM(cu.saldo) AS saldo_combinado
FROM Clientes c
JOIN Cuentas cu
  ON c.id_cliente = cu.id_cliente
GROUP BY c.id_cliente, c.nombre
HAVING COUNT(cu.id_cuenta) > 1;
```

### Qué cambia respecto a la consulta anterior

La lógica del grupo es la misma, pero ahora en vez de contar cuentas, sumamos sus saldos.

`SUM` responde:

> “si junto todas las cuentas de esta persona, ¿cuánto dinero total resulta?”

---

## 8. Consulta: clientes con saldo combinado, considerando solo quienes tengan al menos una cuenta negativa

```sql
SELECT c.nombre,
       SUM(cu.saldo) AS saldo_combinado
FROM Clientes c
JOIN Cuentas cu
  ON c.id_cliente = cu.id_cliente
WHERE c.id_cliente IN (
    SELECT DISTINCT id_cliente
    FROM Cuentas
    WHERE saldo < 0
)
GROUP BY c.id_cliente, c.nombre;
```

### Esta consulta tiene una trampa conceptual importante

No pide mostrar solo las cuentas negativas.
Pide mostrar el **saldo combinado total del cliente**, pero **solo para clientes que tengan al menos una cuenta negativa**.

Eso significa:

1. primero identificamos qué clientes tienen alguna cuenta negativa;
2. luego, para esos clientes, sumamos **todas** sus cuentas.

### Analogía

Imagina una lista de alumnos y sus notas.
La condición fuera:

> “mostrar el promedio final de los alumnos que tengan al menos una nota roja”.

No promedias solo las notas rojas.
Primero decides **quién entra al listado**, y luego calculas su promedio completo.

Aquí pasa exactamente lo mismo.

---

## Conceptos trabajados

### DDL

- `CREATE TABLE`
- `PRIMARY KEY`
- `FOREIGN KEY`
- `CHECK`
- `ON DELETE CASCADE`
- `ON UPDATE CASCADE`
- `CREATE SEQUENCE`

### DML

- `INSERT`
- `UPDATE`
- `DELETE`

### Consultas

- `JOIN`
- `WHERE`
- `GROUP BY`
- `HAVING`
- `COUNT`
- `SUM`
- `AVG`
- `MAX`
- subconsultas
- `IN`

---

## Errores comunes de estudiantes

### 1. Intentar usar `COUNT` en `WHERE`

Incorrecto:

```sql
SELECT c.nombre, COUNT(*)
FROM Clientes c
JOIN Cuentas cu ON c.id_cliente = cu.id_cliente
WHERE COUNT(*) > 1
GROUP BY c.nombre;
```

Correcto: usar `HAVING`.

---

### 2. Olvidar el `JOIN`

Si unimos `Clientes` y `Cuentas` sin condición, se genera un producto cartesiano, o sea, una combinación incorrecta de todas las filas con todas las filas.

Por eso siempre debe existir algo como:

```sql
ON c.id_cliente = cu.id_cliente
```

---

### 3. Calcular mal el promedio de edad de clientes con saldo negativo

Si un cliente aparece varias veces con saldos negativos y no se controla eso, puede influir más de la cuenta en el promedio.

Por eso en esta solución se usa `AVG(DISTINCT c.edad)`.

---

## Cierre didáctico

Este ejercicio es muy bueno porque mezcla estructura, integridad y consultas.

Primero se diseña la base de datos.
Después se cargan datos.
Luego se modifican.
Y finalmente se consulta información resumida.

Es parecido a administrar un pequeño sistema real:

- creas las reglas,
- guardas la información,
- la corriges cuando cambia,
- y después obtienes reportes.
