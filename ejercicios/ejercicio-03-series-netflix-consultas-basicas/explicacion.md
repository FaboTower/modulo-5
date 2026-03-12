# Ejercicio 03 — Series de Netflix

## Objetivo

Practicar consultas SQL usando:

- `INSERT`
- `SELECT`
- `WHERE`
- `ORDER BY`
- funciones de agregación como `MIN`, `MAX` y `AVG`
- filtros con `IN`, `NOT IN` y `BETWEEN`
- eliminación de datos con `DELETE`
- búsqueda por patrones con `LIKE`
- operaciones entre columnas

La tabla usada es `serie_netflix` y contiene estos campos:

- `nombre`
- `temporadas`
- `genero`
- `anio_estreno`

---

## Idea general del ejercicio

Este ejercicio mezcla dos cosas muy importantes en SQL:

1. **consultar datos**
2. **modificar datos**

Es como si tuvieras una biblioteca de series:

- a veces quieres **mirar información**
- a veces quieres **agregar registros**
- a veces quieres **borrar o recuperar datos**

SQL permite hacer las tres cosas.

---

## Datos base

El ejercicio parte con este registro inicial:

```sql
INSERT INTO serie_netflix (nombre, temporadas, genero, anio_estreno)
VALUES ('Black Mirror', 5, 'Ciencia ficción', 2011);
```

Luego se agregan 9 series más para poder trabajar consultas más interesantes.

---

## 1) Insertar 9 series adicionales

```sql
INSERT INTO serie_netflix (nombre, temporadas, genero, anio_estreno) VALUES
('Breaking Bad', 5, 'Drama', 2008),
('Dark', 3, 'Ciencia ficción', 2017),
('Stranger Things', 4, 'Ciencia ficción', 2016),
('The Crown', 6, 'Drama histórico', 2016),
('Narcos', 3, 'Crimen', 2015),
('Friends', 10, 'Comedia', 1994),
('The Witcher', 3, 'Fantasía', 2019),
('Peaky Blinders', 6, 'Drama', 2013),
('Lupin', 2, 'Suspenso', 2021);
```

### Qué se aprende aquí

- un `INSERT` puede agregar **varias filas de una vez**
- esto ahorra tiempo y deja el script más limpio

---

## 2) Series con más de 3 temporadas ordenadas por año descendente

```sql
SELECT *
FROM serie_netflix
WHERE temporadas > 3
ORDER BY anio_estreno DESC;
```

### Qué se aprende aquí

- `WHERE temporadas > 3` filtra
- `ORDER BY anio_estreno DESC` ordena desde la más nueva hacia la más antigua

Piensa en esto como ordenar una lista desde el estreno más reciente al más viejo.

---

## 3) Año de la serie más antigua

```sql
SELECT MIN(anio_estreno) AS anio_serie_mas_antigua
FROM serie_netflix;
```

### Qué se aprende aquí

`MIN()` busca el valor más pequeño de una columna.

Si los años representan fechas de estreno, el menor año corresponde a la serie más antigua.

---

## 4) Año de la serie más nueva

```sql
SELECT MAX(anio_estreno) AS anio_serie_mas_nueva
FROM serie_netflix;
```

### Qué se aprende aquí

`MAX()` busca el valor mayor.

En este caso, el año más alto representa la serie más nueva.

---

## 5) Promedio de año de estreno

```sql
SELECT AVG(anio_estreno) AS promedio_anio_estreno
FROM serie_netflix;
```

### Qué se aprende aquí

`AVG()` calcula el promedio.

Aquí el resultado puede quedar con decimales, porque no siempre la división será exacta.

---

## 6) Promedio de temporadas

```sql
SELECT AVG(temporadas) AS promedio_temporadas
FROM serie_netflix;
```

### Qué se aprende aquí

El promedio nos da una idea de cuántas temporadas tiene, en general, una serie del conjunto.

Es una buena instancia para explicar que el promedio no tiene por qué coincidir con un valor real existente en la tabla.

---

## 7) Series que tengan 1, 2, 4, 5 o 7 temporadas

```sql
SELECT *
FROM serie_netflix
WHERE temporadas IN (1, 2, 4, 5, 7);
```

### Qué se aprende aquí

`IN` sirve para preguntar si un valor está dentro de una lista.

Es mucho más limpio que escribir:

```sql
WHERE temporadas = 1
   OR temporadas = 2
   OR temporadas = 4
   OR temporadas = 5
   OR temporadas = 7
```

---

## 8) Series que NO tengan 1, 2, 4, 5 o 7 temporadas

```sql
SELECT *
FROM serie_netflix
WHERE temporadas NOT IN (1, 2, 4, 5, 7);
```

### Qué se aprende aquí

`NOT IN` hace exactamente lo contrario: excluye esos valores.

---

## 9) Borrar todas las series con año de estreno superior a 2010

```sql
DELETE FROM serie_netflix
WHERE anio_estreno > 2010;
```

### Qué se aprende aquí

- `DELETE` elimina filas
- `WHERE` define cuáles

Muy buena oportunidad para remarcar una regla clave:

> nunca usar `DELETE` sin `WHERE` si no quieres borrar toda la tabla.

---

## 10) Reinsertar los datos recién borrados

```sql
INSERT INTO serie_netflix (nombre, temporadas, genero, anio_estreno) VALUES
('Black Mirror', 5, 'Ciencia ficción', 2011),
('Dark', 3, 'Ciencia ficción', 2017),
('Stranger Things', 4, 'Ciencia ficción', 2016),
('The Crown', 6, 'Drama histórico', 2016),
('Narcos', 3, 'Crimen', 2015),
('The Witcher', 3, 'Fantasía', 2019),
('Peaky Blinders', 6, 'Drama', 2013),
('Lupin', 2, 'Suspenso', 2021);
```

### Qué se aprende aquí

Después de borrar, podemos recuperar los datos insertándolos otra vez.

Esto también sirve para mostrar que un script SQL puede incluir una secuencia lógica de acciones:

- insertar
- consultar
- borrar
- restaurar

---

## 11) Agregar la serie Doctor House

```sql
INSERT INTO serie_netflix (nombre, temporadas, genero, anio_estreno)
VALUES ('Doctor House', 8, 'Drama Médico', 2004);
```

### Nota importante

Como `nombre` es clave primaria, no puedes insertar dos veces exactamente el mismo nombre.

Si ya existiera `Doctor House`, una alternativa sería agregar otra serie distinta o usar otro nombre, por ejemplo:

```sql
VALUES ('House M.D.', 8, 'Drama Médico', 2004);
```

---

## 12) Series estrenadas entre 2005 y 2020

```sql
SELECT *
FROM serie_netflix
WHERE anio_estreno BETWEEN 2005 AND 2020;
```

### Qué se aprende aquí

`BETWEEN` incluye ambos extremos.

O sea, esta consulta considera:

- 2005
- 2020
- y todo lo que esté entremedio

---

## 13) Series con nombre comenzado en B o terminado en e

```sql
SELECT *
FROM serie_netflix
WHERE nombre LIKE 'B%'
   OR nombre LIKE '%e';
```

### Qué se aprende aquí

`LIKE` se usa para patrones:

- `'B%'` = empieza con B
- `'%e'` = termina con e

Y con `OR` aceptamos cualquiera de las dos condiciones.

---

## 14) Series cuyo año de estreno más temporadas excede 2010

```sql
SELECT *
FROM serie_netflix
WHERE anio_estreno + temporadas > 2010;
```

### Qué se aprende aquí

En SQL también podemos hacer operaciones matemáticas entre columnas.

Aquí se suma:

- `anio_estreno`
- `temporadas`

Y luego se compara el resultado.

Esta consulta es útil para que el estudiante vea que `WHERE` no filtra solo por columnas directas, sino también por expresiones calculadas.

---

## Errores comunes de estudiantes

### 1. Olvidar el `WHERE` en un `DELETE`

```sql
DELETE FROM serie_netflix;
```

Eso borraría **todas** las series.

---

### 2. Usar `=` en vez de `IN`

Incorrecto:

```sql
WHERE temporadas = (1, 2, 4, 5, 7)
```

Correcto:

```sql
WHERE temporadas IN (1, 2, 4, 5, 7)
```

---

### 3. Confundir `LIKE` con texto exacto

Incorrecto si buscas patrón:

```sql
WHERE nombre = 'B%'
```

Correcto:

```sql
WHERE nombre LIKE 'B%'
```

---

### 4. Intentar insertar una clave primaria repetida

Si `nombre` ya existe, PostgreSQL dará error porque la clave primaria debe ser única.

---

## Resumen de conceptos trabajados

En este ejercicio se practicó:

- inserción múltiple con `INSERT`
- filtros con `WHERE`
- ordenamiento con `ORDER BY`
- agregaciones con `MIN`, `MAX`, `AVG`
- selección por lista con `IN` y `NOT IN`
- rangos con `BETWEEN`
- eliminación con `DELETE`
- patrones con `LIKE`
- cálculos dentro de la consulta

---

## Idea pedagógica para cerrar

Una muy buena forma de explicarlo en clase es esta:

- `SELECT` = mirar
- `INSERT` = agregar
- `DELETE` = quitar
- `WHERE` = filtrar
- `ORDER BY` = ordenar
- `AVG`, `MIN`, `MAX` = resumir información

Eso ayuda mucho a que el estudiante vea SQL no como algo abstracto, sino como acciones concretas sobre datos.
