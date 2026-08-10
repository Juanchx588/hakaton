-- =====================================================================
-- ANDINO360 - Sistema Integral de Gestión Hotelera
-- Hotel Andino S.A.S.
-- Motor: MySQL 8.0
-- Normalización: 3FN
-- =====================================================================

CREATE DATABASE IF NOT EXISTS andino360
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE andino360;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================================
-- MÓDULO 1: SEGURIDAD Y USUARIOS
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla: roles
-- Roles del sistema (Administrador, Recepcionista, Mesero, Cocina, Caja)
-- ---------------------------------------------------------------------
CREATE TABLE roles (
    id_rol          INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(50)     NOT NULL,
    descripcion     VARCHAR(255)    NULL,
    estado          ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_rol),
    UNIQUE KEY uq_roles_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Catálogo de roles de usuario del sistema';

-- ---------------------------------------------------------------------
-- Tabla: usuarios
-- Usuarios internos del sistema (personal del hotel)
-- ---------------------------------------------------------------------
CREATE TABLE usuarios (
    id_usuario      INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_rol          INT UNSIGNED    NOT NULL,
    nombres         VARCHAR(100)    NOT NULL,
    apellidos       VARCHAR(100)    NOT NULL,
    email           VARCHAR(150)    NOT NULL,
    password_hash   VARCHAR(255)    NOT NULL,
    telefono        VARCHAR(20)     NULL,
    estado          ENUM('ACTIVO','INACTIVO','BLOQUEADO') NOT NULL DEFAULT 'ACTIVO',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_usuario),
    UNIQUE KEY uq_usuarios_email (email),
    KEY idx_usuarios_rol (id_rol),
    CONSTRAINT fk_usuarios_rol
        FOREIGN KEY (id_rol) REFERENCES roles (id_rol)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Usuarios internos (empleados) del sistema';

-- =====================================================================
-- MÓDULO 2: HUÉSPEDES Y HABITACIONES
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla: huespedes
-- ---------------------------------------------------------------------
CREATE TABLE huespedes (
    id_huesped          INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    tipo_documento      ENUM('CC','CE','PASAPORTE','TI','OTRO') NOT NULL DEFAULT 'CC',
    numero_documento    VARCHAR(30)     NOT NULL,
    nombres             VARCHAR(100)    NOT NULL,
    apellidos           VARCHAR(100)    NOT NULL,
    email               VARCHAR(150)    NULL,
    telefono            VARCHAR(20)     NULL,
    nacionalidad        VARCHAR(60)     NULL,
    fecha_nacimiento    DATE            NULL,
    estado              ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_huesped),
    UNIQUE KEY uq_huespedes_documento (tipo_documento, numero_documento)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Huéspedes registrados en el hotel';

-- ---------------------------------------------------------------------
-- Tabla: tipos_habitacion
-- ---------------------------------------------------------------------
CREATE TABLE tipos_habitacion (
    id_tipo_habitacion  INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    nombre              VARCHAR(60)     NOT NULL,
    descripcion         VARCHAR(255)    NULL,
    capacidad_maxima    TINYINT UNSIGNED NOT NULL DEFAULT 1,
    precio_base         DECIMAL(12,2)   NOT NULL,
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_tipo_habitacion),
    UNIQUE KEY uq_tipos_habitacion_nombre (nombre),
    CONSTRAINT chk_tipos_habitacion_precio CHECK (precio_base >= 0),
    CONSTRAINT chk_tipos_habitacion_capacidad CHECK (capacidad_maxima > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Tipos/categorías de habitación (Sencilla, Doble, Suite, etc.)';

-- ---------------------------------------------------------------------
-- Tabla: habitaciones
-- ---------------------------------------------------------------------
CREATE TABLE habitaciones (
    id_habitacion       INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_tipo_habitacion  INT UNSIGNED    NOT NULL,
    numero              VARCHAR(10)     NOT NULL,
    piso                SMALLINT        NOT NULL,
    estado              ENUM('DISPONIBLE','OCUPADA','MANTENIMIENTO','LIMPIEZA') NOT NULL DEFAULT 'DISPONIBLE',
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_habitacion),
    UNIQUE KEY uq_habitaciones_numero (numero),
    KEY idx_habitaciones_tipo (id_tipo_habitacion),
    KEY idx_habitaciones_estado (estado),
    CONSTRAINT fk_habitaciones_tipo
        FOREIGN KEY (id_tipo_habitacion) REFERENCES tipos_habitacion (id_tipo_habitacion)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Habitaciones físicas del hotel';

-- =====================================================================
-- MÓDULO 3: RESERVAS, CHECK-IN Y CHECK-OUT
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla: planes_alimenticios
-- (declarada antes de reservas/check_in por dependencia de check_in)
-- ---------------------------------------------------------------------
CREATE TABLE planes_alimenticios (
    id_plan             INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    nombre              VARCHAR(60)     NOT NULL,
    descripcion         VARCHAR(255)    NULL,
    precio              DECIMAL(12,2)   NOT NULL DEFAULT 0,
    estado              ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_plan),
    UNIQUE KEY uq_planes_nombre (nombre),
    CONSTRAINT chk_planes_precio CHECK (precio >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Planes alimenticios ofrecidos (Desayuno, Todo Incluido, etc.)';

-- ---------------------------------------------------------------------
-- Tabla: reservas
-- ---------------------------------------------------------------------
CREATE TABLE reservas (
    id_reserva          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_huesped          INT UNSIGNED    NOT NULL,
    id_habitacion       INT UNSIGNED    NOT NULL,
    id_usuario          INT UNSIGNED    NOT NULL COMMENT 'Usuario que registró la reserva',
    fecha_reserva        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_entrada        DATE            NOT NULL,
    fecha_salida          DATE            NOT NULL,
    numero_adultos       TINYINT UNSIGNED NOT NULL DEFAULT 1,
    numero_ninos         TINYINT UNSIGNED NOT NULL DEFAULT 0,
    estado               ENUM('PENDIENTE','CONFIRMADA','CANCELADA','COMPLETADA') NOT NULL DEFAULT 'PENDIENTE',
    created_at           DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at           DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_reserva),
    KEY idx_reservas_huesped (id_huesped),
    KEY idx_reservas_habitacion (id_habitacion),
    KEY idx_reservas_usuario (id_usuario),
    KEY idx_reservas_fechas (fecha_entrada, fecha_salida),
    CONSTRAINT fk_reservas_huesped
        FOREIGN KEY (id_huesped) REFERENCES huespedes (id_huesped)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_reservas_habitacion
        FOREIGN KEY (id_habitacion) REFERENCES habitaciones (id_habitacion)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_reservas_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_reservas_fechas CHECK (fecha_salida > fecha_entrada)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Reservas realizadas por huéspedes';

-- ---------------------------------------------------------------------
-- Tabla: check_in
-- Registra la entrada efectiva del huésped y genera el código QR
-- ---------------------------------------------------------------------
CREATE TABLE check_in (
    id_check_in         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_reserva          BIGINT UNSIGNED NOT NULL,
    id_habitacion       INT UNSIGNED    NOT NULL,
    id_huesped          INT UNSIGNED    NOT NULL,
    id_usuario          INT UNSIGNED    NOT NULL COMMENT 'Usuario/recepcionista que realizó el check-in',
    id_plan             INT UNSIGNED    NOT NULL,
    fecha_hora_checkin   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    codigo_qr            VARCHAR(100)    NOT NULL COMMENT 'Código QR único que identifica la estadía activa',
    estado                ENUM('ACTIVO','FINALIZADO','ANULADO') NOT NULL DEFAULT 'ACTIVO',
    created_at            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_check_in),
    UNIQUE KEY uq_check_in_reserva (id_reserva),
    UNIQUE KEY uq_check_in_codigo_qr (codigo_qr),
    KEY idx_check_in_habitacion (id_habitacion),
    KEY idx_check_in_huesped (id_huesped),
    KEY idx_check_in_usuario (id_usuario),
    KEY idx_check_in_plan (id_plan),
    KEY idx_check_in_estado (estado),
    CONSTRAINT fk_check_in_reserva
        FOREIGN KEY (id_reserva) REFERENCES reservas (id_reserva)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_check_in_habitacion
        FOREIGN KEY (id_habitacion) REFERENCES habitaciones (id_habitacion)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_check_in_huesped
        FOREIGN KEY (id_huesped) REFERENCES huespedes (id_huesped)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_check_in_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_check_in_plan
        FOREIGN KEY (id_plan) REFERENCES planes_alimenticios (id_plan)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Registro de check-in (entrada) y generación de QR de estadía';

-- ---------------------------------------------------------------------
-- Tabla: check_out
-- ---------------------------------------------------------------------
CREATE TABLE check_out (
    id_check_out            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_check_in             BIGINT UNSIGNED NOT NULL,
    id_usuario              INT UNSIGNED    NOT NULL COMMENT 'Usuario/recepcionista que realizó el check-out',
    fecha_hora_checkout      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    observaciones             VARCHAR(500)    NULL,
    total_consumos_adicionales DECIMAL(12,2)  NOT NULL DEFAULT 0,
    estado                    ENUM('COMPLETADO','ANULADO') NOT NULL DEFAULT 'COMPLETADO',
    created_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_check_out),
    UNIQUE KEY uq_check_out_check_in (id_check_in),
    KEY idx_check_out_usuario (id_usuario),
    CONSTRAINT fk_check_out_check_in
        FOREIGN KEY (id_check_in) REFERENCES check_in (id_check_in)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_check_out_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_check_out_total CHECK (total_consumos_adicionales >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Registro de check-out (salida) del huésped';

-- =====================================================================
-- MÓDULO 4: PLANES ALIMENTICIOS Y MENÚ
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla: categorias_menu
-- ---------------------------------------------------------------------
CREATE TABLE categorias_menu (
    id_categoria_menu   INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    nombre               VARCHAR(60)     NOT NULL,
    descripcion           VARCHAR(255)    NULL,
    created_at            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_categoria_menu),
    UNIQUE KEY uq_categorias_menu_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Categorías del menú (Desayuno, Almuerzo, Cena, Bebidas, etc.)';

-- ---------------------------------------------------------------------
-- Tabla: beneficios_plan
-- Define qué categorías del menú y cuántas unidades diarias cubre un plan
-- ---------------------------------------------------------------------
CREATE TABLE beneficios_plan (
    id_beneficio         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_plan               INT UNSIGNED    NOT NULL,
    id_categoria_menu     INT UNSIGNED    NOT NULL,
    cantidad_maxima_dia   TINYINT UNSIGNED NOT NULL DEFAULT 1,
    descripcion            VARCHAR(255)    NULL,
    created_at             DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_beneficio),
    UNIQUE KEY uq_beneficios_plan_categoria (id_plan, id_categoria_menu),
    KEY idx_beneficios_plan (id_plan),
    KEY idx_beneficios_categoria (id_categoria_menu),
    CONSTRAINT fk_beneficios_plan
        FOREIGN KEY (id_plan) REFERENCES planes_alimenticios (id_plan)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_beneficios_categoria
        FOREIGN KEY (id_categoria_menu) REFERENCES categorias_menu (id_categoria_menu)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_beneficios_cantidad CHECK (cantidad_maxima_dia > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Beneficios/derechos que cubre cada plan alimenticio por categoría de menú';

-- ---------------------------------------------------------------------
-- Tabla: menu
-- ---------------------------------------------------------------------
CREATE TABLE menu (
    id_menu               INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_categoria_menu      INT UNSIGNED    NOT NULL,
    nombre                  VARCHAR(120)    NOT NULL,
    descripcion              VARCHAR(500)    NULL,
    precio                    DECIMAL(12,2)   NOT NULL DEFAULT 0,
    estado                    ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    created_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_menu),
    KEY idx_menu_categoria (id_categoria_menu),
    KEY idx_menu_estado (estado),
    CONSTRAINT fk_menu_categoria
        FOREIGN KEY (id_categoria_menu) REFERENCES categorias_menu (id_categoria_menu)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_menu_precio CHECK (precio >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Platos y productos ofrecidos en el restaurante';

-- =====================================================================
-- MÓDULO 5: INVENTARIO DE COCINA Y RECETAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla: categorias_productos
-- ---------------------------------------------------------------------
CREATE TABLE categorias_productos (
    id_categoria_producto  INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    nombre                  VARCHAR(60)     NOT NULL,
    descripcion              VARCHAR(255)    NULL,
    created_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_categoria_producto),
    UNIQUE KEY uq_categorias_productos_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Categorías de productos de inventario (Cárnicos, Verduras, Lácteos, etc.)';

-- ---------------------------------------------------------------------
-- Tabla: productos
-- Inventario de insumos/ingredientes de cocina
-- ---------------------------------------------------------------------
CREATE TABLE productos (
    id_producto             INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_categoria_producto    INT UNSIGNED    NOT NULL,
    nombre                    VARCHAR(120)    NOT NULL,
    unidad_medida             ENUM('KG','G','L','ML','UNIDAD','LB','OZ') NOT NULL,
    stock_actual              DECIMAL(12,3)   NOT NULL DEFAULT 0,
    stock_minimo              DECIMAL(12,3)   NOT NULL DEFAULT 0,
    costo_unitario            DECIMAL(12,2)   NOT NULL DEFAULT 0,
    estado                    ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    created_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_producto),
    KEY idx_productos_categoria (id_categoria_producto),
    KEY idx_productos_estado (estado),
    CONSTRAINT fk_productos_categoria
        FOREIGN KEY (id_categoria_producto) REFERENCES categorias_productos (id_categoria_producto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_productos_stock_actual CHECK (stock_actual >= 0),
    CONSTRAINT chk_productos_stock_minimo CHECK (stock_minimo >= 0),
    CONSTRAINT chk_productos_costo CHECK (costo_unitario >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Productos/insumos del inventario de cocina';

-- ---------------------------------------------------------------------
-- Tabla: recetas
-- Relaciona un plato del menú con su receta (1 a 1)
-- ---------------------------------------------------------------------
CREATE TABLE recetas (
    id_receta               INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    id_menu                  INT UNSIGNED    NOT NULL,
    nombre                    VARCHAR(120)    NOT NULL,
    descripcion                VARCHAR(500)    NULL,
    created_at                  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_receta),
    UNIQUE KEY uq_recetas_menu (id_menu),
    CONSTRAINT fk_recetas_menu
        FOREIGN KEY (id_menu) REFERENCES menu (id_menu)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Recetas asociadas a cada plato del menú';

-- ---------------------------------------------------------------------
-- Tabla: detalle_recetas
-- Ingredientes (productos) y cantidades requeridas por receta
-- ---------------------------------------------------------------------
CREATE TABLE detalle_recetas (
    id_detalle_receta         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_receta                  INT UNSIGNED    NOT NULL,
    id_producto                 INT UNSIGNED    NOT NULL,
    cantidad_requerida           DECIMAL(12,3)   NOT NULL,
    unidad_medida                 ENUM('KG','G','L','ML','UNIDAD','LB','OZ') NOT NULL,
    created_at                     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_detalle_receta),
    UNIQUE KEY uq_detalle_recetas_receta_producto (id_receta, id_producto),
    KEY idx_detalle_recetas_receta (id_receta),
    KEY idx_detalle_recetas_producto (id_producto),
    CONSTRAINT fk_detalle_recetas_receta
        FOREIGN KEY (id_receta) REFERENCES recetas (id_receta)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_recetas_producto
        FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_detalle_recetas_cantidad CHECK (cantidad_requerida > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Detalle de ingredientes y cantidades por receta';

-- =====================================================================
-- MÓDULO 6: CONSUMOS EN RESTAURANTE
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla: consumos
-- Registra cada consumo escaneado por QR en el restaurante
-- ---------------------------------------------------------------------
CREATE TABLE consumos (
    id_consumo               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_check_in               BIGINT UNSIGNED NOT NULL,
    id_menu                    INT UNSIGNED    NOT NULL,
    id_usuario                  INT UNSIGNED    NOT NULL COMMENT 'Usuario/mesero que registró el consumo',
    fecha_hora                   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cantidad                      SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    cubierto_por_plan              TINYINT(1)      NOT NULL DEFAULT 1 COMMENT '1 = incluido en el plan, 0 = genera cobro adicional',
    valor_cobrado                   DECIMAL(12,2)   NOT NULL DEFAULT 0,
    estado                           ENUM('VALIDADO','RECHAZADO','ANULADO') NOT NULL DEFAULT 'VALIDADO',
    observaciones                     VARCHAR(255)    NULL,
    created_at                         DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                         DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_consumo),
    KEY idx_consumos_check_in (id_check_in),
    KEY idx_consumos_menu (id_menu),
    KEY idx_consumos_usuario (id_usuario),
    KEY idx_consumos_fecha (fecha_hora),
    KEY idx_consumos_estado (estado),
    CONSTRAINT fk_consumos_check_in
        FOREIGN KEY (id_check_in) REFERENCES check_in (id_check_in)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_consumos_menu
        FOREIGN KEY (id_menu) REFERENCES menu (id_menu)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_consumos_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_consumos_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_consumos_valor CHECK (valor_cobrado >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Consumos de restaurante validados vía escaneo de QR';

-- ---------------------------------------------------------------------
-- Tabla: movimientos_inventario
-- Registra las entradas, salidas y ajustes de inventario.
-- Las salidas por consumo se enlazan al consumo que las originó.
-- ---------------------------------------------------------------------
CREATE TABLE movimientos_inventario (
    id_movimiento             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_producto                 INT UNSIGNED    NOT NULL,
    id_usuario                    INT UNSIGNED    NOT NULL COMMENT 'Usuario responsable del movimiento',
    id_consumo                     BIGINT UNSIGNED NULL COMMENT 'Consumo que originó la salida automática (si aplica)',
    tipo_movimiento                  ENUM('ENTRADA','SALIDA','AJUSTE') NOT NULL,
    cantidad                          DECIMAL(12,3)   NOT NULL,
    motivo                              VARCHAR(255)    NULL,
    fecha_hora                            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at                              DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                              DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_movimiento),
    KEY idx_movimientos_producto (id_producto),
    KEY idx_movimientos_usuario (id_usuario),
    KEY idx_movimientos_consumo (id_consumo),
    KEY idx_movimientos_tipo (tipo_movimiento),
    KEY idx_movimientos_fecha (fecha_hora),
    CONSTRAINT fk_movimientos_producto
        FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_movimientos_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_movimientos_consumo
        FOREIGN KEY (id_consumo) REFERENCES consumos (id_consumo)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_movimientos_cantidad CHECK (cantidad > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Movimientos de inventario (entradas, salidas y ajustes)';

-- =====================================================================
-- MÓDULO 7: FLUJO DE CAJA
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabla: flujo_caja
-- Cabecera de caja diaria (apertura y cierre)
-- ---------------------------------------------------------------------
CREATE TABLE flujo_caja (
    id_flujo_caja             INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    fecha                       DATE            NOT NULL,
    id_usuario_apertura           INT UNSIGNED    NOT NULL,
    id_usuario_cierre               INT UNSIGNED    NULL,
    monto_apertura                    DECIMAL(14,2)   NOT NULL DEFAULT 0,
    monto_cierre                        DECIMAL(14,2)   NULL,
    estado                                ENUM('ABIERTA','CERRADA') NOT NULL DEFAULT 'ABIERTA',
    observaciones                          VARCHAR(255)    NULL,
    created_at                              DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                                DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_flujo_caja),
    UNIQUE KEY uq_flujo_caja_fecha (fecha),
    KEY idx_flujo_caja_usuario_apertura (id_usuario_apertura),
    KEY idx_flujo_caja_usuario_cierre (id_usuario_cierre),
    KEY idx_flujo_caja_estado (estado),
    CONSTRAINT fk_flujo_caja_usuario_apertura
        FOREIGN KEY (id_usuario_apertura) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_flujo_caja_usuario_cierre
        FOREIGN KEY (id_usuario_cierre) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_flujo_caja_montos CHECK (monto_apertura >= 0 AND (monto_cierre IS NULL OR monto_cierre >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Cabecera de caja diaria del hotel (apertura y cierre)';

-- ---------------------------------------------------------------------
-- Tabla: ingresos
-- Movimientos de ingreso de caja (incluye cobros por consumos adicionales)
-- ---------------------------------------------------------------------
CREATE TABLE ingresos (
    id_ingreso                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_flujo_caja                 INT UNSIGNED    NOT NULL,
    id_consumo                       BIGINT UNSIGNED NULL COMMENT 'Consumo que originó el ingreso (si aplica)',
    id_usuario                          INT UNSIGNED    NOT NULL,
    concepto                              VARCHAR(150)    NOT NULL,
    monto                                    DECIMAL(14,2)   NOT NULL,
    metodo_pago                                ENUM('EFECTIVO','TARJETA','TRANSFERENCIA','OTRO') NOT NULL DEFAULT 'EFECTIVO',
    fecha_hora                                   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at                                     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                                       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_ingreso),
    KEY idx_ingresos_flujo_caja (id_flujo_caja),
    KEY idx_ingresos_consumo (id_consumo),
    KEY idx_ingresos_usuario (id_usuario),
    KEY idx_ingresos_fecha (fecha_hora),
    CONSTRAINT fk_ingresos_flujo_caja
        FOREIGN KEY (id_flujo_caja) REFERENCES flujo_caja (id_flujo_caja)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ingresos_consumo
        FOREIGN KEY (id_consumo) REFERENCES consumos (id_consumo)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_ingresos_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ingresos_monto CHECK (monto > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Registros de ingresos de caja, incluyendo cobros por consumos adicionales';

-- ---------------------------------------------------------------------
-- Tabla: egresos
-- Movimientos de egreso de caja
-- ---------------------------------------------------------------------
CREATE TABLE egresos (
    id_egreso                   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_flujo_caja                   INT UNSIGNED    NOT NULL,
    id_usuario                         INT UNSIGNED    NOT NULL,
    concepto                             VARCHAR(150)    NOT NULL,
    categoria_egreso                       VARCHAR(80)     NULL,
    monto                                    DECIMAL(14,2)   NOT NULL,
    fecha_hora                                 DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at                                   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                                     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_egreso),
    KEY idx_egresos_flujo_caja (id_flujo_caja),
    KEY idx_egresos_usuario (id_usuario),
    KEY idx_egresos_fecha (fecha_hora),
    CONSTRAINT fk_egresos_flujo_caja
        FOREIGN KEY (id_flujo_caja) REFERENCES flujo_caja (id_flujo_caja)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_egresos_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_egresos_monto CHECK (monto > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Registros de egresos de caja';// Manejador del Login
document.addEventListener('DOMContentLoaded', () => {
    const loginForm = document.getElementById('loginForm');
    if (loginForm) {
        loginForm.addEventListener('submit', (e) => {
            e.preventDefault();
            window.location.href = 'dashboard.html';
        });
    }
});

// Simulación de Escaneo de QR en Restaurante
function simularEscaneoQR() {
    const qrResult = document.getElementById('qrResult');
    const scanBtn = document.getElementById('btnScan');
    
    if (qrResult && scanBtn) {
        scanBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span> Escaneando...';
        scanBtn.disabled = true;

        setTimeout(() => {
            scanBtn.innerHTML = '<i class="bi bi-qr-code-scan me-2"></i> Escanear Código QR';
            scanBtn.disabled = false;
            qrResult.classList.remove('d-none');
        }, 1200);
    }
}

// Simulación de Registro de Pedido
function registrarPedido() {
    alert('✅ Pedido registrado con éxito. Se ha descontado del inventario y validado el beneficio del huésped.');
    window.location.href = 'inventario.html';
}

// Simulación de Registro de Huésped
function guardarHuesped(event) {
    event.preventDefault();
    alert('✅ Huésped registrado exitosamente en el sistema.');
    window.location.href = 'checkin.html';
}

-- =====================================================================
-- FIN DEL SCRIPT
-- =====================================================================