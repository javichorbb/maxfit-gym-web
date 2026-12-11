# MaxFit – Sistema Integral de Gestión para Gimnasios

![Java](https://img.shields.io/badge/Java-21-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![Maven](https://img.shields.io/badge/Apache%20Maven-C71A36?style=for-the-badge&logo=apachemaven&logoColor=white)
![Tomcat](https://img.shields.io/badge/Apache%20Tomcat%209-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)
![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![Bootstrap](https://img.shields.io/badge/Bootstrap%205-7952B3?style=for-the-badge&logo=bootstrap&logoColor=white)

## Descripción General

**MaxFit** es un sistema web de gestión administrativa y operativa diseñado específicamente para gimnasios y centros de entrenamiento. Está desarrollado en **Java 21** bajo el estándar **Java Web (Servlets 4.0, JSP y JSTL)** con persistencia en **Microsoft SQL Server**.

El propósito principal del sistema es centralizar en una sola plataforma todos los procesos del negocio: desde el registro de clientes y la venta de membresías mediante contratos, hasta el control diario de asistencia, la programación de clases grupales con sus horarios e instructores, la generación de reportes gerenciales en PDF y la administración segura de usuarios según su rol.

---

## Arquitectura y Flujo de Peticiones

El proyecto sigue una arquitectura **MVC (Modelo-Vista-Controlador)** por capas, apoyada en una cadena de filtros HTTP (`Filter`) que interceptan cada solicitud antes de llegar al controlador:

1. **Capa de Filtros (`filter/`)**:
   - `EncodingFilter`: Garantiza codificación `UTF-8` en todas las peticiones y respuestas.
   - `AuthFilter`: Verifica que el usuario tenga una sesión activa antes de acceder a cualquier ruta privada; si no está autenticado, guarda la URL solicitada y redirige a `/login`.
   - `RoleFilter`: Comprueba que el rol del usuario autenticado tenga permiso para acceder a la ruta solicitada.
   - `CsrfFilter`: Protege los formularios y peticiones `POST` contra ataques Cross-Site Request Forgery mediante tokens de sesión.
2. **Capa de Controladores (`controller/`)**:
   - Servlets que heredan de `AbstractController`, reciben parámetros HTTP, validan permisos específicos por acción (por ejemplo, restringir ediciones o eliminaciones solo al administrador), invocan servicios/DAOs y envían datos a las vistas JSP.
3. **Capa de Servicios (`service/`)**:
   - Contiene la lógica de negocio y utilidades transversales: autenticación (`AuthService`), hashing y verificación de contraseñas (`PasswordService`), generación de gráficos (`ReportChartService`) y construcción de documentos PDF (`ReportPdfService`).
4. **Capa de Acceso a Datos (`dao/`)**:
   - Clases JDBC que ejecutan consultas SQL parametrizadas (`PreparedStatement`) contra SQL Server a través de `DatabaseConnection`, evitando inyección SQL y mapeando resultados hacia objetos del dominio (`model/`).
5. **Capa de Vistas (`WEB-INF/views/`)**:
   - Páginas JSP con etiquetas JSTL (`<c:forEach>`, `<c:if>`, `<fmt:>`), estilos propios en `static/css/`, scripts en `static/js/`, Bootstrap 5 y Chart.js.

---

## Tecnologías Utilizadas

### Frontend y Presentación
- **JSP 2.3.3 y JSTL 1.2**: Renderizado dinámico en el servidor sin exponer lógica Java en las vistas.
- **Bootstrap 5 + CSS personalizado**: Diseño responsivo para escritorio y dispositivos móviles.
- **Chart.js**: Gráficos interactivos en el navegador dentro del módulo de reportes y paneles.

### Backend y Servidor
- **Java 21 (JDK 21)**: Compilación y ejecución del backend.
- **Java Servlets 4.0.1**: Manejo de rutas, sesiones HTTP, redirecciones y descarga de archivos PDF.
- **Apache Tomcat 9 embebido (`cargo-maven3-plugin` 1.10.19)**: Permite compilar y levantar el servidor directamente desde Maven sin instalar Tomcat manualmente.
- **Maven (`pom.xml` + `mvnw.cmd`)**: Gestión de dependencias y empaquetado `.war`.

### Base de Datos, Seguridad y Reportes
- **Microsoft SQL Server + `mssql-jdbc` 12.6.1.jre11**: Base de datos relacional `gimnasio_db`.
- **jBCrypt 0.4**: Encriptación unidireccional de contraseñas con sal automática (`PasswordService`), incluyendo actualización automática de hash si cambia el costo configurado en `AppConfig`.
- **OpenPDF 1.3.42**: Generación de documentos PDF en el servidor con tablas, encabezados y logotipos.
- **JFreeChart 1.5.4**: Generación de gráficos estadísticos (dona, barras) en formato imagen PNG en el servidor para incrustarlos dentro de los reportes PDF.

---

## Roles y Matriz de Permisos

MaxFit implementa control de acceso basado en tres roles principales definidos en la tabla `Roles` y en `AppConfig`:

### 1. Administrador (`ROL-ADMIN`)
Tiene control total sobre la operación, configuración y auditoría del gimnasio.
- **Panel principal**: Accede a `/inicio` con la vista general administrativa.
- **Gestión operativa completa**: Puede listar, registrar, editar, cambiar estado y anular/eliminar en `/clients`, `/memberships`, `/contracts`, `/attendance`, `/schedules` y `/calendar`.
- **Gestión de personal y accesos**: Administra empleados (`/employees`) y cuentas de usuario (`/users`), vinculando empleados con sus credenciales y roles.
- **Catálogos del sistema**: Administra métodos de pago (`/payment-methods`) y el módulo `/catalogo` (Cargos, Tipos de Documento y Tipos de Clase).
- **Reportes gerenciales**: Acceso exclusivo a `/reports` para analizar métricas y exportar PDFs.

### 2. Recepcionista (`ROL-RECEP`)
Está enfocado en la atención diaria en mostrador y el flujo operativo de clientes.
- **Panel principal**: Accede a `/dashboard`.
- **Operación permitida**: Puede registrar y consultar clientes (`/clients`), gestionar contratos de membresía (`/contracts`), registrar asistencia diaria (`/attendance`), consultar planes de membresía (`/memberships`) y ver horarios/calendario (`/schedules`, `/calendar`).
- **Restricciones**: No tiene acceso a empleados, usuarios, métodos de pago, catálogos ni reportes. Además, las acciones administrativas sensibles (como editar/eliminar clientes existentes o cancelar contratos/horarios) están protegidas para requerir `ROL-ADMIN`.

### 3. Instructor (`ROL-TRAINER`)
Cuenta con una vista simplificada orientada a su trabajo en sala y clases grupales.
- **Panel principal**: Accede a `/instructor` para visualizar sus clases asignadas.
- **Programación**: Puede consultar `/schedules` y `/calendar` para revisar horarios y cupos.
- **Restricciones**: No accede a clientes, contratos, membresías, asistencia, reportes ni administración.

### Rutas Públicas
Las rutas `/home`, `/login`, `/logout`, `/forgot-password` y los recursos estáticos bajo `/static/*` son accesibles sin iniciar sesión.

---

## Explicación Detallada de los Módulos

1. **Autenticación y Seguridad (`/login`, `/logout`, `/forgot-password`)**:
   - Valida el correo (`trim().toLowerCase()`) contra la tabla `Usuarios`, verifica que la cuenta esté con estado `activo` y comprueba la contraseña usando `BCrypt.checkpw`.
   - Tras iniciar sesión, redirige a la URL original solicitada (si venía de una ruta protegida) o al panel correspondiente al rol.
2. **Clientes (`/clients`)**:
   - Administra la ficha de cada socio: nombres, apellidos, tipo y número de documento (con `numero_documento` único), correo único, teléfono, fecha de nacimiento y género (`Masculino`, `Femenino`, `Otro`).
3. **Membresías (`/memberships`)**:
   - Define los planes disponibles en el gimnasio (por ejemplo: Mensual, Trimestral, Anual) con su precio (`DECIMAL(10,2)`), duración en meses, descripción y estado (`activo` / `inactivo`).
4. **Contratos (`/contracts`)**:
   - Registra cada suscripción adquirida por un cliente. Guarda el cliente, la membresía elegida, el empleado que realizó la venta, el método de pago, `fecha_inicio`, `fecha_fin`, `monto_pagado`, `fecha_pago`, `estado` (`activo`, `vencido`, `cancelado`) y `fecha_cancelacion`.
   - El campo `fecha_cancelacion` permite reconstruir con exactitud el estado histórico de los contratos en fechas pasadas dentro de los reportes.
5. **Asistencia (`/attendance`)**:
   - Controla el ingreso diario de los socios vinculados a un contrato vigente. Maneja los estados `pendiente`, `asistio` y `falto`, registrando `hora_ingreso`.
   - Cuenta con la restricción única `UQ_Asistencia_Dia` (`id_contrato`, `fecha`) para evitar registros duplicados el mismo día.
6. **Clases, Horarios e Inscripciones (`/schedules`, `/calendar`, `/instructor`)**:
   - `Clases`: Define cada clase grupal, su tipo (`TipoClases`), el instructor responsable (`Empleados`), su capacidad máxima y estado (`vigente` / `suspendida`).
   - `Horarios`: Asigna bloques de día de la semana (`1` a `7`), `hora_inicio` y `hora_fin` a cada clase (`programado` / `cancelado`).
   - `Inscripcion_Clases`: Registra qué clientes están inscritos en cada clase y su fecha de inscripción.
7. **Reportes (`/reports`)**:
   - Consolida estadísticas de contratos, ingresos, asistencia y membresías con filtros por periodo (mensual/anual).
   - Muestra gráficos interactivos en la vista web con Chart.js y permite descargar reportes en PDF generados en el servidor con OpenPDF y gráficos embebidos de JFreeChart.
8. **Administración y Catálogos (`/employees`, `/users`, `/payment-methods`, `/catalogo`)**:
   - Permite mantener actualizada la estructura organizacional sin tocar código: cargos de empleados, tipos de documento (con longitud mínima/máxima y si admite caracteres alfanuméricos), tipos de clase y métodos de pago activos/inactivos.

---

## Estructura de la Base de Datos (`gimnasio_db`)

El esquema en SQL Server consta de **14 tablas** organizadas en cuatro grupos:

| Grupo | Tablas | Función principal |
|---|---|---|
| **Catálogos** | `Roles`, `TipoDocumentos`, `Cargos`, `TipoClases`, `MetodosPago`, `Membresias` | Tablas maestras que alimentan formularios, reglas de validación y planes comerciales. |
| **Personas y Acceso** | `Clientes`, `Empleados`, `Usuarios` | Información de socios, personal del gimnasio y credenciales de acceso al sistema. |
| **Operación Comercial** | `Contratos`, `Asistencia` | Suscripciones pagadas, vigencias, cancelaciones y registro diario de ingresos. |
| **Clases Grupales** | `Clases`, `Horarios`, `Inscripcion_Clases` | Oferta de clases, programación semanal e inscripciones de clientes. |

Los archivos SQL incluidos en `sql/` son:
- `sql/schema.sql`: Script DDL completo para crear desde cero la base de datos `gimnasio_db`, las 14 tablas, claves primarias, claves foráneas, restricciones `CHECK`, `UNIQUE` y valores por defecto.
- `sql/seed.sql`: Script opcional con los catálogos iniciales (`Roles`, `TipoDocumentos`, `Cargos`, `MetodosPago`, `TipoClases`) y una plantilla comentada para insertar el primer empleado y usuario administrador.
- `sql/migration_fecha_cancelacion.sql`: Script incremental únicamente para bases de datos antiguas creadas antes de añadir `fecha_cancelacion` en `Contratos` (en `sql/schema.sql` ya viene incluida).

---

## Instalación y Despliegue Local

### Requisitos Previos
- **JDK 21** instalado y configurado en la variable de entorno `JAVA_HOME`.
- **Microsoft SQL Server** ejecutándose en `localhost:1433` (con autenticación SQL Server habilitada).
- **Git** para clonar el repositorio.
- *(Opcional)* **Apache Maven** o **NetBeans** (el proyecto ya incluye `mvnw.cmd`, por lo que no es obligatorio tener Maven instalado).

### Pasos de Instalación

1. **Clonar el repositorio**
   ```powershell
   git clone https://github.com/javichorbb/maxfit-gym-web.git
   cd maxfit-gym-web
   ```

2. **Crear la base de datos en SQL Server**
   Abre SQL Server Management Studio (SSMS) o usa `sqlcmd` y ejecuta en orden:
   1. `sql/schema.sql` para crear `gimnasio_db` y todas sus tablas.
   2. `sql/seed.sql` para cargar los roles y catálogos iniciales.
   3. Para crear tu primer usuario administrador, inserta un registro en `Empleados` y otro en `Usuarios` con rol `ROL-ADMIN` y estado `activo` (el campo `passwordUsuario` debe contener un hash BCrypt válido generado con `PasswordService.hashear("tu_clave")`).

3. **Configurar la conexión a SQL Server**
   Edita `src/main/resources/db.properties` con tus credenciales locales:
   ```properties
   jdbc.url=jdbc:sqlserver://localhost:1433;databaseName=gimnasio_db;encrypt=true;trustServerCertificate=true;loginTimeout=10
   jdbc.user=sa
   jdbc.password=TU_PASSWORD
   ```

4. **Compilar y ejecutar la aplicación**

   **Opción A — Desde la terminal con Tomcat 9 embebido (recomendado para pruebas rápidas):**
   ```powershell
   .\mvnw.cmd package cargo:run
   ```
   *(Si tienes Maven instalado globalmente también funciona `mvn package cargo:run`.)*

   Cuando veas en consola que Tomcat ha iniciado, abre en tu navegador:
   ```text
   http://localhost:8080/Herramientas/
   ```
   Para detener la aplicación, presiona `Ctrl + C` en la terminal.

   **Opción B — Desde NetBeans:**
   Abre el proyecto en NetBeans, haz clic derecho sobre el proyecto y selecciona **Run** (usa `nbactions.xml` para empaquetar el `.war` y desplegarlo en el servidor Tomcat configurado en el IDE).

### Solución de Problemas Comunes
- **Error de conexión a SQL Server**: Verifica que el servicio de SQL Server esté iniciado, que el puerto `1433` esté habilitado en TCP/IP (SQL Server Configuration Manager) y que las credenciales en `db.properties` coincidan.
- **Puerto 8080 ocupado**: Si otro servicio (como un Tomcat externo) usa el puerto `8080`, detén ese servicio o cambia `<cargo.servlet.port>` en `pom.xml`.
- **Error al iniciar sesión**: Confirma que el usuario en `Usuarios` tenga `estado = 'activo'` y que `passwordUsuario` sea un hash BCrypt (comienza por `$2a$` o `$2b$`), no texto plano.

---

## Estructura del Proyecto

```text
maxfit/
├── pom.xml                                  # Dependencias, Java 21 y configuración de Tomcat embebido (Cargo)
├── nbactions.xml                            # Acción Run para despliegue en NetBeans
├── mvnw / mvnw.cmd                          # Maven Wrapper multiplataforma
├── sql/
│   ├── schema.sql                           # Creación completa de gimnasio_db (14 tablas y restricciones)
│   ├── seed.sql                             # Catálogos base y plantilla para usuario administrador
│   └── migration_fecha_cancelacion.sql      # Migración incremental para Contratos
└── src/
    └── main/
        ├── java/com/mycompany/herramientas/
        │   ├── config/                      # DatabaseConnection y constantes globales (AppConfig)
        │   ├── controller/                  # Servlets por módulo (Login, Clients, Contracts, Reports, etc.)
        │   ├── dao/                         # Acceso a datos JDBC e IdGenerator
        │   ├── filter/                      # EncodingFilter, AuthFilter, RoleFilter y CsrfFilter
        │   ├── model/                       # Clases de dominio (Usuario, Cliente, Contrato, Clase, etc.)
        │   └── service/                     # Lógica de negocio (AuthService, PasswordService, PDF, Charts)
        ├── resources/
        │   └── db.properties                # URL JDBC, usuario y contraseña de SQL Server
        └── webapp/
            ├── static/                      # CSS, JavaScript e imágenes de la interfaz
            └── WEB-INF/views/               # Vistas JSP organizadas por módulo
```

---

## Próximas Mejoras

- [ ] Mejorar el diseño y consistencia visual de los modales en todas las vistas.
- [ ] Unificar y optimizar la lógica de validación entre frontend y backend para evitar mensajes duplicados.
- [ ] Completar y optimizar la administración dinámica de roles y secciones de catálogos.
- [ ] Ampliar el módulo de métodos de pago con creación dinámica y control de estado.
- [ ] Estandarizar y verificar la autogeneración de IDs en todas las entidades del sistema.
