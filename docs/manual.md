# Waypoint: manual de uso

Waypoint crea asistentes de configuración (Assisted Setup) a partir de datos, sin código. Las capturas son de Business Central 29 con la empresa de demostración CRONUS.

## 1. Lista de asistentes
Busca **Asistentes Waypoint**. Verás cada asistente, sus pasos y quién lo completó.

![Lista de asistentes](img/lista.jpg)

## 2. Crear un asistente
En la lista, **Inicio > Nuevo asistente paso a paso**.

![Bienvenida del creador](img/nuevo.jpg)

Indica código, descripción y el texto que verá el usuario.

![Describir el asistente](img/describir.jpg)

Añade una línea por paso: página que se abre (`Id. página`) y tabla que se comprueba (`Id. tabla`).

![Pasos](img/pasos.jpg)

Debajo, define los campos del paso. El selector muestra número, nombre y título.

![Selector de campos](img/campos.jpg)

Para cada campo puedes elegir la comprobación, un texto de ayuda y un valor por defecto.

![Campo con comprobación y ayuda](img/campo.jpg)

Pulsa **Finalizar** para guardar.

![Guardar](img/guardar.jpg)

## 3. Ejecutar un asistente
Selecciona el asistente y pulsa **Iniciar asistente**.

![Bienvenida](img/bienvenida.jpg)

Cada paso muestra el estado de las comprobaciones. **Abrir página** abre la configuración y **Aplicar valores por defecto** rellena solo los campos vacíos.

![Paso con comprobaciones](img/paso.jpg)

![Página de configuración](img/pagina.jpg)

Al final, **Finalizar** marca el asistente como completado.

![Fin](img/fin.jpg)

## 4. Mover asistentes entre entornos
En **IA y ficheros** tienes **Exportar** e **Importar** (JSON) y **Generar con IA**.
