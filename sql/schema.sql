-- ============================================================
-- MaxFit — Script de creación de base de datos (SQL Server)
-- Base de datos: gimnasio_db
-- ============================================================

IF DB_ID(N'gimnasio_db') IS NULL
BEGIN
    CREATE DATABASE gimnasio_db;
END
GO

USE gimnasio_db;
GO

-- ============================================================
-- 1. Tablas catálogo (sin dependencias externas)
-- ============================================================

CREATE TABLE Roles (
    id          VARCHAR(20)  NOT NULL,
    nombre_rol  VARCHAR(50)  NOT NULL,
    descripcion VARCHAR(100) NULL,
    CONSTRAINT PK_Roles PRIMARY KEY (id)
);
GO

CREATE TABLE TipoDocumentos (
    id               VARCHAR(20)  NOT NULL,
    nombre_documento VARCHAR(100) NOT NULL,
    abreviado        VARCHAR(10)  NOT NULL,
    [tamañoMax]      INT          NOT NULL,
    [tamañoMin]      INT          NOT NULL,
    esAlfanumerico   BIT          NOT NULL,
    estado           VARCHAR(20)  NOT NULL CONSTRAINT DF_TipoDocumentos_estado DEFAULT ('activo'),
    CONSTRAINT PK_TipoDocumentos PRIMARY KEY (id),
    CONSTRAINT CHK_TipoDocumentos_Estado CHECK (estado IN ('activo', 'inactivo'))
);
GO

CREATE TABLE Cargos (
    id     VARCHAR(20) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    estado VARCHAR(20) NULL CONSTRAINT DF_Cargos_estado DEFAULT ('activo'),
    CONSTRAINT PK_Cargos PRIMARY KEY (id),
    CONSTRAINT CHK_Cargos_Estado CHECK (estado IN ('activo', 'inactivo'))
);
GO

CREATE TABLE TipoClases (
    id     VARCHAR(20) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    estado VARCHAR(20) NULL CONSTRAINT DF_TipoClases_estado DEFAULT ('activo'),
    CONSTRAINT PK_TipoClases PRIMARY KEY (id),
    CONSTRAINT CHK_TipoClases_Estado CHECK (estado IN ('activo', 'inactivo'))
);
GO

CREATE TABLE MetodosPago (
    id            VARCHAR(20) NOT NULL,
    nombre_metodo VARCHAR(50) NOT NULL,
    estado        VARCHAR(20) NULL CONSTRAINT DF_MetodosPago_estado DEFAULT ('activo'),
    CONSTRAINT PK_MetodosPago PRIMARY KEY (id),
    CONSTRAINT CHK_MetodosPago_Estado CHECK (estado IN ('activo', 'inactivo'))
);
GO

CREATE TABLE Membresias (
    id               VARCHAR(20)    NOT NULL,
    nombre_membresia VARCHAR(100)   NOT NULL,
    precio           DECIMAL(10, 2) NOT NULL,
    duracion_meses   INT            NOT NULL,
    descripcion      VARCHAR(200)   NULL,
    estado           VARCHAR(20)    NULL CONSTRAINT DF_Membresias_estado DEFAULT ('activo'),
    CONSTRAINT PK_Membresias PRIMARY KEY (id),
    CONSTRAINT CHK_Membresias_Estado CHECK (estado IN ('activo', 'inactivo'))
);
GO

-- ============================================================
-- 2. Personas y acceso
-- ============================================================

CREATE TABLE Clientes (
    id               VARCHAR(20)  NOT NULL,
    nombre           VARCHAR(100) NOT NULL,
    apellido         VARCHAR(100) NOT NULL,
    id_TipoDocumento VARCHAR(20)  NOT NULL,
    numero_documento VARCHAR(20)  NOT NULL,
    email            VARCHAR(150) NULL,
    telefono         VARCHAR(20)  NULL,
    fecha_nacimiento DATE         NULL,
    genero           VARCHAR(10)  NULL,
    CONSTRAINT PK_Clientes PRIMARY KEY (id),
    CONSTRAINT UQ_Clientes_numero_documento UNIQUE (numero_documento),
    CONSTRAINT UQ_Clientes_email UNIQUE (email),
    CONSTRAINT FK_Clientes_TipoDocumentos FOREIGN KEY (id_TipoDocumento) REFERENCES TipoDocumentos (id),
    CONSTRAINT CHK_Clientes_Genero CHECK (genero IN ('Masculino', 'Femenino', 'Otro'))
);
GO

CREATE TABLE Empleados (
    id               VARCHAR(20)  NOT NULL,
    nombre           VARCHAR(100) NOT NULL,
    apellido         VARCHAR(100) NOT NULL,
    id_TipoDocumento VARCHAR(20)  NOT NULL,
    numeroDocumento  VARCHAR(20)  NOT NULL,
    email            VARCHAR(150) NOT NULL,
    telefono         VARCHAR(20)  NULL,
    id_Cargo         VARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Empleados PRIMARY KEY (id),
    CONSTRAINT UQ_Empleados_numeroDocumento UNIQUE (numeroDocumento),
    CONSTRAINT FK_Empleados_TipoDocumentos FOREIGN KEY (id_TipoDocumento) REFERENCES TipoDocumentos (id),
    CONSTRAINT FK_Empleados_Cargos FOREIGN KEY (id_Cargo) REFERENCES Cargos (id)
);
GO

CREATE TABLE Usuarios (
    id              VARCHAR(20)  NOT NULL,
    email           VARCHAR(150) NOT NULL,
    passwordUsuario VARCHAR(255) NOT NULL,
    id_rol          VARCHAR(20)  NOT NULL,
    id_empleado     VARCHAR(20)  NULL,
    estado          VARCHAR(10)  NULL CONSTRAINT DF_Usuarios_estado DEFAULT ('activo'),
    CONSTRAINT PK_Usuarios PRIMARY KEY (id),
    CONSTRAINT UQ_Usuarios_email UNIQUE (email),
    CONSTRAINT UQ_Usuarios_id_empleado UNIQUE (id_empleado),
    CONSTRAINT FK_Usuarios_Roles FOREIGN KEY (id_rol) REFERENCES Roles (id),
    CONSTRAINT FK_Usuarios_Empleados FOREIGN KEY (id_empleado) REFERENCES Empleados (id),
    CONSTRAINT CHK_Usuarios_Estado CHECK (estado IN ('activo', 'inactivo'))
);
GO

-- ============================================================
-- 3. Contratos y asistencia
-- ============================================================

CREATE TABLE Contratos (
    id                VARCHAR(20)    NOT NULL,
    id_cliente        VARCHAR(20)    NOT NULL,
    id_membresia      VARCHAR(20)    NOT NULL,
    id_empleado       VARCHAR(20)    NOT NULL,
    id_metodo_pago    VARCHAR(20)    NOT NULL,
    fecha_inicio      DATE           NOT NULL,
    fecha_fin         DATE           NOT NULL,
    monto_pagado      DECIMAL(10, 2) NOT NULL,
    fecha_pago        DATETIME       NOT NULL CONSTRAINT DF_Contratos_fecha_pago DEFAULT (GETDATE()),
    estado            VARCHAR(10)    NULL CONSTRAINT DF_Contratos_estado DEFAULT ('activo'),
    fecha_cancelacion DATE           NULL, -- Agregada por migration_fecha_cancelacion.sql
    CONSTRAINT PK_Contratos PRIMARY KEY (id),
    CONSTRAINT FK_Contratos_Clientes FOREIGN KEY (id_cliente) REFERENCES Clientes (id),
    CONSTRAINT FK_Contratos_Membresias FOREIGN KEY (id_membresia) REFERENCES Membresias (id),
    CONSTRAINT FK_Contratos_Empleados FOREIGN KEY (id_empleado) REFERENCES Empleados (id),
    CONSTRAINT FK_Contratos_MetodosPago FOREIGN KEY (id_metodo_pago) REFERENCES MetodosPago (id),
    CONSTRAINT CHK_Contratos_Estado CHECK (estado IN ('activo', 'vencido', 'cancelado'))
);
GO

CREATE TABLE Asistencia (
    id           VARCHAR(20) NOT NULL,
    id_contrato  VARCHAR(20) NOT NULL,
    fecha        DATE        NOT NULL,
    estado       VARCHAR(20) NULL CONSTRAINT DF_Asistencia_estado DEFAULT ('pendiente'),
    hora_ingreso TIME(7)     NULL,
    CONSTRAINT PK_Asistencia PRIMARY KEY (id),
    CONSTRAINT UQ_Asistencia_Dia UNIQUE (id_contrato, fecha),
    CONSTRAINT FK_Asistencia_Contratos FOREIGN KEY (id_contrato) REFERENCES Contratos (id),
    CONSTRAINT CHK_Asistencia_Estado CHECK (estado IN ('pendiente', 'falto', 'asistio'))
);
GO

-- ============================================================
-- 4. Clases, horarios e inscripciones
-- ============================================================

CREATE TABLE Clases (
    id               VARCHAR(20)  NOT NULL,
    nombre_clase     VARCHAR(100) NOT NULL,
    id_empleado      VARCHAR(20)  NOT NULL,
    id_tipoClase     VARCHAR(20)  NOT NULL,
    capacidad_maxima INT          NOT NULL,
    descripcion      VARCHAR(200) NULL,
    estado           VARCHAR(20)  NULL CONSTRAINT DF_Clases_estado DEFAULT ('vigente'),
    CONSTRAINT PK_Clases PRIMARY KEY (id),
    CONSTRAINT FK_Clases_Empleados FOREIGN KEY (id_empleado) REFERENCES Empleados (id),
    CONSTRAINT FK_Clases_TipoClases FOREIGN KEY (id_tipoClase) REFERENCES TipoClases (id),
    CONSTRAINT CHK_Clases_Estado CHECK (estado IN ('vigente', 'suspendida'))
);
GO

CREATE TABLE Horarios (
    id          VARCHAR(20) NOT NULL,
    id_clase    VARCHAR(20) NOT NULL,
    dia_semana  TINYINT     NOT NULL,
    hora_inicio TIME(7)     NOT NULL,
    hora_fin    TIME(7)     NOT NULL,
    estado      VARCHAR(20) NULL CONSTRAINT DF_Horarios_estado DEFAULT ('programado'),
    CONSTRAINT PK_Horarios PRIMARY KEY (id),
    CONSTRAINT FK_Horarios_Clases FOREIGN KEY (id_clase) REFERENCES Clases (id),
    CONSTRAINT CHK_Horarios_DiaSemana CHECK (dia_semana >= 1 AND dia_semana <= 7),
    CONSTRAINT CHK_Horarios_Estado CHECK (estado IN ('programado', 'cancelado'))
);
GO

CREATE TABLE Inscripcion_Clases (
    id                VARCHAR(20) NOT NULL,
    id_cliente        VARCHAR(20) NOT NULL,
    id_clase          VARCHAR(20) NOT NULL,
    fecha_inscripcion DATETIME    NULL CONSTRAINT DF_Inscripcion_Clases_fecha DEFAULT (GETDATE()),
    CONSTRAINT PK_Inscripcion_Clases PRIMARY KEY (id),
    CONSTRAINT FK_Inscripcion_Clientes FOREIGN KEY (id_cliente) REFERENCES Clientes (id),
    CONSTRAINT FK_Inscripcion_Clases FOREIGN KEY (id_clase) REFERENCES Clases (id)
);
GO
