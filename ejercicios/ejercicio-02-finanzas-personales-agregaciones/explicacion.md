# Ejercicio 02 — Finanzas personales

## Objetivo

Practicar consultas SQL usando:

- funciones de agregación (`SUM`, `AVG`, `MAX`)
- subconsultas
- cálculos sobre columnas
- `INSERT`
- `UPDATE`

La idea del ejercicio es muy cotidiana: usar SQL como si fuera una libreta ordenada de deudas y cobros.

---

## Estructura de la tabla

La tabla `finanzas_personales` tiene estos campos:

- `nombre`: nombre de la persona o entidad
- `me_debe`: cuánto dinero me deben a mí
- `cuotas_cobrar`: en cuántas cuotas me lo pagan
- `le_debo`: cuánto dinero le debo yo
- `cuotas_pagar`: en cuántas cuotas debo pagarlo

Una forma muy simple de entenderlo es esta:

- `me_debe` = dinero que **debería entrar**
- `le_debo` = dinero que **debería salir**

Es como mirar una billetera con dos flechas:

- una flecha entra
- otra flecha sale

SQL nos ayuda a sumar, comparar y proyectar esos movimientos.

---

## 1) ¿A quién le debe más dinero y cuánto?

```sql
SELECT nombre, le_debo
FROM finanzas_personales
WHERE le_debo = (
    SELECT MAX(le_debo)
    FROM finanzas_personales
);
```

### Idea clave

`MAX(le_debo)` busca el valor más alto en la columna `le_debo`.

Luego la consulta externa pregunta:

> “Muéstrame la fila que tenga exactamente ese valor máximo”.

### ¿Por qué usar subconsulta?

Porque primero necesitamos descubrir cuál es el monto mayor, y recién después buscar quién lo tiene.

Con los datos entregados, la respuesta es:

- `vicios varios` con `35000`

---

## 2) ¿Quién le debe más dinero a usted y cuánto?

```sql
SELECT nombre, me_debe
FROM finanzas_personales
WHERE me_debe = (
    SELECT MAX(me_debe)
    FROM finanzas_personales
);
```

### Idea clave

Aquí hacemos exactamente la misma lógica, pero ahora sobre `me_debe`.

Con los datos entregados, la respuesta es:

- `compañero trabajo` con `50000`

---

## 3) ¿Cuánto dinero debe en total?

```sql
SELECT SUM(le_debo) AS total_deuda
FROM finanzas_personales;
```

### Idea clave

`SUM()` suma todos los valores de una columna.

Aquí sumamos todo lo que aparece en `le_debo`.

Resultado:

```text
75000
```

### Analogía

Imagina que dejas todas tus deudas escritas en papelitos sobre una mesa. `SUM(le_debo)` sería como tomar una calculadora y sumar todos esos papelitos.

---

## 4) ¿Cuánto dinero debe en promedio?

```sql
SELECT AVG(le_debo) AS promedio_deuda
FROM finanzas_personales;
```

### Idea clave

`AVG()` calcula el promedio.

En este caso, suma todos los valores de `le_debo` y luego los divide por la cantidad de registros.

Resultado con estos datos:

```text
12500
```

### Ojo importante

Este promedio incluye también las filas donde `le_debo = 0`.

Eso significa que si quieres el promedio solo de quienes realmente les debes dinero, podrías filtrar así:

```sql
SELECT AVG(le_debo) AS promedio_deuda_real
FROM finanzas_personales
WHERE le_debo > 0;
```

Ese detalle es muy útil para enseñar que una función agregada cambia bastante según el filtro que le pongamos.

---

## 5) Si no puede pagar más de una cuota al mes, ¿cuántos meses demoraría en saldar su deuda?

```sql
SELECT SUM(cuotas_pagar) AS meses_para_saldar
FROM finanzas_personales
WHERE le_debo > 0;
```

### Idea clave

Si cada deuda está dividida en cuotas, y asumimos que se pagará una cuota por vez, entonces una forma simple de estimar los meses totales es sumar todas las cuotas pendientes.

Resultado:

```text
42
```

### Interpretación didáctica

Este ejercicio no está pensando en calendario real ni en pagos simultáneos complejos. Está usando una lógica de práctica SQL:

> total de cuotas pendientes = total de meses estimados

---

## 6) Si cobra todo lo que le deben y usa ese dinero para pagar sus deudas

### a) Nueva deuda reducida

```sql
SELECT
    SUM(le_debo) - SUM(me_debe) AS nueva_deuda_reducida
FROM finanzas_personales;
```

### Explicación

- `SUM(le_debo)` = todo lo que debes
- `SUM(me_debe)` = todo lo que deberían pagarte

Entonces:

```text
75000 - 60000 = 15000
```

La nueva deuda reducida sería:

```text
15000
```

---

### b) Pago mensual estimado para cubrir lo restante en las cuotas ya acordadas

```sql
SELECT
    ROUND((SUM(le_debo) - SUM(me_debe))::numeric / NULLIF(SUM(cuotas_pagar), 0), 2) AS pago_mensual_estimado
FROM finanzas_personales;
```

### Explicación

Aquí dividimos la nueva deuda reducida entre el total de cuotas ya pactadas.

- `ROUND(..., 2)` redondea a 2 decimales
- `::numeric` evita problemas con división entera
- `NULLIF(SUM(cuotas_pagar), 0)` evita división por cero

Resultado aproximado:

```text
357.14
```

### Observación docente importante

Esta es una **estimación matemática simple** para la guía.

En la vida real, cada deuda puede tener su propia cuota y no siempre tendría sentido redistribuir todo así. Pero para efectos pedagógicos, esta consulta sirve muy bien para practicar cálculo con agregados.

---

## 7) Insertar el nuevo registro de la pareja

```sql
INSERT INTO finanzas_personales (nombre, me_debe, cuotas_cobrar, le_debo, cuotas_pagar)
VALUES ('pareja', 0, 0, 50000, 1);
```

### Explicación

Aquí agregamos un nuevo registro a la tabla.

La situación planteada dice que le debes 50 lucas a tu pareja. Para poder seguir resolviendo el ejercicio, en esta guía asumimos que esa deuda queda en 1 cuota.

### ¿Qué hace `INSERT`?

Agrega una nueva fila.

Es como escribir una nueva línea en una planilla.

---

## 8) ¿De cuánto será la cuota a pagar este mes?

```sql
SELECT ROUND(SUM(le_debo::numeric / cuotas_pagar), 2) AS cuota_mes
FROM finanzas_personales
WHERE cuotas_pagar > 0;
```

### Idea clave

Aquí calculamos la cuota mensual de cada deuda:

```sql
le_debo / cuotas_pagar
```

Y luego sumamos todas esas cuotas mensuales.

### Resultado después del `INSERT`

```text
74500.00
```

### Desglose manual

- tía carmen → `5000 / 1 = 5000`
- papá → `15000 / 3 = 5000`
- nacho → `7000 / 1 = 7000`
- almacén esquina → `13000 / 2 = 6500`
- vicios varios → `35000 / 35 = 1000`
- pareja → `50000 / 1 = 50000`

Total:

```text
74500
```

---

## 9) Actualizar el almacén a 13 cuotas

```sql
UPDATE finanzas_personales
SET cuotas_pagar = 13
WHERE nombre = 'almacén esquina';
```

### Explicación

`UPDATE` modifica registros ya existentes.

Aquí estamos diciendo:

> “Busca la fila cuyo nombre sea `almacén esquina` y cambia `cuotas_pagar` a 13”.

---

## 10) Nueva cuota a pagar este mes después del cambio

```sql
SELECT ROUND(SUM(le_debo::numeric / cuotas_pagar), 2) AS cuota_mes
FROM finanzas_personales
WHERE cuotas_pagar > 0;
```

### Resultado esperado

```text
69000.00
```

### ¿Qué cambió?

Antes:

```text
13000 / 2 = 6500
```

Ahora:

```text
13000 / 13 = 1000
```

Eso reduce la cuota mensual total en:

```text
5500
```

---

## Conceptos SQL que se practican aquí

### Funciones de agregación

```sql
SUM()
AVG()
MAX()
```

Sirven para resumir datos.

---

### Subconsultas

```sql
SELECT ...
WHERE columna = (SELECT MAX(...) FROM ...)
```

Sirven cuando una consulta necesita apoyarse en el resultado de otra.

---

### Inserción de datos

```sql
INSERT INTO ... VALUES (...)
```

Agrega nuevos registros.

---

### Actualización de datos

```sql
UPDATE ...
SET ...
WHERE ...
```

Modifica registros existentes.

---

## Errores comunes de estudiantes

### 1. Olvidar el `WHERE` en un `UPDATE`

Incorrecto:

```sql
UPDATE finanzas_personales
SET cuotas_pagar = 13;
```

Eso cambiaría **todas** las filas.

Correcto:

```sql
UPDATE finanzas_personales
SET cuotas_pagar = 13
WHERE nombre = 'almacén esquina';
```

---

### 2. Hacer división entera sin convertir a decimal

Si no conviertes a `numeric`, algunos motores pueden truncar el resultado.

Por eso es buena práctica usar:

```sql
le_debo::numeric / cuotas_pagar
```

---

### 3. Confundir `me_debe` con `le_debo`

Este ejercicio está diseñado justo para practicar esa diferencia.

Una buena regla mental es:

- `me_debe` → entra dinero
- `le_debo` → sale dinero

---

### 4. Usar agregados sin pensar qué filas participan

Por ejemplo, `AVG(le_debo)` incluye también los ceros si no filtras.

Eso puede cambiar la interpretación del resultado.

---

## Cierre didáctico

Este ejercicio es muy bueno porque muestra que SQL no solo sirve para listar datos, sino también para responder preguntas reales como:

- ¿cuánto debo?
- ¿quién me debe más?
- ¿cuánto pago al mes?
- ¿qué pasa si agrego una nueva deuda?
- ¿qué pasa si renegocio cuotas?

O dicho de otra forma:

> SQL convierte una tabla en una herramienta para tomar decisiones.
