
CREATE SCHEMA proyecto;


CREATE TABLE proyecto.perfiles (
    id_perfil SERIAL PRIMARY KEY,
    nombre VARCHAR(30) UNIQUE NOT NULL,
    estado BOOLEAN NOT NULL,
    descripcion VARCHAR(150) NOT NULL
);


CREATE TABLE proyecto.funcionalidades (
    id_funcionalidad SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255),
    estado BOOLEAN NOT NULL
);

CREATE TABLE proyecto.subcomisiones (
    id_subcomision SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    descripcion VARCHAR(200),
    estado BOOLEAN NOT NULL,
    raz_baja VARCHAR(200)
);

CREATE TABLE proyecto.tipos_actividades (
    id_tip_actividad SERIAL PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    descripcion VARCHAR(200),
    estado BOOLEAN NOT NULL,
    fec_baja DATE,
    raz_baja VARCHAR(200),
    comentarios VARCHAR(200)
);

CREATE TABLE proyecto.espacios (
    id_espacio SERIAL PRIMARY KEY,
    observaciones VARCHAR(100),
    tar_no_socio INT,
    tar_socio INT,
    nombre VARCHAR(30) NOT NULL,
    capacidad INT NOT NULL,
    estado BOOLEAN NOT NULL,
    pre_hor_extra INT,
    pre_limpieza INT,
    fec_vig_precio DATE
);

CREATE TABLE proyecto.usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR(30) NOT NULL,
    apellido VARCHAR(30) NOT NULL,
    contrasenia VARCHAR(100) NOT NULL,
    calle VARCHAR(30) NOT NULL,
    num_puerta INT NOT NULL,
    apto VARCHAR(30),
    id_perfil INT NOT NULL,
    estado BOOLEAN NOT NULL,
    fec_nacimiento DATE NOT NULL,
    tip_documento VARCHAR(30)  NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    num_documento VARCHAR(100) NOT NULL,
    fec_camb_contrasenia TIMESTAMP,
    UNIQUE (tip_documento, num_documento),
    FOREIGN KEY (id_perfil) REFERENCES proyecto.perfiles (id_perfil)
);

CREATE TABLE proyecto.telefonos (
    id_telefono SERIAL PRIMARY KEY,
    id_usuario INT NOT NULL,
    numero VARCHAR(20) NOT NULL,
    UNIQUE (numero, id_usuario),
    FOREIGN KEY (id_usuario) REFERENCES proyecto.usuarios (id_usuario)
);

CREATE TABLE proyecto.socios (
  id_socio SERIAL PRIMARY KEY,
  uso_len_senias BOOLEAN NOT NULL,
  dif_auditiva BOOLEAN NOT NULL,
  id_usuario INTEGER NOT NULL,
  des_dif_auditiva VARCHAR(255),
  FOREIGN KEY (id_usuario) REFERENCES proyecto.usuarios (id_usuario)
);

CREATE TABLE proyecto.socio_subcomisiones (
  id_soc_subcomision SERIAL PRIMARY KEY,
  id_socio INTEGER NOT NULL,
  id_subcomision INTEGER NOT NULL,
  estado BOOLEAN NOT NULL,
  raz_baja VARCHAR(200),
  UNIQUE (id_socio, id_subcomision),
  FOREIGN KEY (id_socio) REFERENCES proyecto.socios (id_socio),
  FOREIGN KEY (id_subcomision) REFERENCES proyecto.subcomisiones (id_subcomision)
);

CREATE TABLE proyecto.reservas_espacio (
  id_reserva SERIAL PRIMARY KEY,
  saldo INT,
  mon_total INT,
  can_personas INT NOT NULL,
  id_espacio INT NOT NULL,
  id_usuario INT NOT NULL,
  hor_inicio TIME NOT NULL,
  hor_fin TIME NOT NULL,
  fec_reserva DATE NOT NULL,
  req_senia BOOLEAN,
  estado VARCHAR(20) NOT NULL,
  hor_extra INT NOT NULL,
  limpieza BOOLEAN NOT NULL,
  fec_evento DATE NOT NULL,
  fec_ven_senia DATE,
  fec_pag_senia DATE,
  fec_confirmacion TIMESTAMP,
  FOREIGN KEY (id_espacio) REFERENCES proyecto.espacios (id_espacio),
  FOREIGN KEY (id_usuario) REFERENCES proyecto.usuarios (id_usuario)
);

CREATE TABLE proyecto.actividades (
    id_actividad SERIAL PRIMARY KEY,
    nom_actividad VARCHAR(30) NOT NULL,
    fec_actividad DATE NOT NULL,
    hor_comienzo TIME NOT NULL,
    descripcion VARCHAR(100),
    costo INT,
    estado VARCHAR(20) NOT NULL,
    hor_fin TIME NOT NULL,
    id_tip_actividad INT NOT NULL,
    req_inscripcion BOOLEAN NOT NULL,
    fec_ape_inscripcion DATE,
    observaciones VARCHAR(200),
    id_espacio INT NOT NULL,
    FOREIGN KEY (id_tip_actividad) REFERENCES proyecto.tipos_actividades (id_tip_actividad),
    FOREIGN KEY (id_espacio) REFERENCES proyecto.espacios (id_espacio)
);

CREATE TABLE proyecto.inscripciones_actividad (
  id_inscripcion SERIAL PRIMARY KEY,
  id_usuario INT NOT NULL,
  id_actividad INT NOT NULL,
  fec_inscripcion DATE NOT NULL,
  estado VARCHAR(20) NOT NULL,
  pagado BOOLEAN NOT NULL,
  FOREIGN KEY (id_usuario)   REFERENCES proyecto.usuarios (id_usuario),
  FOREIGN KEY (id_actividad) REFERENCES proyecto.actividades (id_actividad)
);

CREATE TABLE proyecto.cuotas (
  id_cuota SERIAL PRIMARY KEY,
  id_usuario INT NOT NULL,
  mes INT NOT NULL,
  anio INT NOT NULL,
  fec_vencimiento DATE NOT NULL,
  estado VARCHAR(20) NOT NULL,
  monto NUMERIC(10,2) NOT NULL,
  FOREIGN KEY (id_usuario) REFERENCES proyecto.usuarios (id_usuario)
);


CREATE TABLE proyecto.pagos (
  id_pago  SERIAL PRIMARY KEY,
  id_usuario INT NOT NULL,
  id_usu_registro INT NOT NULL,
  fec_pago DATE NOT NULL,
  monto NUMERIC(10,2) NOT NULL,
  tip_pago VARCHAR(30) NOT NULL,
  for_pago VARCHAR(30) NOT NULL,
  id_cuota INT,
  id_ins_actividad INT,
  id_res_espacio INT,
  observaciones VARCHAR(200),
  estado BOOLEAN NOT NULL,
  FOREIGN KEY (id_usuario) REFERENCES proyecto.usuarios (id_usuario),
  FOREIGN KEY (id_usu_registro) REFERENCES proyecto.usuarios (id_usuario),
  FOREIGN KEY (id_cuota) REFERENCES proyecto.cuotas (id_cuota),
  FOREIGN KEY (id_ins_actividad) REFERENCES proyecto.inscripciones_actividad (id_inscripcion),
  FOREIGN KEY (id_res_espacio) REFERENCES proyecto.reservas_espacio (id_reserva)
);


CREATE TABLE proyecto.auditorias (
  id_auditoria SERIAL PRIMARY KEY,
  ip_cliente VARCHAR(255) NOT NULL,
  fecha DATE NOT NULL,
  hora TIME NOT NULL,
  id_usuario INT NOT NULL,
  id_funcionalidad INT NOT NULL,
  id_afectado INT,
  FOREIGN KEY (id_usuario) REFERENCES proyecto.usuarios (id_usuario),
  FOREIGN KEY (id_funcionalidad) REFERENCES proyecto.funcionalidades (id_funcionalidad)
);

CREATE TABLE proyecto.perfiles_funcionalidades (
  id_perfil INT NOT NULL,
  id_funcionalidad INT NOT NULL,
  PRIMARY KEY (id_perfil, id_funcionalidad),
  FOREIGN KEY (id_perfil) REFERENCES proyecto.perfiles (id_perfil),
  FOREIGN KEY (id_funcionalidad) REFERENCES proyecto.funcionalidades (id_funcionalidad)
);


ALTER TABLE proyecto.usuarios
	ADD CONSTRAINT check_num_puerta CHECK (num_puerta > 0);

ALTER TABLE proyecto.usuarios
	ADD CONSTRAINT check_fec_nacimiento_usuario CHECK (fec_nacimiento >= CURRENT_DATE - INTERVAL '120 years' AND fec_nacimiento <= CURRENT_DATE);

ALTER TABLE proyecto.usuarios
	ADD CONSTRAINT check_tip_documento CHECK (tip_documento IN ('CI', 'PASAPORTE', 'OTRO'));

ALTER TABLE proyecto.usuarios
	ADD CONSTRAINT check_correo CHECK (correo ~* '^[A-Z0-9](?:[A-Z0-9]|[._-](?=[A-Z0-9]))*@[A-Z0-9]+(?:\.[A-Z0-9]+)*\.[A-Z]{2,}$');



ALTER TABLE proyecto.telefonos
 ADD CONSTRAINT check_formato_telefono CHECK (numero ~ '^\+?\d{7,15}$');




ALTER TABLE proyecto.actividades
	ADD CONSTRAINT check_costo_actividad CHECK(costo >= 0);

ALTER TABLE proyecto.actividades
	ADD CONSTRAINT check_horario_actividad CHECK(hor_fin > hor_comienzo);

ALTER TABLE proyecto.actividades
	ADD CONSTRAINT check_fechas_actividad CHECK((req_inscripcion = false) OR (fec_ape_inscripcion IS NOT NULL AND fec_actividad > fec_ape_inscripcion));

ALTER TABLE proyecto.actividades
	ADD CONSTRAINT check_estado_actividad CHECK (estado IN ('PROGRAMADA', 'FINALIZADA', 'CANCELADA'));





ALTER TABLE proyecto.cuotas
	ADD CONSTRAINT check_estado_cuota CHECK (estado IN ('PENDIENTE', 'PAGADA', 'VENCIDA'));

ALTER TABLE proyecto.cuotas
	ADD CONSTRAINT check_anio_cuota CHECK (anio BETWEEN 2023 AND 2030);

ALTER TABLE proyecto.cuotas
	ADD CONSTRAINT check_monto_cuota CHECK (monto > 0);



ALTER TABLE	proyecto.pagos
	ADD CONSTRAINT check_monto_pago CHECK(monto > 0);

ALTER TABLE proyecto.pagos
	ADD CONSTRAINT check_referencia_tip_pago CHECK((tip_pago = 'CUOTA' AND id_cuota IS NOT NULL AND id_ins_actividad IS NULL AND id_res_espacio IS NULL)
										   OR
										  (tip_pago = 'INSCRIPCION_ACTIVIDAD' AND id_ins_actividad IS NOT NULL AND id_cuota IS NULL AND id_res_espacio IS NULL)
										  OR
										  (tip_pago IN('RESERVA_ESPACIO_SENIA', 'RESERVA_ESPACIO_SALDO', 'RESERVA_ESPACIO_TOTAL') AND id_res_espacio IS NOT NULL AND id_cuota IS NULL AND id_ins_actividad IS NULL
										  )
									);

ALTER TABLE proyecto.pagos
	ADD CONSTRAINT check_forma_pago CHECK (for_pago IN('EFECTIVO', 'TRANSFERENCIA', 'MERCADO_PAGO', 'CREDITO', 'DEBITO', 'OTRO'));


ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_can_personas_reserva CHECK (can_personas > 0);

ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_saldo_reserva CHECK (saldo >= 0);

ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_hora_extra_reserva CHECK (hor_extra >= 0);

ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_fecha_reserva CHECK (fec_reserva <= fec_evento);

ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_fecha_evento_reserva CHECK (fec_evento >= CURRENT_DATE);

ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_horario_reserva CHECK(hor_fin > hor_inicio);

ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_monto_reserva CHECK((mon_total >= 0) AND (saldo >= 0) AND (mon_total >= saldo));

ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_estado_reserva CHECK(estado IN ('PENDIENTE', 'SENIADA', 'CONFIRMADA', 'CANCELADA'));


ALTER TABLE proyecto.reservas_espacio
	ADD CONSTRAINT check_fec_pago_senia CHECK (fec_pag_senia IS NULL
															OR (fec_pag_senia >= fec_reserva AND fec_pag_senia <= fec_evento));

ALTER TABLE proyecto.inscripciones_actividad
	ADD CONSTRAINT check_estado_cuota CHECK (estado IN ('PENDIENTE', 'PAGADA', 'VENCIDA'));


ALTER TABLE proyecto.espacios
	ADD CONSTRAINT check_capacidad_reserva CHECK(capacidad >= 0);

ALTER TABLE proyecto.espacios
	ADD CONSTRAINT check_tarifa_no_socio CHECK(tar_no_socio IS NOT NULL AND tar_no_socio > 0);

ALTER TABLE proyecto.espacios
	ADD CONSTRAINT check_tarifa_socio CHECK(tar_socio IS NOT NULL AND tar_socio > 0);

ALTER TABLE proyecto.espacios
	ADD CONSTRAINT check_precio_hora_extra CHECK(pre_hor_extra IS NOT NULL AND pre_hor_extra >= 0);

ALTER TABLE proyecto.espacios
	ADD CONSTRAINT check_precio_limpieza CHECK(pre_limpieza IS NOT NULL AND pre_limpieza >= 0);


ALTER TABLE proyecto.auditorias
	ADD CONSTRAINT check_fecha_auditoria CHECK(fecha <= CURRENT_DATE);


INSERT INTO proyecto.perfiles (id_perfil, nombre, estado, descripcion) VALUES
    (1, 'Auxiliar administrativo', TRUE, 'Perfil con funciones de apoyo administrativo'),
    (2, 'No socio', TRUE, 'Usuario no socio'),
    (3, 'Socio', TRUE, 'Usuario socio de la institución'),
    (4, 'Administrador', TRUE, 'Perfil con funcionalidades de administrador');

INSERT INTO proyecto.funcionalidades (id_funcionalidad, nombre, descripcion, estado) VALUES
  (1,'Registro de Usuario','Registra un nuevo usuario. Valida cédula/correo/documento y perfil. Queda inactivo hasta aprobación.',TRUE),
  (2,'Login de Usuario','Autenticación mediante email y contraseña; devuelve un JWT para futuras peticiones.',TRUE),
  (3,'Listado de Usuarios con filtros','Búsqueda paginada por nombre, apellido, documento, perfil y estado.',TRUE),
  (4,'Modificación de Usuario','Edición de los datos de un usuario (sin cambiar email/documento/contraseña).',TRUE),
  (5,'Baja de Usuario','Desactivación lógica del usuario (estado inactivo).',TRUE),
  (6,'Activar Usuario','Activación lógica de un usuario previamente inactivo.',TRUE),
  (7,'Cambio de perfil de usuario','Actualiza el perfil asignado al usuario; si es Socio, requiere datos adicionales.',TRUE),
  (8,'Modificación de datos propios del Usuario','Un usuario autenticado actualiza sus propios datos personales y contraseña.',TRUE),
  (9,'Ingreso de Tipo de Actividad','Crea un tipo de actividad (nombre/descr). Por defecto queda inactivo.',TRUE),
  (10,'Activar Tipo de Actividad','Activa un tipo de actividad previamente inactivo.',TRUE),
  (11,'Modificación de Tipo de Actividad','Edita la descripción de un tipo de actividad existente.',TRUE),
  (12,'Baja del Tipo de Actividad','Elimina lógicamente un tipo de actividad (registra baja/motivo/comentario).',TRUE),
  (13,'Listado de Tipos de Actividad','Lista todos los tipos de actividad, activos e inactivos.',TRUE),
  (14,'Listado de Tipos Activos','Lista únicamente los tipos de actividad activos.',TRUE),
  (15,'Obtener Tipo de Actividad por ID','Devuelve el detalle de un tipo de actividad según su ID.',TRUE),
  (16,'Crear Subcomisión','Crea una subcomisión en el sistema.',TRUE),
  (17,'Modificación de Subcomisión','Actualiza los datos de una subcomisión existente.',TRUE),
  (18,'Cambio de estado de Subcomisión','Activa o da de baja una subcomisión (con motivo).',TRUE),
  (19,'Obtener Subcomisión por ID','Devuelve los datos de una subcomisión específica según su ID.',TRUE),
  (20,'Listado de Subcomisiones','Lista subcomisiones; permite filtrar por soloActivas.',TRUE),
  (21,'Asignar subcomisión a socio','Asigna una subcomisión a un socio (solo ADMIN/AUX).',TRUE),
  (22,'Baja de asignación socio-subcomisión','Baja lógica de una asignación socio-subcomisión con razón (solo ADMIN/AUX).',TRUE),
  (23,'Autoasignación de subcomisión','El socio autenticado se autoasigna a una subcomisión.',TRUE),
  (24,'Listar asignaciones activas de un socio','Lista las asignaciones activas de un socio específico (solo ADMIN/AUX).',TRUE),
  (25,'Crear reserva de espacio (Admin/Aux)','Crea una reserva de espacio y devuelve los datos de confirmación.',TRUE),
  (26,'Cancelar reserva de espacio (Admin/Aux)','Marca la reserva como inactiva (baja lógica) y libera el espacio.',TRUE),
  (27,'Crear reserva de espacio (Usuario)','El usuario autenticado crea una reserva para sí mismo.',TRUE),
  (28,'Cancelar propia reserva de espacio','El usuario autenticado cancela su propia reserva activa.',TRUE),
  (29,'Listar mis reservas activas (paginado)','Devuelve las reservas activas del usuario autenticado con paginación.',TRUE),
  (30,'Listar todas las reservas activas (paginado)','Devuelve todas las reservas activas del sistema con paginación (solo ADMIN/AUX).',TRUE),
  (31,'Listar reservas activas por usuario (paginado)','Devuelve las reservas activas de un usuario específico con paginación (solo ADMIN/AUX).',TRUE),
  (32,'Consultar espacios disponibles','Lista los espacios disponibles según fecha, horario y cantidad de personas, evitando solapamientos.',TRUE),
  (33,'Verificar reservas con seña vencida','Ejecuta el proceso manual que cancela reservas cuya seña no fue pagada en tiempo y forma.',TRUE),
  (34,'Reporte de reservas de espacios','Devuelve un listado detallado de reservas por fechas, espacios y estados.',TRUE),
  (35,'Enviar reporte de reservas (Excel por email)','Genera el Excel del reporte de reservas según filtros y lo envía por correo.',TRUE),
  (36,'Filtrar reporte de auditoría','Permite filtrar por usuario, rango de fechas e ID de funcionalidad y devuelve el listado en JSON.',TRUE),
  (37,'Enviar reporte de auditoría (Excel por email)','Genera el Excel del reporte de auditoría según los filtros y lo envía por correo electrónico.',TRUE),
  (38,'Listar inscripciones por fechas y tipo','Devuelve un listado de inscripciones filtrando por rango de fechas, actividades, tipos y estados.',TRUE),
  (39,'Enviar reporte de inscripciones (Excel por email)','Genera el Excel de inscripciones según los filtros y lo envía por correo electrónico.',TRUE),
  (40,'Crear perfil','Crea un perfil de usuario con el estado inactivo por defecto.',TRUE),
  (41,'Eliminar perfil (baja lógica)','Desactiva un perfil cambiando su estado a inactivo.',TRUE),
  (42,'Activar perfil','Activa un perfil previamente inactivo.',TRUE),
  (43,'Actualizar perfil','Modifica los datos de un perfil existente (excepto su estado).',TRUE),
  (44,'Listar perfiles','Obtiene todos los perfiles con filtros opcionales (nombre, estado).',TRUE),
  (45,'Obtener perfil por ID','Devuelve el detalle de un perfil según su ID.',TRUE),
  (46,'Crear inscripción (modo admin)','Crea una inscripción para un usuario en una actividad activa que requiera inscripción.',TRUE),
  (47,'Cancelar inscripción (modo admin)','Cancela una inscripción activa existente (baja lógica).',TRUE),
  (48,'Crear inscripción (modo usuario)','El usuario autenticado se inscribe a una actividad activa que requiere inscripción.',TRUE),
  (49,'Cancelar inscripción propia','El usuario autenticado cancela su propia inscripción activa.',TRUE),
  (50,'Listar mis inscripciones activas (paginado)','Devuelve las inscripciones activas del usuario autenticado, con paginación.',TRUE),
  (51,'Listar inscripciones activas (paginado)','Devuelve todas las inscripciones activas del sistema, con paginación (solo Administrador o Auxiliar Administrativo).',TRUE),
  (52,'Listar inscripciones activas por usuario (paginado)','Devuelve las inscripciones activas de un usuario específico, con paginación (solo Administrador o Auxiliar Administrativo).',TRUE),
  (53,'Registrar pago de cuota','Registrar el pago de una cuota pendiente o vencida (incluye recargos si corresponde).',TRUE),
  (54,'Registrar pago de inscripción a actividad','Registrar el pago de una inscripción a actividad para un usuario.',TRUE),
  (55,'Registrar pago de seña de reserva','Registrar el pago de la seña para una reserva de espacio (si aplica).',TRUE),
  (56,'Registrar pago de saldo de reserva','Registrar el pago del saldo pendiente de una reserva (luego de la seña).',TRUE),
  (57,'Modificar pago','Modificar forma de pago, fecha y observaciones de un pago activo.',TRUE),
  (58,'Cancelar pago','Cancelar un pago y revertir efectos en cuotas/inscripciones/reservas.',TRUE),
  (59,'Listar pagos (paginado)','Listar pagos registrados con paginación.',TRUE),
  (60,'Listar pagos por usuario','Listar todos los pagos realizados por un usuario específico.',TRUE),
  (61,'Crear funcionalidad','Crear una nueva funcionalidad en el sistema (solo ADMIN).',TRUE),
  (62,'Listar funcionalidades (filtros/paginación)','Listar funcionalidades con filtros de estado/nombre y paginación.',TRUE),
  (63,'Obtener funcionalidad por ID','Obtener detalles de una funcionalidad específica por su ID.',TRUE),
  (64,'Actualizar funcionalidad','Actualizar la descripción de una funcionalidad existente (no cambia el nombre).',TRUE),
  (65,'Baja lógica de funcionalidad','Marcar una funcionalidad como inactiva (baja lógica).',TRUE),
  (66,'Asignar funcionalidades a perfil','Agregar una o varias funcionalidades a un perfil.',TRUE),
  (67,'Desasignar funcionalidades de perfil','Eliminar una o varias funcionalidades previamente asignadas a un perfil.',TRUE),
  (68,'Sobrescribir funcionalidades de perfil','Reemplazar completamente las funcionalidades asignadas a un perfil por un nuevo conjunto.',TRUE),
  (69,'Listar funcionalidades de un perfil','Listar todas las funcionalidades actualmente asignadas a un perfil.',TRUE),
  (70,'Crear espacio','Registrar un nuevo espacio en el sistema (queda inactivo por defecto).',TRUE),
  (71,'Listar espacios','Listar espacios con filtros opcionales por nombre y estado.',TRUE),
  (72,'Actualizar espacio','Actualizar los datos de un espacio existente.',TRUE),
  (73,'Cambiar estado de espacio','Activar o desactivar un espacio; rechaza desactivar si hay actividades futuras.',TRUE),
  (74,'Generar cuotas mensuales','Ejecución manual de la generación mensual de cuotas.',TRUE),
  (75,'Verificar cuotas vencidas','Ejecución manual para verificar y marcar cuotas vencidas.',TRUE),
  (76,'Listar cuotas pendientes o vencidas por usuario','Listar cuotas en estado PENDIENTENTE o VENCIDA para un usuario específico.',TRUE),
  (77,'Crear actividad','Crear una nueva actividad (queda inactiva inicialmente y valida solapamientos de espacio/fechas).',TRUE),
  (78,'Modificar actividad','Modificar datos de una actividad existente (excepto el nombre), con validaciones de fechas y solapamientos.',TRUE),
  (79,'Cambiar estado de actividad','Activar o inactivar (baja lógica) una actividad con restricciones según su estado/fechas.',TRUE),
  (80,'Listar actividades con filtros','Listado general con filtros por nombre, tipo, fecha, costo y estado.',TRUE),
  (81,'Listar actividades inscribibles','Listado de actividades disponibles para inscribirse con filtros opcionales.',TRUE),
(82,'Cambiar contraseña',
      'Permite al usuario autenticado cambiar su contraseña actual.',TRUE),
  (83,'Obtener Actividad por ID',
      'Devuelve los datos de una actividad específica según el ID.',TRUE),
  (84,'Listar actividades participables',
      'Listado de actividades en las que el usuario puede participar actualmente (inscribibles pagas y gratuitas sin inscripción).',TRUE),
  (85,'Marcar actividades finalizadas (proceso manual)',
      'Proceso manual que marca como FINALIZADAS las actividades PROGRAMADAS cuyo fin ya ocurrió.',TRUE),
  (86,'Obtener monto total de cuotas pendientes',
      'Calcula la suma total de los montos de todas las cuotas en estado PENDIENTE o VENCIDA.',TRUE),
  (87,'Listar mis inscripciones confirmadas (paginado)',
      'Devuelve las inscripciones confirmadas del usuario autenticado, con paginación.',TRUE),
  (88,'Listar inscripciones confirmadas por usuario (paginado)',
      'Devuelve las inscripciones confirmadas de un usuario específico, con paginación.',TRUE),
  (89,'Listar inscripciones activas por actividad (paginado)',
      'Devuelve las inscripciones activas de una actividad específica, con paginación.',TRUE),
  (90,'Registrar pago total de reserva',
      'Registrar el pago total del saldo pendiente de una reserva de espacio.',TRUE),
  (91,'Verificar reservas con pago total tardío',
      'Cancela reservas en estado PENDIENTE con fecha de evento próxima y saldo pendiente (proceso manual).',TRUE),
  (92,'Verificar cancelaciones de reservas (seña vencida + pago total tardío)',
      'Ejecución conjunta de los procesos de cancelación automática por seña vencida y pago total tardío.',TRUE),
  (93,'Login OAuth',
      'Autenticación con proveedores externos (Google/Meta), devuelve el token de sesión.',TRUE),
  (94,'Solicitud de recuperación de contraseña',
      'Envía un enlace temporal de recuperación al correo indicado (si existe).',TRUE),
  (95,'Restablecer contraseña con token',
      'Restablece la contraseña a partir de un token de recuperación válido.',TRUE),
  (96,'Obtener Usuario por ID',
      'Devuelve los datos completos de un usuario para su edición.',TRUE),
  (97,'Funcionalidad para testing',
      'Esta es una funcionalidad de prueba.',TRUE),
  (98,'Funcionalidad de prueba demo',
      'Esta funcionalidad es de prueba para la demo.',TRUE);


INSERT INTO proyecto.perfiles_funcionalidades (id_perfil, id_funcionalidad) VALUES
  -- Perfil 1 - Auxiliar administrativo
  (1,3),(1,4),(1,5),(1,6),(1,7),(1,8),(1,9),(1,10),(1,11),(1,12),(1,13),(1,14),
  (1,15),(1,16),(1,17),(1,18),(1,19),(1,20),(1,21),(1,22),(1,23),(1,24),(1,25),
  (1,26),(1,27),(1,28),(1,29),(1,30),(1,31),(1,32),(1,33),(1,34),(1,35),(1,36),
  (1,37),(1,38),(1,39),(1,40),(1,41),(1,42),(1,43),(1,44),(1,45),(1,46),(1,47),
  (1,48),(1,49),(1,50),(1,51),(1,52),(1,53),(1,54),(1,55),(1,56),(1,57),(1,58),
  (1,59),(1,60),(1,70),(1,71),(1,72),(1,73),(1,74),(1,75),(1,76),(1,77),
  (1,78),(1,79),(1,80),(1,81),
  (1,83),(1,84),(1,85),(1,86),(1,87),(1,88),(1,89),(1,90),(1,91),(1,92),

  -- Perfil 2 - No socio
  (2,8),(2,27),(2,28),(2,29),(2,32),(2,48),(2,49),(2,50),(2,81),
  (2,83),(2,84),(2,87),

  -- Perfil 3 - Socio
  (3,8),(3,19),(3,20),(3,23),(3,27),(3,28),(3,29),(3,32),
  (3,48),(3,49),(3,50),(3,81),
  (3,83),(3,84),(3,87),

  -- Perfil 4 - Administrador
  (4,3),(4,4),(4,5),(4,6),(4,7),(4,8),(4,9),(4,10),(4,11),(4,12),(4,13),(4,14),
  (4,15),(4,16),(4,17),(4,18),(4,19),(4,20),(4,21),(4,22),(4,23),(4,24),(4,25),
  (4,26),(4,27),(4,28),(4,29),(4,30),(4,31),(4,32),(4,33),(4,34),(4,35),(4,36),
  (4,37),(4,38),(4,39),(4,40),(4,41),(4,42),(4,43),(4,44),(4,45),(4,46),(4,47),
  (4,48),(4,49),(4,50),(4,51),(4,52),
  (4,61),(4,62),(4,63),(4,64),(4,65),(4,66),(4,67),(4,68),(4,69),
  (4,70),(4,71),(4,72),(4,73),
  (4,77),(4,78),(4,79),(4,80),(4,81),
  (4,83),(4,84),(4,85),(4,87),(4,88),(4,89),(4,91),(4,92);

