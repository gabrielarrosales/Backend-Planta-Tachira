CREATE DATABASE "BdPlantaTachira" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'Spanish_Venezuela.1252';
CREATE FUNCTION public.fn_actualizar_fecha_ultimo_mantenimiento() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
$$;
CREATE TABLE public.area (
    id_area smallint NOT NULL,
    nombre_area character varying(50) NOT NULL,
    estado_area boolean DEFAULT true NOT NULL
);
CREATE SEQUENCE public.area_id_area_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.area_id_area_seq OWNED BY public.area.id_area;
CREATE TABLE public.base_mantenimiento_preventivo (
    id_base_mantenimiento_preventivo bigint CONSTRAINT base_mantenimiento_preventi_id_base_mantenimiento_prev_not_null NOT NULL,
    id_plan bigint NOT NULL,
    nombre_base_mantenimiento_preventivo character varying(80) CONSTRAINT base_mantenimiento_preventi_nombre_base_mantenimiento__not_null NOT NULL,
    descripcion_base_mantenimiento_preventivo text CONSTRAINT base_mantenimiento_preventi_descripcion_base_mantenimi_not_null NOT NULL,
    semana_base_mantenimiento_preventivo smallint CONSTRAINT base_mantenimiento_preventi_semana_base_mantenimiento__not_null NOT NULL,
    id_personal_mantenimiento bigint CONSTRAINT base_mantenimiento_preventiv_id_personal_mantenimiento_not_null NOT NULL,
    estado_base_mantenimiento_preventivo boolean DEFAULT true CONSTRAINT base_mantenimiento_preventi_estado_base_mantenimiento__not_null NOT NULL,
    creado_base_mantenimiento_preventivo timestamp with time zone DEFAULT now() CONSTRAINT base_mantenimiento_preventi_creado_base_mantenimiento__not_null NOT NULL,
    actualizado_base_mantenimiento_preventivo timestamp with time zone,
    CONSTRAINT base_mantenimiento_preventiv_semana_base_mantenimiento_pr_check CHECK ((semana_base_mantenimiento_preventivo >= 1))
);
CREATE SEQUENCE public.base_mantenimiento_preventivo_id_base_mantenimiento_prevent_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.base_mantenimiento_preventivo_id_base_mantenimiento_prevent_seq OWNED BY public.base_mantenimiento_preventivo.id_base_mantenimiento_preventivo;
CREATE TABLE public.bitacora_cambio (
    id_bitacora bigint NOT NULL,
    tabla_afectada character varying(60) NOT NULL,
    id_registro_afectado character varying(60) NOT NULL,
    accion_bitacora character varying(10) NOT NULL,
    id_usuario bigint,
    fecha_hora_bitacora timestamp with time zone DEFAULT now() NOT NULL,
    valores_anteriores jsonb,
    valores_nuevos jsonb,
    motivo_bitacora text,
    id_transaccion uuid,
    CONSTRAINT bitacora_cambio_accion_bitacora_check CHECK (((accion_bitacora)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying])::text[])))
);
CREATE SEQUENCE public.bitacora_cambio_id_bitacora_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.bitacora_cambio_id_bitacora_seq OWNED BY public.bitacora_cambio.id_bitacora;
CREATE TABLE public.ciclo (
    id_ciclo bigint NOT NULL,
    id_plan bigint NOT NULL,
    numero_ciclo character varying(30) NOT NULL,
    duracion_semanas_ciclo smallint NOT NULL,
    fecha_inicio_ciclo date NOT NULL,
    fecha_fin_ciclo date NOT NULL,
    zona_horaria_ciclo character varying(50) DEFAULT 'America/Caracas'::character varying NOT NULL,
    estado_ciclo character varying(20) NOT NULL,
    motivo_cancelacion_ciclo text,
    id_usuario bigint NOT NULL,
    creado_ciclo timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ciclo_check CHECK ((fecha_fin_ciclo >= fecha_inicio_ciclo)),
    CONSTRAINT ciclo_duracion_semanas_ciclo_check CHECK ((duracion_semanas_ciclo >= 1)),
    CONSTRAINT ciclo_estado_ciclo_check CHECK (((estado_ciclo)::text = ANY ((ARRAY['planificado'::character varying, 'activo'::character varying, 'pausado'::character varying, 'cerrado'::character varying, 'cancelado'::character varying])::text[])))
);
CREATE SEQUENCE public.ciclo_id_ciclo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.ciclo_id_ciclo_seq OWNED BY public.ciclo.id_ciclo;
CREATE TABLE public.ciclo_semana (
    id_ciclo_semana bigint NOT NULL,
    id_ciclo bigint NOT NULL,
    numero_semana smallint NOT NULL,
    fecha_inicio_semana date NOT NULL,
    fecha_fin_semana date NOT NULL,
    CONSTRAINT ciclo_semana_check CHECK ((fecha_fin_semana >= fecha_inicio_semana)),
    CONSTRAINT ciclo_semana_numero_semana_check CHECK ((numero_semana >= 1))
);
CREATE SEQUENCE public.ciclo_semana_id_ciclo_semana_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.ciclo_semana_id_ciclo_semana_seq OWNED BY public.ciclo_semana.id_ciclo_semana;
CREATE TABLE public.color (
    id_color smallint NOT NULL,
    nombre_color character varying(30) NOT NULL,
    estado_color boolean DEFAULT true NOT NULL
);
CREATE SEQUENCE public.color_id_color_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.color_id_color_seq OWNED BY public.color.id_color;
CREATE TABLE public.departamento (
    id_departamento smallint NOT NULL,
    nombre_departamento character varying(50) NOT NULL,
    estado_departamento boolean DEFAULT true NOT NULL
);
CREATE SEQUENCE public.departamento_id_departamento_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.departamento_id_departamento_seq OWNED BY public.departamento.id_departamento;
CREATE TABLE public.detalle_base_mantenimiento_preventivo (
    id_detalle_base_mantenimiento_preventivo bigint CONSTRAINT detalle_base_mantenimiento__id_detalle_base_mantenimie_not_null NOT NULL,
    id_base_mantenimiento_preventivo bigint CONSTRAINT detalle_base_mantenimiento__id_base_mantenimiento_prev_not_null NOT NULL,
    id_inventario_planta bigint CONSTRAINT detalle_base_mantenimiento_preven_id_inventario_planta_not_null NOT NULL
);
CREATE SEQUENCE public.detalle_base_mantenimiento_pr_id_detalle_base_mantenimiento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.detalle_base_mantenimiento_pr_id_detalle_base_mantenimiento_seq OWNED BY public.detalle_base_mantenimiento_preventivo.id_detalle_base_mantenimiento_preventivo;
CREATE TABLE public.evento_mantenimiento (
    id_evento_mantenimiento bigint NOT NULL,
    id_inventario_planta bigint NOT NULL,
    tipo_evento character varying(20) NOT NULL,
    id_ocurrencia_tarea_equipo bigint,
    id_pendiente_equipo bigint,
    id_personal_mantenimiento bigint NOT NULL,
    fecha_hora_ejecucion timestamp with time zone NOT NULL,
    descripcion_evento text NOT NULL,
    observaciones_evento text,
    id_usuario bigint NOT NULL,
    creado_evento timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_evento_origen CHECK (((((tipo_evento)::text = 'correctivo'::text) AND (id_ocurrencia_tarea_equipo IS NULL)) OR (((tipo_evento)::text = 'preventivo'::text) AND ((id_ocurrencia_tarea_equipo IS NOT NULL) OR (id_pendiente_equipo IS NOT NULL))))),
    CONSTRAINT evento_mantenimiento_tipo_evento_check CHECK (((tipo_evento)::text = ANY ((ARRAY['preventivo'::character varying, 'correctivo'::character varying])::text[])))
);
CREATE SEQUENCE public.evento_mantenimiento_id_evento_mantenimiento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.evento_mantenimiento_id_evento_mantenimiento_seq OWNED BY public.evento_mantenimiento.id_evento_mantenimiento;
CREATE TABLE public.inventario_planta (
    id_inventario_planta bigint NOT NULL,
    id_departamento smallint NOT NULL,
    id_area smallint NOT NULL,
    id_tipo smallint NOT NULL,
    id_marca smallint NOT NULL,
    id_color smallint NOT NULL,
    modelo_inventario character varying(80) NOT NULL,
    codigo_bien character varying(30) NOT NULL,
    serial character varying(60) NOT NULL,
    especificaciones_tecnicas text,
    estado_inventario boolean DEFAULT true NOT NULL,
    fecha_ultimo_mantenimiento date,
    creado_inventario timestamp with time zone DEFAULT now() NOT NULL,
    actualizado_inventario timestamp with time zone
);
CREATE SEQUENCE public.inventario_planta_id_inventario_planta_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.inventario_planta_id_inventario_planta_seq OWNED BY public.inventario_planta.id_inventario_planta;
CREATE TABLE public.manual_procedimiento (
    id_manual bigint NOT NULL,
    codigo_manual character varying(40) NOT NULL,
    titulo_manual character varying(120) NOT NULL,
    descripcion_manual text,
    version_manual character varying(20) DEFAULT '1.0'::character varying NOT NULL,
    nombre_archivo_original character varying(150) NOT NULL,
    ruta_archivo_pdf text NOT NULL,
    tamano_bytes bigint NOT NULL,
    hash_archivo character varying(64),
    id_departamento smallint,
    id_tipo smallint,
    estado_manual boolean DEFAULT true NOT NULL,
    id_usuario bigint NOT NULL,
    creado_manual timestamp with time zone DEFAULT now() NOT NULL,
    actualizado_manual timestamp with time zone,
    CONSTRAINT manual_procedimiento_tamano_bytes_check CHECK ((tamano_bytes > 0))
);
CREATE SEQUENCE public.manual_procedimiento_id_manual_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.manual_procedimiento_id_manual_seq OWNED BY public.manual_procedimiento.id_manual;
CREATE TABLE public.marca (
    id_marca smallint NOT NULL,
    nombre_marca character varying(50) NOT NULL,
    estado_marca boolean DEFAULT true NOT NULL
);
CREATE SEQUENCE public.marca_id_marca_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.marca_id_marca_seq OWNED BY public.marca.id_marca;
CREATE TABLE public.ocurrencia_tarea (
    id_ocurrencia_tarea bigint NOT NULL,
    id_base_mantenimiento_preventivo bigint NOT NULL,
    id_ciclo bigint NOT NULL,
    id_ciclo_semana bigint NOT NULL,
    semana_planificada smallint NOT NULL,
    semana_programada smallint NOT NULL,
    fecha_inicio_ocurrencia date NOT NULL,
    fecha_fin_ocurrencia date NOT NULL,
    estado_ocurrencia character varying(20) NOT NULL,
    id_personal_mantenimiento bigint NOT NULL,
    id_ocurrencia_tarea_origen bigint,
    creado_ocurrencia timestamp with time zone DEFAULT now() NOT NULL,
    actualizado_ocurrencia timestamp with time zone,
    CONSTRAINT ocurrencia_tarea_check CHECK ((fecha_fin_ocurrencia >= fecha_inicio_ocurrencia)),
    CONSTRAINT ocurrencia_tarea_estado_ocurrencia_check CHECK (((estado_ocurrencia)::text = ANY ((ARRAY['pendiente'::character varying, 'en_progreso'::character varying, 'parcial'::character varying, 'completada'::character varying, 'atrasada'::character varying, 'cancelada'::character varying])::text[]))),
    CONSTRAINT ocurrencia_tarea_semana_planificada_check CHECK ((semana_planificada >= 1)),
    CONSTRAINT ocurrencia_tarea_semana_programada_check CHECK ((semana_programada >= 1))
);
CREATE TABLE public.ocurrencia_tarea_equipo (
    id_ocurrencia_tarea_equipo bigint NOT NULL,
    id_ocurrencia_tarea bigint NOT NULL,
    id_inventario_planta bigint NOT NULL,
    id_personal_mantenimiento bigint NOT NULL,
    estado_ocurrencia_equipo character varying(20) NOT NULL,
    fecha_limite_equipo date NOT NULL,
    fecha_completado_equipo timestamp with time zone,
    id_personal_mantenimiento_ejecutor bigint,
    observaciones_equipo text,
    CONSTRAINT ocurrencia_tarea_equipo_estado_ocurrencia_equipo_check CHECK (((estado_ocurrencia_equipo)::text = ANY ((ARRAY['pendiente'::character varying, 'en_espera'::character varying, 'en_proceso'::character varying, 'completado'::character varying, 'atrasado'::character varying, 'arrastrado'::character varying])::text[])))
);
CREATE SEQUENCE public.ocurrencia_tarea_equipo_id_ocurrencia_tarea_equipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.ocurrencia_tarea_equipo_id_ocurrencia_tarea_equipo_seq OWNED BY public.ocurrencia_tarea_equipo.id_ocurrencia_tarea_equipo;
CREATE SEQUENCE public.ocurrencia_tarea_id_ocurrencia_tarea_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.ocurrencia_tarea_id_ocurrencia_tarea_seq OWNED BY public.ocurrencia_tarea.id_ocurrencia_tarea;
CREATE TABLE public.pausa_ciclo (
    id_pausa_ciclo bigint NOT NULL,
    id_ciclo bigint NOT NULL,
    fecha_pausa timestamp with time zone DEFAULT now() NOT NULL,
    fecha_reanudacion timestamp with time zone,
    motivo_pausa text NOT NULL,
    id_usuario bigint NOT NULL,
    id_usuario_reanuda bigint,
    CONSTRAINT pausa_ciclo_check CHECK (((fecha_reanudacion IS NULL) OR (fecha_reanudacion >= fecha_pausa)))
);
CREATE SEQUENCE public.pausa_ciclo_id_pausa_ciclo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.pausa_ciclo_id_pausa_ciclo_seq OWNED BY public.pausa_ciclo.id_pausa_ciclo;
CREATE TABLE public.pendiente_equipo (
    id_pendiente_equipo bigint NOT NULL,
    id_inventario_planta bigint NOT NULL,
    id_plan bigint,
    id_ciclo bigint,
    id_ocurrencia_tarea_equipo bigint,
    fecha_limite_original date,
    fecha_ingreso_pendiente timestamp with time zone DEFAULT now() NOT NULL,
    estado_pendiente_equipo character varying(20) NOT NULL,
    id_personal_mantenimiento bigint NOT NULL,
    id_personal_mantenimiento_ejecutor bigint,
    fecha_completado_pendiente timestamp with time zone,
    id_evento_mantenimiento bigint,
    motivo_ingreso character varying(30) NOT NULL,
    diferido_proximo_ciclo boolean DEFAULT false NOT NULL,
    observaciones_pendiente text,
    CONSTRAINT pendiente_equipo_estado_pendiente_equipo_check CHECK (((estado_pendiente_equipo)::text = ANY ((ARRAY['pendiente'::character varying, 'en_espera'::character varying, 'en_proceso'::character varying, 'completado'::character varying, 'cancelado'::character varying])::text[]))),
    CONSTRAINT pendiente_equipo_motivo_ingreso_check CHECK (((motivo_ingreso)::text = ANY ((ARRAY['atraso'::character varying, 'vacaciones'::character varying, 'reposo_medico'::character varying, 'fuerza_mayor'::character varying, 'otro'::character varying])::text[])))
);
CREATE SEQUENCE public.pendiente_equipo_id_pendiente_equipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.pendiente_equipo_id_pendiente_equipo_seq OWNED BY public.pendiente_equipo.id_pendiente_equipo;
CREATE TABLE public.permisos_personal_mantenimiento (
    id_permisos_personal_mantenimiento bigint CONSTRAINT permisos_personal_mantenimi_id_permisos_personal_mante_not_null NOT NULL,
    id_personal_mantenimiento bigint CONSTRAINT permisos_personal_mantenimie_id_personal_mantenimiento_not_null NOT NULL,
    tipo_permiso character varying(30) NOT NULL,
    razon_permisos_personal_mantenimiento character varying(120) CONSTRAINT permisos_personal_mantenimi_razon_permisos_personal_ma_not_null NOT NULL,
    es_indefinido boolean DEFAULT false NOT NULL,
    fecha_inicio_permisos_personal_mantenimiento date CONSTRAINT permisos_personal_mantenimi_fecha_inicio_permisos_pers_not_null NOT NULL,
    fecha_fin_permisos_personal_mantenimiento date,
    id_usuario bigint NOT NULL,
    creado_permisos_personal_mantenimiento timestamp with time zone DEFAULT now() CONSTRAINT permisos_personal_mantenimi_creado_permisos_personal_m_not_null NOT NULL,
    CONSTRAINT chk_permiso_fechas CHECK ((((es_indefinido = true) AND (fecha_fin_permisos_personal_mantenimiento IS NULL)) OR ((es_indefinido = false) AND (fecha_fin_permisos_personal_mantenimiento IS NOT NULL) AND (fecha_fin_permisos_personal_mantenimiento >= fecha_inicio_permisos_personal_mantenimiento)))),
    CONSTRAINT permisos_personal_mantenimiento_tipo_permiso_check CHECK (((tipo_permiso)::text = ANY ((ARRAY['vacaciones'::character varying, 'reposo_medico'::character varying, 'permiso_personal'::character varying, 'otro'::character varying])::text[])))
);
CREATE SEQUENCE public.permisos_personal_mantenimien_id_permisos_personal_mantenim_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.permisos_personal_mantenimien_id_permisos_personal_mantenim_seq OWNED BY public.permisos_personal_mantenimiento.id_permisos_personal_mantenimiento;
CREATE TABLE public.personal_mantenimiento (
    id_personal_mantenimiento bigint NOT NULL,
    nombre_personal_mantenimiento character varying(50) NOT NULL,
    apellido_personal_mantenimiento character varying(50) NOT NULL,
    id_departamento smallint NOT NULL,
    estado_personal_mantenimiento boolean DEFAULT true NOT NULL,
    creado_personal_mantenimiento timestamp with time zone DEFAULT now() NOT NULL,
    actualizado_personal_mantenimiento timestamp with time zone
);
CREATE SEQUENCE public.personal_mantenimiento_id_personal_mantenimiento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.personal_mantenimiento_id_personal_mantenimiento_seq OWNED BY public.personal_mantenimiento.id_personal_mantenimiento;
CREATE TABLE public.plan_mantenimiento (
    id_plan bigint NOT NULL,
    nombre_plan character varying(100) NOT NULL,
    descripcion_plan text,
    duracion_semanas_default smallint DEFAULT 13 NOT NULL,
    estado_plan character varying(20) DEFAULT 'activo'::character varying NOT NULL,
    fecha_ultimo_ciclo_cerrado date,
    total_ciclos_generados integer DEFAULT 0 NOT NULL,
    id_usuario bigint NOT NULL,
    creado_plan timestamp with time zone DEFAULT now() NOT NULL,
    actualizado_plan timestamp with time zone,
    CONSTRAINT plan_mantenimiento_duracion_semanas_default_check CHECK ((duracion_semanas_default >= 1)),
    CONSTRAINT plan_mantenimiento_estado_plan_check CHECK (((estado_plan)::text = ANY ((ARRAY['activo'::character varying, 'inactivo'::character varying, 'archivado'::character varying])::text[]))),
    CONSTRAINT plan_mantenimiento_total_ciclos_generados_check CHECK ((total_ciclos_generados >= 0))
);
CREATE SEQUENCE public.plan_mantenimiento_id_plan_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.plan_mantenimiento_id_plan_seq OWNED BY public.plan_mantenimiento.id_plan;
CREATE TABLE public.reprogramacion_tarea (
    id_reprogramacion bigint NOT NULL,
    id_ocurrencia_tarea bigint NOT NULL,
    semana_anterior smallint NOT NULL,
    semana_nueva smallint NOT NULL,
    motivo_reprogramacion text NOT NULL,
    id_usuario bigint NOT NULL,
    fecha_hora_reprogramacion timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT reprogramacion_tarea_semana_anterior_check CHECK ((semana_anterior >= 1)),
    CONSTRAINT reprogramacion_tarea_semana_nueva_check CHECK ((semana_nueva >= 1))
);
CREATE SEQUENCE public.reprogramacion_tarea_id_reprogramacion_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.reprogramacion_tarea_id_reprogramacion_seq OWNED BY public.reprogramacion_tarea.id_reprogramacion;
CREATE TABLE public.rol (
    id_rol smallint NOT NULL,
    nombre_rol character varying(50) NOT NULL,
    estado_rol boolean DEFAULT true NOT NULL,
    creado_rol timestamp with time zone DEFAULT now() NOT NULL
);
CREATE SEQUENCE public.rol_id_rol_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.rol_id_rol_seq OWNED BY public.rol.id_rol;
CREATE TABLE public.tipo (
    id_tipo smallint NOT NULL,
    nombre_tipo character varying(50) NOT NULL,
    estado_tipo boolean DEFAULT true NOT NULL
);
CREATE SEQUENCE public.tipo_id_tipo_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.tipo_id_tipo_seq OWNED BY public.tipo.id_tipo;
CREATE TABLE public.usuario (
    id_usuario bigint NOT NULL,
    nombre_usuario character varying(50) NOT NULL,
    apellido_usuario character varying(50) NOT NULL,
    username_usuario character varying(50) NOT NULL,
    contrasena_usuario text NOT NULL,
    id_rol smallint NOT NULL,
    id_personal_mantenimiento bigint,
    estado_usuario boolean DEFAULT true NOT NULL,
    ultimo_acceso_usuario timestamp with time zone,
    creado_usuario timestamp with time zone DEFAULT now() NOT NULL,
    actualizado_usuario timestamp with time zone
);
CREATE SEQUENCE public.usuario_id_usuario_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.usuario_id_usuario_seq OWNED BY public.usuario.id_usuario;
ALTER TABLE ONLY public.area ALTER COLUMN id_area SET DEFAULT nextval('public.area_id_area_seq'::regclass);
ALTER TABLE ONLY public.base_mantenimiento_preventivo ALTER COLUMN id_base_mantenimiento_preventivo SET DEFAULT nextval('public.base_mantenimiento_preventivo_id_base_mantenimiento_prevent_seq'::regclass);
ALTER TABLE ONLY public.bitacora_cambio ALTER COLUMN id_bitacora SET DEFAULT nextval('public.bitacora_cambio_id_bitacora_seq'::regclass);
ALTER TABLE ONLY public.ciclo ALTER COLUMN id_ciclo SET DEFAULT nextval('public.ciclo_id_ciclo_seq'::regclass);
ALTER TABLE ONLY public.ciclo_semana ALTER COLUMN id_ciclo_semana SET DEFAULT nextval('public.ciclo_semana_id_ciclo_semana_seq'::regclass);
ALTER TABLE ONLY public.color ALTER COLUMN id_color SET DEFAULT nextval('public.color_id_color_seq'::regclass);
ALTER TABLE ONLY public.departamento ALTER COLUMN id_departamento SET DEFAULT nextval('public.departamento_id_departamento_seq'::regclass);
ALTER TABLE ONLY public.detalle_base_mantenimiento_preventivo ALTER COLUMN id_detalle_base_mantenimiento_preventivo SET DEFAULT nextval('public.detalle_base_mantenimiento_pr_id_detalle_base_mantenimiento_seq'::regclass);
ALTER TABLE ONLY public.evento_mantenimiento ALTER COLUMN id_evento_mantenimiento SET DEFAULT nextval('public.evento_mantenimiento_id_evento_mantenimiento_seq'::regclass);
ALTER TABLE ONLY public.inventario_planta ALTER COLUMN id_inventario_planta SET DEFAULT nextval('public.inventario_planta_id_inventario_planta_seq'::regclass);
ALTER TABLE ONLY public.manual_procedimiento ALTER COLUMN id_manual SET DEFAULT nextval('public.manual_procedimiento_id_manual_seq'::regclass);
ALTER TABLE ONLY public.marca ALTER COLUMN id_marca SET DEFAULT nextval('public.marca_id_marca_seq'::regclass);
ALTER TABLE ONLY public.ocurrencia_tarea ALTER COLUMN id_ocurrencia_tarea SET DEFAULT nextval('public.ocurrencia_tarea_id_ocurrencia_tarea_seq'::regclass);
ALTER TABLE ONLY public.ocurrencia_tarea_equipo ALTER COLUMN id_ocurrencia_tarea_equipo SET DEFAULT nextval('public.ocurrencia_tarea_equipo_id_ocurrencia_tarea_equipo_seq'::regclass);
ALTER TABLE ONLY public.pausa_ciclo ALTER COLUMN id_pausa_ciclo SET DEFAULT nextval('public.pausa_ciclo_id_pausa_ciclo_seq'::regclass);
ALTER TABLE ONLY public.pendiente_equipo ALTER COLUMN id_pendiente_equipo SET DEFAULT nextval('public.pendiente_equipo_id_pendiente_equipo_seq'::regclass);
ALTER TABLE ONLY public.permisos_personal_mantenimiento ALTER COLUMN id_permisos_personal_mantenimiento SET DEFAULT nextval('public.permisos_personal_mantenimien_id_permisos_personal_mantenim_seq'::regclass);
ALTER TABLE ONLY public.personal_mantenimiento ALTER COLUMN id_personal_mantenimiento SET DEFAULT nextval('public.personal_mantenimiento_id_personal_mantenimiento_seq'::regclass);
ALTER TABLE ONLY public.plan_mantenimiento ALTER COLUMN id_plan SET DEFAULT nextval('public.plan_mantenimiento_id_plan_seq'::regclass);
ALTER TABLE ONLY public.reprogramacion_tarea ALTER COLUMN id_reprogramacion SET DEFAULT nextval('public.reprogramacion_tarea_id_reprogramacion_seq'::regclass);
ALTER TABLE ONLY public.rol ALTER COLUMN id_rol SET DEFAULT nextval('public.rol_id_rol_seq'::regclass);
ALTER TABLE ONLY public.tipo ALTER COLUMN id_tipo SET DEFAULT nextval('public.tipo_id_tipo_seq'::regclass);
ALTER TABLE ONLY public.usuario ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuario_id_usuario_seq'::regclass);
ALTER TABLE ONLY public.area
    ADD CONSTRAINT area_nombre_area_key UNIQUE (nombre_area);
ALTER TABLE ONLY public.area
    ADD CONSTRAINT area_pkey PRIMARY KEY (id_area);
ALTER TABLE ONLY public.base_mantenimiento_preventivo
    ADD CONSTRAINT base_mantenimiento_preventivo_pkey PRIMARY KEY (id_base_mantenimiento_preventivo);
ALTER TABLE ONLY public.bitacora_cambio
    ADD CONSTRAINT bitacora_cambio_pkey PRIMARY KEY (id_bitacora);
ALTER TABLE ONLY public.ciclo
    ADD CONSTRAINT ciclo_pkey PRIMARY KEY (id_ciclo);
ALTER TABLE ONLY public.ciclo_semana
    ADD CONSTRAINT ciclo_semana_pkey PRIMARY KEY (id_ciclo_semana);
ALTER TABLE ONLY public.color
    ADD CONSTRAINT color_nombre_color_key UNIQUE (nombre_color);
ALTER TABLE ONLY public.color
    ADD CONSTRAINT color_pkey PRIMARY KEY (id_color);
ALTER TABLE ONLY public.departamento
    ADD CONSTRAINT departamento_nombre_departamento_key UNIQUE (nombre_departamento);
ALTER TABLE ONLY public.departamento
    ADD CONSTRAINT departamento_pkey PRIMARY KEY (id_departamento);
ALTER TABLE ONLY public.detalle_base_mantenimiento_preventivo
    ADD CONSTRAINT detalle_base_mantenimiento_preventivo_pkey PRIMARY KEY (id_detalle_base_mantenimiento_preventivo);
ALTER TABLE ONLY public.evento_mantenimiento
    ADD CONSTRAINT evento_mantenimiento_pkey PRIMARY KEY (id_evento_mantenimiento);
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_codigo_bien_key UNIQUE (codigo_bien);
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_pkey PRIMARY KEY (id_inventario_planta);
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_serial_key UNIQUE (serial);
ALTER TABLE ONLY public.manual_procedimiento
    ADD CONSTRAINT manual_procedimiento_codigo_manual_key UNIQUE (codigo_manual);
ALTER TABLE ONLY public.manual_procedimiento
    ADD CONSTRAINT manual_procedimiento_pkey PRIMARY KEY (id_manual);
ALTER TABLE ONLY public.marca
    ADD CONSTRAINT marca_nombre_marca_key UNIQUE (nombre_marca);
ALTER TABLE ONLY public.marca
    ADD CONSTRAINT marca_pkey PRIMARY KEY (id_marca);
ALTER TABLE ONLY public.ocurrencia_tarea_equipo
    ADD CONSTRAINT ocurrencia_tarea_equipo_pkey PRIMARY KEY (id_ocurrencia_tarea_equipo);
ALTER TABLE ONLY public.ocurrencia_tarea
    ADD CONSTRAINT ocurrencia_tarea_pkey PRIMARY KEY (id_ocurrencia_tarea);
ALTER TABLE ONLY public.pausa_ciclo
    ADD CONSTRAINT pausa_ciclo_pkey PRIMARY KEY (id_pausa_ciclo);
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_pkey PRIMARY KEY (id_pendiente_equipo);
ALTER TABLE ONLY public.permisos_personal_mantenimiento
    ADD CONSTRAINT permisos_personal_mantenimiento_pkey PRIMARY KEY (id_permisos_personal_mantenimiento);
ALTER TABLE ONLY public.personal_mantenimiento
    ADD CONSTRAINT personal_mantenimiento_pkey PRIMARY KEY (id_personal_mantenimiento);
ALTER TABLE ONLY public.plan_mantenimiento
    ADD CONSTRAINT plan_mantenimiento_nombre_plan_key UNIQUE (nombre_plan);
ALTER TABLE ONLY public.plan_mantenimiento
    ADD CONSTRAINT plan_mantenimiento_pkey PRIMARY KEY (id_plan);
ALTER TABLE ONLY public.reprogramacion_tarea
    ADD CONSTRAINT reprogramacion_tarea_pkey PRIMARY KEY (id_reprogramacion);
ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_nombre_rol_key UNIQUE (nombre_rol);
ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_pkey PRIMARY KEY (id_rol);
ALTER TABLE ONLY public.tipo
    ADD CONSTRAINT tipo_nombre_tipo_key UNIQUE (nombre_tipo);
ALTER TABLE ONLY public.tipo
    ADD CONSTRAINT tipo_pkey PRIMARY KEY (id_tipo);
ALTER TABLE ONLY public.ciclo_semana
    ADD CONSTRAINT uq_ciclo_numero_semana UNIQUE (id_ciclo, numero_semana);
ALTER TABLE ONLY public.detalle_base_mantenimiento_preventivo
    ADD CONSTRAINT uq_detalle_base_equipo UNIQUE (id_base_mantenimiento_preventivo, id_inventario_planta);
ALTER TABLE ONLY public.ocurrencia_tarea_equipo
    ADD CONSTRAINT uq_ocurrencia_equipo UNIQUE (id_ocurrencia_tarea, id_inventario_planta);
ALTER TABLE ONLY public.ciclo
    ADD CONSTRAINT uq_plan_numero_ciclo UNIQUE (id_plan, numero_ciclo);
ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);
ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_username_usuario_key UNIQUE (username_usuario);
CREATE INDEX idx_bitacora_tabla_fecha ON public.bitacora_cambio USING btree (tabla_afectada, fecha_hora_bitacora DESC);
CREATE INDEX idx_evento_inventario_fecha ON public.evento_mantenimiento USING btree (id_inventario_planta, fecha_hora_ejecucion DESC);
CREATE INDEX idx_inventario_filtros ON public.inventario_planta USING btree (id_departamento, id_area, id_tipo, estado_inventario);
CREATE INDEX idx_manual_filtros ON public.manual_procedimiento USING btree (id_departamento, id_tipo, estado_manual);
CREATE INDEX idx_ocurrencia_ciclo_estado ON public.ocurrencia_tarea USING btree (id_ciclo, estado_ocurrencia, semana_programada);
CREATE INDEX idx_ocurrencia_equipo_estado ON public.ocurrencia_tarea_equipo USING btree (id_ocurrencia_tarea, estado_ocurrencia_equipo, id_personal_mantenimiento);
CREATE INDEX idx_pendiente_cierre_ciclo ON public.pendiente_equipo USING btree (id_ciclo, estado_pendiente_equipo, diferido_proximo_ciclo);
CREATE UNIQUE INDEX uq_pausa_abierta_ciclo ON public.pausa_ciclo USING btree (id_ciclo) WHERE (fecha_reanudacion IS NULL);
CREATE UNIQUE INDEX uq_pendiente_activo_ocurrencia_equipo ON public.pendiente_equipo USING btree (id_ocurrencia_tarea_equipo) WHERE ((id_ocurrencia_tarea_equipo IS NOT NULL) AND ((estado_pendiente_equipo)::text = ANY ((ARRAY['pendiente'::character varying, 'en_espera'::character varying, 'en_proceso'::character varying])::text[])));
CREATE TRIGGER trg_evento_actualiza_inventario AFTER INSERT ON public.evento_mantenimiento FOR EACH ROW EXECUTE FUNCTION public.fn_actualizar_fecha_ultimo_mantenimiento();
ALTER TABLE ONLY public.base_mantenimiento_preventivo
    ADD CONSTRAINT base_mantenimiento_preventivo_id_personal_mantenimiento_fkey FOREIGN KEY (id_personal_mantenimiento) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.base_mantenimiento_preventivo
    ADD CONSTRAINT base_mantenimiento_preventivo_id_plan_fkey FOREIGN KEY (id_plan) REFERENCES public.plan_mantenimiento(id_plan) ON DELETE RESTRICT;
ALTER TABLE ONLY public.bitacora_cambio
    ADD CONSTRAINT bitacora_cambio_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ciclo
    ADD CONSTRAINT ciclo_id_plan_fkey FOREIGN KEY (id_plan) REFERENCES public.plan_mantenimiento(id_plan) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ciclo
    ADD CONSTRAINT ciclo_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ciclo_semana
    ADD CONSTRAINT ciclo_semana_id_ciclo_fkey FOREIGN KEY (id_ciclo) REFERENCES public.ciclo(id_ciclo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.detalle_base_mantenimiento_preventivo
    ADD CONSTRAINT detalle_base_mantenimiento_pr_id_base_mantenimiento_preven_fkey FOREIGN KEY (id_base_mantenimiento_preventivo) REFERENCES public.base_mantenimiento_preventivo(id_base_mantenimiento_preventivo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.detalle_base_mantenimiento_preventivo
    ADD CONSTRAINT detalle_base_mantenimiento_preventivo_id_inventario_planta_fkey FOREIGN KEY (id_inventario_planta) REFERENCES public.inventario_planta(id_inventario_planta) ON DELETE RESTRICT;
ALTER TABLE ONLY public.evento_mantenimiento
    ADD CONSTRAINT evento_mantenimiento_id_inventario_planta_fkey FOREIGN KEY (id_inventario_planta) REFERENCES public.inventario_planta(id_inventario_planta) ON DELETE RESTRICT;
ALTER TABLE ONLY public.evento_mantenimiento
    ADD CONSTRAINT evento_mantenimiento_id_ocurrencia_tarea_equipo_fkey FOREIGN KEY (id_ocurrencia_tarea_equipo) REFERENCES public.ocurrencia_tarea_equipo(id_ocurrencia_tarea_equipo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.evento_mantenimiento
    ADD CONSTRAINT evento_mantenimiento_id_personal_mantenimiento_fkey FOREIGN KEY (id_personal_mantenimiento) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.evento_mantenimiento
    ADD CONSTRAINT evento_mantenimiento_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.evento_mantenimiento
    ADD CONSTRAINT fk_evento_pendiente_equipo FOREIGN KEY (id_pendiente_equipo) REFERENCES public.pendiente_equipo(id_pendiente_equipo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_id_area_fkey FOREIGN KEY (id_area) REFERENCES public.area(id_area) ON DELETE RESTRICT;
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_id_color_fkey FOREIGN KEY (id_color) REFERENCES public.color(id_color) ON DELETE RESTRICT;
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_id_departamento_fkey FOREIGN KEY (id_departamento) REFERENCES public.departamento(id_departamento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_id_marca_fkey FOREIGN KEY (id_marca) REFERENCES public.marca(id_marca) ON DELETE RESTRICT;
ALTER TABLE ONLY public.inventario_planta
    ADD CONSTRAINT inventario_planta_id_tipo_fkey FOREIGN KEY (id_tipo) REFERENCES public.tipo(id_tipo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.manual_procedimiento
    ADD CONSTRAINT manual_procedimiento_id_departamento_fkey FOREIGN KEY (id_departamento) REFERENCES public.departamento(id_departamento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.manual_procedimiento
    ADD CONSTRAINT manual_procedimiento_id_tipo_fkey FOREIGN KEY (id_tipo) REFERENCES public.tipo(id_tipo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.manual_procedimiento
    ADD CONSTRAINT manual_procedimiento_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea_equipo
    ADD CONSTRAINT ocurrencia_tarea_equipo_id_inventario_planta_fkey FOREIGN KEY (id_inventario_planta) REFERENCES public.inventario_planta(id_inventario_planta) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea_equipo
    ADD CONSTRAINT ocurrencia_tarea_equipo_id_ocurrencia_tarea_fkey FOREIGN KEY (id_ocurrencia_tarea) REFERENCES public.ocurrencia_tarea(id_ocurrencia_tarea) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea_equipo
    ADD CONSTRAINT ocurrencia_tarea_equipo_id_personal_mantenimiento_ejecutor_fkey FOREIGN KEY (id_personal_mantenimiento_ejecutor) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea_equipo
    ADD CONSTRAINT ocurrencia_tarea_equipo_id_personal_mantenimiento_fkey FOREIGN KEY (id_personal_mantenimiento) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea
    ADD CONSTRAINT ocurrencia_tarea_id_base_mantenimiento_preventivo_fkey FOREIGN KEY (id_base_mantenimiento_preventivo) REFERENCES public.base_mantenimiento_preventivo(id_base_mantenimiento_preventivo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea
    ADD CONSTRAINT ocurrencia_tarea_id_ciclo_fkey FOREIGN KEY (id_ciclo) REFERENCES public.ciclo(id_ciclo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea
    ADD CONSTRAINT ocurrencia_tarea_id_ciclo_semana_fkey FOREIGN KEY (id_ciclo_semana) REFERENCES public.ciclo_semana(id_ciclo_semana) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea
    ADD CONSTRAINT ocurrencia_tarea_id_ocurrencia_tarea_origen_fkey FOREIGN KEY (id_ocurrencia_tarea_origen) REFERENCES public.ocurrencia_tarea(id_ocurrencia_tarea) ON DELETE RESTRICT;
ALTER TABLE ONLY public.ocurrencia_tarea
    ADD CONSTRAINT ocurrencia_tarea_id_personal_mantenimiento_fkey FOREIGN KEY (id_personal_mantenimiento) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pausa_ciclo
    ADD CONSTRAINT pausa_ciclo_id_ciclo_fkey FOREIGN KEY (id_ciclo) REFERENCES public.ciclo(id_ciclo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pausa_ciclo
    ADD CONSTRAINT pausa_ciclo_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pausa_ciclo
    ADD CONSTRAINT pausa_ciclo_id_usuario_reanuda_fkey FOREIGN KEY (id_usuario_reanuda) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_id_ciclo_fkey FOREIGN KEY (id_ciclo) REFERENCES public.ciclo(id_ciclo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_id_evento_mantenimiento_fkey FOREIGN KEY (id_evento_mantenimiento) REFERENCES public.evento_mantenimiento(id_evento_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_id_inventario_planta_fkey FOREIGN KEY (id_inventario_planta) REFERENCES public.inventario_planta(id_inventario_planta) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_id_ocurrencia_tarea_equipo_fkey FOREIGN KEY (id_ocurrencia_tarea_equipo) REFERENCES public.ocurrencia_tarea_equipo(id_ocurrencia_tarea_equipo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_id_personal_mantenimiento_ejecutor_fkey FOREIGN KEY (id_personal_mantenimiento_ejecutor) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_id_personal_mantenimiento_fkey FOREIGN KEY (id_personal_mantenimiento) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.pendiente_equipo
    ADD CONSTRAINT pendiente_equipo_id_plan_fkey FOREIGN KEY (id_plan) REFERENCES public.plan_mantenimiento(id_plan) ON DELETE RESTRICT;
ALTER TABLE ONLY public.permisos_personal_mantenimiento
    ADD CONSTRAINT permisos_personal_mantenimiento_id_personal_mantenimiento_fkey FOREIGN KEY (id_personal_mantenimiento) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.permisos_personal_mantenimiento
    ADD CONSTRAINT permisos_personal_mantenimiento_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.personal_mantenimiento
    ADD CONSTRAINT personal_mantenimiento_id_departamento_fkey FOREIGN KEY (id_departamento) REFERENCES public.departamento(id_departamento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.plan_mantenimiento
    ADD CONSTRAINT plan_mantenimiento_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.reprogramacion_tarea
    ADD CONSTRAINT reprogramacion_tarea_id_ocurrencia_tarea_fkey FOREIGN KEY (id_ocurrencia_tarea) REFERENCES public.ocurrencia_tarea(id_ocurrencia_tarea) ON DELETE RESTRICT;
ALTER TABLE ONLY public.reprogramacion_tarea
    ADD CONSTRAINT reprogramacion_tarea_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE RESTRICT;
ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_id_personal_mantenimiento_fkey FOREIGN KEY (id_personal_mantenimiento) REFERENCES public.personal_mantenimiento(id_personal_mantenimiento) ON DELETE RESTRICT;
ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_id_rol_fkey FOREIGN KEY (id_rol) REFERENCES public.rol(id_rol) ON DELETE RESTRICT;
