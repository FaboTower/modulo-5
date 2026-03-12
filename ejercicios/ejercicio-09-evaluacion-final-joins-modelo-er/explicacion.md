# Ejercicio 9 — Evaluación final: JOIN y modelo ER

## Enunciado trabajado

La evaluación se divide en dos partes:

### Parte 1: JOIN
Sobre las tablas `reparto_soltera_otra_vez` y `reparto_papi_ricky`, se pide:

1. Obtener los actores que participaron en ambas teleseries, mostrando el sueldo en cada una y la suma de ambos sueldos.
2. Obtener los actores que participaron exclusivamente en **Soltera Otra Vez**, con sueldo mayor a 90.
3. Obtener los actores con sueldo inferior a 85 que actuaron en cualquiera de las dos teleseries, pero no en ambas.

### Parte 2: Modelo entidad–relación
Se pide:

1. Completar el diagrama ER.
2. Crear los scripts de tablas, campos y llaves.
3. Poblar el nuevo sistema con los mismos datos del ejercicio anterior, pero ahora en un modelo mejorado.
4. Consultar todas las teleseries y todos los actores asociados, sin incluir actores de rol secundario.

Según el PDF, esta es exactamente la lógica pedida para la evaluación. fileciteturn0file0L1-L14

---

## Parte 1 — Cómo pensar los JOIN

Piensa que cada tabla es como una lista de asistencia de una teleserie distinta:

- una lista para **Soltera Otra Vez**
- otra lista para **Papi Ricky**

La columna que permite cruzarlas es `nombre`.

Es como tener dos cursos y comparar qué estudiantes:

- están en ambos cursos
- están solo en uno
- o están solo en el otro

---

## 1. Actores que participaron en ambas teleseries

```sql
SELECT
    s.nombre,
    s.sueldo AS sueldo_soltera_otra_vez,
    p.sueldo AS sueldo_papi_ricky,
    s.sueldo + p.sueldo AS sueldo_total
FROM reparto_soltera_otra_vez s
INNER JOIN reparto_papi_ricky p
    ON s.nombre = p.nombre
ORDER BY s.nombre;
```

### Idea clave

Aquí usamos `INNER JOIN` porque queremos la **intersección**:

> solo los nombres que aparecen en las dos tablas.

### Qué muestra

- nombre del actor
- sueldo en *Soltera Otra Vez*
- sueldo en *Papi Ricky*
- suma de ambos sueldos

---

## 2. Actores exclusivos de Soltera Otra Vez con sueldo mayor a 90

```sql
SELECT
    s.nombre,
    s.temporadas,
    s.protagonico,
    s.sueldo
FROM reparto_soltera_otra_vez s
LEFT JOIN reparto_papi_ricky p
    ON s.nombre = p.nombre
WHERE p.nombre IS NULL
  AND s.sueldo > 90
ORDER BY s.nombre;
```

### Idea clave

Usamos `LEFT JOIN` desde `reparto_soltera_otra_vez` hacia `reparto_papi_ricky`.

Luego filtramos con:

```sql
WHERE p.nombre IS NULL
```

Eso significa:

> “tráeme los actores de Soltera Otra Vez que no encontraron pareja en la tabla de Papi Ricky”.

O sea, los exclusivos.

Después agregamos el filtro del sueldo:

```sql
AND s.sueldo > 90
```

---

## 3. Actores con sueldo inferior a 85 que estuvieron en una u otra, pero no en ambas

```sql
SELECT
    s.nombre,
    'Soltera Otra Vez' AS teleserie,
    s.sueldo
FROM reparto_soltera_otra_vez s
LEFT JOIN reparto_papi_ricky p
    ON s.nombre = p.nombre
WHERE p.nombre IS NULL
  AND s.sueldo < 85

UNION ALL

SELECT
    p.nombre,
    'Papi Ricky' AS teleserie,
    p.sueldo
FROM reparto_papi_ricky p
LEFT JOIN reparto_soltera_otra_vez s
    ON p.nombre = s.nombre
WHERE s.nombre IS NULL
  AND p.sueldo < 85
ORDER BY nombre;
```

### Idea clave

Aquí buscamos la **diferencia simétrica**:

- los que están solo en la primera tabla
- más los que están solo en la segunda tabla

Luego, en ambos casos, aplicamos el filtro:

```sql
sueldo < 85
```

### Por qué usar `UNION ALL`

Porque estamos juntando dos grupos distintos:

- exclusivos de una teleserie
- exclusivos de la otra

Es una forma muy clara y didáctica de resolverlo.

---

## Parte 2 — Modelo ER propuesto

El PDF indica que hay que terminar un modelo mejorado y poblarlo con los mismos datos del ejercicio anterior. fileciteturn0file0L10-L14

Como el material no muestra en el texto parseado el diagrama completo, propuse un diseño relacional limpio y coherente.

### Entidades

#### 1. `actores`
Guarda a cada persona una sola vez.

#### 2. `teleseries`
Guarda cada teleserie una sola vez.

#### 3. `participaciones`
Relaciona actores con teleseries.

Esta tabla resuelve una relación **N:M**:

- un actor puede actuar en muchas teleseries
- una teleserie puede tener muchos actores

---

## ¿Por qué este modelo es mejor?

En las tablas originales, cada teleserie tenía su propia tabla de reparto.
Eso funciona para un ejercicio corto, pero escala mal.

Sería como hacer:

- una tabla `reparto_pelicula_1`
- otra tabla `reparto_pelicula_2`
- otra tabla `reparto_pelicula_3`

Eso obliga a duplicar estructura y hace muy difícil consultar en conjunto.

En cambio, con el modelo nuevo:

- los actores están centralizados
- las teleseries están centralizadas
- las participaciones conectan ambos mundos

Es mucho más parecido a cómo se diseña una base de datos real.

---

## Tablas creadas

### `actores`

```sql
CREATE TABLE actores (
    id_actor SERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL UNIQUE
);
```

### `teleseries`

```sql
CREATE TABLE teleseries (
    id_teleserie SERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL UNIQUE
);
```

### `participaciones`

```sql
CREATE TABLE participaciones (
    id_participacion SERIAL PRIMARY KEY,
    id_actor INT NOT NULL,
    id_teleserie INT NOT NULL,
    tipo_unidad VARCHAR(20) NOT NULL CHECK (tipo_unidad IN ('temporadas', 'capitulos')),
    unidades_participacion INT NOT NULL CHECK (unidades_participacion > 0),
    protagonico BOOLEAN NOT NULL,
    sueldo INT NOT NULL CHECK (sueldo >= 0),
    CONSTRAINT fk_participacion_actor
        FOREIGN KEY (id_actor)
        REFERENCES actores(id_actor)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_participacion_teleserie
        FOREIGN KEY (id_teleserie)
        REFERENCES teleseries(id_teleserie)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT uq_actor_teleserie UNIQUE (id_actor, id_teleserie)
);
```

---

## Decisión importante del diseño

En una tabla original aparece `temporadas` y en la otra `capitulos`.

En vez de crear dos tablas distintas otra vez, se dejó en `participaciones` esta idea:

- `tipo_unidad` → dice si hablamos de `temporadas` o `capitulos`
- `unidades_participacion` → guarda el número

### Analogía simple

Es como tener una columna “tipo de medida” y otra “valor”.

Por ejemplo:

- `tipo_unidad = 'temporadas'`, `unidades_participacion = 3`
- `tipo_unidad = 'capitulos'`, `unidades_participacion = 135`

Así evitamos duplicar estructuras.

---

## Consulta final pedida en el nuevo modelo

El PDF pide:

> mostrar todas las teleseries y todos los actores de reparto asociados, sin incluir actores de rol secundario. fileciteturn0file0L10-L14

La consulta propuesta es:

```sql
SELECT
    t.nombre AS teleserie,
    a.nombre AS actor,
    p.tipo_unidad,
    p.unidades_participacion,
    p.sueldo
FROM participaciones p
INNER JOIN actores a
    ON p.id_actor = a.id_actor
INNER JOIN teleseries t
    ON p.id_teleserie = t.id_teleserie
WHERE p.protagonico = true
ORDER BY t.nombre, a.nombre;
```

### Qué hace

- une `participaciones` con `actores`
- une `participaciones` con `teleseries`
- deja fuera los secundarios con:

```sql
WHERE p.protagonico = true
```

---

## Conceptos trabajados en esta evaluación

- `INNER JOIN`
- `LEFT JOIN`
- `UNION ALL`
- filtros con `WHERE`
- `ORDER BY`
- modelado ER
- paso de modelo conceptual a relacional
- `PRIMARY KEY`
- `FOREIGN KEY`
- `CHECK`
- `UNIQUE`
- relación N:M

---

## Errores comunes que pueden cometer los estudiantes

### 1. Usar `INNER JOIN` cuando necesitan encontrar exclusivos
Si usan `INNER JOIN`, solo verán coincidencias en ambas tablas.
No sirve para encontrar los que están solo en una.

### 2. Olvidar `IS NULL` en el `LEFT JOIN`
El `LEFT JOIN` por sí solo no filtra exclusivos.
La clave está en:

```sql
WHERE tabla_derecha.nombre IS NULL
```

### 3. Diseñar una tabla por cada teleserie
Eso repite estructura y no escala bien.
La solución correcta es separar:

- actores
- teleseries
- participaciones

### 4. No resolver la relación N:M
Si un actor puede actuar en varias teleseries y cada teleserie tiene varios actores, necesitas una tabla intermedia.

---

## Conclusión didáctica

Esta evaluación mezcla dos habilidades muy importantes:

1. **consultar información cruzando tablas**
2. **diseñar una base de datos mejor que la estructura inicial**

Dicho de forma simple:

- en la primera parte, el estudiante **lee datos relacionados**
- en la segunda parte, el estudiante **aprende a modelarlos correctamente**

Es un muy buen cierre de módulo, porque junta SQL de consulta con pensamiento de diseño.
