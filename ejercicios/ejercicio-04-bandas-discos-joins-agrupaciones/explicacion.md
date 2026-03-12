# Ejercicio 4 — Bandas y discos (joins y agrupaciones)

## Objetivo

En este ejercicio trabajamos con **dos tablas relacionadas**:

- `bandas`: guarda información de la banda y su país.
- `bandas_discos`: guarda información de los discos publicados por cada banda.

La idea principal es aprender a:

- unir tablas con `JOIN`
- filtrar con `WHERE`
- eliminar duplicados con `DISTINCT`
- agrupar con `GROUP BY`
- contar registros con `COUNT`
- usar subconsultas con `MAX`

---

## Estructura mental del problema

Piensa estas tablas como si fueran dos listas:

- una lista dice **quién es la banda y de qué país es**
- la otra lista dice **qué disco sacó y en qué año**

Para responder varias preguntas, necesitamos “juntar ambas listas” usando el nombre de la banda.

La relación clave es esta:

```sql
bandas.nombre = bandas_discos.nombre_banda
```

Eso se hace con un `JOIN`.

---

## 1. Discos de bandas no alemanas publicados desde el 2000

```sql
SELECT bd.nombre_disco,
       bd.nombre_banda,
       b.pais,
       bd.anio_disco
FROM bandas b
JOIN bandas_discos bd
  ON b.nombre = bd.nombre_banda
WHERE b.pais <> 'Alemania'
  AND bd.anio_disco >= 2000;
```

### Qué se está haciendo

- se unen las tablas `bandas` y `bandas_discos`
- se excluyen las bandas de Alemania
- se filtran solo discos desde el año 2000 en adelante

### Conceptos clave

- `<>` significa “distinto de”
- `>= 2000` significa “desde 2000 inclusive”

---

## 2. Disco más reciente de las bandas inglesas que terminan en “s”

```sql
SELECT bd.nombre_banda,
       bd.nombre_disco,
       bd.anio_disco
FROM bandas b
JOIN bandas_discos bd
  ON b.nombre = bd.nombre_banda
WHERE b.pais = 'UK'
  AND b.nombre LIKE '%s'
  AND bd.anio_disco = (
    SELECT MAX(bd2.anio_disco)
    FROM bandas b2
    JOIN bandas_discos bd2
      ON b2.nombre = bd2.nombre_banda
    WHERE b2.pais = 'UK'
      AND b2.nombre LIKE '%s'
  );
```

### Qué se está haciendo

Primero se filtran bandas:

- del país `UK`
- cuyo nombre termine en `s`

Después una subconsulta busca el año más reciente con `MAX(anio_disco)`.

### Analogía

Es como decir:

> “De todas las bandas inglesas que terminan en s, dime cuál fue el disco del año más nuevo”.

---

## 3. Bandas alemanas con letra K en su nombre y discos desde 1999

```sql
SELECT DISTINCT b.nombre,
       b.pais
FROM bandas b
JOIN bandas_discos bd
  ON b.nombre = bd.nombre_banda
WHERE b.pais = 'Alemania'
  AND b.nombre ILIKE '%K%'
  AND bd.anio_disco >= 1999;
```

### Por qué usamos `DISTINCT`

Una banda puede tener varios discos que cumplan la condición.
Si no usamos `DISTINCT`, la banda aparecería repetida.

### Por qué usamos `ILIKE`

Porque así no importa si la letra está como `K` o `k`.

---

## 4. Todas las bandas y el número de discos registrados

```sql
SELECT b.nombre,
       COUNT(bd.nombre_disco) AS cantidad_discos
FROM bandas b
LEFT JOIN bandas_discos bd
  ON b.nombre = bd.nombre_banda
GROUP BY b.nombre;
```

### Qué se está haciendo

- `GROUP BY` agrupa las filas por banda
- `COUNT(...)` cuenta cuántos discos tiene cada una
- `LEFT JOIN` asegura que, aunque una banda no tuviera discos, igual aparezca

### Idea docente importante

`GROUP BY` sirve cuando queremos una respuesta “resumen”.

Por ejemplo:

- cuántos discos tiene cada banda
- cuántos clientes hay por ciudad
- cuántos productos hay por categoría

---

## 5. Todos los años en que salieron discos

```sql
SELECT DISTINCT anio_disco
FROM bandas_discos
ORDER BY anio_disco;
```

### Qué se está haciendo

- `DISTINCT` elimina años repetidos
- `ORDER BY` ordena de menor a mayor

Esto responde:

> “¿Qué años aparecen al menos una vez en la tabla de discos?”

---

## 6. Bandas que tienen discos cuyo nombre empieza en A

```sql
SELECT bd.nombre_banda,
       bd.nombre_disco
FROM bandas_discos bd
WHERE bd.nombre_disco ILIKE 'A%';
```

### Explicación

- `A%` significa “empieza con A”
- `%` es un comodín que representa cualquier cantidad de caracteres

Ejemplos que coincidirían:

- `Abbey Road`
- `ADIOS`
- `Aenima`

---

## 7. Bandas con discos de más de una palabra

```sql
SELECT bd.nombre_banda,
       bd.nombre_disco
FROM bandas_discos bd
WHERE bd.nombre_disco LIKE '% %';
```

### Truco interesante

Aquí buscamos un espacio dentro del texto.

```sql
LIKE '% %'
```

Eso significa:

> “el nombre contiene al menos un espacio”

Si tiene un espacio, entonces tiene más de una palabra.

---

## 8. Bandas con discos de más de una palabra, mostrando cantidad

```sql
SELECT bd.nombre_banda,
       COUNT(*) AS cantidad_discos_mas_de_una_palabra
FROM bandas_discos bd
WHERE bd.nombre_disco LIKE '% %'
GROUP BY bd.nombre_banda;
```

### Qué cambia respecto al punto 7

En el punto 7 mostrábamos cada disco.

En el punto 8 resumimos por banda:

- filtramos los discos con más de una palabra
- agrupamos por banda
- contamos cuántos tiene cada una

---

## Conceptos aprendidos en este ejercicio

## `JOIN`

Une información de dos tablas relacionadas.

```sql
FROM bandas b
JOIN bandas_discos bd
  ON b.nombre = bd.nombre_banda
```

---

## `DISTINCT`

Elimina filas repetidas.

Muy útil cuando un `JOIN` produce varias filas para una misma entidad.

---

## `GROUP BY`

Agrupa registros para poder resumir datos.

Se usa casi siempre junto a funciones como:

- `COUNT()`
- `MAX()`
- `MIN()`
- `AVG()`
- `SUM()`

---

## `COUNT()`

Cuenta registros.

Ejemplo:

```sql
COUNT(*)
```

Cuenta todas las filas del grupo.

---

## `MAX()`

Entrega el valor más alto.

En este ejercicio sirve para encontrar el año más reciente.

---

## `LIKE` e `ILIKE`

Patrones comunes:

```sql
'A%'    -- empieza con A
'%s'    -- termina con s
'% %'   -- contiene un espacio
'%K%'   -- contiene una K en cualquier posición
```

---

## Errores comunes de estudiantes

### 1. Olvidar la condición del `JOIN`

Incorrecto:

```sql
FROM bandas b
JOIN bandas_discos bd
```

Correcto:

```sql
FROM bandas b
JOIN bandas_discos bd
  ON b.nombre = bd.nombre_banda
```

Sin el `ON`, la relación queda mal o directamente da error.

---

### 2. Usar `WHERE COUNT(*) > 1`

Eso no funciona, porque `COUNT()` se evalúa después del agrupamiento.

Cuando se quiere filtrar resultados agrupados, normalmente se usa `HAVING`.

---

### 3. Olvidar `DISTINCT`

Si pides bandas, pero la tabla tiene varios discos por banda, una misma banda puede salir repetida varias veces.

---

### 4. Confundir `LIKE '%s'` con `LIKE 's%'`

- `'%s'` → termina en s
- `'s%'` → empieza en s

---

## Cierre didáctico

Este ejercicio es muy bueno porque enseña una idea central de bases de datos relacionales:

> muchas veces la información importante no está en una sola tabla, sino repartida entre varias.

Y ahí es donde `JOIN` se vuelve fundamental.

Primero relacionamos los datos, luego filtramos, y finalmente resumimos si hace falta.

Ese es el flujo natural de muchísimas consultas reales.
