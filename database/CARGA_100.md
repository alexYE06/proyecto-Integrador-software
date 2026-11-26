# Completar la base hasta 100 registros por tabla

Ejecuta **`completar_100_por_tabla.sql` completo** en una sesión independiente conectada a `sistema_alertas`, con la aplicación cerrada y sin otras cargas simultáneas. El editor debe reconocer `DELIMITER` y ejecutar procedimientos MySQL. También puedes usar el cliente MySQL:

```bash
mysql -h 127.0.0.1 -u root -p --default-character-set=utf8mb4 sistema_alertas < database/completar_100_por_tabla.sql
```

El archivo se ejecuta desde la raíz del proyecto. Requiere las 12 tablas de `crear_base_datos.sql`, MySQL 8 o superior, InnoDB y permisos para crear y ejecutar procedimientos. No importa otros archivos SQL. **No uses `datos_prueba.sql` ni la antigua carga de 100 filas adicionales.**

## Qué agrega

Cuenta las filas al ejecutarse y agrega solo las faltantes. Los conteos observados antes de preparar la carga fueron:

| Tabla | Existentes | Por agregar | Total |
|---|---:|---:|---:|
| usuario | 52 | 48 | 100 |
| conductor | 50 | 50 | 100 |
| operador | 50 | 50 | 100 |
| bus | 50 | 50 | 100 |
| comisaria | 0 | 100 | 100 |
| asignacion_turno | 0 | 100 | 100 |
| alerta | 70 | 30 | 100 |
| telemetria_gps | 50 | 50 | 100 |
| evidencia_multimedia | 0 | 100 | 100 |
| despacho_auxilio | 0 | 100 | 100 |
| cerco_preventivo | 0 | 100 | 100 |
| notificacion | 0 | 100 | 100 |

Estos valores son orientativos: si agregas registros antes, el script recalcula lo que falta. Conserva los registros previos. Si alguna tabla ya supera 100, detiene la carga; no borra filas para bajar el conteo. Una segunda ejecución, con las tablas completas, no agrega datos.

## Usuarios y estados

Los usuarios nuevos se llaman `usuario1`, `usuario2`, etc. Si un nombre ya existe, lo salta. Con los conteos indicados y esos nombres libres, crea `usuario1` hasta `usuario48`.

**Contraseña común de los usuarios nuevos: `Carmen2026!`.** Las contraseñas de los usuarios anteriores no cambian. Cada quinto usuario nuevo tiene rol `Administrador`; los demás, `Operador`. Cada décimo está `Inactivo`, para probar ese filtro; los demás, `Activo`. Por ejemplo, `usuario1` es Operador activo y `usuario5`, Administrador activo.

Los perfiles de operador se vinculan a usuarios que todavía no tienen perfil, incluidos los dos usuarios iniciales. Los administradores reciben cargo de Coordinador de Central; los demás alternan Operador de Central, Supervisor de Turno y Analista de Monitoreo. Se conserva el estado de su usuario.

Las **30 alertas nuevas** se distribuyen del **10 al 14 de noviembre de 2026**, seis por día y seis por cada estado: Recibida, En Evaluación, Auxilio Despachado, Atendida y Falsa Alarma. Los totales de toda la base no necesariamente quedan equilibrados porque se conservan las 70 alertas anteriores.

Conductores: Activo/Inactivo. Buses: Activo/Mantenimiento/Inactivo. Despachos: Atendido/Despachado/En camino. Cercos: Finalizado/Activo. Notificaciones: Pendiente/Enviada/Leída. Las tablas GPS, comisaría y evidencia no tienen columna `estado`; no se inventa una.

## Coherencia de los datos

- Usa claves existentes y comprueba nombres de usuario, DNI, licencia, placa y código de unidad antes de insertar.
- Cada alerta nueva usa un conductor, bus y operador activos.
- Genera turnos históricos Finalizado que cubren las horas de las alertas. Evita solapar un conductor o bus. Si sobran espacios hasta 100, agrega turnos futuros Programado/Cancelado. Si todos los turnos son históricos, no cambia sus estados arbitrariamente para introducir variedad.
- Cada posición GPS asociada a una alerta usa el bus de esa alerta.
- Los despachos nuevos solo se asocian con Atendida o Auxilio Despachado. Una alerta puede recibir apoyo de varias comisarías: cada par alerta/comisaría es distinto. No se interpretan 100 despachos como 100 alertas diferentes.
- Cada cerco usa la misma alerta y comisaría de un despacho y comienza después. Los cercos de alertas atendidas están finalizados y tienen fecha de cierre; los de auxilio despachado permanecen activos.
- Las notificaciones se vinculan al usuario del operador de la alerta. Son registros de ejemplo; la carga no envía comunicaciones.
- Usa una transacción: ante un error revierte las inserciones de esta carga. No desactiva claves foráneas. Los números autoincrementales pueden dejar huecos tras un error, sin afectar la integridad.
- Utiliza collation explícita en comparaciones de texto con valores generados para evitar el error 1267.

## Datos de ejemplo y archivos multimedia

Personas, placas y comisarías son datos académicos, no identidades ni dependencias verificadas. Las comisarías tienen nombres normales de barrios y sectores. Sus domicilios, teléfonos y coordenadas quedan `NULL` porque no se cuenta con un directorio real; los teléfonos nuevos de personas también quedan `NULL`.

Las evidencias usan Imagen, Video o Audio, con rutas como `evidencias/alerta_1/registro_1.mp4`. **El SQL crea referencias, no archivos multimedia**. Para abrirlas desde la aplicación, debes colocar archivos compatibles en esas rutas o actualizarlas hacia archivos existentes.

## Comprobación

Al finalizar se muestran 12 filas, todas con total 100, y la distribución de estados de alerta. Puedes ejecutar adicionalmente `verificar_carga_100.sql`; los indicadores de inconsistencias deberían dar cero. Esta revisión también incluye registros anteriores: si alguno ya era inconsistente, la carga no lo corrige silenciosamente.

La carga se validó en una instancia temporal independiente utilizando las semanas 13 y 14 y `datos_consulta3.sql`, sin `datos_prueba.sql`. Los datos de la base habitual no se modificaron durante la validación.

Resultados de la validación: 100 filas en las 12 tablas; conservación de todas las filas anteriores; segunda ejecución sin cambios; nueve indicadores de inconsistencias en cero; compatibilidad con tablas de collations distintas; rechazo de tablas con más de 100 filas; reversión completa ante un error después de varias inserciones.
