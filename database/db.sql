-- ============================================================================
-- SCRIPT DE CREACIÓN DE BASE DE DATOS (POSTGRESQL / PGADMIN 4)
-- Sistema de Gestión Administrativa Local: Inventario, Mantenimiento y Manuales
-- ============================================================================

BEGIN;

-- ============================================================================
-- GRUPO 1: CATÁLOGOS BASE
-- ============================================================================

CREATE TABLE Departamento (
    Id_departamento smallserial PRIMARY KEY,
    Nombre_departamento varchar(50) NOT NULL UNIQUE,
    Estado_departamento boolean NOT NULL DEFAULT true
);

CREATE TABLE Area (
    Id_area smallserial PRIMARY KEY,
    Nombre_area varchar(50) NOT NULL UNIQUE,
    Estado_area boolean NOT NULL DEFAULT true
);

CREATE TABLE Tipo (
    Id_tipo smallserial PRIMARY KEY,
    Nombre_tipo varchar(50) NOT NULL UNIQUE,
    Estado_tipo boolean NOT NULL DEFAULT true
);

CREATE TABLE Marca (
    Id_marca smallserial PRIMARY KEY,
    Nombre_marca varchar(50) NOT NULL UNIQUE,
    Estado_marca boolean NOT NULL DEFAULT true
);

CREATE TABLE Color (
    Id_color smallserial PRIMARY KEY,
    Nombre_color varchar(30) NOT NULL UNIQUE,
    Estado_color boolean NOT NULL DEFAULT true
);

-- ============================================================================
-- GRUPO 2: SEGURIDAD Y PERSONAL DE MANTENIMIENTO
-- ============================================================================

CREATE TABLE Rol (
    Id_rol smallserial PRIMARY KEY,
    Nombre_rol varchar(50) NOT NULL UNIQUE,
    Estado_rol boolean NOT NULL DEFAULT true,
    Creado_rol timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE Personal_mantenimiento (
    Id_personal_mantenimiento bigserial PRIMARY KEY,
    Nombre_personal_mantenimiento varchar(50) NOT NULL,
    Apellido_personal_mantenimiento varchar(50) NOT NULL,
    Id_departamento smallint NOT NULL REFERENCES Departamento(Id_departamento) ON DELETE RESTRICT,
    Estado_personal_mantenimiento boolean NOT NULL DEFAULT true,
    Creado_personal_mantenimiento timestamptz NOT NULL DEFAULT now(),
    Actualizado_personal_mantenimiento timestamptz
);

CREATE TABLE Usuario (
    Id_usuario bigserial PRIMARY KEY,
    Nombre_usuario varchar(50) NOT NULL,
    Apellido_usuario varchar(50) NOT NULL,
    Username_usuario varchar(50) NOT NULL UNIQUE,
    Contrasena_usuario text NOT NULL,
    Id_rol smallint NOT NULL REFERENCES Rol(Id_rol) ON DELETE RESTRICT,
    Id_personal_mantenimiento bigint NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Estado_usuario boolean NOT NULL DEFAULT true,
    Ultimo_acceso_usuario timestamptz,
    Creado_usuario timestamptz NOT NULL DEFAULT now(),
    Actualizado_usuario timestamptz
);

CREATE TABLE Permisos_personal_mantenimiento (
    Id_permisos_personal_mantenimiento bigserial PRIMARY KEY,
    Id_personal_mantenimiento bigint NOT NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Tipo_permiso varchar(30) NOT NULL CHECK (Tipo_permiso IN ('vacaciones', 'reposo_medico', 'permiso_personal', 'otro')),
    Razon_permisos_personal_mantenimiento varchar(120) NOT NULL,
    Es_indefinido boolean NOT NULL DEFAULT false,
    Fecha_inicio_permisos_personal_mantenimiento date NOT NULL,
    Fecha_fin_permisos_personal_mantenimiento date NULL,
    Id_usuario bigint NOT NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Creado_permisos_personal_mantenimiento timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_permiso_fechas CHECK (
        (Es_indefinido = true AND Fecha_fin_permisos_personal_mantenimiento IS NULL)
        OR
        (Es_indefinido = false AND Fecha_fin_permisos_personal_mantenimiento IS NOT NULL
         AND Fecha_fin_permisos_personal_mantenimiento >= Fecha_inicio_permisos_personal_mantenimiento)
    )
);

-- ============================================================================
-- GRUPO 3: ACTIVOS / INVENTARIO
-- ============================================================================

CREATE TABLE Inventario_planta (
    Id_inventario_planta bigserial PRIMARY KEY,
    Id_departamento smallint NOT NULL REFERENCES Departamento(Id_departamento) ON DELETE RESTRICT,
    Id_area smallint NOT NULL REFERENCES Area(Id_area) ON DELETE RESTRICT,
    Id_tipo smallint NOT NULL REFERENCES Tipo(Id_tipo) ON DELETE RESTRICT,
    Id_marca smallint NOT NULL REFERENCES Marca(Id_marca) ON DELETE RESTRICT,
    Id_color smallint NOT NULL REFERENCES Color(Id_color) ON DELETE RESTRICT,
    Modelo_inventario varchar(80) NOT NULL,
    Codigo_bien varchar(30) NOT NULL UNIQUE,
    Serial varchar(60) NOT NULL UNIQUE,
    Especificaciones_tecnicas text,
    Estado_inventario boolean NOT NULL DEFAULT true,
    Fecha_ultimo_mantenimiento date NULL,
    Creado_inventario timestamptz NOT NULL DEFAULT now(),
    Actualizado_inventario timestamptz
);

-- ============================================================================
-- GRUPO 4: PLANES Y PLANTILLAS BASE
-- ============================================================================

CREATE TABLE Plan_mantenimiento (
    Id_plan bigserial PRIMARY KEY,
    Nombre_plan varchar(100) NOT NULL UNIQUE,
    Descripcion_plan text,
    Duracion_semanas_default smallint NOT NULL DEFAULT 13 CHECK (Duracion_semanas_default >= 1),
    Estado_plan varchar(20) NOT NULL DEFAULT 'activo' CHECK (Estado_plan IN ('activo', 'inactivo', 'archivado')),
    Fecha_ultimo_ciclo_cerrado date NULL,
    Total_ciclos_generados int NOT NULL DEFAULT 0 CHECK (Total_ciclos_generados >= 0),
    Id_usuario bigint NOT NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Creado_plan timestamptz NOT NULL DEFAULT now(),
    Actualizado_plan timestamptz
);

CREATE TABLE Base_mantenimiento_preventivo (
    Id_base_mantenimiento_preventivo bigserial PRIMARY KEY,
    Id_plan bigint NOT NULL REFERENCES Plan_mantenimiento(Id_plan) ON DELETE RESTRICT,
    Nombre_base_mantenimiento_preventivo varchar(80) NOT NULL,
    Descripcion_base_mantenimiento_preventivo text NOT NULL,
    Semana_base_mantenimiento_preventivo smallint NOT NULL CHECK (Semana_base_mantenimiento_preventivo >= 1),
    Id_personal_mantenimiento bigint NOT NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Estado_base_mantenimiento_preventivo boolean NOT NULL DEFAULT true,
    Creado_base_mantenimiento_preventivo timestamptz NOT NULL DEFAULT now(),
    Actualizado_base_mantenimiento_preventivo timestamptz
);

CREATE TABLE Detalle_base_mantenimiento_preventivo (
    Id_detalle_base_mantenimiento_preventivo bigserial PRIMARY KEY,
    Id_base_mantenimiento_preventivo bigint NOT NULL REFERENCES Base_mantenimiento_preventivo(Id_base_mantenimiento_preventivo) ON DELETE RESTRICT,
    Id_inventario_planta bigint NOT NULL REFERENCES Inventario_planta(Id_inventario_planta) ON DELETE RESTRICT,
    CONSTRAINT uq_detalle_base_equipo UNIQUE (Id_base_mantenimiento_preventivo, Id_inventario_planta)
);

-- ============================================================================
-- GRUPO 5: CICLOS, SEMANAS Y PAUSAS
-- ============================================================================

CREATE TABLE Ciclo (
    Id_ciclo bigserial PRIMARY KEY,
    Id_plan bigint NOT NULL REFERENCES Plan_mantenimiento(Id_plan) ON DELETE RESTRICT,
    Numero_ciclo varchar(30) NOT NULL,
    Duracion_semanas_ciclo smallint NOT NULL CHECK (Duracion_semanas_ciclo >= 1),
    Fecha_inicio_ciclo date NOT NULL,
    Fecha_fin_ciclo date NOT NULL CHECK (Fecha_fin_ciclo >= Fecha_inicio_ciclo),
    Zona_horaria_ciclo varchar(50) NOT NULL DEFAULT 'America/Caracas',
    Estado_ciclo varchar(20) NOT NULL CHECK (Estado_ciclo IN ('planificado', 'activo', 'pausado', 'cerrado', 'cancelado')),
    Motivo_cancelacion_ciclo text NULL,
    Id_usuario bigint NOT NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Creado_ciclo timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_plan_numero_ciclo UNIQUE (Id_plan, Numero_ciclo)
);

CREATE TABLE Ciclo_semana (
    Id_ciclo_semana bigserial PRIMARY KEY,
    Id_ciclo bigint NOT NULL REFERENCES Ciclo(Id_ciclo) ON DELETE RESTRICT,
    Numero_semana smallint NOT NULL CHECK (Numero_semana >= 1),
    Fecha_inicio_semana date NOT NULL,
    Fecha_fin_semana date NOT NULL CHECK (Fecha_fin_semana >= Fecha_inicio_semana),
    CONSTRAINT uq_ciclo_numero_semana UNIQUE (Id_ciclo, Numero_semana)
);

CREATE TABLE Pausa_ciclo (
    Id_pausa_ciclo bigserial PRIMARY KEY,
    Id_ciclo bigint NOT NULL REFERENCES Ciclo(Id_ciclo) ON DELETE RESTRICT,
    Fecha_pausa timestamptz NOT NULL DEFAULT now(),
    Fecha_reanudacion timestamptz NULL CHECK (Fecha_reanudacion IS NULL OR Fecha_reanudacion >= Fecha_pausa),
    Motivo_pausa text NOT NULL,
    Id_usuario bigint NOT NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Id_usuario_reanuda bigint NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT
);

-- ============================================================================
-- GRUPO 6: EJECUCIÓN, REPROGRAMACIONES, PENDIENTES Y EVENTOS
-- ============================================================================

CREATE TABLE Ocurrencia_tarea (
    Id_ocurrencia_tarea bigserial PRIMARY KEY,
    Id_base_mantenimiento_preventivo bigint NOT NULL REFERENCES Base_mantenimiento_preventivo(Id_base_mantenimiento_preventivo) ON DELETE RESTRICT,
    Id_ciclo bigint NOT NULL REFERENCES Ciclo(Id_ciclo) ON DELETE RESTRICT,
    Id_ciclo_semana bigint NOT NULL REFERENCES Ciclo_semana(Id_ciclo_semana) ON DELETE RESTRICT,
    Semana_planificada smallint NOT NULL CHECK (Semana_planificada >= 1),
    Semana_programada smallint NOT NULL CHECK (Semana_programada >= 1),
    Fecha_inicio_ocurrencia date NOT NULL,
    Fecha_fin_ocurrencia date NOT NULL CHECK (Fecha_fin_ocurrencia >= Fecha_inicio_ocurrencia),
    Estado_ocurrencia varchar(20) NOT NULL CHECK (Estado_ocurrencia IN ('pendiente', 'en_progreso', 'parcial', 'completada', 'atrasada', 'cancelada')),
    Id_personal_mantenimiento bigint NOT NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Id_ocurrencia_tarea_origen bigint NULL REFERENCES Ocurrencia_tarea(Id_ocurrencia_tarea) ON DELETE RESTRICT,
    Creado_ocurrencia timestamptz NOT NULL DEFAULT now(),
    Actualizado_ocurrencia timestamptz
);

CREATE TABLE Ocurrencia_tarea_equipo (
    Id_ocurrencia_tarea_equipo bigserial PRIMARY KEY,
    Id_ocurrencia_tarea bigint NOT NULL REFERENCES Ocurrencia_tarea(Id_ocurrencia_tarea) ON DELETE RESTRICT,
    Id_inventario_planta bigint NOT NULL REFERENCES Inventario_planta(Id_inventario_planta) ON DELETE RESTRICT,
    Id_personal_mantenimiento bigint NOT NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Estado_ocurrencia_equipo varchar(20) NOT NULL CHECK (Estado_ocurrencia_equipo IN ('pendiente', 'en_espera', 'en_proceso', 'completado', 'atrasado', 'arrastrado')),
    Fecha_limite_equipo date NOT NULL,
    Fecha_completado_equipo timestamptz NULL,
    Id_personal_mantenimiento_ejecutor bigint NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Observaciones_equipo text,
    CONSTRAINT uq_ocurrencia_equipo UNIQUE (Id_ocurrencia_tarea, Id_inventario_planta)
);

CREATE TABLE Reprogramacion_tarea (
    Id_reprogramacion bigserial PRIMARY KEY,
    Id_ocurrencia_tarea bigint NOT NULL REFERENCES Ocurrencia_tarea(Id_ocurrencia_tarea) ON DELETE RESTRICT,
    Semana_anterior smallint NOT NULL CHECK (Semana_anterior >= 1),
    Semana_nueva smallint NOT NULL CHECK (Semana_nueva >= 1),
    Motivo_reprogramacion text NOT NULL,
    Id_usuario bigint NOT NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Fecha_hora_reprogramacion timestamptz NOT NULL DEFAULT now()
);

-- Se crea primero Evento_mantenimiento y luego Pendiente_equipo;
-- la FK cruzada entre ambas se agrega inmediatamente después con ALTER TABLE.
CREATE TABLE Evento_mantenimiento (
    Id_evento_mantenimiento bigserial PRIMARY KEY,
    Id_inventario_planta bigint NOT NULL REFERENCES Inventario_planta(Id_inventario_planta) ON DELETE RESTRICT,
    Tipo_evento varchar(20) NOT NULL CHECK (Tipo_evento IN ('preventivo', 'correctivo')),
    Id_ocurrencia_tarea_equipo bigint NULL REFERENCES Ocurrencia_tarea_equipo(Id_ocurrencia_tarea_equipo) ON DELETE RESTRICT,
    Id_pendiente_equipo bigint NULL,
    Id_personal_mantenimiento bigint NOT NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Fecha_hora_ejecucion timestamptz NOT NULL,
    Descripcion_evento text NOT NULL,
    Observaciones_evento text,
    Id_usuario bigint NOT NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Creado_evento timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_evento_origen CHECK (
        (Tipo_evento = 'correctivo' AND Id_ocurrencia_tarea_equipo IS NULL)
        OR
        (Tipo_evento = 'preventivo' AND (Id_ocurrencia_tarea_equipo IS NOT NULL OR Id_pendiente_equipo IS NOT NULL))
    )
);

CREATE TABLE Pendiente_equipo (
    Id_pendiente_equipo bigserial PRIMARY KEY,
    Id_inventario_planta bigint NOT NULL REFERENCES Inventario_planta(Id_inventario_planta) ON DELETE RESTRICT,
    Id_plan bigint NULL REFERENCES Plan_mantenimiento(Id_plan) ON DELETE RESTRICT,
    Id_ciclo bigint NULL REFERENCES Ciclo(Id_ciclo) ON DELETE RESTRICT,
    Id_ocurrencia_tarea_equipo bigint NULL REFERENCES Ocurrencia_tarea_equipo(Id_ocurrencia_tarea_equipo) ON DELETE RESTRICT,
    Fecha_limite_original date NULL,
    Fecha_ingreso_pendiente timestamptz NOT NULL DEFAULT now(),
    Estado_pendiente_equipo varchar(20) NOT NULL CHECK (Estado_pendiente_equipo IN ('pendiente', 'en_espera', 'en_proceso', 'completado', 'cancelado')),
    Id_personal_mantenimiento bigint NOT NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Id_personal_mantenimiento_ejecutor bigint NULL REFERENCES Personal_mantenimiento(Id_personal_mantenimiento) ON DELETE RESTRICT,
    Fecha_completado_pendiente timestamptz NULL,
    Id_evento_mantenimiento bigint NULL REFERENCES Evento_mantenimiento(Id_evento_mantenimiento) ON DELETE RESTRICT,
    Motivo_ingreso varchar(30) NOT NULL CHECK (Motivo_ingreso IN ('atraso', 'vacaciones', 'reposo_medico', 'fuerza_mayor', 'otro')),
    Diferido_proximo_ciclo boolean NOT NULL DEFAULT false,
    Observaciones_pendiente text
);

ALTER TABLE Evento_mantenimiento
    ADD CONSTRAINT fk_evento_pendiente_equipo
    FOREIGN KEY (Id_pendiente_equipo)
    REFERENCES Pendiente_equipo(Id_pendiente_equipo)
    ON DELETE RESTRICT;

-- ============================================================================
-- GRUPO 7: AUDITORÍA
-- ============================================================================

CREATE TABLE Bitacora_cambio (
    Id_bitacora bigserial PRIMARY KEY,
    Tabla_afectada varchar(60) NOT NULL,
    Id_registro_afectado varchar(60) NOT NULL,
    Accion_bitacora varchar(10) NOT NULL CHECK (Accion_bitacora IN ('INSERT', 'UPDATE', 'DELETE')),
    Id_usuario bigint NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Fecha_hora_bitacora timestamptz NOT NULL DEFAULT now(),
    Valores_anteriores jsonb,
    Valores_nuevos jsonb,
    Motivo_bitacora text,
    Id_transaccion uuid
);

-- ============================================================================
-- GRUPO 8: DOCUMENTACIÓN / MANUALES DE PROCEDIMIENTO
-- ============================================================================

CREATE TABLE Manual_procedimiento (
    Id_manual bigserial PRIMARY KEY,
    Codigo_manual varchar(40) NOT NULL UNIQUE,
    Titulo_manual varchar(120) NOT NULL,
    Descripcion_manual text NULL,
    Version_manual varchar(20) NOT NULL DEFAULT '1.0',
    Nombre_archivo_original varchar(150) NOT NULL,
    Ruta_archivo_pdf text NOT NULL,
    Tamano_bytes bigint NOT NULL CHECK (Tamano_bytes > 0),
    Hash_archivo varchar(64) NULL,
    Id_departamento smallint NULL REFERENCES Departamento(Id_departamento) ON DELETE RESTRICT,
    Id_tipo smallint NULL REFERENCES Tipo(Id_tipo) ON DELETE RESTRICT,
    Estado_manual boolean NOT NULL DEFAULT true,
    Id_usuario bigint NOT NULL REFERENCES Usuario(Id_usuario) ON DELETE RESTRICT,
    Creado_manual timestamptz NOT NULL DEFAULT now(),
    Actualizado_manual timestamptz
);

-- ============================================================================
-- ÍNDICES DE RENDIMIENTO E INTEGRIDAD PARCIAL
-- ============================================================================

-- Evita dos pausas abiertas simultáneamente en un mismo ciclo
CREATE UNIQUE INDEX uq_pausa_abierta_ciclo
    ON Pausa_ciclo (Id_ciclo)
    WHERE Fecha_reanudacion IS NULL;

-- Evita duplicar un pendiente activo para la misma ocurrencia de equipo
CREATE UNIQUE INDEX uq_pendiente_activo_ocurrencia_equipo
    ON Pendiente_equipo (Id_ocurrencia_tarea_equipo)
    WHERE Id_ocurrencia_tarea_equipo IS NOT NULL
      AND Estado_pendiente_equipo IN ('pendiente', 'en_espera', 'en_proceso');

-- Índices para consultas rápidas de tableros, filtros y cierre de ciclo
CREATE INDEX idx_inventario_filtros
    ON Inventario_planta (Id_departamento, Id_area, Id_tipo, Estado_inventario);

CREATE INDEX idx_ocurrencia_ciclo_estado
    ON Ocurrencia_tarea (Id_ciclo, Estado_ocurrencia, Semana_programada);

CREATE INDEX idx_ocurrencia_equipo_estado
    ON Ocurrencia_tarea_equipo (Id_ocurrencia_tarea, Estado_ocurrencia_equipo, Id_personal_mantenimiento);

CREATE INDEX idx_pendiente_cierre_ciclo
    ON Pendiente_equipo (Id_ciclo, Estado_pendiente_equipo, Diferido_proximo_ciclo);

CREATE INDEX idx_evento_inventario_fecha
    ON Evento_mantenimiento (Id_inventario_planta, Fecha_hora_ejecucion DESC);

CREATE INDEX idx_manual_filtros
    ON Manual_procedimiento (Id_departamento, Id_tipo, Estado_manual);

CREATE INDEX idx_bitacora_tabla_fecha
    ON Bitacora_cambio (Tabla_afectada, Fecha_hora_bitacora DESC);

-- ============================================================================
-- TRIGGERS DE AUTOMATIZACIÓN (FECHA DE ACTUALIZACIÓN Y ÚLTIMO MANTENIMIENTO)
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_actualizar_fecha_ultimo_mantenimiento()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE Inventario_planta
    SET Fecha_ultimo_mantenimiento = GREATEST(
            COALESCE(Fecha_ultimo_mantenimiento, NEW.Fecha_hora_ejecucion::date),
            NEW.Fecha_hora_ejecucion::date
        ),
        Actualizado_inventario = now()
    WHERE Id_inventario_planta = NEW.Id_inventario_planta;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_evento_actualiza_inventario
AFTER INSERT ON Evento_mantenimiento
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_fecha_ultimo_mantenimiento();

COMMIT;