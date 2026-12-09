-- =====================================================================
-- Base de datos: agrofincas
-- Proyecto: software de registros agrícolas (BPA) para varias fincas
-- Evidencia: GA6-220501096-AA1-EV02 - Modelo entidad relación
-- Aprendiz: Robinson Laguna Moreno - ADSO, SENA
-- Motor: MySQL / MariaDB (phpMyAdmin)
-- =====================================================================
-- En InfinityFree la base de datos ya viene creada (if0_xxxx_...).
-- Entra a ella en phpMyAdmin, pestaña SQL, y pega desde CREATE TABLE.
-- =====================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- 1. ROLES: tipos de usuario (seguridad por roles)
-- ---------------------------------------------------------------------
CREATE TABLE roles (
  id_rol      INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(30)  NOT NULL UNIQUE,
  descripcion VARCHAR(150)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. USUARIOS: personas que entran al sistema
-- ---------------------------------------------------------------------
CREATE TABLE usuarios (
  id_usuario      INT AUTO_INCREMENT PRIMARY KEY,
  id_rol          INT          NOT NULL,
  nombres         VARCHAR(60)  NOT NULL,
  apellidos       VARCHAR(60)  NOT NULL,
  documento       VARCHAR(15)  NOT NULL UNIQUE,
  correo          VARCHAR(100) NOT NULL UNIQUE,
  telefono        VARCHAR(15),
  contrasena_hash VARCHAR(255) NOT NULL,   -- se guarda protegida con hash, nunca en texto plano
  activo          TINYINT(1)   NOT NULL DEFAULT 1,
  fecha_registro  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_usuarios_roles FOREIGN KEY (id_rol)
    REFERENCES roles(id_rol) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. FINCAS
-- ---------------------------------------------------------------------
CREATE TABLE fincas (
  id_finca       INT AUTO_INCREMENT PRIMARY KEY,
  nombre         VARCHAR(80)  NOT NULL,
  vereda         VARCHAR(80),
  municipio      VARCHAR(60)  NOT NULL,
  departamento   VARCHAR(60)  NOT NULL,
  area_hectareas DECIMAL(8,2) NOT NULL,
  CONSTRAINT chk_fincas_area CHECK (area_hectareas > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. USUARIO_FINCA: tabla intermedia (muchos a muchos)
--    Un usuario puede trabajar en varias fincas y una finca tiene varios usuarios
-- ---------------------------------------------------------------------
CREATE TABLE usuario_finca (
  id_usuario   INT  NOT NULL,
  id_finca     INT  NOT NULL,
  cargo        ENUM('propietario','administrador','trabajador','tecnico') NOT NULL,
  fecha_inicio DATE NOT NULL,
  PRIMARY KEY (id_usuario, id_finca),
  CONSTRAINT fk_uf_usuarios FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_uf_fincas FOREIGN KEY (id_finca)
    REFERENCES fincas(id_finca) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. LOTES: divisiones de cada finca
-- ---------------------------------------------------------------------
CREATE TABLE lotes (
  id_lote        INT AUTO_INCREMENT PRIMARY KEY,
  id_finca       INT          NOT NULL,
  nombre         VARCHAR(50)  NOT NULL,
  area_hectareas DECIMAL(8,2) NOT NULL,
  CONSTRAINT chk_lotes_area CHECK (area_hectareas > 0),
  CONSTRAINT uq_lote_finca UNIQUE (id_finca, nombre),
  CONSTRAINT fk_lotes_fincas FOREIGN KEY (id_finca)
    REFERENCES fincas(id_finca) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. CULTIVOS: catálogo (limón, naranja, mandarina...)
-- ---------------------------------------------------------------------
CREATE TABLE cultivos (
  id_cultivo INT AUTO_INCREMENT PRIMARY KEY,
  nombre     VARCHAR(50) NOT NULL,
  variedad   VARCHAR(50),
  CONSTRAINT uq_cultivo UNIQUE (nombre, variedad)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. SIEMBRAS: qué cultivo hay en cada lote
-- ---------------------------------------------------------------------
CREATE TABLE siembras (
  id_siembra     INT AUTO_INCREMENT PRIMARY KEY,
  id_lote        INT  NOT NULL,
  id_cultivo     INT  NOT NULL,
  fecha_siembra  DATE NOT NULL,
  numero_plantas INT  NOT NULL,
  CONSTRAINT chk_siembras_plantas CHECK (numero_plantas > 0),
  CONSTRAINT fk_siembras_lotes FOREIGN KEY (id_lote)
    REFERENCES lotes(id_lote) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_siembras_cultivos FOREIGN KEY (id_cultivo)
    REFERENCES cultivos(id_cultivo) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. LABORES: trabajos hechos en un lote (poda, plateo, riego...)
-- ---------------------------------------------------------------------
CREATE TABLE labores (
  id_labor    INT AUTO_INCREMENT PRIMARY KEY,
  id_lote     INT          NOT NULL,
  id_usuario  INT          NOT NULL,          -- quién la hizo
  tipo_labor  VARCHAR(50)  NOT NULL,
  fecha       DATE         NOT NULL,
  horas       DECIMAL(4,1) NOT NULL,
  descripcion VARCHAR(255),
  CONSTRAINT chk_labores_horas CHECK (horas > 0 AND horas <= 24),
  CONSTRAINT fk_labores_lotes FOREIGN KEY (id_lote)
    REFERENCES lotes(id_lote) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_labores_usuarios FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 9. PRODUCTOS: plaguicidas, fertilizantes y otros insumos
-- ---------------------------------------------------------------------
CREATE TABLE productos (
  id_producto            INT AUTO_INCREMENT PRIMARY KEY,
  nombre_comercial       VARCHAR(80) NOT NULL,
  ingrediente_activo     VARCHAR(80),
  tipo                   ENUM('plaguicida','fungicida','herbicida','fertilizante','otro') NOT NULL,
  registro_ica           VARCHAR(30) UNIQUE,
  periodo_carencia_dias  INT NOT NULL DEFAULT 0,  -- días a esperar antes de cosechar
  CONSTRAINT chk_productos_carencia CHECK (periodo_carencia_dias >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 10. APLICACIONES: registro BPA de cada aplicación de producto
-- ---------------------------------------------------------------------
CREATE TABLE aplicaciones (
  id_aplicacion  INT AUTO_INCREMENT PRIMARY KEY,
  id_lote        INT           NOT NULL,
  id_producto    INT           NOT NULL,
  id_usuario     INT           NOT NULL,       -- quién aplicó
  fecha          DATE          NOT NULL,
  dosis          DECIMAL(10,2) NOT NULL,
  unidad         ENUM('ml','l','g','kg','cc') NOT NULL,
  plaga_objetivo VARCHAR(80),
  observaciones  VARCHAR(255),
  CONSTRAINT chk_aplicaciones_dosis CHECK (dosis > 0),
  CONSTRAINT fk_aplicaciones_lotes FOREIGN KEY (id_lote)
    REFERENCES lotes(id_lote) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_aplicaciones_productos FOREIGN KEY (id_producto)
    REFERENCES productos(id_producto) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_aplicaciones_usuarios FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 11. COSECHAS
-- ---------------------------------------------------------------------
CREATE TABLE cosechas (
  id_cosecha  INT AUTO_INCREMENT PRIMARY KEY,
  id_lote     INT           NOT NULL,
  id_usuario  INT           NOT NULL,          -- quién registró
  fecha       DATE          NOT NULL,
  cantidad_kg DECIMAL(10,2) NOT NULL,
  destino     VARCHAR(80),
  CONSTRAINT chk_cosechas_kg CHECK (cantidad_kg > 0),
  CONSTRAINT fk_cosechas_lotes FOREIGN KEY (id_lote)
    REFERENCES lotes(id_lote) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_cosechas_usuarios FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- DATOS DE PRUEBA (solo para probar; no son datos reales)
-- ---------------------------------------------------------------------
INSERT INTO roles (nombre, descripcion) VALUES
('administrador', 'Gestiona usuarios, fincas y todos los registros'),
('trabajador',    'Registra labores, aplicaciones y cosechas'),
('tecnico',       'Consulta registros y hace recomendaciones');

-- Las contraseñas se guardan protegidas con hash (SHA2 de 256 bits)
INSERT INTO usuarios (id_rol, nombres, apellidos, documento, correo, telefono, contrasena_hash) VALUES
(1, 'Robinson', 'Laguna Moreno', '1000000001', 'admin@agrofincas.com', '3000000001', SHA2('ClavePrueba1', 256)),
(2, 'Juan', 'Pérez', '1000000002', 'juan@agrofincas.com', '3000000002', SHA2('ClavePrueba2', 256));

INSERT INTO fincas (nombre, vereda, municipio, departamento, area_hectareas) VALUES
('Finca El Naranjal', 'San Joaquín', 'La Mesa', 'Cundinamarca', 12.50);

INSERT INTO usuario_finca (id_usuario, id_finca, cargo, fecha_inicio) VALUES
(1, 1, 'administrador', '2025-07-01'),
(2, 1, 'trabajador',    '2025-09-15');

INSERT INTO lotes (id_finca, nombre, area_hectareas) VALUES
(1, 'Lote 1', 4.00),
(1, 'Lote 2', 3.50);

INSERT INTO cultivos (nombre, variedad) VALUES
('Limón', 'Tahití'),
('Naranja', 'Valencia');

INSERT INTO siembras (id_lote, id_cultivo, fecha_siembra, numero_plantas) VALUES
(1, 1, '2022-03-10', 800),
(2, 2, '2021-05-20', 650);

INSERT INTO labores (id_lote, id_usuario, tipo_labor, fecha, horas, descripcion) VALUES
(1, 2, 'Plateo', '2026-10-20', 6.0, 'Plateo general del lote');

INSERT INTO productos (nombre_comercial, ingrediente_activo, tipo, registro_ica, periodo_carencia_dias) VALUES
('Producto A', 'Abamectina', 'plaguicida', 'ICA-0001', 14),
('Abono B', 'NPK 15-15-15', 'fertilizante', NULL, 0);

INSERT INTO aplicaciones (id_lote, id_producto, id_usuario, fecha, dosis, unidad, plaga_objetivo, observaciones) VALUES
(1, 1, 2, '2026-10-22', 250.00, 'ml', 'Ácaro', 'Aplicación con bomba de espalda');

INSERT INTO cosechas (id_lote, id_usuario, fecha, cantidad_kg, destino) VALUES
(2, 2, '2026-11-01', 1200.00, 'Corabastos');

-- ---------------------------------------------------------------------
-- SEGURIDAD: usuario de la aplicación con permisos limitados
-- (InfinityFree no deja crear usuarios; esto se deja documentado y se
--  ejecuta en un servidor propio o en XAMPP local)
-- ---------------------------------------------------------------------
-- CREATE USER 'app_agrofincas'@'localhost' IDENTIFIED BY 'poner_una_clave_segura';
-- GRANT SELECT, INSERT, UPDATE ON agrofincas.* TO 'app_agrofincas'@'localhost';
-- FLUSH PRIVILEGES;
-- (No se le da DELETE, DROP ni ALTER: la app no puede borrar registros ni tablas)
