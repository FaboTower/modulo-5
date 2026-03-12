# Ejercicio 01 — Consultas SQL sobre tabla `clientes`

## Objetivo

Practicar consultas SQL usando filtros por:

- igualdad
- comparación numérica
- patrones de texto
- combinación de condiciones

La tabla trabaja con estos campos:

- `rut`: identificador del cliente
- `nombre`: nombre del cliente
- `edad`: edad del cliente

> En algunos materiales puede aparecer `root` en vez de `rut`.  
> Debes usar el nombre real de la columna en tu base de datos.

---

## Idea principal

Cuando usamos `WHERE`, estamos filtrando registros.

Ejemplo:

```sql
SELECT * FROM clientes
WHERE edad > 25;
```

Esto significa:

> “Muéstrame todos los clientes, pero solo los que tengan más de 25 años”.

Una buena analogía es pensar en `WHERE` como un colador:

- `SELECT *` trae todo
- `WHERE` deja pasar solo lo que cumple la condición

---

## Desarrollo de las consultas

### 1) Clientes con rut exacto `13133133-3`

```sql
SELECT * FROM clientes
WHERE rut = '13133133-3';
```

### ¿Qué se aprende aquí?
- uso de `=` para igualdad exacta
- uso de comillas en valores de texto

---

### 2) Clientes mayores de 25 años

```sql
SELECT * FROM clientes
WHERE edad > 25;
```

### ¿Qué se aprende aquí?
- comparación numérica con `>`

Otros operadores parecidos:

- `>` mayor que
- `<` menor que
- `>=` mayor o igual
- `<=` menor o igual

---

### 3) Clientes que no se llamen Mario

```sql
SELECT * FROM clientes
WHERE nombre NOT ILIKE 'mario';
```

### ¿Qué se aprende aquí?
- `NOT` invierte la condición
- `ILIKE` en PostgreSQL ignora mayúsculas y minúsculas

Esto permite que coincida igual si el dato está como:

- `Mario`
- `mario`
- `MARIO`

Alternativa más genérica:

```sql
SELECT * FROM clientes
WHERE nombre <> 'Mario';
```

---

### 4) Clientes con rut que empiece en `13`

```sql
SELECT * FROM clientes
WHERE rut LIKE '13%';
```

### ¿Qué se aprende aquí?
- uso de `LIKE` para buscar patrones
- `%` significa “cualquier cantidad de caracteres”

Entonces:

- `'13%'` → empieza con `13`
- `'%13'` → termina con `13`
- `'%13%'` → contiene `13`

---

### 5) Clientes con nombre terminado en `a`

```sql
SELECT * FROM clientes
WHERE nombre ILIKE '%a';
```

### ¿Qué se aprende aquí?
- buscar texto que termine en cierto patrón
- `ILIKE` permite ignorar mayúsculas y minúsculas

Ejemplos que coinciden:

- `Pepa`
- `Ana`
- `Amanda`

---

### 6) Clientes con nombre empezado en `P` y edad mayor a 34

```sql
SELECT * FROM clientes
WHERE nombre ILIKE 'P%' AND edad > 34;
```

### ¿Qué se aprende aquí?
- combinar condiciones con `AND`

`AND` significa:

> ambas condiciones deben cumplirse al mismo tiempo

---

### 7) Clientes con rut empezado en `1`, nombre no empezado en `M` y edad menor a 40

```sql
SELECT * FROM clientes
WHERE rut LIKE '1%'
  AND nombre NOT ILIKE 'M%'
  AND edad < 40;
```

### ¿Qué se aprende aquí?
- combinar varias condiciones
- usar `NOT ILIKE` para excluir patrones

Esta consulta es buena para mostrar que una búsqueda puede tener varios filtros simultáneos.

---

### 8) Clientes con rut empezado en `13` o terminado en `1`,
### nombre dentro de una lista específica y edad entre 20 y 80

```sql
SELECT * FROM clientes
WHERE (rut LIKE '13%' OR rut LIKE '%1')
  AND nombre IN ('Diego', 'Mario', 'Pato', 'Pepa')
  AND edad BETWEEN 20 AND 80;
```

### ¿Qué se aprende aquí?

#### `OR`
Permite aceptar una condición o la otra:

- empieza en `13`
- o termina en `1`

#### `IN`
Permite comparar contra varios valores sin repetir muchos `OR`.

En vez de escribir:

```sql
nombre = 'Diego' OR nombre = 'Mario' OR nombre = 'Pato' OR nombre = 'Pepa'
```

podemos escribir:

```sql
nombre IN ('Diego', 'Mario', 'Pato', 'Pepa')
```

#### `BETWEEN`
Sirve para rangos:

```sql
edad BETWEEN 20 AND 80
```

Incluye ambos extremos, es decir:

- 20 sí entra
- 80 sí entra

#### paréntesis
Los paréntesis ayudan a agrupar la lógica y evitar interpretaciones incorrectas.

---

## Resumen de herramientas usadas

### Comparación

```sql
=   igual
<>  distinto
>   mayor que
<   menor que
>=  mayor o igual
<=  menor o igual
```

### Operadores lógicos

```sql
AND
OR
NOT
```

### Búsqueda por patrones

```sql
LIKE
ILIKE
```

### Comodines

```sql
'abc%'   -- empieza con abc
'%abc'   -- termina con abc
'%abc%'  -- contiene abc
```

### Listas y rangos

```sql
IN (...)
BETWEEN a AND b
```

---

## Errores comunes de estudiantes

### 1. Olvidar las comillas en textos
Incorrecto:

```sql
WHERE nombre = Mario;
```

Correcto:

```sql
WHERE nombre = 'Mario';
```

---

### 2. Confundir `LIKE` con igualdad exacta
Incorrecto si buscas exactitud:

```sql
WHERE nombre LIKE 'Mario';
```

Puede funcionar, pero conceptualmente si buscas exactitud es más claro usar:

```sql
WHERE nombre = 'Mario';
```

---

### 3. No usar paréntesis cuando mezclan `AND` y `OR`
Esto puede cambiar completamente el resultado.

Siempre que la condición sea un poco más compleja, conviene agrupar.

---

### 4. Pensar que `BETWEEN` excluye los extremos
No los excluye. Los incluye.

---

## Cierre didáctico

Este ejercicio enseña algo muy importante:

SQL no solo sirve para “ver datos”, sino para **filtrarlos con precisión**.

Podemos pensar las consultas así:

- `SELECT` = qué quiero ver
- `FROM` = de dónde lo saco
- `WHERE` = qué condiciones debe cumplir

O, en modo cotidiano:

> “Muéstrame de la tabla clientes solo los registros que coincidan con esta búsqueda”.

