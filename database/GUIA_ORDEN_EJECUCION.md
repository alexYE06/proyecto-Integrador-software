# Guía para preparar la base de datos del proyecto

Esta guía permite que todos los integrantes preparen la misma base `sistema_alertas`, con las alertas de las semanas 13 y 14, los datos de la Consulta 3 y **100 registros totales en cada una de las 12 tablas**.

Los archivos SQL se **ejecutan en MySQL**; no se compilan como las clases Java. No hay que ejecutar todos los archivos de la carpeta: algunos cargan datos, otros solo consultan y otros pertenecen a pruebas separadas. `datos_prueba.sql` queda excluido de este procedimiento.

## 1. Elegir el punto de partida

- **Base nueva:** sigue los pasos de la sección 2. Los scripts de las semanas 13 y 14 usan identificadores numéricos previstos para una base recién creada y sin cargas anteriores.
- **Base con datos del proyecto:** pasa a la sección 4. No repitas las cargas antiguas automáticamente.
- **Respaldo recibido de un compañero:** restaurarlo es una alternativa a cargar desde cero. Después revisa los conteos y sigue la sección 4; no vuelvas a insertar las semanas 13 y 14 sobre el respaldo.

Antes de comenzar, MySQL debe estar iniciado. Usa una conexión a `127.0.0.1`, puerto `3306`, con un usuario que pueda crear la base, insertar registros y crear y ejecutar procedimientos. Se requiere MySQL 8 o superior. Mantén cerrada la aplicación durante las cargas para que nadie agregue registros al mismo tiempo.

## 2. Orden para una base nueva

Ejecuta un archivo completo por vez. Si aparece un error, detente antes del siguiente paso.

| Paso | Archivo | Qué hace | Qué comprobar |
|---|---|---|---|
| 1 | `crear_base_datos.sql` | Crea `sistema_alertas` y las 12 tablas con sus relaciones. | Aparecen las 12 tablas. |
| 2 | `verificar_esquema.sql` | Revisa las tablas y columnas de la base seleccionada. | La consulta de tablas faltantes devuelve cero filas. |
| 3 | `inserts_semana13_20_registros.sql` | Crea los usuarios iniciales y la primera carga de conductores, operadores, buses, alertas y GPS. | 22 usuarios y 20 filas en cada una de esas otras cinco tablas. |
| 4 | `inserts_semana14_30_registros.sql` | Agrega 30 registros a esas seis tablas. Depende de la carga anterior. | 52 usuarios y 50 conductores, operadores, buses, alertas y GPS. |
| 5 | `datos_consulta3.sql` | Agrega 20 alertas del 12 al 16 de agosto de 2026 y las distribuye entre cinco buses. | 70 alertas en total; cuatro alertas de esta carga por día. |
| 6 | `completar_100_por_tabla.sql` | Cuenta los datos existentes y agrega solo lo necesario para llegar a 100 por tabla. | Las 12 tablas muestran total 100. |
| 7 | `verificar_carga_100.sql` | Revisa conteos, relaciones, turnos y posibles inconsistencias. | 100 por tabla y cero en los indicadores de inconsistencias. |
| 8 | `consultas_sistema_alertas.sql` | Permite consultar y analizar los datos mediante 76 consultas. | Ejecutar la configuración inicial y luego la consulta que se necesite. |

Antes de ejecutar `verificar_esquema.sql`, selecciona explícitamente la base:

```sql
USE sistema_alertas;
```

**No cambies de lugar las semanas 13 y 14 ni ejecutes primero la carga de 100.** Las cargas antiguas relacionan datos mediante IDs fijos; el orden es necesario para que esos IDs correspondan a los registros esperados.

### Conteos para comprobar el avance

| Tabla | Después de Semana 13 | Después de Semana 14 | Después de Consulta 3 | Después de completar |
|---|---:|---:|---:|---:|
| usuario | 22 | 52 | 52 | 100 |
| conductor | 20 | 50 | 50 | 100 |
| operador | 20 | 50 | 50 | 100 |
| bus | 20 | 50 | 50 | 100 |
| alerta | 20 | 50 | 70 | 100 |
| telemetria_gps | 20 | 50 | 50 | 100 |
| comisaria | 0 | 0 | 0 | 100 |
| asignacion_turno | 0 | 0 | 0 | 100 |
| evidencia_multimedia | 0 | 0 | 0 | 100 |
| despacho_auxilio | 0 | 0 | 0 | 100 |
| cerco_preventivo | 0 | 0 | 0 | 100 |
| notificacion | 0 | 0 | 0 | 100 |

Estos resultados corresponden a una base nueva, sin insertar otros datos entre pasos. La consulta 01 del catálogo permite revisar los conteos en cualquier momento.

## 3. Cómo ejecutar los archivos

### Desde un editor de bases de datos

1. Conecta el editor a tu servidor MySQL.
2. Abre el archivo del paso correspondiente.
3. Usa la opción de **ejecutar script completo**. En una carga no basta con ejecutar la línea donde está el cursor.
4. Revisa todos los resultados y mensajes. Si hay un error, no continúes con el siguiente archivo.
5. Para `completar_100_por_tabla.sql`, el editor debe admitir `DELIMITER` y procedimientos MySQL. Si no los admite, usa la terminal.

En el catálogo de consultas, en cambio, ejecuta primero `USE` y los `SET` del encabezado y después selecciona solo el SELECT que quieras consultar. Debes permanecer en la misma conexión para conservar esos parámetros.

### Desde la terminal

Abre una terminal en la **raíz del proyecto**, donde está la carpeta `database`, y conecta:

```bash
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4
```

Sustituye `root` si utilizas otro usuario. La contraseña se introduce cuando MySQL la solicita.

Dentro del indicador `mysql>`, ejecuta estas instrucciones **una por una, comprobando que cada archivo termine sin errores**:

```sql
SOURCE database/crear_base_datos.sql;
USE sistema_alertas;
SOURCE database/verificar_esquema.sql;
SOURCE database/inserts_semana13_20_registros.sql;
SOURCE database/inserts_semana14_30_registros.sql;
SOURCE database/datos_consulta3.sql;
SOURCE database/completar_100_por_tabla.sql;
SOURCE database/verificar_carga_100.sql;
```

No pegues toda la secuencia si todavía no revisaste los resultados de cada carga. Después puedes abrir el catálogo en tu editor o ejecutarlo completo con:

```sql
SOURCE database/consultas_sistema_alertas.sql;
```

Esto último muestra muchos resultados: el archivo contiene 76 consultas. Para salir:

```sql
exit;
```

## 4. Si la base ya tiene datos

Primero selecciona `sistema_alertas` y ejecuta `verificar_esquema.sql`. Después revisa los conteos usando la primera consulta de `consultas_sistema_alertas.sql`.

- **Ya tiene las semanas 13, 14 y las 20 alertas de Consulta 3:** ejecuta únicamente `completar_100_por_tabla.sql` y después `verificar_carga_100.sql`.
- **Ya tiene 100 filas por tabla:** no necesitas cargar datos. Ejecuta la verificación y las consultas.
- **Falta una carga anterior o hay conteos inesperados:** identifica qué registros existen antes de insertar. Un conteo parecido no demuestra que sean los mismos datos ni que coincidan los IDs.
- **Una carga antigua falló a mitad:** no la repitas completa sin revisar lo insertado. Las semanas 13 y 14 pueden haber dejado filas guardadas antes del error.
- **Alguna tabla supera 100:** el script de completar se detiene y no elimina datos. Revisa el origen de las filas con el equipo.

`crear_base_datos.sql` usa `IF NOT EXISTS`: ejecutarlo otra vez **no vacía ni reinicia** una base anterior ni sus identificadores. Tampoco corrige automáticamente un esquema diferente.

## 5. Archivos fuera de la secuencia principal

| Archivo | Cómo tratarlo |
|---|---|
| `datos_consulta02_oct_nov.sql` | Carga opcional antigua con dependencias específicas. No ejecutarla en la preparación estándar descrita aquí. |
| `demo/crear_demo.sql` | Crea otra base llamada `sat_carmen_integracion_prueba`. Es para pruebas separadas, no para completar `sistema_alertas`. |
| `init.sql` | Actualmente está vacío; no realiza ninguna acción. |
| `CARGA_100.md` | Documentación de la carga de 100 registros. Se lee, no se ejecuta. |
| `GUIA_ORDEN_EJECUCION.md` | Esta guía. Se lee, no se ejecuta. |

### Por qué no se incluye la carga antigua de Consulta 02

`datos_consulta02_oct_nov.sql` busca conductores con DNI `71234567` y `73456789`, buses con placas `ABC-123` y `DEF-456`, un operador llamado Andrea Flores Ramos vinculado a `operador1` y la comisaría Carmen de la Legua. La secuencia de semanas 13 y 14 no crea ese conjunto de registros.

Como utiliza `JOIN`, si faltan esas coincidencias puede insertar **cero filas sin mostrar un error**. Además, sus ejemplos relacionan despachos con alertas Recibida o En Evaluación, distintos del criterio usado en la nueva carga de 100. Por eso no forma parte de esta instalación común.

La Consulta 02 de la aplicación sí se puede utilizar: `completar_100_por_tabla.sql` ya crea comisarías, despachos y cercos relacionados. No necesitas ejecutar el script antiguo para habilitar esa consulta. Tampoco debes ejecutarlo después de completar 100, porque podría agregar registros y superar el objetivo.

## 6. Qué archivos se pueden repetir

| Archivo | ¿Repetirlo? |
|---|---|
| `crear_base_datos.sql` | No duplica tablas, pero tampoco reinicia ni migra una base existente. |
| Semanas 13 y 14 | **No sobre una base ya cargada.** Usan INSERT directos e IDs previstos. |
| `datos_consulta3.sql` | Omite las alertas identificadas por sus descripciones, pero vuelve a actualizar su distribución por bus. No repetirlo si esas asignaciones fueron modificadas intencionalmente. |
| `completar_100_por_tabla.sql` | Sí: recalcula faltantes; si todas las tablas ya tienen 100, no agrega filas. |
| `verificar_esquema.sql` y `verificar_carga_100.sql` | Sí: solo consultan. |
| `consultas_sistema_alertas.sql` | Sí: consulta datos y configura variables de sesión. |

## 7. Comprobaciones para trabajar en equipo

Al terminar, todos deben conectarse a `sistema_alertas` y ver **12 tablas con 100 filas cada una**. Las fechas predeterminadas del catálogo abarcan todo 2026. Para comprobar la Consulta 3 original, usa del `2026-08-12` al `2026-08-17` como límite final exclusivo; así incluyes hasta el día 16 completo.

Con esta secuencia, los usuarios nuevos son `usuario1` hasta `usuario48`, siempre que esos nombres estuvieran libres, y comparten la contraseña `Carmen2026!`. Por ejemplo, `usuario1` es Operador activo y `usuario5` es Administrador activo. Los usuarios anteriores conservan sus contraseñas. Algunos usuarios nuevos están inactivos para probar ese estado; no podrán iniciar sesión.

Las personas y comisarías agregadas son datos académicos de ejemplo. Las rutas de evidencias son referencias: para abrir fotos, videos o audios en la aplicación deben existir los archivos correspondientes. La base no los crea por sí sola.

Para más detalle sobre los estados, relaciones y comportamiento ante errores, consulta [CARGA_100.md](CARGA_100.md).
