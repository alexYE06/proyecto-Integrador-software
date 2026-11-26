-- Completa HASTA 100 filas totales por tabla; conserva las filas existentes.
-- Datos académicos de ejemplo con nombres normales; no son registros reales.
-- NO depende de datos_prueba.sql. Ejecutar completo, con la aplicación cerrada.
-- Requiere MySQL 8+, tablas InnoDB y permisos CREATE ROUTINE / EXECUTE.
-- Usuarios NUEVOS: usuario1, usuario2... libres; contraseña común: Carmen2026!
-- No cambia contraseñas, roles ni estados de usuarios existentes.
-- Las rutas multimedia son referencias de ejemplo; no crean archivos físicos.
-- Si una tabla supera 100, o no se pueden conservar relaciones coherentes,
-- aborta sin borrar registros. Una segunda ejecución completa no agrega filas.

USE sistema_alertas;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

DELIMITER $$
DROP PROCEDURE IF EXISTS completar_tablas_100$$
CREATE PROCEDURE completar_tablas_100()
BEGIN
    DECLARE n INT DEFAULT 0;
    DECLARE cantidad INT;
    DECLARE posicion INT;
    DECLARE elegibles INT;
    DECLARE cid INT;
    DECLARE bid INT;
    DECLARE oid INT;
    DECLARE uid INT;
    DECLARE aid INT;
    DECLARE cmid INT;
    DECLARE did INT;
    DECLARE momento DATETIME;
    DECLARE inicio DATETIME;
    DECLARE fin DATETIME;
    DECLARE clave VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    DECLARE nombre VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    DECLARE apellido VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    DECLARE situacion VARCHAR(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    DECLARE detalle VARCHAR(255);
    DECLARE bloqueo INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        IF bloqueo = 1 THEN
            DO RELEASE_LOCK(CONCAT(DATABASE(), ':completar100'));
        END IF;
        RESIGNAL;
    END;

    SELECT GET_LOCK(CONCAT(DATABASE(), ':completar100'), 0) INTO bloqueo;
    IF COALESCE(bloqueo,0) <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Ya hay otra carga de 100 registros ejecutándose.';
    END IF;
    -- La carga requiere transacciones reales; no desactiva las claves foráneas.
    IF (SELECT COUNT(*) FROM information_schema.tables
        WHERE table_schema=DATABASE() AND engine='InnoDB'
          AND table_name IN ('usuario','conductor','operador','bus','comisaria','asignacion_turno','alerta','telemetria_gps','evidencia_multimedia','despacho_auxilio','cerco_preventivo','notificacion')) <> 12 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Faltan tablas o alguna no usa InnoDB. Revise crear_base_datos.sql.';
    END IF;
    START TRANSACTION;
    IF EXISTS (SELECT 1 FROM (SELECT 'usuario' AS tabla, COUNT(*) AS total FROM usuario
UNION ALL
SELECT 'conductor' AS tabla, COUNT(*) AS total FROM conductor
UNION ALL
SELECT 'operador' AS tabla, COUNT(*) AS total FROM operador
UNION ALL
SELECT 'bus' AS tabla, COUNT(*) AS total FROM bus
UNION ALL
SELECT 'comisaria' AS tabla, COUNT(*) AS total FROM comisaria
UNION ALL
SELECT 'asignacion_turno' AS tabla, COUNT(*) AS total FROM asignacion_turno
UNION ALL
SELECT 'alerta' AS tabla, COUNT(*) AS total FROM alerta
UNION ALL
SELECT 'telemetria_gps' AS tabla, COUNT(*) AS total FROM telemetria_gps
UNION ALL
SELECT 'evidencia_multimedia' AS tabla, COUNT(*) AS total FROM evidencia_multimedia
UNION ALL
SELECT 'despacho_auxilio' AS tabla, COUNT(*) AS total FROM despacho_auxilio
UNION ALL
SELECT 'cerco_preventivo' AS tabla, COUNT(*) AS total FROM cerco_preventivo
UNION ALL
SELECT 'notificacion' AS tabla, COUNT(*) AS total FROM notificacion) conteos WHERE total > 100) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Hay una tabla con más de 100 filas. No se borrará ningún registro.';
    END IF;

    -- 1. Usuarios: elige nombres libres, aunque haya huecos en la numeración.
    SET n=0;
    SELECT COUNT(*) INTO cantidad FROM usuario;
    WHILE cantidad < 100 DO
        SET n=n+1;
        SET clave=CONCAT('usuario',n);
        IF NOT EXISTS (SELECT 1 FROM usuario WHERE nombre_usuario=clave COLLATE utf8mb4_unicode_ci) THEN
            INSERT INTO usuario(nombre_usuario,contrasena,rol,estado)
            VALUES(clave,'Carmen2026!',IF(MOD(n,5)=0,'Administrador','Operador'),
                   IF(MOD(n,10)=0,'Inactivo','Activo'));
            SET cantidad=cantidad+1;
        END IF;
    END WHILE;

    -- 2. Conductores: DNI y licencia únicos; nombres y apellidos combinados.
    SET n=0;
    SELECT COUNT(*) INTO cantidad FROM conductor;
    WHILE cantidad < 100 DO
        SET n=n+1;
        SET clave=CAST(82000000+n AS CHAR);
        IF NOT EXISTS (SELECT 1 FROM conductor WHERE dni=clave COLLATE utf8mb4_unicode_ci
                       OR licencia=CONCAT('Q',clave) COLLATE utf8mb4_unicode_ci) THEN
            SET nombre=ELT(1+MOD(n-1,10),'Andrés','Gabriel','Mateo','Diego','Renato','Álvaro','Samuel','Nicolás','Sebastián','Luis');
            SET apellido=CONCAT(ELT(1+MOD(FLOOR((n-1)/10),10),'Medina','Cabrera','Fuentes','Rivas','Aguilar','Mendoza','Ponce','Salinas','Reyes','Vega'),' ',
                                ELT(1+MOD(n-1,10),'Vargas','Rojas','Torres','Flores','Silva','Castro','Ramos','Díaz','Soto','León'));
            INSERT INTO conductor(nombres,apellidos,dni,telefono,licencia,estado)
            VALUES(nombre,apellido,clave,NULL,CONCAT('Q',clave),IF(MOD(n,10)=0,'Inactivo','Activo'));
            SET cantidad=cantidad+1;
        END IF;
    END WHILE;

    -- 3. Buses: comprueba ambas claves únicas antes de insertar.
    SET n=0;
    SELECT COUNT(*) INTO cantidad FROM bus;
    WHILE cantidad < 100 DO
        SET n=n+1;
        SET clave=CONCAT('BC',LPAD(FLOOR((n-1)/1000),1,'0'),'-',LPAD(MOD(n,1000),3,'0'));
        IF NOT EXISTS (SELECT 1 FROM bus WHERE placa=clave COLLATE utf8mb4_unicode_ci
                       OR codigo_unidad=CONCAT('U-',LPAD(n,4,'0')) COLLATE utf8mb4_unicode_ci) THEN
            INSERT INTO bus(placa,codigo_unidad,modelo,capacidad,estado)
            VALUES(clave,CONCAT('U-',LPAD(n,4,'0')),
                   ELT(1+MOD(n-1,4),'Mercedes-Benz OF 1721','Volvo B270F','Volkswagen 17.230','Scania K250'),
                   40+5*MOD(n,3),CASE WHEN MOD(n,10)=0 THEN 'Inactivo' WHEN MOD(n,10)=9 THEN 'Mantenimiento' ELSE 'Activo' END);
            SET cantidad=cantidad+1;
        END IF;
    END WHILE;

    -- 4. Comisarías de ejemplo: sectores, sin atribuir teléfonos/domicilios reales.
    SET n=0;
    SELECT COUNT(*) INTO cantidad FROM comisaria;
    WHILE cantidad < 100 DO
        SET n=n+1;
        SET clave=CONCAT('Comisaría ',ELT(1+MOD(n-1,10),'Los Jardines','Santa Rosa','Las Palmeras','El Porvenir','San Gabriel','Los Olivos','La Esperanza','Vista Alegre','San Martín','El Progreso'),
                         ' - Sector ',1+FLOOR((n-1)/10));
        IF NOT EXISTS (SELECT 1 FROM comisaria cm WHERE cm.nombre=clave COLLATE utf8mb4_unicode_ci) THEN
            INSERT INTO comisaria(nombre,direccion,telefono,latitud,longitud)
            VALUES(clave,NULL,NULL,NULL,NULL);
            SET cantidad=cantidad+1;
        END IF;
    END WHILE;

    -- 5. Un perfil por usuario disponible. Administradores también pueden
    -- tener perfil de personal de central, con cargo de coordinación.
    SET n=0;
    SELECT COUNT(*) INTO cantidad FROM operador;
    WHILE cantidad < 100 DO
        SET uid=NULL;
        SELECT MIN(u.id_usuario) INTO uid FROM usuario u
        WHERE NOT EXISTS (SELECT 1 FROM operador o WHERE o.id_usuario=u.id_usuario);
        IF uid IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No quedan usuarios sin perfil para completar los operadores.';
        END IF;
        SET n=n+1;
        SET nombre=ELT(1+MOD(n-1,10),'Andrea','Valentina','Rodrigo','Daniela','Bruno','Isabel','Joaquín','Natalia','Adrián','Paola');
        SET apellido=CONCAT(ELT(1+MOD(FLOOR((n-1)/10),10),'Cabrera','Salinas','Ponce','Mendoza','Reyes','Aguilar','Vega','Rivas','Fuentes','Medina'),' ',
                            ELT(1+MOD(n-1,10),'León','Soto','Díaz','Ramos','Castro','Silva','Flores','Torres','Rojas','Vargas'));
        INSERT INTO operador(id_usuario,nombres,apellidos,telefono,cargo,estado)
        SELECT uid,nombre,apellido,NULL,
               IF(u.rol='Administrador','Coordinador de Central',ELT(1+MOD(n,3),'Operador de Central','Supervisor de Turno','Analista de Monitoreo')),u.estado
        FROM usuario u WHERE u.id_usuario=uid;
        SET cantidad=cantidad+1;
    END WHILE;

    -- 6. Alertas: seis por día, estados rotativos, personal y buses activos.
    SET n=0;
    SELECT COUNT(*) INTO cantidad FROM alerta;
    IF cantidad < 100 AND (
        NOT EXISTS(SELECT 1 FROM conductor WHERE estado='Activo') OR
        NOT EXISTS(SELECT 1 FROM bus WHERE estado='Activo') OR
        NOT EXISTS(SELECT 1 FROM operador o JOIN usuario u USING(id_usuario) WHERE o.estado='Activo' AND u.estado='Activo')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Se requiere al menos un conductor, bus y operador activos.';
    END IF;
    WHILE cantidad < 100 DO
        SET n=n+1;
        SELECT COUNT(*) INTO elegibles FROM conductor WHERE estado='Activo';
        SET posicion=MOD(n-1,elegibles);
        SELECT id_conductor INTO cid FROM conductor WHERE estado='Activo' ORDER BY id_conductor LIMIT posicion,1;
        SELECT COUNT(*) INTO elegibles FROM bus WHERE estado='Activo';
        SET posicion=MOD(n-1,elegibles);
        SELECT id_bus INTO bid FROM bus WHERE estado='Activo' ORDER BY id_bus LIMIT posicion,1;
        SELECT COUNT(*) INTO elegibles FROM operador o JOIN usuario u USING(id_usuario) WHERE o.estado='Activo' AND u.estado='Activo';
        SET posicion=MOD(n-1,elegibles);
        SELECT o.id_operador INTO oid FROM operador o JOIN usuario u USING(id_usuario)
        WHERE o.estado='Activo' AND u.estado='Activo' ORDER BY o.id_operador LIMIT posicion,1;
        SET momento=TIMESTAMP(DATE_ADD('2026-11-10',INTERVAL FLOOR((n-1)/6) DAY),MAKETIME(8+MOD(n-1,6),0,0));
        SET situacion=ELT(1+MOD(n-1,5),'Recibida','En Evaluación','Auxilio Despachado','Atendida','Falsa Alarma');
        SET detalle=ELT(1+MOD(n-1,5),'Aviso recibido; pendiente de verificación.',
                       'Central verifica la situación reportada por el conductor.',
                       'Apoyo solicitado; pendiente del cierre de la intervención.',
                       'Intervención concluida y situación controlada.',
                       'Activación accidental confirmada por central.');
        IF NOT EXISTS(SELECT 1 FROM alerta WHERE id_conductor=cid AND id_bus=bid AND fecha_hora=momento) THEN
            INSERT INTO alerta(id_conductor,id_bus,id_operador,fecha_hora,tipo_activacion,estado,descripcion)
            VALUES(cid,bid,oid,momento,ELT(1+MOD(n-1,3),'Tres pulsaciones botón encendido','Reporte manual de central','Llamada de emergencia'),situacion,detalle);
            SET cantidad=cantidad+1;
        END IF;
    END WHILE;

    -- 7. Turnos que cubren las alertas existentes y nuevas, sin solapamiento.
    -- Los turnos históricos se cierran aunque una incidencia siga pendiente.
    SET n=0;
    SELECT COUNT(*) INTO cantidad FROM asignacion_turno;
    IF cantidad < 100 THEN
        WHILE n < 100 DO
            SELECT id_conductor,id_bus,fecha_hora INTO cid,bid,momento FROM alerta ORDER BY fecha_hora,id_alerta LIMIT n,1;
            IF NOT EXISTS(SELECT 1 FROM asignacion_turno WHERE id_conductor=cid AND id_bus=bid AND fecha=DATE(momento)
                          AND hora_inicio<=TIME(momento) AND COALESCE(hora_fin,'23:59:59')>=TIME(momento) AND estado<>'Cancelado') THEN
                SET inicio=GREATEST(TIMESTAMP(DATE(momento)),DATE_SUB(momento,INTERVAL 15 MINUTE));
                SET fin=LEAST(TIMESTAMP(DATE(momento),'23:59:59'),DATE_ADD(momento,INTERVAL 15 MINUTE));
                IF cantidad>=100 OR EXISTS(SELECT 1 FROM asignacion_turno
                    WHERE fecha=DATE(momento) AND (id_conductor=cid OR id_bus=bid) AND estado<>'Cancelado'
                      AND hora_inicio<TIME(fin) AND COALESCE(hora_fin,'23:59:59')>TIME(inicio)) THEN
                    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se pueden cubrir las alertas con turnos sin solapamientos y máximo 100 filas.';
                END IF;
                INSERT INTO asignacion_turno(id_conductor,id_bus,fecha,hora_inicio,hora_fin,estado)
                VALUES(cid,bid,DATE(momento),TIME(inicio),TIME(fin),'Finalizado');
                SET cantidad=cantidad+1;
            END IF;
            SET n=n+1;
        END WHILE;
    END IF;
    SET n=0;
    WHILE cantidad < 100 DO
        SET n=n+1;
        SELECT MIN(id_conductor) INTO cid FROM conductor WHERE estado='Activo';
        SELECT MIN(id_bus) INTO bid FROM bus WHERE estado='Activo';
        SET momento=DATE_ADD(GREATEST(CURRENT_DATE(),'2026-12-01'),INTERVAL n DAY);
        IF NOT EXISTS(SELECT 1 FROM asignacion_turno WHERE fecha=DATE(momento) AND (id_conductor=cid OR id_bus=bid)) THEN
            INSERT INTO asignacion_turno(id_conductor,id_bus,fecha,hora_inicio,hora_fin,estado)
            VALUES(cid,bid,DATE(momento),'06:00:00','14:00:00',IF(MOD(n,3)=0,'Cancelado','Programado'));
            SET cantidad=cantidad+1;
        END IF;
    END WHILE;

    -- 8. GPS: prioriza alertas sin posiciones, siempre con su mismo bus.
    SELECT COUNT(*) INTO cantidad FROM telemetria_gps;
    WHILE cantidad < 100 DO
        SELECT a.id_alerta,a.id_bus,a.fecha_hora INTO aid,bid,momento FROM alerta a
        ORDER BY (SELECT COUNT(*) FROM telemetria_gps g WHERE g.id_alerta=a.id_alerta),a.id_alerta LIMIT 1;
        SELECT COALESCE(MAX(fecha_hora),momento) INTO momento FROM telemetria_gps WHERE id_alerta=aid;
        INSERT INTO telemetria_gps(id_bus,id_alerta,latitud,longitud,velocidad,fecha_hora)
        VALUES(bid,aid,-12.0300000-MOD(aid,20)*0.001,-76.9300000-MOD(aid,25)*0.001,MOD(aid*7,45),DATE_ADD(momento,INTERVAL 5 SECOND));
        SET cantidad=cantidad+1;
    END WHILE;

    -- 9. Referencias de evidencia: tipos normales, rutas distintas por alerta.
    SELECT COUNT(*) INTO cantidad FROM evidencia_multimedia;
    WHILE cantidad < 100 DO
        SELECT a.id_alerta,a.fecha_hora INTO aid,momento FROM alerta a
        ORDER BY (SELECT COUNT(*) FROM evidencia_multimedia e WHERE e.id_alerta=a.id_alerta),a.id_alerta LIMIT 1;
        SELECT COUNT(*)+1 INTO n FROM evidencia_multimedia WHERE id_alerta=aid;
        SET clave=CONCAT('evidencias/alerta_',aid,'/registro_',n,ELT(1+MOD(aid,3),'.jpg','.mp4','.wav'));
        WHILE EXISTS(SELECT 1 FROM evidencia_multimedia WHERE ruta_archivo=clave COLLATE utf8mb4_unicode_ci) DO
            SET n=n+1;
            SET clave=CONCAT('evidencias/alerta_',aid,'/registro_',n,ELT(1+MOD(aid,3),'.jpg','.mp4','.wav'));
        END WHILE;
        INSERT INTO evidencia_multimedia(id_alerta,tipo,ruta_archivo,fecha_hora,descripcion)
        VALUES(aid,ELT(1+MOD(aid,3),'Imagen','Video','Audio'),clave,DATE_ADD(momento,INTERVAL 10 SECOND),'Referencia multimedia asociada al incidente');
        SET cantidad=cantidad+1;
    END WHILE;

    -- 10. Apoyo de varias comisarías por incidente, sin repetir alerta/comisaría.
    -- No se asignan despachos a Recibida, En Evaluación ni Falsa Alarma.
    SELECT COUNT(*) INTO cantidad FROM despacho_auxilio;
    WHILE cantidad < 100 DO
        SET aid=NULL;
        SELECT a.id_alerta,a.id_operador,a.fecha_hora,a.estado,c.id_comisaria
        INTO aid,oid,momento,situacion,cmid
        FROM alerta a CROSS JOIN comisaria c
        WHERE a.estado IN('Atendida','Auxilio Despachado') AND a.id_operador IS NOT NULL
          AND NOT EXISTS(SELECT 1 FROM despacho_auxilio d WHERE d.id_alerta=a.id_alerta AND d.id_comisaria=c.id_comisaria)
        ORDER BY (SELECT COUNT(*) FROM despacho_auxilio d WHERE d.id_alerta=a.id_alerta),a.id_alerta,c.id_comisaria LIMIT 1;
        IF aid IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No hay suficientes alertas elegibles con operador para generar despachos coherentes.';
        END IF;
        SELECT COUNT(*) INTO n FROM despacho_auxilio WHERE id_alerta=aid;
        INSERT INTO despacho_auxilio(id_alerta,id_comisaria,id_operador,fecha_hora,estado,observacion)
        VALUES(aid,cmid,oid,DATE_ADD(momento,INTERVAL (5+n) MINUTE),
               IF(situacion='Atendida','Atendido',IF(MOD(n,2)=0,'Despachado','En camino')),
               IF(n=0,'Apoyo principal para la atención del incidente.','Apoyo complementario coordinado entre comisarías.'));
        SET cantidad=cantidad+1;
    END WHILE;

    -- 11. Cercos: misma comisaría y alerta del despacho, posteriores a este.
    SELECT COUNT(*) INTO cantidad FROM cerco_preventivo;
    WHILE cantidad < 100 DO
        SET did=NULL;
        SELECT d.id_despacho,d.id_alerta,d.id_comisaria,d.fecha_hora,a.estado INTO did,aid,cmid,momento,situacion
        FROM despacho_auxilio d JOIN alerta a ON a.id_alerta=d.id_alerta
        WHERE a.estado IN('Atendida','Auxilio Despachado')
          AND NOT EXISTS(SELECT 1 FROM cerco_preventivo c WHERE c.id_alerta=d.id_alerta AND c.id_comisaria=d.id_comisaria)
        ORDER BY d.id_despacho LIMIT 1;
        IF did IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No hay suficientes pares alerta/comisaría con despacho para completar cercos.';
        END IF;
        SET inicio=DATE_ADD(momento,INTERVAL 2 MINUTE);
        INSERT INTO cerco_preventivo(id_alerta,id_comisaria,descripcion,fecha_inicio,fecha_fin,estado)
        VALUES(aid,cmid,'Control preventivo del perímetro de la unidad.',inicio,
               IF(situacion='Atendida',DATE_ADD(inicio,INTERVAL 30 MINUTE),NULL),
               IF(situacion='Atendida','Finalizado','Activo'));
        SET cantidad=cantidad+1;
    END WHILE;

    -- 12. Notificaciones: destinatario vinculado al operador de la alerta.
    SELECT COUNT(*) INTO cantidad FROM notificacion;
    WHILE cantidad < 100 DO
        SELECT a.id_alerta,a.fecha_hora,COALESCE(o.id_usuario,(SELECT MIN(id_usuario) FROM usuario WHERE estado='Activo'))
        INTO aid,momento,uid FROM alerta a LEFT JOIN operador o ON o.id_operador=a.id_operador
        ORDER BY (SELECT COUNT(*) FROM notificacion t WHERE t.id_alerta=a.id_alerta),a.id_alerta LIMIT 1;
        SELECT COALESCE(MAX(fecha_hora),momento) INTO momento FROM notificacion WHERE id_alerta=aid;
        INSERT INTO notificacion(id_alerta,id_usuario,mensaje,fecha_hora,estado)
        VALUES(aid,uid,CONCAT('Alerta ',aid,': revisar el registro y su seguimiento operativo.'),
               DATE_ADD(momento,INTERVAL 1 MINUTE),ELT(1+MOD(aid,3),'Pendiente','Enviada','Leída'));
        SET cantidad=cantidad+1;
    END WHILE;

    IF EXISTS(SELECT 1 FROM (SELECT 'usuario' AS tabla, COUNT(*) AS total FROM usuario
UNION ALL
SELECT 'conductor' AS tabla, COUNT(*) AS total FROM conductor
UNION ALL
SELECT 'operador' AS tabla, COUNT(*) AS total FROM operador
UNION ALL
SELECT 'bus' AS tabla, COUNT(*) AS total FROM bus
UNION ALL
SELECT 'comisaria' AS tabla, COUNT(*) AS total FROM comisaria
UNION ALL
SELECT 'asignacion_turno' AS tabla, COUNT(*) AS total FROM asignacion_turno
UNION ALL
SELECT 'alerta' AS tabla, COUNT(*) AS total FROM alerta
UNION ALL
SELECT 'telemetria_gps' AS tabla, COUNT(*) AS total FROM telemetria_gps
UNION ALL
SELECT 'evidencia_multimedia' AS tabla, COUNT(*) AS total FROM evidencia_multimedia
UNION ALL
SELECT 'despacho_auxilio' AS tabla, COUNT(*) AS total FROM despacho_auxilio
UNION ALL
SELECT 'cerco_preventivo' AS tabla, COUNT(*) AS total FROM cerco_preventivo
UNION ALL
SELECT 'notificacion' AS tabla, COUNT(*) AS total FROM notificacion) conteos WHERE total<>100) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El conteo final no es 100 por tabla. Se revierte la carga.';
    END IF;
    COMMIT;
    DO RELEASE_LOCK(CONCAT(DATABASE(), ':completar100'));
END$$
DELIMITER ;

CALL completar_tablas_100();
DROP PROCEDURE IF EXISTS completar_tablas_100;

-- Resultado esperado: 12 filas, todas con total = 100.
SELECT 'usuario' AS tabla, COUNT(*) AS total FROM usuario
UNION ALL
SELECT 'conductor' AS tabla, COUNT(*) AS total FROM conductor
UNION ALL
SELECT 'operador' AS tabla, COUNT(*) AS total FROM operador
UNION ALL
SELECT 'bus' AS tabla, COUNT(*) AS total FROM bus
UNION ALL
SELECT 'comisaria' AS tabla, COUNT(*) AS total FROM comisaria
UNION ALL
SELECT 'asignacion_turno' AS tabla, COUNT(*) AS total FROM asignacion_turno
UNION ALL
SELECT 'alerta' AS tabla, COUNT(*) AS total FROM alerta
UNION ALL
SELECT 'telemetria_gps' AS tabla, COUNT(*) AS total FROM telemetria_gps
UNION ALL
SELECT 'evidencia_multimedia' AS tabla, COUNT(*) AS total FROM evidencia_multimedia
UNION ALL
SELECT 'despacho_auxilio' AS tabla, COUNT(*) AS total FROM despacho_auxilio
UNION ALL
SELECT 'cerco_preventivo' AS tabla, COUNT(*) AS total FROM cerco_preventivo
UNION ALL
SELECT 'notificacion' AS tabla, COUNT(*) AS total FROM notificacion;

SELECT estado,COUNT(*) AS cantidad FROM alerta GROUP BY estado ORDER BY estado;
