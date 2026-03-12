-- =====================================================
-- EJERCICIO 07
-- Modelado ER y Normalización
-- Sistemas: Envíos, Retail y Cuentas Bancarias
-- Motor objetivo: PostgreSQL
-- =====================================================

-- =====================================================
-- A) SISTEMA DE ENVÍO DE ENCOMIENDAS
-- =====================================================

DROP TABLE IF EXISTS historial_estado_encomienda CASCADE;
DROP TABLE IF EXISTS encomienda CASCADE;
DROP TABLE IF EXISTS tarifa_envio CASCADE;
DROP TABLE IF EXISTS sucursal CASCADE;
DROP TABLE IF EXISTS cliente_envio CASCADE;

CREATE TABLE cliente_envio (
    id_cliente SERIAL PRIMARY KEY,
    rut VARCHAR(20) UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    email VARCHAR(120) UNIQUE,
    direccion VARCHAR(200) NOT NULL
);

CREATE TABLE sucursal (
    id_sucursal SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    ciudad VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    telefono VARCHAR(20)
);

CREATE TABLE tarifa_envio (
    id_tarifa SERIAL PRIMARY KEY,
    nombre_tarifa VARCHAR(80) NOT NULL,
    peso_min_kg NUMERIC(10,2) NOT NULL CHECK (peso_min_kg >= 0),
    peso_max_kg NUMERIC(10,2) NOT NULL CHECK (peso_max_kg >= peso_min_kg),
    precio NUMERIC(12,2) NOT NULL CHECK (precio >= 0),
    dias_estimados INT NOT NULL CHECK (dias_estimados > 0)
);

CREATE TABLE encomienda (
    id_encomienda SERIAL PRIMARY KEY,
    id_cliente_remitente INT NOT NULL,
    id_cliente_destinatario INT NOT NULL,
    id_sucursal_origen INT NOT NULL,
    id_sucursal_destino INT NOT NULL,
    id_tarifa INT NOT NULL,
    fecha_envio DATE NOT NULL,
    peso_kg NUMERIC(10,2) NOT NULL CHECK (peso_kg > 0),
    descripcion VARCHAR(200),
    direccion_destino VARCHAR(200) NOT NULL,
    estado_actual VARCHAR(30) NOT NULL,
    CONSTRAINT fk_encomienda_remitente
        FOREIGN KEY (id_cliente_remitente)
        REFERENCES cliente_envio(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_encomienda_destinatario
        FOREIGN KEY (id_cliente_destinatario)
        REFERENCES cliente_envio(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_encomienda_sucursal_origen
        FOREIGN KEY (id_sucursal_origen)
        REFERENCES sucursal(id_sucursal)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_encomienda_sucursal_destino
        FOREIGN KEY (id_sucursal_destino)
        REFERENCES sucursal(id_sucursal)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_encomienda_tarifa
        FOREIGN KEY (id_tarifa)
        REFERENCES tarifa_envio(id_tarifa)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_estado_actual_envio
        CHECK (estado_actual IN ('creada', 'recibida', 'en_transito', 'en_reparto', 'entregada', 'devuelta', 'cancelada')),
    CONSTRAINT chk_clientes_distintos
        CHECK (id_cliente_remitente <> id_cliente_destinatario)
);

CREATE TABLE historial_estado_encomienda (
    id_historial SERIAL PRIMARY KEY,
    id_encomienda INT NOT NULL,
    estado VARCHAR(30) NOT NULL,
    fecha_estado TIMESTAMP NOT NULL,
    observacion VARCHAR(200),
    CONSTRAINT fk_historial_encomienda
        FOREIGN KEY (id_encomienda)
        REFERENCES encomienda(id_encomienda)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT chk_estado_historial_envio
        CHECK (estado IN ('creada', 'recibida', 'en_transito', 'en_reparto', 'entregada', 'devuelta', 'cancelada'))
);

CREATE INDEX idx_encomienda_remitente ON encomienda(id_cliente_remitente);
CREATE INDEX idx_encomienda_destinatario ON encomienda(id_cliente_destinatario);
CREATE INDEX idx_historial_encomienda ON historial_estado_encomienda(id_encomienda);


-- =====================================================
-- B) SISTEMA DE VENTA DE PRODUCTOS DE RETAIL
-- =====================================================

DROP TABLE IF EXISTS detalle_pedido CASCADE;
DROP TABLE IF EXISTS pago_pedido CASCADE;
DROP TABLE IF EXISTS pedido CASCADE;
DROP TABLE IF EXISTS producto CASCADE;
DROP TABLE IF EXISTS categoria CASCADE;
DROP TABLE IF EXISTS cliente_retail CASCADE;

CREATE TABLE cliente_retail (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    direccion VARCHAR(200)
);

CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE,
    descripcion VARCHAR(200)
);

CREATE TABLE producto (
    id_producto SERIAL PRIMARY KEY,
    id_categoria INT NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    descripcion VARCHAR(250),
    precio NUMERIC(12,2) NOT NULL CHECK (precio >= 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    sku VARCHAR(40) UNIQUE,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categoria(id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE pedido (
    id_pedido SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha_pedido TIMESTAMP NOT NULL,
    estado VARCHAR(30) NOT NULL,
    direccion_envio VARCHAR(200) NOT NULL,
    total NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total >= 0),
    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente_retail(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_estado_pedido
        CHECK (estado IN ('pendiente', 'pagado', 'preparando', 'enviado', 'entregado', 'cancelado'))
);

CREATE TABLE detalle_pedido (
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(12,2) NOT NULL CHECK (precio_unitario >= 0),
    descuento NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (descuento >= 0 AND descuento <= 100),
    PRIMARY KEY (id_pedido, id_producto),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE pago_pedido (
    id_pago SERIAL PRIMARY KEY,
    id_pedido INT NOT NULL,
    fecha_pago TIMESTAMP NOT NULL,
    metodo_pago VARCHAR(30) NOT NULL,
    monto NUMERIC(12,2) NOT NULL CHECK (monto >= 0),
    estado_pago VARCHAR(30) NOT NULL,
    referencia VARCHAR(100),
    CONSTRAINT fk_pago_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT chk_metodo_pago
        CHECK (metodo_pago IN ('efectivo', 'debito', 'credito', 'transferencia', 'wallet')),
    CONSTRAINT chk_estado_pago
        CHECK (estado_pago IN ('pendiente', 'aprobado', 'rechazado', 'reembolsado'))
);

CREATE INDEX idx_pedido_cliente ON pedido(id_cliente);
CREATE INDEX idx_producto_categoria ON producto(id_categoria);
CREATE INDEX idx_pago_pedido ON pago_pedido(id_pedido);


-- =====================================================
-- C) SISTEMA ADMINISTRADOR DE CUENTAS BANCARIAS
-- =====================================================

DROP TABLE IF EXISTS transaccion_bancaria CASCADE;
DROP TABLE IF EXISTS cuenta_bancaria CASCADE;
DROP TABLE IF EXISTS tipo_transaccion CASCADE;
DROP TABLE IF EXISTS cliente_banco CASCADE;

CREATE TABLE cliente_banco (
    id_cliente SERIAL PRIMARY KEY,
    rut VARCHAR(20) UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE,
    telefono VARCHAR(20),
    fecha_registro DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE cuenta_bancaria (
    id_cuenta SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL,
    numero_cuenta VARCHAR(30) NOT NULL UNIQUE,
    tipo_cuenta VARCHAR(30) NOT NULL,
    saldo NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (saldo >= 0),
    moneda CHAR(3) NOT NULL DEFAULT 'CLP',
    estado VARCHAR(20) NOT NULL DEFAULT 'activa',
    fecha_apertura DATE NOT NULL,
    CONSTRAINT fk_cuenta_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente_banco(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_tipo_cuenta
        CHECK (tipo_cuenta IN ('corriente', 'vista', 'ahorro')),
    CONSTRAINT chk_estado_cuenta
        CHECK (estado IN ('activa', 'bloqueada', 'cerrada'))
);

CREATE TABLE tipo_transaccion (
    id_tipo_transaccion SERIAL PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL UNIQUE,
    signo CHAR(1) NOT NULL,
    CONSTRAINT chk_signo_transaccion CHECK (signo IN ('+', '-'))
);

CREATE TABLE transaccion_bancaria (
    id_transaccion SERIAL PRIMARY KEY,
    id_cuenta INT NOT NULL,
    id_tipo_transaccion INT NOT NULL,
    fecha_transaccion TIMESTAMP NOT NULL,
    monto NUMERIC(14,2) NOT NULL CHECK (monto > 0),
    descripcion VARCHAR(200),
    saldo_resultante NUMERIC(14,2) CHECK (saldo_resultante >= 0),
    CONSTRAINT fk_transaccion_cuenta
        FOREIGN KEY (id_cuenta)
        REFERENCES cuenta_bancaria(id_cuenta)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_transaccion_tipo
        FOREIGN KEY (id_tipo_transaccion)
        REFERENCES tipo_transaccion(id_tipo_transaccion)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE INDEX idx_cuenta_cliente ON cuenta_bancaria(id_cliente);
CREATE INDEX idx_transaccion_cuenta ON transaccion_bancaria(id_cuenta);
CREATE INDEX idx_transaccion_tipo ON transaccion_bancaria(id_tipo_transaccion);


-- =====================================================
-- INSERCIONES BÁSICAS DE REFERENCIA (OPCIONALES)
-- =====================================================

INSERT INTO tipo_transaccion (nombre, signo) VALUES
('deposito', '+'),
('transferencia_recibida', '+'),
('giro', '-'),
('transferencia_emitida', '-'),
('pago_servicio', '-');
