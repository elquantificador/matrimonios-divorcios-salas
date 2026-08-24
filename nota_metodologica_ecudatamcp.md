# Los datos públicos de Ecuador están dispersos. EcuDataMCP busca conectarlos

*EcuDataMCP es un proyecto de código abierto que permite a asistentes de inteligencia artificial buscar, consultar y utilizar información oficial de Ecuador desde una interfaz común.*

En Ecuador, hacer una pregunta aparentemente sencilla puede requerir recorrer varios portales públicos.

Para buscar una serie económica, probablemente haya que ir al Banco Central del Ecuador. Para encontrar una encuesta de hogares, al INEC. La información sobre compañías está en la Superintendencia de Compañías; la contratación pública, en SERCOP; los datos tributarios, en el SRI; y el catálogo de sismos, en el Instituto Geofísico de la Escuela Politécnica Nacional.

El problema no es solamente encontrar la institución correcta. Cada fuente publica la información de una manera distinta. Algunas ofrecen APIs, otras mantienen catálogos de metadatos, otras publican archivos de Excel o CSV, y algunas dependen de páginas web o sistemas diseñados para ser consultados manualmente.

Incluso después de encontrar el archivo correcto, todavía hay que responder varias preguntas: ¿qué periodo cubre?, ¿qué representa cada variable?, ¿cuál es la versión más reciente?, ¿el archivo puede descargarse?, ¿los registros son acumulativos o corresponden únicamente a un periodo?

Esta fragmentación aumenta innecesariamente el costo de utilizar información pública. Un investigador, periodista o analista puede terminar dedicando más tiempo a localizar y entender los archivos que a analizar los datos.

Idealmente, el proceso debería comenzar con la pregunta, no con el portal.

## Una capa común para fuentes distintas

Junto con [Luis Figueroa](https://github.com/DweskZ), desarrollé [EcuDataMCP](https://github.com/DweskZ/EcuDataMCP), un servidor de código abierto que funciona como una capa común de acceso a distintas fuentes públicas ecuatorianas.

MCP, o *Model Context Protocol*, es un protocolo que permite que un asistente de inteligencia artificial descubra y utilice herramientas externas con parámetros definidos. En EcuDataMCP, estas herramientas realizan operaciones concretas, como buscar una encuesta, consultar los metadatos de un dataset, recuperar una serie estadística, revisar los archivos disponibles o buscar un procedimiento de contratación pública.

EcuDataMCP no pretende reemplazar los portales oficiales ni convertirse en una copia centralizada de todos sus datos. Su función es conectar al asistente con las fuentes originales y ofrecer una interfaz relativamente consistente sobre sistemas que, en la práctica, funcionan de maneras muy diferentes.

En la versión 0.6.1, revisada para este artículo, el servidor registra 38 herramientas. Estas pueden devolver resultados legibles para una persona o respuestas estructuradas en JSON, un formato que permite encadenar varias operaciones dentro de un mismo flujo de trabajo.

Por ejemplo, el asistente puede comenzar buscando información sobre empleo, identificar una encuesta relevante, revisar sus metadatos, verificar si existen microdatos descargables y devolver los enlaces correspondientes. También puede encontrar un indicador económico, obtener sus observaciones y preparar los datos para un análisis posterior.

El número de herramientas, sin embargo, no es el objetivo principal. Lo importante es que permiten acceder mediante una interfaz común a fuentes que antes debían consultarse por separado.

## ¿Qué conecta EcuDataMCP?

Las fuentes disponibles pueden agruparse en cuatro grandes áreas.

**Economía y empresas.** EcuDataMCP permite buscar series estadísticas del Banco Central del Ecuador, localizar archivos publicados directamente por el SRI y consultar información de la Superintendencia de Compañías. Esta última integración incluye el directorio empresarial, información básica de las compañías, el registro de auditores externos y, cuando se construye la base local correspondiente, estados financieros e indicadores como ingresos, activos, patrimonio, liquidez, endeudamiento y rentabilidad.

**Estadísticas oficiales y microdatos.** El servidor se conecta con el catálogo nacional de Datos Abiertos y con ANDA, el catálogo de encuestas y censos del INEC. Esto permite buscar operaciones estadísticas, revisar sus metadatos, identificar los archivos asociados y comprobar si existen microdatos disponibles para descarga.

**Actividad del Estado.** Las herramientas de gob.ec permiten consultar trámites, instituciones y regulaciones. La integración con SERCOP utiliza información publicada bajo el estándar OCDS para buscar procedimientos de contratación y revisar datos sobre compradores, proveedores, adjudicaciones y contratos.

**Territorio y riesgos.** El proyecto incluye referencias geográficas de provincias, cantones y parroquias, el catálogo sísmico del IG-EPN y fuentes de la Secretaría de Gestión de Riesgos relacionadas con eventos reportados y estaciones de alerta temprana para tsunamis.

Estas integraciones no son idénticas. Algunas fuentes ofrecen APIs relativamente estructuradas; otras requieren procesar archivos o páginas web. EcuDataMCP coordina esos mecanismos detrás de herramientas que el asistente puede utilizar según la pregunta.

## De la pregunta al análisis

EcuDataMCP resulta más útil cuando una consulta exige varios pasos. Una pregunta sobre empleo, por ejemplo, puede comenzar con `search_anda` para localizar encuestas del INEC. Después, `get_anda_survey_info` permite revisar el periodo, la cobertura, las variables y las condiciones de acceso. Si la encuesta publica microdatos, `download_anda_microdata` devuelve los enlaces de los archivos disponibles.

El mismo principio se aplica a otras fuentes. Para una serie del Banco Central, primero se busca el indicador y luego se revisan su frecuencia, unidad y observaciones. Para contratación pública, se identifica el procedimiento antes de consultar compradores, proveedores, adjudicaciones o contratos. El orden importa: buscar, leer los metadatos, obtener o consultar los datos y recién entonces analizarlos.

[Sismicidad Ecuador](https://danielstats.io/apps/sismos-ecuador/) muestra un resultado posible de ese flujo. La aplicación utiliza el catálogo público del IG-EPN para presentar la actividad sísmica reciente en un mapa interactivo, con ubicación, magnitud, profundidad y filtros temporales y geográficos. EcuDataMCP facilita la consulta de la fuente. La transformación de los registros, la validación y el diseño de la aplicación siguen siendo parte del trabajo analítico.

## Nota metodológica: EcuDataMCP para escribir artículos de El Quantificador

Un caso concreto apareció al actualizar el artículo [¿Qué pasó con los matrimonios de la pandemia?](https://github.com/elquantificador/matrimonios-divorcios-salas). La pregunta era precisa: ¿cuántos de los matrimonios inscritos en Ecuador durante 2020 registraron un divorcio antes de cumplir cinco años?

Responderla exigía reunir las bases del Registro Estadístico de Matrimonios y Divorcios (REMD) publicadas por el INEC entre 2015 y 2025. Usamos EcuDataMCP para localizar las ediciones correctas en los catálogos de ANDA y BIINEC, revisar sus metadatos e identificar los archivos de matrimonios y divorcios disponibles para cada año.

La consulta también reveló una limitación práctica. La mayoría de los archivos tenía un enlace de descarga directa desde ANDA. Los archivos de 2024 estaban servidos por BIINEC mediante una sesión interactiva y tuvieron que descargarse por separado. El flujo reproducible documenta esa excepción en lugar de asumir que todas las ediciones funcionan de la misma manera.

Con los enlaces identificados, un script en R descargó los archivos públicos, extrajo las bases en formato SPSS y creó un inventario de fuentes. El resto del trabajo ocurrió fuera del MCP: armonizamos nombres de variables que cambiaban entre años, revisamos la estructura de los registros y definimos una regla para conectar cada matrimonio con un posible divorcio.

Los archivos no incluyen un identificador común para seguir a una pareja. El enlace combina la fecha del matrimonio registrada en ambos archivos con el sexo y las fechas de nacimiento de sus dos integrantes, sin depender del orden en que aparecen. Solo aceptamos combinaciones completas y únicas en ambas fuentes. Esta decisión reduce coincidencias ambiguas, pero puede perder divorcios cuando existen errores o datos faltantes.

El análisis final siguió 34.990 matrimonios inscritos en 2020 y encontró un divorcio registrado para 1.714 durante los cinco años siguientes. Eso equivale a 4,9% de la cohorte. La cifra describe divorcios que pudimos conectar con esta regla; no incluye separaciones sin trámite legal ni eventos que los campos publicados no permitieron enlazar.

Este caso resume el papel de EcuDataMCP en una investigación. El servidor concentró la búsqueda de catálogos, metadatos y archivos. La definición del universo, la depuración, el enlace de registros, el análisis estadístico y la interpretación quedaron documentados en el repositorio del artículo. Acceder a los datos fue el comienzo del trabajo, no su final.

## Los datos públicos son más desordenados de lo que parece

Una de las principales lecciones del desarrollo de EcuDataMCP es que publicar un archivo en internet no significa que esté listo para ser analizado.

Los metadatos pueden ser incompletos o incluso contradecir el archivo real. Durante las pruebas del proyecto encontramos, por ejemplo, un recurso del SRI declarado como CSV que en realidad se descargaba como un archivo `.tar.gz`. En otro caso, un archivo sobre precios de exportación de cacao estaba registrado como CSV, pero la dirección de descarga correspondía a un archivo de Excel.

Confiar únicamente en el formato declarado por el catálogo habría enviado ambos archivos al lector equivocado. EcuDataMCP tuvo que incorporar una verificación adicional que da prioridad al tipo de archivo observado en la dirección de descarga.

El formato no es el único problema. También existen dificultades dentro de los propios datos.

En un archivo del IESS sobre pagos del Seguro de Desempleo, la tabla incluía una fila denominada `TOTAL:` junto con las observaciones desagregadas. Sumar todas las filas sin excluir ese total producía exactamente el doble del valor correcto.

El mismo dataset contenía dos recursos con nombres muy parecidos para un mismo mes. Uno resumía los pagos acumulados por mes; el otro desagregaba la información por provincia y género. Una búsqueda automática podía confundirlos a pesar de que representaban estructuras distintas.

Este problema aparece con frecuencia cuando una institución publica varios archivos periódicos. El archivo más reciente puede reemplazar a los anteriores porque contiene una serie acumulada, o puede añadir únicamente las observaciones de un nuevo periodo. Sumar todos los archivos en el primer caso duplica información. Usar solamente el último en el segundo caso elimina parte de la serie.

Estas diferencias no siempre están explicadas en los metadatos. En algunos casos deben inferirse comparando estructuras, fechas, nombres de variables y resultados.

EcuDataMCP incorpora validaciones, advertencias y manejo específico para varios de estos problemas. Sin embargo, ninguna herramienta puede sustituir completamente la revisión metodológica.

El objetivo es reducir la fricción y hacer visibles los riesgos, no ocultarlos. Un resultado que vaya a sostener una investigación, una noticia o una decisión debe verificarse frente a la fuente original y documentarse de manera reproducible.

## ¿Qué sigue?

La siguiente etapa del proyecto no consiste simplemente en sumar instituciones para aumentar el número de fuentes.

La prioridad es hacer que las conexiones existentes sean más fáciles de usar y más confiables. Esto incluye mejorar el manejo de formatos, producir mensajes de error más claros cuando una fuente pública falla y mantener validaciones de extremo a extremo con resultados conocidos.

También queremos mejorar la búsqueda. Los catálogos gubernamentales suelen depender de coincidencias textuales y sus metadatos no siempre utilizan los términos que emplean los usuarios. Una persona puede buscar “ENEMDU”, mientras que el catálogo registra el nombre completo de la encuesta. Resolver estas diferencias requiere expansión de siglas, mejores índices y, cuando sea útil, métodos de búsqueda semántica.

Otro paso importante será ofrecer un endpoint remoto estable. Actualmente, el servidor puede instalarse localmente con Python o Docker, pero ese requisito sigue siendo una barrera para usuarios que solamente quieren conectarlo con su asistente. Un servicio alojado reduciría considerablemente ese costo de entrada.

Las nuevas fuentes deben incorporarse cuando exista una necesidad analítica clara, una aplicación concreta o demanda de usuarios. La cobertura por sí sola no es una buena medida de éxito.

La ambición de largo plazo es sencilla: que una persona pueda comenzar por la pregunta y que el sistema le ayude a encontrar la institución, el dataset y el archivo correspondientes. No debería ser necesario conocer de antemano la estructura completa del Estado ecuatoriano para utilizar sus datos públicos.

## Usar y contribuir

El código de EcuDataMCP está disponible bajo una licencia abierta en GitHub:

[github.com/DweskZ/EcuDataMCP](https://github.com/DweskZ/EcuDataMCP)

El repositorio contiene instrucciones de instalación, documentación de las fuentes, ejemplos de uso, pruebas y el roadmap técnico.

También puedes revisar dos usos concretos de sus fuentes:

[Sismicidad Ecuador](https://danielstats.io/apps/sismos-ecuador/)

[¿Qué pasó con los matrimonios de la pandemia?](https://github.com/elquantificador/matrimonios-divorcios-salas)

Las contribuciones pueden tomar varias formas: reportar una fuente que dejó de funcionar, proponer una nueva institución, mejorar la documentación, añadir pruebas, corregir un parser o desarrollar una nueva integración.

Ecuador ya produce una cantidad importante de información pública. El siguiente desafío es hacerla más fácil de encontrar, entender y utilizar.
