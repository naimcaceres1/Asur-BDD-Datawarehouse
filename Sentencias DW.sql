ALTER DATABASE "datawarehouse" SET TIME ZONE 'America/Montevideo';

ALTER DATABASE "datawarehouse" OWNER TO aux_admin;
GRANT ALL PRIVILEGES ON DATABASE "datawarehouse" TO aux_admin;


CREATE SCHEMA IF NOT EXISTS stage AUTHORIZATION aux_admin;
CREATE SCHEMA IF NOT EXISTS ods AUTHORIZATION aux_admin;
CREATE SCHEMA IF NOT EXISTS dw AUTHORIZATION aux_admin;
GRANT ALL ON SCHEMA stage TO aux_admin;
GRANT ALL ON SCHEMA ods TO aux_admin;
GRANT ALL ON SCHEMA dw TO aux_admin;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA stage TO aux_admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA ods TO aux_admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA dw TO aux_admin;

-- Todas las secuencias actuales de esos esquemas
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA stage TO aux_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA ods TO aux_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA dw TO aux_admin;

-- Todas las funciones/procedimientos actuales de esos esquemas
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA stage TO aux_admin;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA ods TO aux_admin;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA dw TO aux_admin;

-- PRIVILEGIOS POR DEFECTO PARA OBJETOS NUEVOS (ejecutar como el rol que crea los objetos)

-- Tablas nuevas
ALTER DEFAULT PRIVILEGES IN SCHEMA stage GRANT ALL ON TABLES TO aux_admin;
ALTER DEFAULT PRIVILEGES IN SCHEMA ods GRANT ALL ON TABLES TO aux_admin;
ALTER DEFAULT PRIVILEGES IN SCHEMA dw GRANT ALL ON TABLES TO aux_admin;

-- Secuencias nuevas
ALTER DEFAULT PRIVILEGES IN SCHEMA stage GRANT ALL ON SEQUENCES TO aux_admin;
ALTER DEFAULT PRIVILEGES IN SCHEMA ods GRANT ALL ON SEQUENCES TO aux_admin;
ALTER DEFAULT PRIVILEGES IN SCHEMA dw GRANT ALL ON SEQUENCES TO aux_admin;

-- Funciones nuevas
ALTER DEFAULT PRIVILEGES IN SCHEMA stage GRANT ALL ON FUNCTIONS TO aux_admin;
ALTER DEFAULT PRIVILEGES IN SCHEMA ods GRANT ALL ON FUNCTIONS TO aux_admin;
ALTER DEFAULT PRIVILEGES IN SCHEMA dw GRANT ALL ON FUNCTIONS TO aux_admin;

CREATE EXTENSION IF NOT EXISTS dblink;
CREATE EXTENSION IF NOT EXISTS unaccent;

/*
	STAGE: Este esquema concentra los datos de reservas de espacios que traemos desde la base OLTP AsurFinal.
	Lo usamos como "copia" de trabajo para no modificar la base principal y preparar los datos para el ODS y el DW.
*/

-- Tablas del esquema STAGE para reservas de espacios (espacios, estados y hechos de reserva)


CREATE TABLE IF NOT EXISTS stage.d_espacios (
   nombre_espacio VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS stage.d_estados_reserva (
   nombre_estado VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS stage.h_reservas_espacio (
	nombre_espacio VARCHAR(100) NOT NULL,
	nombre_estado VARCHAR(100) NOT NULL,
	fecha DATE NOT NULL
);


-- Creamos procedimiento para vaciar y rellenar los datos de TODAS las TABLAS del esquema STAGE relacionadas con reservas
-- Utilizamos TRUNCATE y RESTART IDENTITY, TRUNCATE elimina todas las filas, y RESTART IDENTITY reinicia las secuencias (PKs a 1)
-- Mediante DBLINK traemos los datos desde la base OLTP "AsurFinal" (esquema proyecto) y los cargamos en STAGE

CREATE OR REPLACE PROCEDURE stage.recargar_stage()
LANGUAGE plpgsql
AS $$
BEGIN
  TRUNCATE TABLE
    stage.d_espacios,
    stage.d_estados_reserva,
    stage.h_reservas_espacio
  RESTART IDENTITY;

  INSERT INTO stage.h_reservas_espacio (nombre_espacio, nombre_estado, fecha)
  SELECT
    nombre_espacio,
    nombre_estado,
    fecha
  FROM dblink(
    'host=autorack.proxy.rlwy.net port=29156 dbname=asursemilla user=aux_admin password=PDigitales',
    'SELECT 
        e.nombre  AS nombre_espacio,
        r.estado AS nombre_estado,
        r.fec_reserva AS fecha
     FROM proyecto.reservas_espacio r
     JOIN proyecto.espacios e 
        ON r.id_espacio = e.id_espacio'
  ) AS t(
    nombre_espacio varchar(100),
    nombre_estado varchar(100),
    fecha date
  );

  INSERT INTO stage.d_espacios (nombre_espacio)
  SELECT DISTINCT nombre_espacio
  FROM stage.h_reservas_espacio;

  INSERT INTO stage.d_estados_reserva (nombre_estado)
  SELECT DISTINCT nombre_estado
  FROM stage.h_reservas_espacio;
END;
$$;

CALL stage.recargar_stage();


/*
	ODS: Este esquema normaliza y estandariza los datos que traemos desde nuestro STAGE.
	Son las tablas que "alimentarán" el DW.
	Creamos vistas de control de calidad para evitar inconsistencias y anomalías.
*/

-- TABLAS DE dtENSIONES


CREATE TABLE IF NOT EXISTS ods.d_espacio(
	nom_espacio VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS ods.d_estado_reserva(
	nom_estado VARCHAR(100) NOT NULL
);

-- HECHOS

CREATE TABLE IF NOT EXISTS ods.h_reservas_espacio(
	nom_espacio VARCHAR(100) NOT NULL,
	fecha DATE NOT NULL,
	estado VARCHAR(100) NOT NULL
);



-- Cargas y Normalización/Estandarización de los datos
-- Creamos procedtientos para cargar los datos e irlos estandarizando como se debe.
-- Antes de insertar los datos en la tabla, necesito borrar todos los registros que hay. Usamos TRUNCATE.
-- Siempre usamos UPPER, TRIM y UNACCENT para estandarizar cadenas de texto.



CREATE OR REPLACE PROCEDURE ods.p_d_cargar_espacio()
LANGUAGE plpgsql AS $$
BEGIN
	TRUNCATE TABLE ods.d_espacio;
	INSERT INTO ods.d_espacio (nom_espacio)
	SELECT
		UNACCENT(UPPER(TRIM(e.nombre_espacio))) AS nom_espacio
	FROM stage.d_espacios e
	GROUP BY UNACCENT(UPPER(TRIM(e.nombre_espacio)))
	ORDER BY nom_espacio ASC;
END;
$$;

CREATE OR REPLACE PROCEDURE ods.p_d_cargar_estado_reserva()
LANGUAGE plpgsql AS $$
BEGIN
	TRUNCATE TABLE ods.d_estado_reserva;
	INSERT INTO ods.d_estado_reserva (nom_estado)
	SELECT
		UNACCENT(UPPER(TRIM(er.nombre_estado))) AS nom_estado
	FROM stage.d_estados_reserva er
	GROUP BY UPPER(TRIM(er.nombre_estado))
	ORDER BY nom_estado ASC;
END;
$$;

-- Carga de hechos ODS

CREATE OR REPLACE PROCEDURE ods.p_h_cargar_reservas_espacio()
LANGUAGE plpgsql AS $$
BEGIN
	TRUNCATE TABLE ods.h_reservas_espacio;
	INSERT INTO ods.h_reservas_espacio (nom_espacio,
										fecha,
										estado)
	SELECT
		UNACCENT(UPPER(TRIM(h.nombre_espacio))) AS nom_espacio,
		CAST(h.fecha AS DATE) AS fecha,
		UPPER(TRIM(h.nombre_estado)) AS estado
	FROM stage.h_reservas_espacio h;
END;
$$;



-- Recargar todos los datos de nuestro ODS

CREATE OR REPLACE PROCEDURE ods.recargar_ods()
LANGUAGE plpgsql
AS $$
BEGIN
	-- Primero recargamos STAGE desde la OLTP remota
	CALL stage.recargar_stage();

	-- Luego cargamos dtensiones
	CALL ods.p_d_cargar_espacio();
	CALL ods.p_d_cargar_estado_reserva();

	-- Y la tabla de hechos
	CALL ods.p_h_cargar_reservas_espacio();

	RAISE NOTICE 'ODS recargado correctamente';
END;
$$;

-- LLamamos al proceidmiento para cargar todos los datos

CALL ods.recargar_ods();


/*
COMENZAMOS CON LAS VISTAS DE CONTROL DE CALIDAD
*/



CREATE OR REPLACE VIEW ods.v_control_reservas_espacio_inexistente AS
SELECT DISTINCT
	h.nom_espacio
FROM ods.h_reservas_espacio h
WHERE NOT EXISTS (
  SELECT 1
  FROM ods.d_espacio e
  WHERE UPPER(e.nom_espacio) = UPPER(h.nom_espacio)
);



CREATE OR REPLACE VIEW ods.v_control_reservas_estado_inexistente AS
SELECT DISTINCT
	UPPER(TRIM(h.estado)) AS estado
FROM ods.h_reservas_espacio h
WHERE NOT EXISTS (
  SELECT 1
  FROM ods.d_estado_reserva er
  WHERE UPPER(er.nom_estado) = UPPER(TRIM(h.estado))
);


/*
	WITH tabla AS() se utiliza para crear una tabla temporal con nombre (estados_reserva en este caso)
	que solo existe en la ejecución de la vista, es una "vista temporal" que no se guarda en la BDD.
	Aquí buscamos estados de reserva que no estén dentro del conjunto esperado.
*/


CREATE OR REPLACE VIEW ods.v_control_estados_reserva_erroneos AS
WITH estados_reserva(estado) AS (
  VALUES ('PENDIENTE'), ('SENIADA'), ('CONFIRMADA'), ('CANCELADA')
)
SELECT DISTINCT
	UPPER(TRIM(h.estado)) AS estado
FROM ods.h_reservas_espacio h
WHERE NOT EXISTS (
  SELECT 1
  FROM estados_reserva er
  WHERE UPPER(er.estado) = UPPER(TRIM(h.estado))
);


CREATE OR REPLACE VIEW ods.v_control_reservas_fecha_futura AS
SELECT 
    h.nom_espacio,
    h.fecha,
    h.estado
FROM ods.h_reservas_espacio h
WHERE h.fecha > CURRENT_DATE
ORDER BY h.fecha ASC;



SELECT * FROM ods.v_control_reservas_fecha_futura;	
SELECT * FROM ods.v_control_reservas_espacio_inexistente;
SELECT * FROM ods.v_control_reservas_estado_inexistente;
SELECT * FROM ods.v_control_estados_reserva_erroneos;


CREATE TABLE IF NOT EXISTS dw.dt_espacio (
	sk_espacio SERIAL PRIMARY KEY,
	nombre_espacio VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS dw.dt_estados_reserva (
	sk_estado_reserva SERIAL PRIMARY KEY,
	nombre_estado VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS dw.dt_tiempo (
	sk_tiempo INT PRIMARY KEY,
	fecha DATE NOT NULL,
	anio INT NOT NULL,
	mes INT NOT NULL,
	trimestre VARCHAR(2) NOT NULL
);


CREATE TABLE IF NOT EXISTS dw.ht_reservas(
	sk_espacio INT NOT NULL,
	sk_estado_reserva INT NOT NULL,
	sk_tiempo INT NOT NULL,
	periodo_carga VARCHAR(6) NOT NULL,
	cantidad INT NOT NULL,
	PRIMARY KEY (sk_espacio, sk_estado_reserva, sk_tiempo),
	FOREIGN KEY (sk_espacio) REFERENCES dw.dt_espacio(sk_espacio),
	FOREIGN KEY (sk_estado_reserva) REFERENCES dw.dt_estados_reserva(sk_estado_reserva),
	FOREIGN KEY (sk_tiempo) REFERENCES dw.dt_tiempo(sk_tiempo)
);


CREATE TABLE IF NOT EXISTS dw.hist_cargas_ht(
	id_carga SERIAL,
	tabla_ht TEXT,
	fecha_carga TIMESTAMP,
	periodo VARCHAR(6),
	reg_borrados INT,
	reg_insertados INT
);


/*
AUDITORÍA: UNA TABLA DE AUDITORÍA POR CADA dtENSIÓN Y HECHO
Guardamos:
	- acción (INSERT/UPDATE/DELETE)
	- usuario
	- fecha
	- detalle de la fila afectada como JSONB
*/


CREATE TABLE IF NOT EXISTS dw.aud_dt_espacio(
	id_auditoria SERIAL,
	sk_espacio INT,
	accion VARCHAR(30),
	usuario TEXT,
	fecha TIMESTAMP,
	detalle JSONB
);

CREATE TABLE IF NOT EXISTS dw.aud_dt_estados_reserva(
	id_auditoria SERIAL,
	sk_estado_reserva INT,
	accion VARCHAR(30),
	usuario TEXT,
	fecha TIMESTAMP,
	detalle JSONB
);

CREATE TABLE IF NOT EXISTS dw.aud_dt_tiempo(
	id_auditoria SERIAL,
	sk_tiempo INT,
	accion VARCHAR(30),
	usuario TEXT,
	fecha TIMESTAMP,
	detalle JSONB
);


CREATE OR REPLACE FUNCTION dw.f_trimestre(fecha DATE)
	RETURNS VARCHAR(2)
	LANGUAGE sql IMMUTABLE
AS $$
	SELECT CASE
		WHEN EXTRACT(MONTH FROM fecha) BETWEEN 1 AND 3 THEN 'Q1'
		WHEN EXTRACT(MONTH FROM fecha) BETWEEN 4 AND 6 THEN 'Q2'
		WHEN EXTRACT(MONTH FROM fecha) BETWEEN 7 AND 9 THEN 'Q3'
		ELSE 'Q4'
	END
$$;



CREATE OR REPLACE PROCEDURE dw.p_cargar_dt_espacio()
LANGUAGE plpgsql AS $$
BEGIN
	-- solo insertamos espacios que no existan
	INSERT INTO dw.dt_espacio(nombre_espacio)
	SELECT
		e.nom_espacio AS nombre_espacio
	FROM ods.d_espacio e
	WHERE NOT EXISTS (
		SELECT 1 
		FROM dw.dt_espacio d 
		WHERE d.nombre_espacio = e.nom_espacio
	)
	ORDER BY e.nom_espacio ASC;
	
	RAISE NOTICE 'Espacios cargados en dt_espacio';
END;
$$;


CREATE OR REPLACE PROCEDURE dw.p_cargar_dt_estados_reserva()
LANGUAGE plpgsql AS $$
BEGIN
	-- solo insertamos estados que no existan
	INSERT INTO dw.dt_estados_reserva(nombre_estado)
	SELECT
		er.nom_estado AS nombre_estado
	FROM ods.d_estado_reserva er
	WHERE NOT EXISTS (
		SELECT 1 
		FROM dw.dt_estados_reserva d 
		WHERE d.nombre_estado = er.nom_estado
	)
	ORDER BY nombre_estado ASC;
	
	RAISE NOTICE 'Estados cargados en dt_estados_reserva';
END;
$$;


CREATE OR REPLACE PROCEDURE dw.p_cargar_dt_tiempo(fec_desde DATE, fec_hasta DATE)
LANGUAGE plpgsql
AS $$
DECLARE
	fec DATE;
BEGIN
	IF fec_desde IS NULL
	   OR fec_hasta IS NULL
	   OR fec_desde > fec_hasta THEN
		RAISE EXCEPTION 'Rango inválido para dt_tiempo';
	END IF;

	-- solo insertamos fechas que no existan
	fec := fec_desde;
	WHILE fec <= fec_hasta LOOP
		IF NOT EXISTS (SELECT 1 FROM dw.dt_tiempo WHERE fecha = fec) THEN
			INSERT INTO dw.dt_tiempo(
				sk_tiempo,
				fecha,
				anio,
				mes,
				trimestre
			)
			VALUES(
				CAST(TO_CHAR(fec, 'YYYYMMDD') AS INT),
				fec,
				CAST(EXTRACT(YEAR FROM fec) AS INT),
				CAST(EXTRACT(MONTH FROM fec) AS INT),
				dw.f_trimestre(fec)
			);
		END IF;
		fec := fec + 1;
	END LOOP;
	
	RAISE NOTICE 'Dimensión tiempo cargada para % - %', fec_desde, fec_hasta;
END;
$$;


/*
PROCEDIMIENTO PARA CARGAR LA TABLA DE HECHOS
*/

CREATE OR REPLACE PROCEDURE dw.p_cargar_ht_reservas(p_periodo VARCHAR(6))
LANGUAGE plpgsql AS $$
DECLARE
    borrados    INT := 0;
    ingresados  INT := 0;

    v_anio      INT;
    v_trim      VARCHAR(2);
    v_fec_desde DATE;
    v_fec_hasta DATE;
BEGIN
    -- Normalizamos el período: '2023Q1', '2024Q2', etc.
    p_periodo := UPPER(TRIM(p_periodo));

    v_anio := SUBSTRING(p_periodo, 1, 4)::INT;
    v_trim := SUBSTRING(p_periodo, 5, 2);  -- 'Q1','Q2','Q3','Q4'

    CASE v_trim
        WHEN 'Q1' THEN
            v_fec_desde := MAKE_DATE(v_anio, 1, 1);
            v_fec_hasta := MAKE_DATE(v_anio, 3, 31);
        WHEN 'Q2' THEN
            v_fec_desde := MAKE_DATE(v_anio, 4, 1);
            v_fec_hasta := MAKE_DATE(v_anio, 6, 30);
        WHEN 'Q3' THEN
            v_fec_desde := MAKE_DATE(v_anio, 7, 1);
            v_fec_hasta := MAKE_DATE(v_anio, 9, 30);
        WHEN 'Q4' THEN
            v_fec_desde := MAKE_DATE(v_anio,10, 1);
            v_fec_hasta := MAKE_DATE(v_anio,12,31);
        ELSE
            RAISE EXCEPTION 'PERIODO INVALIDO (ESPERADO YYYYQx, ej. 2025Q1): %', p_periodo;
    END CASE;
	
    -- 1) Borramos SOLO las filas cuyo sk_tiempo cae en ese rango
    DELETE FROM dw.ht_reservas h
    USING dw.dt_tiempo t
    WHERE h.sk_tiempo = t.sk_tiempo
      AND t.fecha BETWEEN v_fec_desde AND v_fec_hasta;

    GET DIAGNOSTICS borrados = ROW_COUNT;
	
    -- 2) Insertamos nuevamente los hechos SOLO para ese período
    INSERT INTO dw.ht_reservas(
        sk_espacio,
        sk_estado_reserva,
        sk_tiempo,
        periodo_carga,
        cantidad
    )
    SELECT
        e.sk_espacio,
        er.sk_estado_reserva,
        t.sk_tiempo,
        p_periodo,
        COUNT(*) AS cantidad
    FROM ods.h_reservas_espacio h
    JOIN dw.dt_espacio e
        ON e.nombre_espacio = h.nom_espacio
    JOIN dw.dt_estados_reserva er
        ON er.nombre_estado = h.estado
    JOIN dw.dt_tiempo t
        ON t.fecha = h.fecha
    WHERE h.fecha BETWEEN v_fec_desde AND v_fec_hasta
    GROUP BY
        e.sk_espacio,
        er.sk_estado_reserva,
        t.sk_tiempo,
        p_periodo;

    GET DIAGNOSTICS ingresados = ROW_COUNT;
	
    -- 3) Registro en el histórico
    INSERT INTO dw.hist_cargas_ht(
        tabla_ht,
        periodo,
        fecha_carga,
        reg_borrados,
        reg_insertados
    )
    VALUES (
        'ht_reservas',
        p_periodo,
        CURRENT_TIMESTAMP,
        borrados,
        ingresados
    );
END;
$$;




-- Funciones de auditoría

CREATE OR REPLACE FUNCTION dw.f_aud_dt_espacio()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    fila JSONB;
    v_sk INT;
BEGIN
    fila := TO_JSONB(COALESCE(NEW, OLD));
    v_sk := (COALESCE(NEW, OLD)).sk_espacio;

    INSERT INTO dw.aud_dt_espacio(sk_espacio, accion, usuario, fecha, detalle)
    VALUES (v_sk, TG_OP, CURRENT_USER, NOW(), fila);

    RETURN COALESCE(NEW, OLD);
END;
$$;


CREATE OR REPLACE FUNCTION dw.f_aud_dt_estados_reserva()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    fila JSONB;
    v_sk INT;
BEGIN
    fila := TO_JSONB(COALESCE(NEW, OLD));
    v_sk := (COALESCE(NEW, OLD)).sk_estado_reserva;

    INSERT INTO dw.aud_dt_estados_reserva(sk_estado_reserva, accion, usuario, fecha, detalle)
    VALUES (v_sk, TG_OP, CURRENT_USER, NOW(), fila);

    RETURN COALESCE(NEW, OLD);
END;
$$;


CREATE OR REPLACE FUNCTION dw.f_aud_dt_tiempo()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    fila JSONB;
    v_sk INT;
BEGIN
    fila := TO_JSONB(COALESCE(NEW, OLD));
    v_sk := (COALESCE(NEW, OLD)).sk_tiempo;

    INSERT INTO dw.aud_dt_tiempo(sk_tiempo, accion, usuario, fecha, detalle)
    VALUES (v_sk, TG_OP, CURRENT_USER, NOW(), fila);

    RETURN COALESCE(NEW, OLD);
END;
$$;



-- Triggers de auditoría

CREATE TRIGGER t_aud_dt_espacio
	AFTER INSERT OR UPDATE OR DELETE ON dw.dt_espacio
	FOR EACH ROW EXECUTE FUNCTION dw.f_aud_dt_espacio();

CREATE TRIGGER t_aud_dt_estados_reserva
	AFTER INSERT OR UPDATE OR DELETE ON dw.dt_estados_reserva
	FOR EACH ROW EXECUTE FUNCTION dw.f_aud_dt_estados_reserva();

CREATE TRIGGER t_aud_dt_tiempo
	AFTER INSERT OR UPDATE OR DELETE ON dw.dt_tiempo
	FOR EACH ROW EXECUTE FUNCTION dw.f_aud_dt_tiempo();
	
CALL ods.recargar_ods();
CALL dw.p_cargar_dt_espacio();
CALL dw.p_cargar_dt_estados_reserva();
CALL dw.p_cargar_dt_tiempo('2020-01-01','2025-11-29');


CALL dw.p_cargar_ht_reservas('2022Q1');
CALL dw.p_cargar_ht_reservas('2022Q2');
CALL dw.p_cargar_ht_reservas('2022Q3');
CALL dw.p_cargar_ht_reservas('2022Q4');

CALL dw.p_cargar_ht_reservas('2023Q1');
CALL dw.p_cargar_ht_reservas('2023Q2');
CALL dw.p_cargar_ht_reservas('2023Q3');
CALL dw.p_cargar_ht_reservas('2023Q4');

CALL dw.p_cargar_ht_reservas('2024Q1');
CALL dw.p_cargar_ht_reservas('2024Q2');
CALL dw.p_cargar_ht_reservas('2024Q3');
CALL dw.p_cargar_ht_reservas('2024Q4');

CALL dw.p_cargar_ht_reservas('2025Q1');
CALL dw.p_cargar_ht_reservas('2025Q2');
CALL dw.p_cargar_ht_reservas('2025Q3');
CALL dw.p_cargar_ht_reservas('2025Q4');


/*
VISTAS PARA RESPONDER LAS PREGUNTAS DEL NEGOCIO
Estas vistas las vas a consumir desde Looker Studio.
*/

-- ¿Qué porcentaje de reservas tuvo cada espacio por trimestre (distinguiendo confirmadas y canceladas)?

CREATE OR REPLACE VIEW dw.v_resumen_espacio_trimestre AS
SELECT 
    t.anio,                         
    t.trimestre,                    
    e.nombre_espacio,                   
    SUM(h.cantidad) AS total_reservas,         
    
    SUM(
        CASE 
            WHEN er.nombre_estado = 'CONFIRMADA' 
            THEN h.cantidad 
            ELSE 0 
        END
    ) AS reservas_confirmadas,   
    
    SUM(
        CASE 
            WHEN er.nombre_estado = 'CANCELADA' 
            THEN h.cantidad 
            ELSE 0 
        END
    ) AS reservas_canceladas,   
    
    CASE
        WHEN SUM(h.cantidad) > 0 THEN
            ROUND(
                100.0 * SUM(
                    CASE 
                        WHEN er.nombre_estado = 'CANCELADA' 
                        THEN h.cantidad 
                        ELSE 0 
                    END
                ) / SUM(h.cantidad),
                2
            )
        ELSE 0
    END AS pct_cancelacion_total, 
	
    CASE
        WHEN SUM(
                CASE 
                    WHEN er.nombre_estado IN ('CONFIRMADA','CANCELADA') 
                    THEN h.cantidad 
                    ELSE 0 
                END
            ) > 0
        THEN ROUND(
            100.0 * SUM(
                CASE 
                    WHEN er.nombre_estado = 'CANCELADA' 
                    THEN h.cantidad 
                    ELSE 0 
                END
            )
            / SUM(
                CASE 
                    WHEN er.nombre_estado IN ('CONFIRMADA','CANCELADA') 
                    THEN h.cantidad 
                    ELSE 0 
                END
            ),
            2
        )
        ELSE 0
    END AS pct_cancelacion_efectiva 
    
FROM dw.ht_reservas h
JOIN dw.dt_tiempo t 
    ON t.sk_tiempo = h.sk_tiempo
JOIN dw.dt_espacio e 
    ON e.sk_espacio = h.sk_espacio
JOIN dw.dt_estados_reserva er 
    ON er.sk_estado_reserva = h.sk_estado_reserva
    
GROUP BY
    t.anio,
    t.trimestre,
    e.nombre_espacio;

select * from dw.v_resumen_espacio_trimestre

------------------------------------------------

-- ¿Cuál fue el espacio más reservado en cada trimestre?


CREATE OR REPLACE VIEW dw.v_espacio_mas_reservado_trimestre AS
WITH rankeados AS (
    SELECT
        anio,
        trimestre,
        nombre_espacio,
        total_reservas,
        RANK() OVER (
            PARTITION BY anio, trimestre   
            ORDER BY total_reservas DESC  
        ) AS rn            
    FROM dw.v_resumen_espacio_trimestre
)
SELECT
    anio,
    trimestre,
    nombre_espacio,   
    total_reservas     
FROM rankeados
WHERE rn = 1;    



-----------------------------------------------

-- ¿Cuál fue el espacio que tuvo mayor porcentaje de cancelación de reservas por trimestre?

CREATE OR REPLACE VIEW dw.v_espacio_mayor_cancelacion_trimestre AS
WITH rankeados AS (
    SELECT
        anio,
        trimestre,
        nombre_espacio,
        total_reservas,
        reservas_canceladas,
        pct_cancelacion_efectiva,
        RANK() OVER (
            PARTITION BY anio, trimestre            
            ORDER BY pct_cancelacion_efectiva DESC  
        ) AS rn                                      
    FROM dw.v_resumen_espacio_trimestre
    WHERE total_reservas > 0                    
)
SELECT
    anio,
    trimestre,
    nombre_espacio,            
    total_reservas,          
    reservas_canceladas,        
    pct_cancelacion_efectiva     
FROM rankeados
WHERE rn = 1;

GRANT CONNECT ON DATABASE "datawarehouse" TO data_analyst;
GRANT CONNECT ON DATABASE "datawarehouse" TO looker_analyst;

-- Rol de analista de datos solo con USO del esquema y SELECT
GRANT USAGE ON SCHEMA dw TO data_analyst;
GRANT SELECT ON ALL TABLES IN SCHEMA dw TO data_analyst;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA dw TO data_analyst;

-- looker_analyst hereda de data_analyst
GRANT data_analyst TO looker_analyst;

-- Privilegios por defecto para futuras tablas/vistas del esquema dw
ALTER DEFAULT PRIVILEGES IN SCHEMA dw
    GRANT SELECT ON TABLES TO data_analyst;

ALTER DEFAULT PRIVILEGES IN SCHEMA dw
    GRANT SELECT ON SEQUENCES TO data_analyst;






