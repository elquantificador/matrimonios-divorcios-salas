---
title: "Cómo EcuDataMCP ayudó a reconstruir los registros de matrimonios y divorcios"
date: "2026-08-23"
lang: es
slug: "nota-metodologica-ecudatamcp-matrimonios-divorcios"
authors:
  - daniel-sanchez
categories:
  - Metodología
tags:
  - EcuDataMCP
  - INEC
  - REMD
  - datos abiertos
  - reproducibilidad
description: "Nota metodológica suplementaria sobre el uso de EcuDataMCP para localizar, documentar y preparar los registros REMD que sostienen el análisis de matrimonios de la pandemia."
thumbnail: "outputs/graphs/fig_records_2015_2025.png"
images:
  - "outputs/graphs/fig_records_2015_2025.png"
edition: "Julio - Diciembre 2026"
related_article: "articulo_final.md"
---

*Nota metodológica suplementaria de [¿Qué pasó con los matrimonios de la pandemia?](articulo_final.md).*

# EcuDataMCP ubicó los archivos; el análisis hizo el resto

El artículo sobre los matrimonios inscritos en 2020 no parte de una sola base. Para reconstruir la serie de matrimonios y divorcios de 2015 a 2025 y seguir la cohorte de la pandemia durante cinco años, reunimos 22 archivos del Registro Estadístico de Matrimonios y Divorcios (REMD) del INEC: un archivo de matrimonios y otro de divorcios por cada año.

Encontrarlos no fue un paso trivial. Las ediciones están repartidas entre catálogos y archivos con nombres, formatos y mecanismos de descarga distintos. EcuDataMCP redujo esa búsqueda inicial. El servidor permitió localizar las operaciones estadísticas del INEC, revisar sus metadatos y recuperar los enlaces directos cuando el catálogo los ofrecía. Después comenzó el trabajo que ninguna búsqueda automática resuelve: descargar, leer, armonizar y enlazar los registros.

Esta nota separa esas dos partes del flujo. EcuDataMCP ayudó a encontrar y documentar las fuentes. El repositorio del artículo hizo el análisis.

# La pregunta llevó a 22 archivos públicos

La pregunta central era concreta: ¿cuántos matrimonios inscritos en Ecuador durante 2020 registraron un divorcio antes de cumplir cinco años?

Responderla exigía dos cosas distintas. Primero, los registros de matrimonios para identificar las cohortes que iban a seguirse. Segundo, los registros de divorcios para buscar eventos posteriores. El Gráfico 1 del artículo también compara los volúmenes anuales, por lo que utiliza ambas series completas entre 2015 y 2025.

El archivo no es un detalle administrativo. Un matrimonio inscrito en diciembre de 2020 solo puede observarse hasta diciembre de 2025. Por eso, 2025 completa la ventana de seguimiento de la cohorte de la pandemia. Las cohortes de 2015 a 2019 sirven como comparación porque también tienen cinco años completos de observación dentro de los archivos publicados.

# EcuDataMCP resolvió la búsqueda inicial

El punto de entrada fue el catálogo ANDA del INEC. EcuDataMCP expone tres herramientas que ordenan ese recorrido:

| Paso | Herramienta | Resultado |
|---|---|---|
| Localizar la operación estadística | `search_anda` | Encuestas, censos y registros que coinciden con la búsqueda, junto con su identificador y enlace oficial. |
| Revisar la edición correcta | `get_anda_survey_info` | Cobertura, periodo, entidad responsable, metadatos y condiciones de acceso. |
| Recuperar archivos disponibles | `download_anda_microdata` | Enlaces directos de los microdatos cuando ANDA los publica. |

Estas herramientas no sustituyen la fuente. Llevan al catálogo y a los archivos oficiales, que siguen siendo la referencia para verificar qué año se está usando, qué contiene cada archivo y bajo qué condiciones se publica.

En este caso, el resultado fue un inventario reproducible: año, operación, identificador de catálogo, nombre esperado del archivo, enlace de descarga y forma de acceso. Ese inventario vive en [el script de descarga](code/cleaning/01_download_raw_data.R), no en una conversación ni en una lista manual de enlaces.

# 2024 mostró el límite de la automatización

La mayoría de las ediciones del REMD se descarga directamente desde ANDA. La edición de 2024 fue distinta: los archivos de matrimonios y divorcios están servidos por BIINEC mediante una sesión interactiva. No existe un enlace directo estable que el script pueda usar sin esa sesión.

La excepción quedó escrita en el flujo de descarga. Cuando faltan esos archivos, el script se detiene y señala el catálogo correspondiente; no finge que la descarga fue automática. Una vez obtenidos desde BIINEC, los archivos se guardan en `data/raw/source_archives/` con los nombres que espera el proceso de extracción.

Esa diferencia importa porque un enlace visible en un catálogo no garantiza un archivo reutilizable por código. El MCP puede encontrar el catálogo y describir el recurso. El acceso efectivo depende todavía de cómo la institución publica cada edición.

# Después de la descarga empezó el análisis

El MCP no descargó los archivos de 2024, no definió la cohorte y no decidió qué divorcio correspondía a qué matrimonio. Esas decisiones están en el código del artículo.

Primero, el proceso en R extrae los archivos SPSS y estandariza los campos que cambian de nombre o formato entre años. Después construye una clave para enlazar cada matrimonio con un posible divorcio: la fecha exacta del matrimonio, el sexo y las fechas de nacimiento de las dos personas, sin depender del orden en que aparecen en el registro.

Solo se aceptan combinaciones completas y únicas. La regla evita que una coincidencia ambigua se cuente como divorcio, aunque también puede perder un caso real cuando hay un dato faltante o un error de digitación. Sobre esa cohorte depurada se estiman las curvas y la comparación histórica.

El resultado final no es un conteo descargado del catálogo. Es un análisis reproducible de 34.990 matrimonios inscritos en 2020, de los cuales 1.714 registran un divorcio durante los cinco años siguientes. La proporción es 4,9%. El artículo principal explica qué significa esa cifra y cuáles son sus límites; esta nota explica cómo se llegó a los archivos que la hacen posible.

# El acceso a los datos es el comienzo del trabajo

EcuDataMCP ahorra tiempo en la parte más repetitiva de una investigación: encontrar la institución correcta, ubicar una operación estadística y saber qué archivos existen. También permite dejar un rastro claro de la fuente en lugar de depender de una pestaña perdida o de una descarga hecha manualmente meses atrás.

Pero una fuente encontrada no es todavía una variable lista para analizar. Hay que comprobar el contenido real del archivo, distinguir registros anuales de series acumuladas, leer las definiciones y decidir cómo tratar los errores, los valores faltantes y las diferencias entre ediciones. En el REMD, además, hubo que construir una regla de enlace porque los archivos no publican un identificador común de pareja.

La lección del caso es concreta: una buena infraestructura de búsqueda acelera la investigación, pero no reemplaza el criterio metodológico. EcuDataMCP hizo más fácil llegar a los registros. El análisis siguió dependiendo de decisiones que deben quedar visibles y que otra persona pueda revisar.

# Cómo reproducir el flujo

1. Instala o ejecuta [EcuDataMCP](https://github.com/DweskZ/EcuDataMCP) para explorar el catálogo ANDA y documentar las fuentes oficiales.
2. Revisa [el inventario de descargas](code/cleaning/01_download_raw_data.R). El script descarga y extrae los archivos con acceso directo.
3. Obtén manualmente los dos archivos de 2024 desde BIINEC y guárdalos en `data/raw/source_archives/` con los nombres indicados en el script.
4. Ejecuta [MASTER.R](MASTER.R). El proceso verifica los insumos, construye la cohorte, exporta tablas y figuras y deja la información de la sesión de R utilizada.
5. Lee [el artículo principal](articulo_final.md) junto con [la documentación del enlace](documentation/dictionaries/remd_linkage_fields_2020_2025.md). El primero interpreta los resultados; la segunda detalla los campos administrativos usados para conectar los registros.

*Esta nota se elaboró con la versión 0.6.1 de EcuDataMCP y con el flujo de código publicado en este repositorio. Los archivos crudos del REMD no se incluyen en Git; el repositorio documenta su origen oficial y la forma de reconstruir los resultados.*
