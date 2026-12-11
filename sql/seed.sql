-- ============================================================
-- MaxFit — Datos iniciales de catálogos (opcional)
-- Ejecutar después de sql/schema.sql
-- ============================================================

USE gimnasio_db;
GO

-- Roles del sistema
INSERT INTO Roles (id, nombre_rol, descripcion) VALUES
('ROL-ADMIN',   'Administrador', 'Acceso total'),
('ROL-RECEP',   'Recepcionista', 'Gestión operativa'),
('ROL-TRAINER', 'Instructor',    'Vista de sus clases');
GO

-- Tipos de documento base
INSERT INTO TipoDocumentos (id, nombre_documento, abreviado, [tamañoMax], [tamañoMin], esAlfanumerico, estado) VALUES
('TDOC-DNI', 'Documento Nacional de Identidad', 'DNI', 8, 8, 0, 'activo');
GO

-- Cargos base
INSERT INTO Cargos (id, nombre, estado) VALUES
('CARGO-ADM',     'Administrador', 'activo'),
('CARGO-REC',     'Recepcionista', 'activo'),
('CARGO-TRAINER', 'Instructor',    'activo');
GO

-- Métodos de pago base
INSERT INTO MetodosPago (id, nombre_metodo, estado) VALUES
('PAY-EFECTIVO',   'Efectivo',      'activo'),
('PAY-YAPE',       'Yape',          'activo'),
('PAY-PLIN',       'Plin',          'activo'),
('PAY-VISA',       'Visa',          'activo'),
('PAY-MASTERCARD', 'Mastercard',    'activo'),
('PAY-TRANSFER',   'Transferencia', 'activo');
GO

-- Tipos de clase base
INSERT INTO TipoClases (id, nombre, estado) VALUES
('TCL-CARDIO',    'Cardio',    'activo'),
('TCL-CROSSFIT',  'CrossFit',  'activo'),
('TCL-FUNCIONAL', 'Funcional', 'activo'),
('TCL-PILATES',   'Pilates',   'activo'),
('TCL-SPINNING',  'Spinning',  'activo'),
('TCL-YOGA',      'Yoga',      'activo'),
('TCL-ZUMBA',     'Zumba',     'activo'),
('TCL-BOX',       'Boxeo',     'inactivo');
GO

-- ============================================================
-- Usuario administrador inicial (ejemplo)
-- Nota: passwordUsuario debe ser un hash BCrypt válido.
-- Puedes generar el hash con PasswordService.hashear("tu_clave")
-- o reemplazar el valor de ejemplo antes de ejecutar.
-- ============================================================
/*
INSERT INTO Empleados (id, nombre, apellido, id_TipoDocumento, numeroDocumento, email, telefono, id_Cargo)
VALUES ('EMP-001', 'Admin', 'MaxFit', 'TDOC-DNI', '00000000', 'admin@maxfit.com', '999999999', 'CARGO-ADM');

INSERT INTO Usuarios (id, email, passwordUsuario, id_rol, id_empleado, estado)
VALUES ('USR-001', 'admin@maxfit.com', '$2a$12$REEMPLAZAR_CON_HASH_BCRYPT_VALIDO', 'ROL-ADMIN', 'EMP-001', 'activo');
*/
