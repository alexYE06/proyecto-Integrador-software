# Sistema de alerta en tiempo real para optimizar la respuesta ante extorsiones en Carmen de la Punta S.A.

## Proyecto Integrador I

Sistema orientado al monitoreo y gestión de alertas de emergencia para apoyar la respuesta ante situaciones de extorsión que afecten a conductores y unidades de transporte.

La función principal del sistema considera la generación silenciosa de una alerta mediante tres pulsaciones consecutivas del botón de encendido del dispositivo del conductor.

## Integrantes

- Alex Jeanpierre Mejia Huanuqueño
- Leonardo Duran Chavez Alfonso
- Josef Amderson Chavez Bernuy
- Piero Alexis Yauri Esteban
- Jesús Miguel Horna Ticlayauri
- Nayely Merarí Ramirez Garcia

## Tecnologías

- Java
- Maven
- MySQL Server
- MySQL Workbench
- JDBC
- MySQL Connector/J
- Arquitectura MVC
- Patrón DAO
- Git
- GitHub

## Base de datos

La base de datos principal del sistema se denomina:

`sistema_alertas`

Los scripts SQL se encuentran en la carpeta:

`database/`

**Para preparar la base en equipo, sigue la [guía de orden de ejecución](database/GUIA_ORDEN_EJECUCION.md).** Incluye la instalación desde cero y qué hacer si ya tienes datos.

Scripts de carga disponibles en `database/`:

- `crear_base_datos.sql`: crea las tablas del esquema.
- `inserts_semana13_20_registros.sql` e `inserts_semana14_30_registros.sql`: datos académicos de las semanas 13 y 14.
- `datos_consulta3.sql`: 20 alertas de agosto para la Consulta 03, después de las cargas de semanas 13 y 14.
- `datos_consulta02_oct_nov.sql`: carga antigua opcional con dependencias que no crea la secuencia principal; consulta la guía antes de usarla.
- `completar_100_por_tabla.sql`: cuenta las filas existentes y agrega solo las faltantes hasta llegar a **100 totales en cada una de las 12 tablas**. No utiliza `datos_prueba.sql`. Conserva los registros y contraseñas anteriores; los usuarios nuevos se llaman `usuario1`, `usuario2`, etc., con contraseña `Carmen2026!` y roles Administrador/Operador. Consulta [las instrucciones de carga](database/CARGA_100.md).

Orden de carga desde cero: esquema → Semana 13 → Semana 14 → Consulta 3 → completar hasta 100 → verificar. No repitas las semanas 13 y 14 sobre una base ya cargada.

## Catálogo de consultas SQL

`database/consultas_sistema_alertas.sql` contiene **76 consultas numeradas** de solo lectura para las 12 tablas: catálogos, estados, consultas 01/02/03, estadísticas diarias y por bus, seguimiento de alertas, despachos, cercos, evidencias, notificaciones, GPS, turnos y calidad de datos.

Ejecuta primero `USE` y los `SET` del inicio, y después selecciona la consulta deseada en la misma conexión. El periodo inicial abarca 2026: inicio inclusivo y fin exclusivo. Para consultar el 5 de noviembre, usa `@fecha_inicio='2026-11-05'` y `@fecha_fin='2026-11-06'`. Cada consulta indica su alcance; los listados generales y las comprobaciones de calidad revisan toda la base. Los filtros opcionales solo afectan a los SELECT que los mencionan.

Las consultas 25–28 corresponden a las tres consultas principales y al análisis diario por bus. La 30 prepara totales para Jasper y la 31 incluye días sin alertas. El calendario recursivo admite hasta 1000 días con la configuración predeterminada. El archivo requiere MySQL 8 o superior y no cambia datos. Los estados de alerta reflejan su situación actual, no su estado histórico al terminar el periodo.

## Arquitectura del proyecto

El sistema utiliza una arquitectura MVC complementada con el patrón DAO.

```text
src/main/java/
├── modelo/
├── dao/
├── conexion/
├── controlador/
└── vista/
```

## Formularios de la central

Desde el menú lateral de la central se puede abrir:

- **Registrar alerta:** selecciona un conductor y una unidad activos, permite asignar
  opcionalmente un operador y guarda el tipo de activación, estado y descripción en
  la tabla `alerta`.
- **Registrar operador:** guarda el perfil en `operador` y crea su cuenta con rol
  `Operador` en `usuario` dentro de una única transacción.

Para registrar una alerta deben existir conductores y buses con estado `Activo`.
Los dos formularios utilizan la conexión JDBC configurada en `ConexionBD`.
## Consolidación de semanas 14 y 15

Reportes Jasper, Consulta 01 y registros integrados. Consulta docs/CONSOLIDACION.md para iniciar, probar, revisar las brechas y preparar semana 16. Ejecuta COMPILAR.ps1 e INICIAR.ps1 desde la raíz. Las funciones móviles, mapas y servicios en vivo siguen siendo prototipos; no son una plataforma operativa de emergencias.
