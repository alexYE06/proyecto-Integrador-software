-- Solo lectura. Verificación posterior a completar_100_por_tabla.sql.
USE sistema_alertas;
SELECT 'usuario' tabla,COUNT(*) total FROM usuario
UNION ALL SELECT 'conductor',COUNT(*) FROM conductor
UNION ALL SELECT 'operador',COUNT(*) FROM operador
UNION ALL SELECT 'bus',COUNT(*) FROM bus
UNION ALL SELECT 'comisaria',COUNT(*) FROM comisaria
UNION ALL SELECT 'asignacion_turno',COUNT(*) FROM asignacion_turno
UNION ALL SELECT 'alerta',COUNT(*) FROM alerta
UNION ALL SELECT 'telemetria_gps',COUNT(*) FROM telemetria_gps
UNION ALL SELECT 'evidencia_multimedia',COUNT(*) FROM evidencia_multimedia
UNION ALL SELECT 'despacho_auxilio',COUNT(*) FROM despacho_auxilio
UNION ALL SELECT 'cerco_preventivo',COUNT(*) FROM cerco_preventivo
UNION ALL SELECT 'notificacion',COUNT(*) FROM notificacion;

-- Esperado: cero en cada indicador. Puede detectar problemas preexistentes.
SELECT 'usuarios con nombre repetido' comprobacion,COUNT(*) inconsistencias
FROM (SELECT nombre_usuario FROM usuario GROUP BY nombre_usuario HAVING COUNT(*)>1) duplicados
UNION ALL
SELECT 'perfiles de operador repetidos',COUNT(*) FROM
(SELECT id_usuario FROM operador GROUP BY id_usuario HAVING COUNT(*)>1) duplicados
UNION ALL
SELECT 'GPS con bus distinto al de la alerta',COUNT(*)
FROM telemetria_gps g JOIN alerta a ON a.id_alerta=g.id_alerta WHERE g.id_bus<>a.id_bus
UNION ALL
SELECT 'alertas con estados fuera de los cinco acordados',COUNT(*) FROM alerta
WHERE estado NOT IN ('Recibida','En Evaluación','Auxilio Despachado','Atendida','Falsa Alarma')
UNION ALL
SELECT 'despachos en alertas no elegibles o anteriores al aviso',COUNT(*)
FROM despacho_auxilio d JOIN alerta a ON a.id_alerta=d.id_alerta
WHERE a.estado NOT IN('Atendida','Auxilio Despachado') OR d.fecha_hora<a.fecha_hora
UNION ALL
SELECT 'cercos sin despacho previo de la misma comisaría',COUNT(*) FROM cerco_preventivo c
WHERE NOT EXISTS(SELECT 1 FROM despacho_auxilio d WHERE d.id_alerta=c.id_alerta AND d.id_comisaria=c.id_comisaria AND d.fecha_hora<=c.fecha_inicio)
UNION ALL
SELECT 'cercos con cierre o estado incoherente',COUNT(*) FROM cerco_preventivo c JOIN alerta a USING(id_alerta)
WHERE c.fecha_fin<c.fecha_inicio
   OR (a.estado='Atendida' AND (c.estado<>'Finalizado' OR c.fecha_fin IS NULL))
   OR (a.estado='Auxilio Despachado' AND (c.estado<>'Activo' OR c.fecha_fin IS NOT NULL))
UNION ALL
SELECT 'turnos solapados',COUNT(*) FROM asignacion_turno t JOIN asignacion_turno s
ON t.id_asignacion<s.id_asignacion AND t.fecha=s.fecha
AND (t.id_bus=s.id_bus OR t.id_conductor=s.id_conductor)
AND t.estado<>'Cancelado' AND s.estado<>'Cancelado'
AND t.hora_inicio<COALESCE(s.hora_fin,'23:59:59') AND s.hora_inicio<COALESCE(t.hora_fin,'23:59:59')
UNION ALL
SELECT 'alertas sin turno que las cubra',COUNT(*) FROM alerta a
WHERE NOT EXISTS(SELECT 1 FROM asignacion_turno t WHERE t.id_bus=a.id_bus AND t.id_conductor=a.id_conductor
AND t.fecha=DATE(a.fecha_hora) AND t.estado<>'Cancelado' AND t.hora_inicio<=TIME(a.fecha_hora)
AND COALESCE(t.hora_fin,'23:59:59')>=TIME(a.fecha_hora));

SELECT estado,COUNT(*) cantidad FROM alerta GROUP BY estado;
SELECT rol,estado,COUNT(*) cantidad FROM usuario GROUP BY rol,estado;
