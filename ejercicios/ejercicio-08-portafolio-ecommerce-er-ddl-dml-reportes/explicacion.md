# Ejercicio 08 — Portafolio Módulo 5: modelado y consultas SQL para e-commerce

Este ejercicio mezcla tres capas muy importantes del trabajo con bases de datos:

1. **modelar** el problema,
2. **crear** la estructura en SQL,
3. **consultar y modificar** los datos como si fuera una tienda real.

Una buena analogía es pensar en una tienda online como un pequeño ecosistema:

- `usuarios` = las personas que compran,
- `productos` = lo que la tienda vende,
- `inventario` = cuántas unidades quedan,
- `ordenes` = los pedidos,
- `orden_items` = el detalle de cada pedido.

---

## 1. Modelo ER propuesto

Relaciones principales del ejercicio:

- **usuarios 1:N ordenes**
  - un usuario puede tener muchas órdenes,
  - una orden pertenece a un solo usuario.

- **ordenes 1:N orden_items**
  - una orden puede tener muchas líneas,
  - cada línea pertenece a una sola orden.

- **productos 1:N orden_items**
  - un producto puede aparecer en muchas órdenes,
  - cada línea referencia un solo producto.

- **productos 1:1 inventario**
  - cada producto tiene un solo registro de stock,
  - cada registro de inventario pertenece a un producto.

Esto es muy didáctico porque muestra dos ideas clave:

- una relación simple **1:N**,
- y una tabla de detalle que resuelve una relación práctica entre pedidos y productos.

---

## 2. Decisiones de diseño

### Tabla `usuarios`
Guarda la identidad básica del comprador.

Campos importantes:
- `id_usuario` como `SERIAL PRIMARY KEY`
- `email` con `UNIQUE` para que no se repita
- `creado_en` con `DEFAULT NOW()` para registrar la fecha de creación

### Tabla `productos`
Contiene el catálogo.

Campos importantes:
- `precio` con `CHECK (precio >= 0)`
- `activo` como booleano para permitir desactivar productos sin borrarlos

### Tabla `inventario`
Se separa de `productos` para representar el stock como una responsabilidad distinta.

Esto ayuda mucho a explicar una idea real de software:

> una cosa es la ficha del producto, otra cosa es su disponibilidad.

### Tabla `ordenes`
Representa la cabecera del pedido.

Campos importantes:
- `id_usuario` como FK hacia `usuarios`
- `fecha`
- `total`

### Tabla `orden_items`
Es el corazón del detalle de compra.

Guarda:
- qué producto se compró,
- en qué orden,
- cuántas unidades,
- y a qué precio unitario se vendió.

Esto último es muy importante para clase:

> aunque el precio del producto cambie mañana, la orden debe conservar el precio al que se vendió ese día.

---

## 3. Restricciones y por qué existen

### `PRIMARY KEY`
Identifica cada fila de manera única.

### `FOREIGN KEY`
Asegura integridad referencial.

Ejemplo:
- no debería existir un `orden_item` que apunte a una orden inexistente.

### `CHECK`
Valida reglas simples del negocio.

Ejemplos usados:
- `stock >= 0`
- `cantidad > 0`
- `precio >= 0`
- `total >= 0`

### `ON DELETE CASCADE`
Se aplicó entre `ordenes` y `orden_items`.

Eso significa:

> si se elimina una orden, sus ítems también se eliminan.

### `ON DELETE RESTRICT`
Se aplicó en relaciones donde no conviene borrar el padre si aún tiene hijos relevantes.

Ejemplo:
- no conviene borrar un usuario si ya tiene órdenes registradas.

---

## 4. Datos de ejemplo

Se cargaron al menos 5 registros por tabla principal para cumplir el enunciado y permitir consultas interesantes.

Se incluyeron:
- 5 usuarios,
- 6 productos,
- 6 filas de inventario,
- 6 órdenes iniciales,
- varios ítems repartidos entre esas órdenes.

Luego se recalcula el `total` de cada orden usando una suma de sus líneas.

Ese paso es muy pedagógico porque muestra cómo una tabla resumen (`ordenes`) puede depender del detalle (`orden_items`).

---

## 5. Consultas pedidas y qué enseñan

### 5.1 Oferta verano: actualizar precio -20%
```sql
UPDATE productos
SET precio = ROUND(precio * 0.80, 2);
```

Aquí se trabaja `UPDATE` con cálculo.

Analogía:

> es como tomar la lista de precios y aplicar una rebaja masiva en toda la tienda.

El `ROUND(..., 2)` ayuda a dejar el valor con dos decimales.

---

### 5.2 Stock crítico
```sql
SELECT p.id_producto, p.nombre, i.stock
FROM inventario i
JOIN productos p USING (id_producto)
WHERE i.stock <= 5;
```

Esta consulta muestra cómo combinar dos tablas con `JOIN`.

La idea es:
- `inventario` tiene el stock,
- `productos` tiene el nombre.

Separados no cuentan la historia completa; juntos sí.

---

### 5.3 Simular compra
La simulación se hace en varios pasos:

1. crear la orden,
2. insertar sus ítems,
3. calcular subtotal, IVA y total,
4. actualizar el total neto en la cabecera.

Esto es excelente para que el estudiante vea una mini transacción de negocio real.

#### Punto fino importante
En PostgreSQL se usó:

```sql
currval(pg_get_serial_sequence('ordenes','id_orden'))
```

Eso permite reutilizar el último `id_orden` generado en la sesión actual.

Es como decir:

> “usa el número de pedido que acabo de crear recién”.

---

### 5.4 Total de ventas de diciembre 2022
```sql
SELECT SUM(oi.cantidad * oi.precio_unitario) AS total_neto
FROM ordenes o
JOIN orden_items oi ON oi.id_orden = o.id_orden
WHERE o.fecha BETWEEN '2022-12-01' AND '2022-12-31';
```

Aquí se cruzan dos ideas:
- filtro por fecha,
- agregación con `SUM`.

Muy útil para reportes mensuales.

---

### 5.5 Usuario con más compras en 2022
Se resolvió con una CTE (`WITH por_usuario AS (...)`).

Eso ayuda mucho a enseñar lectura por etapas:

- primero se resume por usuario,
- luego se ordena,
- finalmente se toma el primero.

La CTE funciona como una “tabla temporal lógica” para pensar mejor el problema.

---

## 6. Sobre índices

Se agregaron índices mínimos en:
- `ordenes(fecha)`
- `ordenes(id_usuario)`
- `orden_items(id_orden)`
- `orden_items(id_producto)`

Pedagógicamente conviene explicarlo así:

> un índice es como el índice de un libro: no cambia el contenido, pero te ayuda a encontrarlo más rápido.

No es obligatorio meter índices en todas partes, pero sí en columnas que se consultan mucho.

---

## 7. Errores comunes que vale la pena comentar en clase

### Error 1: guardar el stock dentro de `productos` “porque es más fácil”
Se puede en casos simples, pero separar `inventario` ayuda a mantener un diseño más limpio.

### Error 2: no guardar `precio_unitario` en `orden_items`
Si no lo guardas, cuando cambie el precio del producto perderás el valor histórico de la venta.

### Error 3: calcular el total de la orden “a ojo”
Lo correcto es derivarlo desde:

```sql
cantidad * precio_unitario
```

y luego sumar todas las líneas.

### Error 4: olvidar `CHECK`
Eso puede permitir datos absurdos como:
- stock negativo,
- cantidades cero,
- precios negativos.

---

## 8. Qué contenidos del módulo se refuerzan aquí

Este ejercicio es muy completo porque integra:

- modelado ER,
- DDL (`CREATE TABLE`),
- DML (`INSERT`, `UPDATE`),
- consultas con `JOIN`,
- reportes con `SUM`,
- filtros por fecha,
- restricciones,
- índices.

En otras palabras, no es solo “hacer tablas”, sino empezar a pensar como alguien que diseña y opera una base de datos de verdad.

---

## 9. Sugerencia docente

Una buena forma de trabajarlo en clase es por capas:

1. dibujar el modelo,
2. crear solo las tablas,
3. insertar pocos datos,
4. probar consultas simples,
5. recién después hacer reportes más completos.

Eso evita que el estudiante sienta que todo ocurre al mismo tiempo.

Es parecido a construir una tienda real:

- primero el plano,
- luego las repisas,
- después los productos,
- finalmente las ventas y los reportes.
