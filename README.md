# 📋 Trabajo Práctico Integrador — Consigna y Criterios de Aceptación
El Trabajo Práctico Integrador consiste en el diseño e implementación de una base de datos relacional que resuelva una situación problemática determinada para una empresa, institución o negocio (real o ficticio), incluyendo los objetos de programación de base de datos (vistas, procedimientos almacenados y triggers) que automaticen y expongan la lógica de negocio correspondiente. Además, requiere la elaboración de un video de demo en donde los participantes deberán mostrar y explicar el funcionamiento de la base de datos y de los objetos de programación elegidos para el TPI. También deberán presentar un documento en el que se explique el problema que resuelve el software para la empresa, institución o negocio. En el documento deben documentar los objetos de programación elegidos con una breve explicación y el código en detalle. Por último, deben enlazar al documento un repositorio donde se encuentren los scripts para la creación de la base de datos, datos para todas las tablas para su correcto funcionamiento y los objetos de programación desarrollados.

## ✅ Criterios excluyentes para la aprobación
### 👥 Organización del equipo
* Grupos de hasta 4 (cuatro) personas.
* Todos los integrantes deben participar en todas las etapas del proyecto (diseño, desarrollo, documentación y presentación). La participación se evalúa tanto en las minutas semanales como en el video demo.

### 🗄️ Alcance de la base de datos
* Modelo de datos relacional que resuelva un caso de uso concreto, con tablas, restricciones (claves primarias, foráneas, checks) y datos de ejemplo cargados (INSERT INTO) que permitan probar todos los objetos entregados.
* Al menos 3 (tres) vistas.
* Al menos 2 (dos) procedimientos almacenados, claramente diferenciados en su rol:
  * Uno de reporte parametrizado: recibe al menos un parámetro y devuelve un conjunto de resultados (no una acción de escritura).
  * Uno de acción sobre la BD: modifica datos (inserta, actualiza o elimina) como resultado de una operación de negocio.
* Al menos 2 (dos) triggers, cubriendo:
  * Un evento de inserción (INSERT).
  * Un evento de eliminación (DELETE).

ℹ️ Aclaración importante: el tipo de trigger (AFTER o INSTEAD OF) es indistinto. Lo que se evalúa es que los eventos INSERT y DELETE estén cubiertos con lógica de negocio real, no una técnica de trigger específica.

### 📦 Entregas y documentación
* Entregas semanales obligatorias en el Foro de Minutas, documentando avances, decisiones tomadas y participación de cada integrante. La primera entrega debe realizarse en la Semana 9 de cursada.
* Documento PDF final que incluya:
  * Carátula con integrantes del equipo y legajos.
  * Explicación del tipo de sistema al que la base de datos brinda servicio (contexto, problema que resuelve, alcance).
  * Detalle de las secciones donde se usan vistas, procedimientos almacenados y triggers, con el código SQL correspondiente anexado.
  * Link a un repositorio público (GitHub u otro) con el script completo de creación de la BD: tablas, restricciones, vistas, procedimientos almacenados, triggers y datos de ejemplo.
  * Link a un video público (preferentemente YouTube), con duración máxima de 25 minutos, donde se muestre el cliente de base de datos y se evidencien en ejecución los efectos de los procedimientos almacenados y triggers (no alcanza con mostrar el código; hay que ejecutarlo y mostrar el resultado) explicando los casos de éxito y los casos de validación (si corresponden).

### 🎬 Video demo
* Cada integrante debe explicar una parte del trabajo y presentarse con apellido y nombre al comenzar su intervención. La voz debe ser clara y nítida. Evitar utilizar música de fondo.
* Debe evidenciarse la ejecución real contra la base de datos (no solo lectura de código) de: diagrama de entidad relación, las vistas, el SP de reporte con parámetros visibles, el SP de acción, funciones de usuario y el efecto de ambos triggers (INSERT y DELETE) (cada grupo puede optar por dividir lo desarrollado de la manera que considere entre los integrantes del equipo).

## ⭐ Criterios opcionales que serán valorados (no excluyentes)
* Un trigger que resuelva una automatización disparada por una modificación (UPDATE).
* Mayor cantidad de vistas, procedimientos almacenados, funciones y triggers que los solicitados.
* Vistas que se apoyen en funciones de usuario (UDF) para su ejecución.
* Una aplicación (de escritorio o web) que se conecte a la BD y disponga de formularios para visualizar vistas y ejecutar procedimientos almacenados y triggers.
* Diseño híbrido que incorpore una base de datos no relacional para almacenar información no estructurada.
* Explicación en el video de demo con cámara encendida.

⚠️ Nota: el cumplimiento de los 5 criterios excluyentes (modelo + 3 vistas + 2 SPs + 2 triggers INSERT/DELETE) es condición necesaria para aprobar, independientemente del puntaje obtenido en las demás dimensiones. Los bonus (trigger UPDATE, vistas con UDF, aplicación cliente, diseño híbrido, cámara encendida) suman puntos adicionales pero no son excluyentes.

