# Ejercicio 07 — Modelado ER y Normalización: envíos, retail y banca

Este ejercicio es distinto a los anteriores porque aquí no partimos desde una tabla ya dada, sino desde un **problema del mundo real**. La idea es pensar como analistas de datos o como arquitectos de software: primero entendemos el negocio, después modelamos entidades y relaciones, luego normalizamos y finalmente recién escribimos SQL.

Una analogía útil:

- el **ER** es como el plano de una casa
- la **normalización** es ordenar bien los espacios para que nada quede duplicado o mal ubicado
- el **DDL** (`CREATE TABLE`) es la construcción real de esa casa en la base de datos

---

## 1. Sistema de envío de encomiendas

### Entidades propuestas

- `cliente_envio`
- `sucursal`
- `tarifa_envio`
- `encomienda`
- `historial_estado_encomienda`

### Relaciones

- Un cliente puede enviar muchas encomiendas.
- Un cliente puede también ser destinatario de muchas encomiendas.
- Una sucursal puede ser origen o destino de muchas encomiendas.
- Una encomienda usa una tarifa.
- Una encomienda puede tener muchos cambios de estado en su historial.

### ¿Por qué así?

Separar `estado_actual` de `historial_estado_encomienda` es una buena práctica.

- `estado_actual` permite consultar rápido cómo va el envío ahora.
- `historial_estado_encomienda` guarda la trazabilidad completa.

Es parecido a tener:

- la **pantalla actual del pedido**
- y además el **historial de movimiento**

### Normalización aplicada

#### 1FN
Cada columna guarda un solo valor. No hay listas dentro de una celda.

#### 2FN
No hay atributos que dependan solo de una parte de una clave compuesta, porque usamos claves simples (`SERIAL`) en casi todas las tablas.

#### 3FN
Los datos descriptivos de clientes, sucursales y tarifas están separados. Por ejemplo, no repetimos ciudad y dirección de sucursal en cada encomienda.

---

## 2. Sistema de venta de productos de retail

### Entidades propuestas

- `cliente_retail`
- `categoria`
- `producto`
- `pedido`
- `detalle_pedido`
- `pago_pedido`

### Relaciones

- Un cliente realiza muchos pedidos.
- Un pedido tiene muchas líneas en `detalle_pedido`.
- Un producto pertenece a una categoría.
- Un pedido puede tener uno o varios pagos, según el negocio.

### La idea importante: relación N:M

Entre `pedido` y `producto` existe una relación **muchos a muchos**:

- un pedido puede tener muchos productos
- un producto puede aparecer en muchos pedidos

Por eso aparece la tabla intermedia `detalle_pedido`.

Esa tabla no solo une ambas entidades, sino que además guarda información propia de la relación:

- `cantidad`
- `precio_unitario`
- `descuento`

Esto es clave para explicar a estudiantes que una tabla intermedia no es “relleno”, sino una entidad muy útil.

### Normalización aplicada

#### 1FN
No guardamos “lista de productos” dentro de la tabla `pedido`.

#### 2FN
En `detalle_pedido`, los atributos dependen de la combinación `id_pedido + id_producto`, no de uno solo.

#### 3FN
La categoría se separa de producto. Así evitamos repetir el nombre de la categoría en todos los productos.

---

## 3. Sistema administrador de cuentas bancarias

### Entidades propuestas

- `cliente_banco`
- `cuenta_bancaria`
- `tipo_transaccion`
- `transaccion_bancaria`

### Relaciones

- Un cliente puede tener muchas cuentas.
- Una cuenta puede tener muchas transacciones.
- Cada transacción pertenece a un tipo.

### Decisión de diseño importante

Separamos `tipo_transaccion` de `transaccion_bancaria`.

¿Por qué?

Porque si guardáramos el texto del tipo directamente en cada transacción (`deposito`, `giro`, `pago`, etc.), repetiríamos ese dato una y otra vez.

Al normalizar:

- en una tabla dejamos el catálogo de tipos
- en otra guardamos cada movimiento concreto

Eso reduce duplicación y mejora consistencia.

### Normalización aplicada

#### 1FN
Cada transacción guarda un solo monto, una sola fecha, un solo tipo.

#### 2FN
No hay dependencias parciales problemáticas.

#### 3FN
Los datos del cliente no viven en la cuenta, y los datos del tipo de transacción no viven repetidos dentro de cada movimiento.

---

## 4. Decisiones de integridad y restricciones

En la solución SQL se agregaron varias restricciones útiles:

### `PRIMARY KEY`
Identifica de manera única cada fila.

### `FOREIGN KEY`
Conecta tablas relacionadas.

Ejemplo:

- una transacción debe apuntar a una cuenta existente
- un detalle de pedido debe apuntar a un pedido y un producto existentes

### `CHECK`
Sirve para validar reglas del negocio.

Ejemplos usados:

- saldos no negativos en cuentas bancarias
- stock no negativo en retail
- peso de encomienda mayor que cero
- estados válidos en pedidos y encomiendas

### `UNIQUE`
Evita datos duplicados en campos que deberían ser únicos, como:

- email
- rut
- número de cuenta
- sku

### `ON DELETE` y `ON UPDATE`
Esto define qué pasa si el registro padre cambia o se elimina.

Ejemplo didáctico:

- `ON DELETE CASCADE` = “si se borra el pedido, se borran también sus detalles”
- `ON DELETE RESTRICT` = “no me dejes borrar el registro padre si todavía tiene hijos relacionados”

---

## 5. Qué contenidos se trabajan aquí

Este ejercicio es excelente para enseñar:

- levantamiento de requerimientos
- diseño conceptual (ER)
- diseño lógico relacional
- normalización hasta 3FN
- diferencias entre relaciones 1:N y N:M
- uso correcto de PK y FK
- restricciones de integridad
- buenas prácticas de nombres y tipos de datos

---

## 6. Errores comunes que cometen estudiantes

### Error 1: guardar listas en una sola columna
Incorrecto:

- una tabla `pedido` con una columna `productos = "teclado, mouse, monitor"`

Correcto:

- usar `detalle_pedido`

---

### Error 2: repetir datos descriptivos en exceso
Incorrecto:

- guardar nombre de categoría en cada detalle
- guardar nombre del cliente dentro de cada transacción

Correcto:

- separar las entidades y relacionarlas con claves foráneas

---

### Error 3: no distinguir entre catálogo y movimiento
Ejemplo típico:

- confundir `tipo_transaccion` con `transaccion_bancaria`

Uno define las clases posibles.
El otro registra cada evento real.

---

### Error 4: no resolver bien una relación muchos a muchos
Si un estudiante conecta `pedido` con `producto` directamente, perderá la posibilidad de guardar:

- cantidad
- precio histórico de la línea
- descuento

Por eso la tabla intermedia es obligatoria.

---

## 7. Cómo explicarlo en clase

Una secuencia pedagógica simple puede ser esta:

### Paso 1
Presentar el problema en lenguaje cotidiano.

### Paso 2
Preguntar:

- ¿qué cosas existen en este sistema?
- ¿qué datos tiene cada cosa?
- ¿cómo se relacionan?

### Paso 3
Dibujar entidades y cardinalidades.

### Paso 4
Transformar eso a tablas.

### Paso 5
Revisar si hay duplicación innecesaria.

### Paso 6
Aplicar restricciones de integridad.

---

## 8. Resumen final

En este ejercicio no hay una única solución “mágica”, pero sí hay soluciones **mejor diseñadas que otras**.

La propuesta del archivo `solucion.sql` busca que los estudiantes vean un modelo:

- ordenado
- consistente
- normalizado
- fácil de mantener
- cercano a un caso real de desarrollo fullstack

La gran enseñanza aquí es esta:

> una buena base de datos no empieza escribiendo `SELECT`, sino entendiendo bien el problema y modelándolo correctamente.
