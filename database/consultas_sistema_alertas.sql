-- CATÁLOGO DE CONSULTAS DEL SISTEMA DE ALERTAS
-- 76 consultas numeradas sobre las 12 tablas reales. MySQL 8+.
-- Es un catálogo amplio, no una enumeración de todas las combinaciones posibles.
-- Solo lectura: USE y SET afectan la sesión; no se insertan, borran ni actualizan filas.
-- Ejecuta primero este bloque de configuración y después la consulta que necesites,
-- en la MISMA conexión. También puedes ejecutar el archivo completo (muchos resultados).
-- Los informes muestran ESTADOS ACTUALES de alertas creadas en el periodo;
-- no reconstruyen cómo estaban en una fecha pasada, pues no hay historial de estados.
-- Fechas YYYY-MM-DD: inicio inclusivo, fin exclusivo. Para el 05/11 completo:
-- SET @fecha_inicio='2026-11-05'; SET @fecha_fin='2026-11-06';
-- Las consultas de inventario y calidad no filtran por fechas.
-- Solo se aplican los parámetros mencionados dentro de cada SELECT.
-- En Jasper: sustituye @fecha_inicio / @fecha_fin por $P{FECHA_INICIO} /
-- $P{FECHA_FIN} (java.sql.Date), y los demás por parámetros tipados del reporte.
-- No copies USE/SET al editor de la consulta de Jasper. En Java utiliza ? y PreparedStatement.

USE sistema_alertas;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET @fecha_inicio = '2026-01-01';
SET @fecha_fin = '2027-01-01'; -- exclusivo: incluye todo 2026
SET @estado = NULL;          -- NULL sin filtro o uno de los cinco estados de alerta
SET @id_bus = NULL;
SET @id_conductor = NULL;
SET @placa = NULL;           -- por ejemplo 'ABC'
SET @id_alerta = 1;          -- cambiar por un ID existente para ficha y cronología
SET @id_usuario = NULL;
SET @min_alertas = 3;

-- ÍNDICE
-- 01. Cantidad total de registros por tabla
-- 02. Listado de usuario
-- 03. Listado de conductor
-- 04. Listado de operador
-- 05. Listado de bus
-- 06. Listado de comisaria
-- 07. Listado de asignacion_turno
-- 08. Listado de alerta
-- 09. Listado de telemetria_gps
-- 10. Listado de evidencia_multimedia
-- 11. Listado de despacho_auxilio
-- 12. Listado de cerco_preventivo
-- 13. Listado de notificacion
-- 14. Estados existentes en usuario
-- 15. Estados existentes en conductor
-- 16. Estados existentes en operador
-- 17. Estados existentes en bus
-- 18. Estados existentes en asignacion_turno
-- 19. Estados existentes en alerta
-- 20. Estados existentes en despacho_auxilio
-- 21. Estados existentes en cerco_preventivo
-- 22. Estados existentes en notificacion
-- 23. Usuarios por rol y estado
-- 24. Modalidades de activación
-- 25. Consulta 01: alertas con filtros combinados
-- 26. Consulta 02: último despacho y cerco por alerta
-- 27. Consulta 03: resumen por bus como en la aplicación
-- 28. Consulta 03 ampliada: análisis diario por bus
-- 29. Indicadores generales del periodo
-- 30. Resumen diario y totales del periodo para Jasper
-- 31. Serie diaria incluyendo días sin alertas
-- 32. Resumen mensual
-- 33. Porcentaje de cada estado
-- 34. Días con al menos el mínimo de alertas
-- 35. Ranking de buses, incluidos buses sin alertas
-- 36. Alertas por conductor
-- 37. Alertas asignadas por operador
-- 38. Matriz de modalidad y estado
-- 39. Variación frente al día calendario anterior
-- 40. Alertas abiertas del periodo
-- 41. Alertas sin operador
-- 42. Alertas sin despacho
-- 43. Auxilio despachado sin registro de despacho
-- 44. Alertas sin evidencia
-- 45. Alertas sin posición GPS
-- 46. Ficha de una alerta sin multiplicar registros
-- 47. Cronología de una alerta
-- 48. Detalle de despachos del periodo
-- 49. Actividad por comisaría
-- 50. Alertas con apoyo de varias comisarías
-- 51. Comisarías sin despachos en el periodo
-- 52. Despachos por operador
-- 53. Cercos activos
-- 54. Cercos por comisaría y estado
-- 55. Evidencias por tipo
-- 56. Evidencias de una alerta
-- 57. Notificaciones por destinatario y estado
-- 58. Notificaciones pendientes de un usuario
-- 59. Última posición GPS por bus
-- 60. Recorrido registrado de un bus
-- 61. Velocidad registrada por bus
-- 62. Asignaciones con conductor y unidad
-- 63. Cantidad de turnos por conductor
-- 64. Nombres de usuario duplicados
-- 65. Usuarios sin perfil de operador
-- 66. Usuarios con varios perfiles de operador
-- 67. DNI o licencias repetidos
-- 68. Posibles alertas duplicadas
-- 69. GPS asociado a un bus distinto al de su alerta
-- 70. Coordenadas fuera de rango
-- 71. Cercos con fechas incoherentes
-- 72. Despachos anteriores a la alerta
-- 73. Estados de alerta no contemplados
-- 74. Turnos que se solapan
-- 75. Comisarías con datos de contacto o ubicación incompletos
-- 76. Resumen de relaciones huérfanas

-- ============================================================
-- A. Inventario y catálogos
-- ============================================================

-- 01. Cantidad total de registros por tabla
-- Toda la base, sin filtro de fechas.
SELECT 'usuario' AS tabla, COUNT(*) AS cantidad FROM usuario
UNION ALL
SELECT 'conductor' AS tabla, COUNT(*) AS cantidad FROM conductor
UNION ALL
SELECT 'operador' AS tabla, COUNT(*) AS cantidad FROM operador
UNION ALL
SELECT 'bus' AS tabla, COUNT(*) AS cantidad FROM bus
UNION ALL
SELECT 'comisaria' AS tabla, COUNT(*) AS cantidad FROM comisaria
UNION ALL
SELECT 'asignacion_turno' AS tabla, COUNT(*) AS cantidad FROM asignacion_turno
UNION ALL
SELECT 'alerta' AS tabla, COUNT(*) AS cantidad FROM alerta
UNION ALL
SELECT 'telemetria_gps' AS tabla, COUNT(*) AS cantidad FROM telemetria_gps
UNION ALL
SELECT 'evidencia_multimedia' AS tabla, COUNT(*) AS cantidad FROM evidencia_multimedia
UNION ALL
SELECT 'despacho_auxilio' AS tabla, COUNT(*) AS cantidad FROM despacho_auxilio
UNION ALL
SELECT 'cerco_preventivo' AS tabla, COUNT(*) AS cantidad FROM cerco_preventivo
UNION ALL
SELECT 'notificacion' AS tabla, COUNT(*) AS cantidad FROM notificacion;

-- 02. Listado de usuario
-- Toda la base. No se muestran contraseñas.
SELECT id_usuario,nombre_usuario,rol,estado
FROM usuario
ORDER BY id_usuario;

-- 03. Listado de conductor
-- Toda la base. No se muestran contraseñas.
SELECT id_conductor,nombres,apellidos,dni,telefono,licencia,estado
FROM conductor
ORDER BY id_conductor;

-- 04. Listado de operador
-- Toda la base. No se muestran contraseñas.
SELECT id_operador,id_usuario,nombres,apellidos,telefono,cargo,estado
FROM operador
ORDER BY id_operador;

-- 05. Listado de bus
-- Toda la base. No se muestran contraseñas.
SELECT id_bus,placa,codigo_unidad,modelo,capacidad,estado
FROM bus
ORDER BY id_bus;

-- 06. Listado de comisaria
-- Toda la base. No se muestran contraseñas.
SELECT id_comisaria,nombre,direccion,telefono,latitud,longitud
FROM comisaria
ORDER BY id_comisaria;

-- 07. Listado de asignacion_turno
-- Toda la base. No se muestran contraseñas.
SELECT id_asignacion,id_conductor,id_bus,fecha,hora_inicio,hora_fin,estado
FROM asignacion_turno
ORDER BY id_asignacion;

-- 08. Listado de alerta
-- Toda la base. No se muestran contraseñas.
SELECT id_alerta,id_conductor,id_bus,id_operador,fecha_hora,tipo_activacion,estado,descripcion
FROM alerta
ORDER BY id_alerta;

-- 09. Listado de telemetria_gps
-- Toda la base. No se muestran contraseñas.
SELECT id_telemetria,id_bus,id_alerta,latitud,longitud,velocidad,fecha_hora
FROM telemetria_gps
ORDER BY id_telemetria;

-- 10. Listado de evidencia_multimedia
-- Toda la base. No se muestran contraseñas.
SELECT id_evidencia,id_alerta,tipo,ruta_archivo,fecha_hora,descripcion
FROM evidencia_multimedia
ORDER BY id_evidencia;

-- 11. Listado de despacho_auxilio
-- Toda la base. No se muestran contraseñas.
SELECT id_despacho,id_alerta,id_comisaria,id_operador,fecha_hora,estado,observacion
FROM despacho_auxilio
ORDER BY id_despacho;

-- 12. Listado de cerco_preventivo
-- Toda la base. No se muestran contraseñas.
SELECT id_cerco,id_alerta,id_comisaria,descripcion,fecha_inicio,fecha_fin,estado
FROM cerco_preventivo
ORDER BY id_cerco;

-- 13. Listado de notificacion
-- Toda la base. No se muestran contraseñas.
SELECT id_notificacion,id_alerta,id_usuario,mensaje,fecha_hora,estado
FROM notificacion
ORDER BY id_notificacion;

-- ============================================================
-- B. Distribución de estados
-- ============================================================

-- 14. Estados existentes en usuario
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM usuario
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 15. Estados existentes en conductor
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM conductor
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 16. Estados existentes en operador
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM operador
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 17. Estados existentes en bus
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM bus
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 18. Estados existentes en asignacion_turno
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM asignacion_turno
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 19. Estados existentes en alerta
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM alerta
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 20. Estados existentes en despacho_auxilio
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM despacho_auxilio
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 21. Estados existentes en cerco_preventivo
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM cerco_preventivo
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 22. Estados existentes en notificacion
-- Toda la base; muestra los valores realmente almacenados.
SELECT estado,COUNT(*) AS cantidad FROM notificacion
GROUP BY estado ORDER BY cantidad DESC,estado;

-- 23. Usuarios por rol y estado
SELECT rol,estado,COUNT(*) AS cantidad FROM usuario GROUP BY rol,estado ORDER BY rol,estado;

-- 24. Modalidades de activación
-- Periodo por fecha de alerta.
SELECT a.tipo_activacion,COUNT(*) AS cantidad FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY a.tipo_activacion ORDER BY cantidad DESC,a.tipo_activacion;

-- ============================================================
-- C. Consultas principales
-- ============================================================

-- 25. Consulta 01: alertas con filtros combinados
-- Versión con condiciones AND. @placa busca una parte de la placa; % y _ actúan como comodines.
SELECT a.id_alerta,a.fecha_hora,b.placa,b.codigo_unidad,
       CONCAT(c.nombres,' ',c.apellidos) AS conductor,a.tipo_activacion,a.estado
FROM alerta a JOIN bus b ON b.id_bus=a.id_bus JOIN conductor c ON c.id_conductor=a.id_conductor
WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
  AND (@estado IS NULL OR a.estado=CONVERT(@estado USING utf8mb4) COLLATE utf8mb4_unicode_ci)
  AND (@id_bus IS NULL OR a.id_bus=@id_bus)
  AND (@id_conductor IS NULL OR a.id_conductor=@id_conductor)
  AND (@placa IS NULL OR b.placa LIKE CONVERT(CONCAT('%',@placa,'%') USING utf8mb4) COLLATE utf8mb4_unicode_ci)
ORDER BY a.fecha_hora,a.id_alerta;

-- 26. Consulta 02: último despacho y cerco por alerta
-- Replica la selección de la aplicación: una fila por alerta. Periodo por último despacho o fecha de alerta si no hay despacho. El cerco prioriza la comisaría del último despacho.
SELECT a.id_alerta,COALESCE(d.fecha_hora,a.fecha_hora) AS fecha_referencia,
       b.codigo_unidad,b.placa,a.estado AS estado_alerta,
       cm.nombre AS comisaria,CONCAT(o.nombres,' ',o.apellidos) AS operador,
       d.estado AS estado_despacho,cp.estado AS estado_cerco
FROM alerta a JOIN bus b ON b.id_bus=a.id_bus
LEFT JOIN despacho_auxilio d ON d.id_despacho=(
    SELECT d2.id_despacho FROM despacho_auxilio d2 WHERE d2.id_alerta=a.id_alerta
    ORDER BY d2.fecha_hora DESC,d2.id_despacho DESC LIMIT 1)
LEFT JOIN comisaria cm ON cm.id_comisaria=d.id_comisaria
LEFT JOIN operador o ON o.id_operador=COALESCE(d.id_operador,a.id_operador)
LEFT JOIN cerco_preventivo cp ON cp.id_cerco=(
    SELECT c2.id_cerco FROM cerco_preventivo c2 WHERE c2.id_alerta=a.id_alerta
    ORDER BY (d.id_comisaria IS NOT NULL AND c2.id_comisaria=d.id_comisaria) DESC,
             c2.fecha_inicio DESC,c2.id_cerco DESC LIMIT 1)
WHERE COALESCE(d.fecha_hora,a.fecha_hora)>=@fecha_inicio
  AND COALESCE(d.fecha_hora,a.fecha_hora)<@fecha_fin
ORDER BY fecha_referencia,a.id_alerta;

-- 27. Consulta 03: resumen por bus como en la aplicación
-- Periodo por alerta. Los cinco estados se muestran por separado y su suma coincide con el total.
SELECT b.id_bus,b.codigo_unidad,b.placa,COUNT(*) AS total_alertas,
       COUNT(CASE WHEN a.estado='Atendida' THEN 1 END) AS atendidas,
       COUNT(CASE WHEN a.estado='Falsa Alarma' THEN 1 END) AS falsas_alarmas,
       COUNT(CASE WHEN a.estado='Auxilio Despachado' THEN 1 END) AS auxilio_despachado,
       COUNT(CASE WHEN a.estado='Recibida' THEN 1 END) AS recibidas,
       COUNT(CASE WHEN a.estado='En Evaluación' THEN 1 END) AS en_evaluacion
FROM alerta a JOIN bus b ON b.id_bus=a.id_bus
WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin) GROUP BY b.id_bus,b.codigo_unidad,b.placa
ORDER BY total_alertas DESC,b.codigo_unidad;

-- 28. Consulta 03 ampliada: análisis diario por bus
-- Abiertas reúne los tres estados pendientes; no sumar abiertas otra vez con sus tres componentes.
SELECT DATE(a.fecha_hora) AS dia,b.id_bus,b.codigo_unidad,b.placa,COUNT(*) AS total_alertas,
       COUNT(CASE WHEN a.estado='Atendida' THEN 1 END) AS atendidas,
       COUNT(CASE WHEN a.estado='Falsa Alarma' THEN 1 END) AS falsas_alarmas,
       COUNT(CASE WHEN a.estado IN ('Recibida','En Evaluación','Auxilio Despachado') THEN 1 END) AS abiertas,
       COUNT(CASE WHEN a.estado='Recibida' THEN 1 END) AS recibidas,
       COUNT(CASE WHEN a.estado='En Evaluación' THEN 1 END) AS en_evaluacion,
       COUNT(CASE WHEN a.estado='Auxilio Despachado' THEN 1 END) AS auxilio_despachado
FROM alerta a JOIN bus b ON b.id_bus=a.id_bus
WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin) AND (@id_bus IS NULL OR a.id_bus=@id_bus)
GROUP BY DATE(a.fecha_hora),b.id_bus,b.codigo_unidad,b.placa ORDER BY dia,b.placa;

-- ============================================================
-- D. Estadísticas de alertas
-- ============================================================

-- 29. Indicadores generales del periodo
SELECT COUNT(*) AS total_alertas,
       COUNT(CASE WHEN a.estado='Atendida' THEN 1 END) AS atendidas,
       COUNT(CASE WHEN a.estado='Falsa Alarma' THEN 1 END) AS falsas_alarmas,
       COUNT(CASE WHEN a.estado IN ('Recibida','En Evaluación','Auxilio Despachado') THEN 1 END) AS abiertas FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin);

-- 30. Resumen diario y totales del periodo para Jasper
-- Los totales del periodo se repiten en cada fila: no volver a sumarlos en Jasper. Solo aparecen días con alertas.
SELECT d.*,SUM(d.total_alertas) OVER () AS periodo_total,
       SUM(d.atendidas) OVER () AS periodo_atendidas,
       SUM(d.falsas_alarmas) OVER () AS periodo_falsas_alarmas,
       SUM(d.abiertas) OVER () AS periodo_abiertas
FROM (SELECT DATE(a.fecha_hora) AS dia,COUNT(*) AS total_alertas,
       COUNT(CASE WHEN a.estado='Atendida' THEN 1 END) AS atendidas,
       COUNT(CASE WHEN a.estado='Falsa Alarma' THEN 1 END) AS falsas_alarmas,
       COUNT(CASE WHEN a.estado IN ('Recibida','En Evaluación','Auxilio Despachado') THEN 1 END) AS abiertas
      FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin) GROUP BY DATE(a.fecha_hora)) d
ORDER BY d.dia;

-- 31. Serie diaria incluyendo días sin alertas
-- Usar fechas a medianoche y un periodo de hasta 1000 días para el límite recursivo predeterminado de MySQL.
WITH RECURSIVE calendario(dia) AS (
    SELECT DATE(@fecha_inicio) WHERE @fecha_inicio<@fecha_fin
    UNION ALL SELECT DATE_ADD(dia,INTERVAL 1 DAY) FROM calendario
    WHERE DATE_ADD(dia,INTERVAL 1 DAY)<DATE(@fecha_fin)
), resumen AS (
    SELECT DATE(a.fecha_hora) AS dia,COUNT(*) AS total_alertas,
       COUNT(CASE WHEN a.estado='Atendida' THEN 1 END) AS atendidas,
       COUNT(CASE WHEN a.estado='Falsa Alarma' THEN 1 END) AS falsas_alarmas,
       COUNT(CASE WHEN a.estado IN ('Recibida','En Evaluación','Auxilio Despachado') THEN 1 END) AS abiertas
    FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin) GROUP BY DATE(a.fecha_hora)
)
SELECT c.dia,COALESCE(r.total_alertas,0) AS total_alertas,
       COALESCE(r.atendidas,0) AS atendidas,COALESCE(r.falsas_alarmas,0) AS falsas_alarmas,
       COALESCE(r.abiertas,0) AS abiertas
FROM calendario c LEFT JOIN resumen r ON r.dia=c.dia ORDER BY c.dia;

-- 32. Resumen mensual
SELECT EXTRACT(YEAR_MONTH FROM a.fecha_hora) AS anio_mes,COUNT(*) AS total_alertas,
       COUNT(CASE WHEN a.estado='Atendida' THEN 1 END) AS atendidas,
       COUNT(CASE WHEN a.estado='Falsa Alarma' THEN 1 END) AS falsas_alarmas,
       COUNT(CASE WHEN a.estado IN ('Recibida','En Evaluación','Auxilio Despachado') THEN 1 END) AS abiertas
FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY EXTRACT(YEAR_MONTH FROM a.fecha_hora) ORDER BY anio_mes;

-- 33. Porcentaje de cada estado
SELECT a.estado,COUNT(*) AS cantidad,
       ROUND(100.0*COUNT(*)/NULLIF(SUM(COUNT(*)) OVER (),0),2) AS porcentaje
FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin) GROUP BY a.estado ORDER BY cantidad DESC,a.estado;

-- 34. Días con al menos el mínimo de alertas
SELECT DATE(a.fecha_hora) AS dia,COUNT(*) AS cantidad FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY DATE(a.fecha_hora) HAVING COUNT(*)>=@min_alertas ORDER BY cantidad DESC,dia;

-- 35. Ranking de buses, incluidos buses sin alertas
-- El filtro se coloca en ON para conservar los buses con cero alertas.
SELECT b.id_bus,b.placa,b.codigo_unidad,COUNT(a.id_alerta) AS total_alertas,
       DENSE_RANK() OVER (ORDER BY COUNT(a.id_alerta) DESC) AS puesto
FROM bus b LEFT JOIN alerta a ON a.id_bus=b.id_bus AND (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY b.id_bus,b.placa,b.codigo_unidad ORDER BY puesto,b.placa;

-- 36. Alertas por conductor
SELECT c.id_conductor,c.nombres,c.apellidos,COUNT(a.id_alerta) AS total_alertas
FROM conductor c LEFT JOIN alerta a ON a.id_conductor=c.id_conductor AND (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY c.id_conductor,c.nombres,c.apellidos ORDER BY total_alertas DESC,c.id_conductor;

-- 37. Alertas asignadas por operador
-- No mide productividad ni quién cerró el incidente: solo el operador actualmente asignado.
SELECT o.id_operador,o.nombres,o.apellidos,COUNT(a.id_alerta) AS asignadas,
       COUNT(CASE WHEN a.estado='Atendida' THEN 1 END) AS atendidas,
       COUNT(CASE WHEN a.estado IN('Recibida','En Evaluación','Auxilio Despachado') THEN 1 END) AS abiertas
FROM operador o LEFT JOIN alerta a ON a.id_operador=o.id_operador AND (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY o.id_operador,o.nombres,o.apellidos ORDER BY asignadas DESC,o.id_operador;

-- 38. Matriz de modalidad y estado
SELECT a.tipo_activacion,a.estado,COUNT(*) AS cantidad FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY a.tipo_activacion,a.estado ORDER BY a.tipo_activacion,a.estado;

-- 39. Variación frente al día calendario anterior
-- Solo días actuales con alertas. Se omite el primer día del periodo; porcentaje NULL si el día anterior tuvo cero.
WITH diario AS (SELECT DATE(a.fecha_hora) AS dia,COUNT(*) AS total FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin) GROUP BY DATE(a.fecha_hora))
SELECT d.dia,d.total,COALESCE(p.total,0) AS total_dia_anterior,
       d.total-COALESCE(p.total,0) AS diferencia,
       ROUND(100.0*(d.total-COALESCE(p.total,0))/NULLIF(p.total,0),2) AS variacion_porcentual
FROM diario d LEFT JOIN diario p ON p.dia=DATE_SUB(d.dia,INTERVAL 1 DAY)
WHERE d.dia>DATE(@fecha_inicio) ORDER BY d.dia;

-- ============================================================
-- E. Seguimiento operativo
-- ============================================================

-- 40. Alertas abiertas del periodo
SELECT a.id_alerta,a.fecha_hora,b.placa,a.estado,a.descripcion FROM alerta a JOIN bus b USING(id_bus)
WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin) AND a.estado IN('Recibida','En Evaluación','Auxilio Despachado') ORDER BY a.fecha_hora,a.id_alerta;

-- 41. Alertas sin operador
-- Periodo por alerta. Una ausencia es una revisión pendiente, no necesariamente un error.
SELECT a.id_alerta,a.fecha_hora,a.id_bus,a.estado FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
AND a.id_operador IS NULL ORDER BY a.fecha_hora,a.id_alerta;

-- 42. Alertas sin despacho
-- Periodo por alerta. Una ausencia es una revisión pendiente, no necesariamente un error.
SELECT a.id_alerta,a.fecha_hora,a.id_bus,a.estado FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
AND NOT EXISTS(SELECT 1 FROM despacho_auxilio d WHERE d.id_alerta=a.id_alerta) ORDER BY a.fecha_hora,a.id_alerta;

-- 43. Auxilio despachado sin registro de despacho
-- Periodo por alerta. Una ausencia es una revisión pendiente, no necesariamente un error.
SELECT a.id_alerta,a.fecha_hora,a.id_bus,a.estado FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
AND a.estado='Auxilio Despachado' AND NOT EXISTS(SELECT 1 FROM despacho_auxilio d WHERE d.id_alerta=a.id_alerta) ORDER BY a.fecha_hora,a.id_alerta;

-- 44. Alertas sin evidencia
-- Periodo por alerta. Una ausencia es una revisión pendiente, no necesariamente un error.
SELECT a.id_alerta,a.fecha_hora,a.id_bus,a.estado FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
AND NOT EXISTS(SELECT 1 FROM evidencia_multimedia e WHERE e.id_alerta=a.id_alerta) ORDER BY a.fecha_hora,a.id_alerta;

-- 45. Alertas sin posición GPS
-- Periodo por alerta. Una ausencia es una revisión pendiente, no necesariamente un error.
SELECT a.id_alerta,a.fecha_hora,a.id_bus,a.estado FROM alerta a WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
AND NOT EXISTS(SELECT 1 FROM telemetria_gps g WHERE g.id_alerta=a.id_alerta) ORDER BY a.fecha_hora,a.id_alerta;

-- 46. Ficha de una alerta sin multiplicar registros
-- Solo usa @id_alerta; no aplica el periodo. Evita unir directamente varias relaciones uno-a-muchos.
SELECT a.id_alerta,a.fecha_hora,a.estado,a.descripcion,b.placa,
       CONCAT(c.nombres,' ',c.apellidos) AS conductor,
       CONCAT(o.nombres,' ',o.apellidos) AS operador,
       (SELECT COUNT(*) FROM despacho_auxilio d WHERE d.id_alerta=a.id_alerta) AS despachos,
       (SELECT COUNT(*) FROM cerco_preventivo cp WHERE cp.id_alerta=a.id_alerta) AS cercos,
       (SELECT COUNT(*) FROM evidencia_multimedia e WHERE e.id_alerta=a.id_alerta) AS evidencias,
       (SELECT COUNT(*) FROM telemetria_gps g WHERE g.id_alerta=a.id_alerta) AS posiciones_gps,
       (SELECT COUNT(*) FROM notificacion n WHERE n.id_alerta=a.id_alerta) AS notificaciones
FROM alerta a JOIN bus b USING(id_bus) JOIN conductor c USING(id_conductor)
LEFT JOIN operador o ON o.id_operador=a.id_operador WHERE a.id_alerta=@id_alerta;

-- 47. Cronología de una alerta
-- Solo @id_alerta. Muestra eventos registrados, no un historial de cambios de estado; no existe tal tabla.
SELECT 'Alerta' AS evento,id_alerta AS id_registro,fecha_hora AS fecha,estado AS detalle FROM alerta WHERE id_alerta=@id_alerta
UNION ALL SELECT 'Despacho',id_despacho,fecha_hora,estado FROM despacho_auxilio WHERE id_alerta=@id_alerta
UNION ALL SELECT 'Inicio de cerco',id_cerco,fecha_inicio,estado FROM cerco_preventivo WHERE id_alerta=@id_alerta
UNION ALL SELECT 'Fin de cerco',id_cerco,fecha_fin,estado FROM cerco_preventivo WHERE id_alerta=@id_alerta AND fecha_fin IS NOT NULL
UNION ALL SELECT 'Evidencia',id_evidencia,fecha_hora,tipo FROM evidencia_multimedia WHERE id_alerta=@id_alerta
UNION ALL SELECT 'Notificación',id_notificacion,fecha_hora,estado FROM notificacion WHERE id_alerta=@id_alerta
ORDER BY fecha,evento,id_registro;

-- ============================================================
-- F. Despachos y comisarías
-- ============================================================

-- 48. Detalle de despachos del periodo
-- Periodo por fecha de despacho, no por fecha de alerta.
SELECT d.id_despacho,d.id_alerta,b.placa,cm.nombre AS comisaria,
       CONCAT(o.nombres,' ',o.apellidos) AS operador,d.fecha_hora,d.estado,d.observacion
FROM despacho_auxilio d JOIN alerta a USING(id_alerta) JOIN bus b USING(id_bus)
JOIN comisaria cm USING(id_comisaria) JOIN operador o ON o.id_operador=d.id_operador
WHERE (d.fecha_hora >= @fecha_inicio AND d.fecha_hora < @fecha_fin) ORDER BY d.fecha_hora,d.id_despacho;

-- 49. Actividad por comisaría
-- No sumar alertas_distintas entre comisarías como si fueran incidentes distintos: una alerta puede recibir varios apoyos.
SELECT cm.id_comisaria,cm.nombre,COUNT(d.id_despacho) AS despachos,
       COUNT(DISTINCT d.id_alerta) AS alertas_distintas
FROM comisaria cm LEFT JOIN despacho_auxilio d ON d.id_comisaria=cm.id_comisaria AND (d.fecha_hora >= @fecha_inicio AND d.fecha_hora < @fecha_fin)
GROUP BY cm.id_comisaria,cm.nombre ORDER BY despachos DESC,cm.id_comisaria;

-- 50. Alertas con apoyo de varias comisarías
-- Periodo por alerta; incluye todos sus despachos.
SELECT a.id_alerta,COUNT(d.id_despacho) AS despachos,COUNT(DISTINCT d.id_comisaria) AS comisarias
FROM alerta a JOIN despacho_auxilio d USING(id_alerta) WHERE (a.fecha_hora >= @fecha_inicio AND a.fecha_hora < @fecha_fin)
GROUP BY a.id_alerta HAVING COUNT(DISTINCT d.id_comisaria)>1 ORDER BY comisarias DESC,a.id_alerta;

-- 51. Comisarías sin despachos en el periodo
SELECT cm.id_comisaria,cm.nombre FROM comisaria cm
WHERE NOT EXISTS(SELECT 1 FROM despacho_auxilio d WHERE d.id_comisaria=cm.id_comisaria AND (d.fecha_hora >= @fecha_inicio AND d.fecha_hora < @fecha_fin)) ORDER BY cm.nombre;

-- 52. Despachos por operador
SELECT o.id_operador,o.nombres,o.apellidos,COUNT(d.id_despacho) AS despachos,
       COUNT(DISTINCT d.id_alerta) AS alertas_distintas
FROM operador o LEFT JOIN despacho_auxilio d ON d.id_operador=o.id_operador AND (d.fecha_hora >= @fecha_inicio AND d.fecha_hora < @fecha_fin)
GROUP BY o.id_operador,o.nombres,o.apellidos ORDER BY despachos DESC,o.id_operador;

-- ============================================================
-- G. Cercos, evidencias y notificaciones
-- ============================================================

-- 53. Cercos activos
-- Todos los activos, incluso los iniciados antes del periodo.
SELECT c.id_cerco,c.id_alerta,cm.nombre,c.fecha_inicio,c.fecha_fin,c.estado FROM cerco_preventivo c JOIN comisaria cm USING(id_comisaria) WHERE c.estado='Activo' ORDER BY c.fecha_inicio,c.id_cerco;

-- 54. Cercos por comisaría y estado
-- Periodo por inicio del cerco.
SELECT c.id_comisaria,cm.nombre,c.estado,COUNT(*) AS cantidad FROM cerco_preventivo c JOIN comisaria cm USING(id_comisaria)
WHERE (c.fecha_inicio >= @fecha_inicio AND c.fecha_inicio < @fecha_fin) GROUP BY c.id_comisaria,cm.nombre,c.estado ORDER BY cm.nombre,c.estado;

-- 55. Evidencias por tipo
-- Cuenta referencias registradas, no comprueba que los archivos existan.
SELECT e.tipo,COUNT(*) AS archivos,COUNT(DISTINCT e.id_alerta) AS alertas FROM evidencia_multimedia e
WHERE (e.fecha_hora >= @fecha_inicio AND e.fecha_hora < @fecha_fin) GROUP BY e.tipo ORDER BY archivos DESC,e.tipo;

-- 56. Evidencias de una alerta
-- Solo @id_alerta, sin periodo.
SELECT id_evidencia,tipo,ruta_archivo,fecha_hora,descripcion FROM evidencia_multimedia WHERE id_alerta=@id_alerta ORDER BY fecha_hora,id_evidencia;

-- 57. Notificaciones por destinatario y estado
-- Periodo por fecha de notificación.
SELECT u.id_usuario,u.nombre_usuario,n.estado,COUNT(*) AS cantidad
FROM notificacion n JOIN usuario u USING(id_usuario) WHERE (n.fecha_hora >= @fecha_inicio AND n.fecha_hora < @fecha_fin)
GROUP BY u.id_usuario,u.nombre_usuario,n.estado ORDER BY u.id_usuario,n.estado;

-- 58. Notificaciones pendientes de un usuario
-- Sin periodo. @id_usuario=NULL consulta todos los destinatarios.
SELECT n.id_notificacion,n.id_alerta,n.mensaje,n.fecha_hora,n.estado FROM notificacion n WHERE n.estado='Pendiente' AND (@id_usuario IS NULL OR n.id_usuario=@id_usuario) ORDER BY n.fecha_hora,n.id_notificacion;

-- ============================================================
-- H. GPS y turnos
-- ============================================================

-- 59. Última posición GPS por bus
-- Toda la base, incluye buses sin GPS. No implica ubicación en tiempo real.
WITH posiciones AS (
 SELECT g.*,ROW_NUMBER() OVER(PARTITION BY g.id_bus ORDER BY g.fecha_hora DESC,g.id_telemetria DESC) AS rn
 FROM telemetria_gps g)
SELECT b.id_bus,b.placa,g.fecha_hora,g.latitud,g.longitud,g.velocidad,g.id_alerta
FROM bus b LEFT JOIN posiciones g ON g.id_bus=b.id_bus AND g.rn=1 ORDER BY b.placa;

-- 60. Recorrido registrado de un bus
-- Periodo por fecha GPS; @id_bus=NULL muestra todos.
SELECT g.id_telemetria,g.id_bus,g.id_alerta,g.fecha_hora,g.latitud,g.longitud,g.velocidad FROM telemetria_gps g
WHERE (g.fecha_hora >= @fecha_inicio AND g.fecha_hora < @fecha_fin) AND (@id_bus IS NULL OR g.id_bus=@id_bus) ORDER BY g.id_bus,g.fecha_hora,g.id_telemetria;

-- 61. Velocidad registrada por bus
-- Media aritmética de muestras, no promedio de un viaje ni distancia recorrida.
SELECT b.id_bus,b.placa,COUNT(g.id_telemetria) AS muestras,
       ROUND(AVG(g.velocidad),2) AS velocidad_media_muestras,MAX(g.velocidad) AS velocidad_maxima
FROM bus b LEFT JOIN telemetria_gps g ON g.id_bus=b.id_bus AND (g.fecha_hora >= @fecha_inicio AND g.fecha_hora < @fecha_fin)
GROUP BY b.id_bus,b.placa ORDER BY velocidad_maxima DESC,b.placa;

-- 62. Asignaciones con conductor y unidad
-- Periodo por fecha del turno.
SELECT t.id_asignacion,t.fecha,t.hora_inicio,t.hora_fin,t.estado,b.placa,
       CONCAT(c.nombres,' ',c.apellidos) AS conductor
FROM asignacion_turno t JOIN bus b USING(id_bus) JOIN conductor c USING(id_conductor)
WHERE t.fecha>=DATE(@fecha_inicio) AND t.fecha<DATE(@fecha_fin)
ORDER BY t.fecha,t.hora_inicio,t.id_asignacion;

-- 63. Cantidad de turnos por conductor
SELECT c.id_conductor,c.nombres,c.apellidos,COUNT(t.id_asignacion) AS turnos
FROM conductor c LEFT JOIN asignacion_turno t ON t.id_conductor=c.id_conductor
AND t.fecha>=DATE(@fecha_inicio) AND t.fecha<DATE(@fecha_fin)
GROUP BY c.id_conductor,c.nombres,c.apellidos ORDER BY turnos DESC,c.id_conductor;

-- ============================================================
-- I. Calidad de datos
-- ============================================================

-- 64. Nombres de usuario duplicados
-- Toda la base. No se muestran contraseñas.
SELECT nombre_usuario,COUNT(*) AS cantidad FROM usuario GROUP BY nombre_usuario HAVING COUNT(*)>1;

-- 65. Usuarios sin perfil de operador
-- Revisión de cobertura; no todos los roles necesitan necesariamente perfil.
SELECT u.id_usuario,u.nombre_usuario,u.rol,u.estado FROM usuario u WHERE NOT EXISTS(SELECT 1 FROM operador o WHERE o.id_usuario=u.id_usuario) ORDER BY u.id_usuario;

-- 66. Usuarios con varios perfiles de operador
SELECT id_usuario,COUNT(*) AS perfiles FROM operador GROUP BY id_usuario HAVING COUNT(*)>1;

-- 67. DNI o licencias repetidos
SELECT 'DNI' AS campo,dni AS valor,COUNT(*) AS cantidad FROM conductor GROUP BY dni HAVING COUNT(*)>1 UNION ALL SELECT 'Licencia',licencia,COUNT(*) FROM conductor GROUP BY licencia HAVING COUNT(*)>1;

-- 68. Posibles alertas duplicadas
-- Coincidencias para revisar: no borra ni determina automáticamente que sean duplicados.
SELECT id_conductor,id_bus,fecha_hora,tipo_activacion,COUNT(*) AS cantidad FROM alerta GROUP BY id_conductor,id_bus,fecha_hora,tipo_activacion HAVING COUNT(*)>1;

-- 69. GPS asociado a un bus distinto al de su alerta
SELECT g.id_telemetria,g.id_alerta,g.id_bus AS bus_gps,a.id_bus AS bus_alerta FROM telemetria_gps g JOIN alerta a USING(id_alerta) WHERE g.id_bus<>a.id_bus;

-- 70. Coordenadas fuera de rango
SELECT id_telemetria,latitud,longitud FROM telemetria_gps WHERE latitud NOT BETWEEN -90 AND 90 OR longitud NOT BETWEEN -180 AND 180;

-- 71. Cercos con fechas incoherentes
SELECT c.id_cerco,c.id_alerta,c.fecha_inicio,c.fecha_fin,a.fecha_hora AS fecha_alerta FROM cerco_preventivo c JOIN alerta a USING(id_alerta) WHERE c.fecha_fin<c.fecha_inicio OR c.fecha_inicio<a.fecha_hora;

-- 72. Despachos anteriores a la alerta
SELECT d.id_despacho,d.id_alerta,d.fecha_hora AS fecha_despacho,a.fecha_hora AS fecha_alerta FROM despacho_auxilio d JOIN alerta a USING(id_alerta) WHERE d.fecha_hora<a.fecha_hora;

-- 73. Estados de alerta no contemplados
SELECT id_alerta,estado FROM alerta WHERE estado NOT IN('Recibida','En Evaluación','Auxilio Despachado','Atendida','Falsa Alarma');

-- 74. Turnos que se solapan
-- Supone turnos dentro del mismo día, como en la carga del proyecto. No modela turnos que cruzan medianoche.
SELECT t.id_asignacion AS turno_1,s.id_asignacion AS turno_2,t.fecha,
       t.id_conductor AS conductor_1,s.id_conductor AS conductor_2,t.id_bus AS bus_1,s.id_bus AS bus_2
FROM asignacion_turno t JOIN asignacion_turno s ON t.id_asignacion<s.id_asignacion
AND t.fecha=s.fecha AND (t.id_conductor=s.id_conductor OR t.id_bus=s.id_bus)
WHERE t.estado<>'Cancelado' AND s.estado<>'Cancelado'
AND t.hora_inicio<COALESCE(s.hora_fin,'23:59:59') AND s.hora_inicio<COALESCE(t.hora_fin,'23:59:59');

-- 75. Comisarías con datos de contacto o ubicación incompletos
-- Es esperable para comisarías de ejemplo; no inventar datos reales para rellenarlas.
SELECT id_comisaria,nombre,direccion,telefono,latitud,longitud FROM comisaria WHERE NULLIF(TRIM(direccion),'') IS NULL OR NULLIF(TRIM(telefono),'') IS NULL OR latitud IS NULL OR longitud IS NULL;

-- 76. Resumen de relaciones huérfanas
-- Todos deberían ser cero con claves foráneas activas. No trata los vínculos opcionales NULL como huérfanos.
SELECT 'operador.id_usuario' AS relacion,COUNT(*) AS huerfanos FROM operador h LEFT JOIN usuario p ON p.id_usuario=h.id_usuario WHERE h.id_usuario IS NOT NULL AND p.id_usuario IS NULL
UNION ALL
SELECT 'asignacion_turno.id_conductor' AS relacion,COUNT(*) AS huerfanos FROM asignacion_turno h LEFT JOIN conductor p ON p.id_conductor=h.id_conductor WHERE h.id_conductor IS NOT NULL AND p.id_conductor IS NULL
UNION ALL
SELECT 'asignacion_turno.id_bus' AS relacion,COUNT(*) AS huerfanos FROM asignacion_turno h LEFT JOIN bus p ON p.id_bus=h.id_bus WHERE h.id_bus IS NOT NULL AND p.id_bus IS NULL
UNION ALL
SELECT 'alerta.id_conductor' AS relacion,COUNT(*) AS huerfanos FROM alerta h LEFT JOIN conductor p ON p.id_conductor=h.id_conductor WHERE h.id_conductor IS NOT NULL AND p.id_conductor IS NULL
UNION ALL
SELECT 'alerta.id_bus' AS relacion,COUNT(*) AS huerfanos FROM alerta h LEFT JOIN bus p ON p.id_bus=h.id_bus WHERE h.id_bus IS NOT NULL AND p.id_bus IS NULL
UNION ALL
SELECT 'alerta.id_operador' AS relacion,COUNT(*) AS huerfanos FROM alerta h LEFT JOIN operador p ON p.id_operador=h.id_operador WHERE h.id_operador IS NOT NULL AND p.id_operador IS NULL
UNION ALL
SELECT 'telemetria_gps.id_bus' AS relacion,COUNT(*) AS huerfanos FROM telemetria_gps h LEFT JOIN bus p ON p.id_bus=h.id_bus WHERE h.id_bus IS NOT NULL AND p.id_bus IS NULL
UNION ALL
SELECT 'telemetria_gps.id_alerta' AS relacion,COUNT(*) AS huerfanos FROM telemetria_gps h LEFT JOIN alerta p ON p.id_alerta=h.id_alerta WHERE h.id_alerta IS NOT NULL AND p.id_alerta IS NULL
UNION ALL
SELECT 'evidencia_multimedia.id_alerta' AS relacion,COUNT(*) AS huerfanos FROM evidencia_multimedia h LEFT JOIN alerta p ON p.id_alerta=h.id_alerta WHERE h.id_alerta IS NOT NULL AND p.id_alerta IS NULL
UNION ALL
SELECT 'despacho_auxilio.id_alerta' AS relacion,COUNT(*) AS huerfanos FROM despacho_auxilio h LEFT JOIN alerta p ON p.id_alerta=h.id_alerta WHERE h.id_alerta IS NOT NULL AND p.id_alerta IS NULL
UNION ALL
SELECT 'despacho_auxilio.id_comisaria' AS relacion,COUNT(*) AS huerfanos FROM despacho_auxilio h LEFT JOIN comisaria p ON p.id_comisaria=h.id_comisaria WHERE h.id_comisaria IS NOT NULL AND p.id_comisaria IS NULL
UNION ALL
SELECT 'despacho_auxilio.id_operador' AS relacion,COUNT(*) AS huerfanos FROM despacho_auxilio h LEFT JOIN operador p ON p.id_operador=h.id_operador WHERE h.id_operador IS NOT NULL AND p.id_operador IS NULL
UNION ALL
SELECT 'cerco_preventivo.id_alerta' AS relacion,COUNT(*) AS huerfanos FROM cerco_preventivo h LEFT JOIN alerta p ON p.id_alerta=h.id_alerta WHERE h.id_alerta IS NOT NULL AND p.id_alerta IS NULL
UNION ALL
SELECT 'cerco_preventivo.id_comisaria' AS relacion,COUNT(*) AS huerfanos FROM cerco_preventivo h LEFT JOIN comisaria p ON p.id_comisaria=h.id_comisaria WHERE h.id_comisaria IS NOT NULL AND p.id_comisaria IS NULL
UNION ALL
SELECT 'notificacion.id_alerta' AS relacion,COUNT(*) AS huerfanos FROM notificacion h LEFT JOIN alerta p ON p.id_alerta=h.id_alerta WHERE h.id_alerta IS NOT NULL AND p.id_alerta IS NULL
UNION ALL
SELECT 'notificacion.id_usuario' AS relacion,COUNT(*) AS huerfanos FROM notificacion h LEFT JOIN usuario p ON p.id_usuario=h.id_usuario WHERE h.id_usuario IS NOT NULL AND p.id_usuario IS NULL;
