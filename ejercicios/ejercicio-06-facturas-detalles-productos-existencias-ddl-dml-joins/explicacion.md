# Ejercicio 6 — Facturas, detalles, productos y existencias

## Objetivo

Este ejercicio mezcla varias ideas importantes del mundo SQL:

- crear una base relacional con varias tablas
- conectar esas tablas con llaves foráneas
- insertar y modificar datos
- cambiar la estructura con `ALTER TABLE`
- consultar información combinando tablas con `JOIN`
- calcular totales con funciones de agregación

Es un ejercicio muy útil porque se parece bastante a un caso real de sistema de ventas.

---

## 1. Cómo pensar el modelo

Aquí tenemos 4 tablas:

- `productos`
- `existencias`
- `facturas`
- `detalles_facturas`

La idea general es esta:

- `productos` guarda el catálogo
- `existencias` guarda cuántas unidades hay de cada producto
- `facturas` guarda la cabecera de una venta
- `detalles_facturas` guarda las líneas o ítems de cada factura

### Analogía simple

Piensa en una boleta de supermercado.

- arriba aparece el número de boleta y el cliente → eso sería `facturas`
- abajo aparecen los productos comprados → eso sería `detalles_facturas`
- cada producto existe antes en el catálogo → eso sería `productos`
- además la tienda sabe cuánto stock tiene de cada producto → eso sería `existencias`

---

## 2. Creación de tablas

### Tabla `productos`

```sql
CREATE TABLE productos (
    id_producto INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio NUMERIC(10,2) NOT NULL CHECK (precio >= 0)
);
```

### Qué asegura esta tabla

- cada producto tiene un ID único
- el nombre no puede venir vacío
- el precio no puede ser negativo

---

### Tabla `facturas`

```sql
CREATE TABLE facturas (
    id_factura INT PRIMARY KEY,
    cliente VARCHAR(100) NOT NULL
);
```

Esta tabla representa la “cabecera” de la factura.

---

### Tabla `existencias`

```sql
CREATE TABLE existencias (
    id_existencia INT PRIMARY KEY,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad >= 0),
    pesoKg NUMERIC(10,2),
    CONSTRAINT fk_existencias_producto
        FOREIGN KEY (id_producto)
        REFERENCES productos(id_producto)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
```

### Idea importante

`existencias` depende de `productos`.

Eso significa que no puede haber stock de un producto inexistente.

Además usamos:

- `ON DELETE CASCADE`
- `ON UPDATE CASCADE`

Con eso, si el producto se elimina o cambia su ID, los registros relacionados se mantienen coherentes.

---

### Tabla `detalles_facturas`

```sql
CREATE TABLE detalles_facturas (
    id_detalle INT PRIMARY KEY,
    id_factura INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    CONSTRAINT fk_detalle_factura
        FOREIGN KEY (id_factura)
        REFERENCES facturas(id_factura)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto)
        REFERENCES productos(id_producto)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
```

Aquí está el corazón del ejercicio.

Esta tabla une:

- una factura
- con uno o más productos
- y además indica cuántas unidades de cada producto se vendieron

---

## 3. Inserción de datos

Se insertan:

- 10 productos
- existencias para todos los productos
- 5 facturas
- entre 3 y 5 líneas de detalle por factura

Esto permite luego practicar consultas más realistas.

---

## 4. Actualizar todas las existencias

```sql
UPDATE existencias
SET cantidad = 10;
```

### Qué hace

Toma todos los registros de la tabla y les deja la cantidad en 10.

Esto es distinto de hacer varios `UPDATE` uno por uno.

Es como decir:

> “sin importar cuánto tenían antes, ahora todos quedan en 10”.

---

## 5. Agregar una nueva columna con `ALTER TABLE`

```sql
ALTER TABLE facturas
ADD COLUMN fecha DATE;
```

### Idea clave

`ALTER TABLE` se usa para cambiar una tabla que ya existe.

Aquí no estamos borrando y creando la tabla desde cero.
La estamos evolucionando.

Eso es muy común en proyectos reales.

---

## 6. Actualizar la nueva columna

```sql
UPDATE facturas SET fecha = '2026-03-01' WHERE id_factura = 1001;
```

Y así sucesivamente para cada factura.

Aquí la idea es mostrar que una vez agregada la columna, ya se puede poblar con datos.

---

## 7. Eliminar una columna

```sql
ALTER TABLE existencias
DROP COLUMN pesoKg;
```

### Qué enseña este punto

Que una tabla no es algo inmóvil.

Podemos:

- agregar columnas
- cambiar columnas
- eliminar columnas

En este caso se elimina `pesoKg`, tal como pide el ejercicio.

---

## 8. Consultar una factura con su detalle

```sql
SELECT f.id_factura,
       f.cliente,
       f.fecha,
       d.id_detalle,
       p.nombre AS nombre_producto,
       p.precio,
       d.cantidad,
       (d.cantidad * p.precio) AS subtotal_linea
FROM facturas f
JOIN detalles_facturas d
  ON f.id_factura = d.id_factura
JOIN productos p
  ON d.id_producto = p.id_producto
WHERE f.id_factura = 1003
ORDER BY d.id_detalle;
```

### Cómo leer esta consulta

Primero tomamos una factura.
Después unimos sus detalles.
Después unimos cada detalle con el producto correspondiente.

Así conseguimos una salida del tipo:

- número de factura
- cliente
- fecha
- producto
- precio
- cantidad
- subtotal por línea

### Analogía

Es como reconstruir una boleta desde piezas separadas.

- `facturas` tiene la cabecera
- `detalles_facturas` tiene las líneas
- `productos` tiene los nombres y precios

El `JOIN` es el pegamento entre esas piezas.

---

## 9. Consultar el valor final de una factura

```sql
SELECT f.id_factura,
       f.cliente,
       SUM(d.cantidad * p.precio) AS total_factura
FROM facturas f
JOIN detalles_facturas d
  ON f.id_factura = d.id_factura
JOIN productos p
  ON d.id_producto = p.id_producto
WHERE f.id_factura = 1003
GROUP BY f.id_factura, f.cliente;
```

### Qué pasa aquí

Cada línea tiene un subtotal:

```sql
cantidad * precio
```

Y luego todos esos subtotales se suman con `SUM(...)`.

Esa es la lógica real del total de una factura.

---

## 10. Eliminar todos los productos

```sql
DELETE FROM productos;
```

### ¿Por qué esto no falla?

Porque las llaves foráneas se definieron con `ON DELETE CASCADE`.

Entonces, al borrar productos:

- también se borran sus registros en `existencias`
- también se borran los detalles asociados en `detalles_facturas`

### Ojo pedagógico

Esto sirve mucho para conversar con estudiantes sobre una idea importante:

> borrar en cascada es cómodo, pero también peligroso si no se entiende bien

Porque una sola instrucción puede arrastrar mucha información relacionada.

---

## Conceptos trabajados

En este ejercicio aparecen varios contenidos clave:

- `CREATE TABLE`
- `PRIMARY KEY`
- `FOREIGN KEY`
- `CHECK`
- `INSERT`
- `UPDATE`
- `DELETE`
- `ALTER TABLE`
- `JOIN`
- `SUM`
- transacciones con `BEGIN` y `COMMIT`

---

## Error común 1: olvidar la relación entre tablas

Muchos estudiantes intentan consultar el detalle de una factura desde una sola tabla.

Pero eso no funciona porque la información está repartida.

Por ejemplo:

- el nombre del producto está en `productos`
- la cantidad está en `detalles_facturas`
- la fecha está en `facturas`

Por eso debemos unir tablas.

---

## Error común 2: olvidar multiplicar cantidad por precio

A veces calculan el total así:

```sql
SUM(p.precio)
```

Eso estaría mal si una línea tiene varias unidades.

Lo correcto es:

```sql
SUM(d.cantidad * p.precio)
```

---

## Error común 3: borrar productos sin pensar en dependencias

Si no existiera `ON DELETE CASCADE`, este `DELETE` podría fallar porque habría registros hijos apuntando a esos productos.

Esto es una gran oportunidad para explicar integridad referencial.

---

## Resumen didáctico

Este ejercicio muestra muy bien cómo una base de datos relacional reparte la información en varias tablas para evitar redundancia.

Podemos resumirlo así:

- `productos` = catálogo
- `existencias` = stock
- `facturas` = cabecera de venta
- `detalles_facturas` = ítems vendidos

Y cuando queremos responder preguntas del negocio, usamos `JOIN` para volver a reunir esas piezas.
