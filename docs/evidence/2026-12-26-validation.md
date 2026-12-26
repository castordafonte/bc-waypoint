# Validación automatizada del 26 de diciembre de 2026

## Resultado

La suite automatizada de Waypoint se ejecutó en Business Central 28, en el
entorno `bc-waypoint-wizard` y la empresa `CRONUS ES`.

| Métrica | Resultado |
|---|---|
| Pruebas ejecutadas | 10 |
| Superadas | 10 |
| Fallidas | 0 |
| Omitidas | 0 |

![Resumen de los resultados de las pruebas](waypoint-tests-10-of-10.png)

## Casos ejecutados

| Prueba | Comportamiento verificado | Resultado |
|---|---|---|
| `ImportedRouteIsAlwaysDisabled` | Una importación válida queda deshabilitada para revisión administrativa. | Superada |
| `InvalidImportKeepsExistingRouteIntact` | Un import no válido no sustituye ni modifica parcialmente una ruta existente. | Superada |
| `UnsupportedSchemaIsRejectedWithoutCreatingRoute` | Un esquema no compatible se rechaza sin crear datos. | Superada |
| `WrongSchemaTypeIsRejected` | Un tipo de esquema incorrecto se rechaza. | Superada |
| `InvalidRecordViewIsRejected` | Una vista de registro no válida se rechaza. | Superada |
| `UnknownObjectIsRejected` | No se importan objetos que no existen en el entorno. | Superada |
| `DuplicateStepIsRejected` | No se aceptan definiciones duplicadas de pasos. | Superada |
| `ApplyingDefaultsDoesNotOverwriteExistingValue` | Aplicar valores predeterminados conserva los valores ya informados. | Superada |
| `ApplyingDefaultsUsesSelectedExistingRecordOnly` | Los valores se aplican solo al registro existente seleccionado. | Superada |
| `ApplyingDefaultsDoesNotCreateMissingRecord` | No se crea implícitamente un registro de configuración inexistente. | Superada |

## Alcance publicado para la prueba

- Aplicación principal: `Waypoint – Configurable Wizard for BC`
  `96be639b-79ef-407a-b757-195af4a1ba62`.
- Paquete temporal de validación: `28.0.0.24`.
- Versión del repositorio, sin alterar: `28.0.0.21`.
- Aplicación de pruebas: `Waypoint - Tests`
  `f1d2bdf1-7d95-4c1b-a2c1-8a8eecae431f`, versión `28.0.0.0`.
- Rama de trabajo: `castordafonte-bc-public-release-hardening`.

## Despliegue y limpieza

El paquete principal temporal y la aplicación de pruebas se publicaron mediante
el flujo de desarrollo del proyecto. Tras completar la suite, Business Central
confirmó la desinstalación exclusiva de `Waypoint - Tests`.

La opción **Eliminar datos de extensión** permaneció desactivada. No se ejecutó
una desinstalación sobre la aplicación principal.

![Diálogo de desinstalación de la aplicación de pruebas](waypoint-tests-uninstall-dialog.jpg)

![Identidad, versión y conservación de datos de la aplicación de pruebas](waypoint-tests-uninstall-details.jpg)

## Limitaciones de la evidencia

- Las capturas se recortaron para retirar la URL del entorno, el identificador
  del tenant y la información visual de la cuenta.
- La imagen `waypoint-tests-10-of-10.png` es un resumen visual generado a partir
  del resultado real de la ejecución; no sustituye al log de la prueba.
- La API de administración no permitió completar una segunda lectura del
  inventario final por timeout. La retirada de la aplicación de pruebas quedó
  confirmada por el mensaje de éxito de Business Central.
- No se generó vídeo. No se dispuso de un registro de grabación reutilizable
  durante la ejecución; no se reconstruyó una demostración artificial.
