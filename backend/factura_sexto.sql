-- Base de datos para el sistema de facturación.

CREATE DATABASE IF NOT EXISTS factura_sexto
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE factura_sexto;

-- ==========================================
-- TABLA: empresas
-- ==========================================
CREATE TABLE IF NOT EXISTS empresas (
  id_empresa INT AUTO_INCREMENT PRIMARY KEY,
  ruc VARCHAR(13) NOT NULL UNIQUE,
  razon_social VARCHAR(150) NOT NULL,
  nombre_comercial VARCHAR(150) NOT NULL,
  direccion_matriz VARCHAR(255) NOT NULL,
  telefono VARCHAR(20) NULL,
  obligado_contabilidad ENUM('SI', 'NO') NOT NULL DEFAULT 'SI'
) ENGINE=InnoDB;

-- ==========================================
-- TABLA: clientes
-- ==========================================
CREATE TABLE IF NOT EXISTS clientes (
  id_cliente INT AUTO_INCREMENT PRIMARY KEY,
  identificacion VARCHAR(20) NOT NULL UNIQUE,
  razon_social VARCHAR(150) NOT NULL,
  direccion VARCHAR(255) NOT NULL,
  telefono VARCHAR(20) NULL,
  correo VARCHAR(150) NULL
) ENGINE=InnoDB;

-- ==========================================
-- TABLA: impuestos
-- ==========================================
CREATE TABLE IF NOT EXISTS impuestos (
  id_impuesto INT AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(10) NOT NULL UNIQUE,
  descripcion VARCHAR(100) NOT NULL,
  porcentaje DECIMAL(5,2) NOT NULL
) ENGINE=InnoDB;

-- ==========================================
-- TABLA: productos
-- ==========================================
CREATE TABLE IF NOT EXISTS productos (
  id_producto INT AUTO_INCREMENT PRIMARY KEY,
  id_impuesto INT NOT NULL,
  codigo VARCHAR(30) NOT NULL UNIQUE,
  descripcion VARCHAR(200) NOT NULL,
  precio_unitario DECIMAL(10,2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  CONSTRAINT fk_productos_impuesto
    FOREIGN KEY (id_impuesto) REFERENCES impuestos(id_impuesto)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ==========================================
-- TABLA: formas_pago
-- ==========================================
CREATE TABLE IF NOT EXISTS formas_pago (
  codigo VARCHAR(10) PRIMARY KEY,
  descripcion VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

-- ==========================================
-- TABLA: facturas
-- ==========================================
CREATE TABLE IF NOT EXISTS facturas (
  id_factura INT AUTO_INCREMENT PRIMARY KEY,
  id_empresa INT NOT NULL,
  id_cliente INT NOT NULL,
  establecimiento CHAR(3) NOT NULL DEFAULT '001',
  punto_emision CHAR(3) NOT NULL DEFAULT '001',
  secuencial CHAR(9) NOT NULL,
  fecha_emision DATE NOT NULL,
  ambiente VARCHAR(20) NOT NULL DEFAULT 'PRUEBAS',
  tipo_emision VARCHAR(20) NOT NULL DEFAULT 'NORMAL',
  subtotal_iva DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  subtotal_0 DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  descuento DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  porcentaje_iva DECIMAL(5,2) NOT NULL DEFAULT 13.00,
  iva DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  propina DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  estado VARCHAR(30) NOT NULL DEFAULT 'EMITIDA',
  UNIQUE KEY uq_numero_factura (id_empresa, establecimiento, punto_emision, secuencial),
  CONSTRAINT fk_facturas_empresa
    FOREIGN KEY (id_empresa) REFERENCES empresas(id_empresa)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_facturas_cliente
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ==========================================
-- TABLA: detalle_factura
-- ==========================================
CREATE TABLE IF NOT EXISTS detalle_factura (
  id_detalle INT AUTO_INCREMENT PRIMARY KEY,
  id_factura INT NOT NULL,
  id_producto INT NOT NULL,
  codigo VARCHAR(30) NOT NULL,
  descripcion VARCHAR(200) NOT NULL,
  cantidad DECIMAL(10,2) NOT NULL,
  precio_unitario DECIMAL(10,2) NOT NULL,
  descuento DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  subtotal DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_detalle_factura
    FOREIGN KEY (id_factura) REFERENCES facturas(id_factura)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_detalle_producto
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ==========================================
-- TABLA: pagos
-- ==========================================
CREATE TABLE IF NOT EXISTS pagos (
  id_pago INT AUTO_INCREMENT PRIMARY KEY,
  id_factura INT NOT NULL,
  codigo_forma_pago VARCHAR(10) NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  plazo INT NOT NULL DEFAULT 0,
  unidad_tiempo VARCHAR(20) NOT NULL DEFAULT 'días',
  CONSTRAINT fk_pagos_factura
    FOREIGN KEY (id_factura) REFERENCES facturas(id_factura)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pagos_forma_pago
    FOREIGN KEY (codigo_forma_pago) REFERENCES formas_pago(codigo)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ==========================================
-- DATOS DE EJEMPLO
-- ==========================================

INSERT INTO empresas (id_empresa, ruc, razon_social, nombre_comercial, direccion_matriz, telefono, obligado_contabilidad) VALUES
(1, '1800000000001', 'Comercial Demostración S.A.', 'TECNO STORE', 'Av. Cevallos y Mera, Ambato - Ecuador', '032 800 000', 'SI'),
(2, '1790012345001', 'Tecnología Avanzada Cía. Ltda.', 'TECH PLUS', 'Av. Amazonas, Quito - Ecuador', '022 345 678', 'SI'),
(3, '0991234567001', 'Distribuidora Electrónica S.A.', 'ELECTRO MUNDO', 'Av. 9 de Octubre, Guayaquil - Ecuador', '042 456 789', 'SI');

INSERT INTO clientes (id_cliente, identificacion, razon_social, direccion, telefono, correo) VALUES
(1, '0000000001', 'Juan Pérez', 'Ambato', '0900000001', 'juan@example.com'),
(2, '1804567890', 'María López', 'Quito - Av. Amazonas N24', '0991234567', 'maria@example.com'),
(3, '1803456789', 'Carlos Ramírez', 'Ambato - Ficoa', '0987654321', 'carlos@example.com'),
(4, '1712345678', 'Ana Torres', 'Quito - La Carolina', '0998765432', 'ana@example.com'),
(5, '0912345678', 'Pedro Sánchez', 'Guayaquil - Urdesa', '0961234567', 'pedro@example.com'),
(6, '1809876543', 'Lucía Fernández', 'Ambato - Izamba', '0971234567', 'lucia@example.com'),
(7, '1723456789', 'Roberto Castillo', 'Quito - Centro Histórico', '0951234567', 'roberto@example.com'),
(8, '0923456789', 'Daniela Morales', 'Guayaquil - Samborondón', '0941234567', 'daniela@example.com'),
(9, '1807654321', 'Andrés Gómez', 'Ambato - Huachi', '0931234567', 'andres@example.com'),
(10, '1734567890', 'Sofía Herrera', 'Quito - Calderón', '0921234567', 'sofia@example.com');

INSERT INTO impuestos (id_impuesto, codigo, descripcion, porcentaje) VALUES
(1, '0', 'IVA 0%', 0.00),
(2, '2', 'IVA 13%', 13.00),
(3, '4', 'IVA 15%', 15.00);

INSERT INTO productos (id_producto, id_impuesto, codigo, descripcion, precio_unitario, stock) VALUES
(1, 2, 'P001', 'Laptop Lenovo', 650.00, 10),
(2, 2, 'P002', 'Mouse inalámbrico', 15.00, 50),
(3, 2, 'P003', 'Teclado USB', 25.00, 30),
(4, 1, 'P004', 'Cable HDMI 2m', 8.00, 40),
(5, 2, 'P005', 'Monitor Samsung 24 pulgadas', 180.00, 15),
(6, 2, 'P006', 'Impresora Epson EcoTank', 220.00, 8),
(7, 2, 'P007', 'Disco SSD Kingston 500GB', 55.00, 25),
(8, 2, 'P008', 'Memoria RAM DDR4 16GB', 48.00, 20),
(9, 2, 'P009', 'Audífonos Logitech', 35.00, 30),
(10, 2, 'P010', 'Webcam Full HD', 42.00, 18),
(11, 2, 'P011', 'Router TP-Link WiFi', 65.00, 12),
(12, 2, 'P012', 'Memoria USB 64GB', 12.00, 60),
(13, 2, 'P013', 'Disco duro externo 1TB', 75.00, 14),
(14, 2, 'P014', 'Parlantes multimedia', 28.00, 22),
(15, 2, 'P015', 'Cable USB tipo C', 6.50, 80),
(16, 2, 'P016', 'Base refrigerante para laptop', 20.00, 16),
(17, 1, 'P017', 'Producto exento de IVA', 10.00, 10);

INSERT INTO formas_pago (codigo, descripcion) VALUES
('01', 'Sin utilización del sistema financiero (Efectivo)'),
('19', 'Tarjeta de crédito'),
('20', 'Transferencia bancaria'),
('16', 'Tarjeta de débito');

INSERT INTO facturas (
id_factura, id_empresa, id_cliente, establecimiento, punto_emision, secuencial,
fecha_emision, ambiente, tipo_emision, subtotal_iva, subtotal_0, subtotal,
descuento, porcentaje_iva, iva, propina, total, estado
) VALUES
(1, 1, 1, '001', '001', '000000001', '2026-12-08', 'PRUEBAS', 'NORMAL', 705.00, 0.00, 705.00, 0.00, 13.00, 91.65, 0.00, 796.65, 'EMITIDA'),
(2, 1, 2, '001', '001', '000000002', '2026-12-09', 'PRUEBAS', 'NORMAL', 40.00, 8.00, 48.00, 0.00, 13.00, 5.20, 0.00, 53.20, 'EMITIDA'),
(3, 1, 3, '001', '001', '000000003', '2026-12-10', 'PRUEBAS', 'NORMAL', 180.00, 0.00, 180.00, 0.00, 13.00, 23.40, 0.00, 203.40, 'EMITIDA'),
(4, 1, 4, '001', '001', '000000004', '2026-12-10', 'PRUEBAS', 'NORMAL', 275.00, 0.00, 275.00, 10.00, 13.00, 35.75, 0.00, 300.75, 'EMITIDA'),
(5, 1, 5, '001', '001', '000000005', '2026-12-10', 'PRUEBAS', 'NORMAL', 110.00, 8.00, 118.00, 0.00, 13.00, 14.30, 0.00, 132.30, 'EMITIDA'),
(6, 1, 6, '001', '001', '000000006', '2026-12-10', 'PRUEBAS', 'NORMAL', 107.00, 0.00, 107.00, 0.00, 13.00, 13.91, 0.00, 120.91, 'EMITIDA'),
(7, 1, 7, '001', '001', '000000007', '2026-12-10', 'PRUEBAS', 'NORMAL', 75.00, 0.00, 75.00, 0.00, 13.00, 9.75, 0.00, 84.75, 'EMITIDA'),
(8, 1, 8, '001', '001', '000000008', '2026-12-10', 'PRUEBAS', 'NORMAL', 90.00, 10.00, 100.00, 0.00, 13.00, 11.70, 0.00, 111.70, 'EMITIDA'),
(9, 1, 9, '001', '001', '000000009', '2026-12-10', 'PRUEBAS', 'NORMAL', 220.00, 0.00, 220.00, 0.00, 13.00, 28.60, 0.00, 248.60, 'EMITIDA'),
(10, 1, 10, '001', '001', '000000010', '2026-12-10', 'PRUEBAS', 'NORMAL', 55.00, 0.00, 55.00, 0.00, 13.00, 7.15, 0.00, 62.15, 'EMITIDA');

INSERT INTO detalle_factura (id_factura, id_producto, codigo, descripcion, cantidad, precio_unitario, descuento, subtotal) VALUES
(1, 1, 'P001', 'Laptop Lenovo', 1.00, 650.00, 0.00, 650.00),
(1, 2, 'P002', 'Mouse inalámbrico', 2.00, 15.00, 0.00, 30.00),
(1, 3, 'P003', 'Teclado USB', 1.00, 25.00, 0.00, 25.00),
(2, 2, 'P002', 'Mouse inalámbrico', 1.00, 15.00, 0.00, 15.00),
(2, 3, 'P003', 'Teclado USB', 1.00, 25.00, 0.00, 25.00),
(2, 4, 'P004', 'Cable HDMI 2m', 1.00, 8.00, 0.00, 8.00),
(3, 5, 'P005', 'Monitor Samsung 24 pulgadas', 1.00, 180.00, 0.00, 180.00),
(4, 6, 'P006', 'Impresora Epson EcoTank', 1.00, 220.00, 0.00, 220.00),
(4, 9, 'P009', 'Audífonos Logitech', 1.00, 35.00, 0.00, 35.00),
(5, 7, 'P007', 'Disco SSD Kingston 500GB', 2.00, 55.00, 0.00, 110.00),
(5, 4, 'P004', 'Cable HDMI 2m', 1.00, 8.00, 0.00, 8.00),
(6, 8, 'P008', 'Memoria RAM DDR4 16GB', 1.00, 48.00, 0.00, 48.00),
(6, 10, 'P010', 'Webcam Full HD', 1.00, 42.00, 0.00, 42.00),
(6, 12, 'P012', 'Memoria USB 64GB', 1.00, 12.00, 0.00, 12.00),
(6, 15, 'P015', 'Cable USB tipo C', 1.00, 6.50, 1.50, 5.00),
(7, 2, 'P002', 'Mouse inalámbrico', 1.00, 15.00, 0.00, 15.00),
(7, 3, 'P003', 'Teclado USB', 1.00, 25.00, 0.00, 25.00),
(7, 9, 'P009', 'Audífonos Logitech', 1.00, 35.00, 0.00, 35.00),
(8, 13, 'P013', 'Disco duro externo 1TB', 1.00, 75.00, 0.00, 75.00),
(8, 14, 'P014', 'Parlantes multimedia', 1.00, 15.00, 0.00, 15.00),
(8, 17, 'P017', 'Producto exento de IVA', 1.00, 10.00, 0.00, 10.00),
(9, 6, 'P006', 'Impresora Epson EcoTank', 1.00, 220.00, 0.00, 220.00),
(10, 7, 'P007', 'Disco SSD Kingston 500GB', 1.00, 55.00, 0.00, 55.00);

INSERT INTO pagos (id_factura, codigo_forma_pago, valor, plazo, unidad_tiempo) VALUES
(1, '20', 796.65, 0, 'días'),
(2, '01', 53.20, 0, 'días'),
(3, '19', 203.40, 0, 'días'),
(4, '20', 300.75, 0, 'días'),
(5, '01', 132.30, 0, 'días'),
(6, '16', 120.91, 0, 'días'),
(7, '19', 84.75, 0, 'días'),
(8, '20', 111.70, 0, 'días'),
(9, '01', 248.60, 0, 'días'),
(10, '19', 62.15, 0, 'días');
