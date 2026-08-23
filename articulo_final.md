---
title: "¿Qué pasó con los matrimonios de la pandemia?"
date: "2026-08-23"
lang: es
slug: "matrimonios-pandemia-ecuador-cinco-anos-despues"
authors:
  - christian-salas
categories:
  - Valores y Comportamiento
tags:
  - matrimonios
  - divorcios
  - Ecuador
  - INEC
  - REMD
description: "Christian Salas sigue durante cinco años 34.990 matrimonios inscritos en Ecuador en 2020 y analiza cuáles aparecen después en el registro de divorcios."
thumbnail: "outputs/graphs/fig_five_year_estimates.png"
images:
  - "outputs/graphs/fig_five_year_estimates.png"
edition: "Julio - Diciembre 2026"
---

*En esta entrega, Christian Salas investiga qué ocurrió durante los cinco años posteriores a la inscripción de 34.990 matrimonios registrados en Ecuador en 2020. El análisis utiliza los registros de matrimonios y divorcios del INEC y el estimador de Kaplan-Meier para identificar cuáles aparecen después asociados con un divorcio.*

# Introducción

Para investigar la situación de los matrimonios y divorcios en el Ecuador, en este artículo presentamos un análisis de supervivencia que sigue durante cinco años a los matrimonios inscritos en 2020.

En pocas palabras, un análisis de supervivencia permite estimar cuánto tiempo transcurre antes de que ocurra un evento. En este caso, el evento es la inscripción de un divorcio que podemos vincular con uno de los matrimonios de la cohorte. Utilizamos las bases de datos del Registro Estadístico de Matrimonios y Divorcios (REMD) publicadas por el Instituto Nacional de Estadística y Censos (INEC) entre 2020 y 2025.

Para realizar el análisis necesitamos la duración del seguimiento y una variable que indique si el divorcio ocurrió o no. Para construirlas, emparejamos la base de matrimonios de 2020 con las bases de divorcios mediante la fecha exacta del matrimonio, el sexo y las fechas de nacimiento de los dos integrantes de la pareja. El enlace se acepta únicamente cuando esa combinación está completa y aparece una sola vez en la cohorte de matrimonios y en los registros de divorcio.

El reloj utiliza fechas administrativas comparables. Comienza en la fecha de inscripción del matrimonio y termina en la fecha de inscripción del divorcio. Cada matrimonio se observa hasta que aparece un divorcio vinculado o hasta que se cumplen exactamente cinco años.

# Resumen descriptivo

Dado que tomamos como base los matrimonios inscritos en 2020, revisemos primero qué ocurre con las edades de los dos contrayentes.

La base original contiene 38.938 matrimonios. Para el gráfico de edades contamos con 34.986 matrimonios elegibles que tienen las dos edades registradas. La mediana de edad es de 30 años para el primer contrayente y de 28 años para el segundo. La mayor concentración corresponde a parejas cuyas edades se encuentran entre los 20 y 30 años.

*Gráfico 1: Edad de los dos contrayentes en los matrimonios inscritos en 2020*

<img src="outputs/graphs/fig_age_hex_2020_cohort.png" alt="Cada punto representa un matrimonio inscrito en 2020 y el color indica dónde se concentran las combinaciones de edades" style="width: 100%; height: auto;">

*Fuente: REMD 2020, INEC. Elaboración propia. Nota: cada punto representa un matrimonio y el color indica cuántos matrimonios aparecen en su cercanía. El gráfico incluye 34.986 matrimonios elegibles con ambas edades registradas.*

# Análisis de supervivencia

Dentro de los cinco años posteriores a la inscripción encontramos 1.714 divorcios vinculados. Los otros 33.276 matrimonios llegan al final del seguimiento sin un divorcio que el procedimiento pueda identificar.

## Estimador de Kaplan-Meier

El estimador de Kaplan-Meier calcula la proporción de matrimonios que permanece sin el evento conforme avanza el tiempo. También incorpora observaciones censuradas. En este análisis, un matrimonio queda censurado cuando llega al quinto año sin un divorcio vinculado.

Todos los gráficos de Kaplan-Meier amplían la escala para que puedas observar diferencias de pocos puntos porcentuales. El eje vertical comienza en 90% o 94%, según la comparación, y termina en 100%.

## El 95,1% llega a cinco años sin un divorcio identificado

En la primera visualización presentamos la estimación de Kaplan-Meier para todos los matrimonios. Al cumplirse el primer año, 99,6% continúa sin un divorcio identificado. La proporción llega a 98,7% al segundo año, 97,6% al tercero, 96,4% al cuarto y 95,1% al quinto.

*Gráfico 2: Supervivencia de Kaplan-Meier para los matrimonios inscritos en 2020*

<img src="outputs/graphs/fig_km_overall.png" alt="Proporción de matrimonios sin un divorcio vinculado durante los cinco años posteriores a la inscripción" style="width: 100%; height: auto;">

*Fuente: REMD 2020-2025, INEC. Elaboración propia. Nota: la curva corresponde a 34.990 matrimonios. El evento es la inscripción de un divorcio vinculado mediante una combinación única de fecha de matrimonio, sexo y fechas de nacimiento.*

En otras palabras, 1.714 matrimonios tienen un divorcio identificado dentro de la ventana de cinco años. El 95,1% restante no aparece con un divorcio vinculado durante ese periodo. Esta cifra describe el resultado del enlace administrativo y no confirma que todas esas parejas continuaron juntas.

## Los matrimonios con hijos reconocidos registran menos divorcios

La siguiente estimación considera como categorías el número de hijos reconocidos al momento de inscribir el matrimonio. Los matrimonios con 0 hijos reconocidos tienen la menor proporción sin un divorcio identificado. La estimación aumenta de manera ordenada con el número de hijos.

*Gráfico 3: Supervivencia según los hijos reconocidos al momento del matrimonio*

<img src="outputs/graphs/fig_km_children.png" alt="Curvas de Kaplan-Meier según el número de hijos reconocidos al inscribir el matrimonio" style="width: 100%; height: auto;">

*Fuente: REMD 2020-2025, INEC. Elaboración propia. Nota: se excluyen los matrimonios sin una categoría válida de hijos reconocidos.*

Al quinto año, 94,0% de los matrimonios con 0 hijos permanece sin un divorcio identificado. La proporción sube a 96,2% con 1 hijo, 97,5% con 2 hijos, 98,4% con 3 hijos y 99,1% con 4 o más hijos.

La prueba de log-rank detecta diferencias entre estas curvas, con un valor p menor a 0,001. Esto confirma que las curvas no son iguales dentro de la cohorte. No demuestra que tener hijos evite un divorcio. Las categorías también pueden diferir en edad, duración previa de la relación, situación económica y otras características familiares.

## Las parejas de distinta nacionalidad registran una proporción similar

En este caso comparamos los matrimonios entre personas de la misma nacionalidad con aquellos formados por personas de distinta nacionalidad. La comparación incluye 34.291 matrimonios en el primer grupo y 660 en el segundo. Excluimos 39 matrimonios con nacionalidad ignorada o incompleta.

*Gráfico 4: Supervivencia según la nacionalidad de la pareja*

<img src="outputs/graphs/fig_km_nationality.png" alt="Curvas de Kaplan-Meier para parejas de la misma nacionalidad y de distinta nacionalidad" style="width: 100%; height: auto;">

*Fuente: REMD 2020-2025, INEC. Elaboración propia.*

A los cinco años, 95,1% de los matrimonios entre personas de la misma nacionalidad permanece sin un divorcio identificado. Entre las parejas de distinta nacionalidad, la estimación es 95,3%. La diferencia es de 0,2 puntos porcentuales.

La prueba de log-rank no encuentra una diferencia entre las curvas, con un valor p de 0,792. En esta cohorte, los registros no muestran una diferencia entre ambos grupos.

## Un divorcio anterior coincide con más divorcios posteriores

Finalmente, comparamos los matrimonios según el estado civil anterior de la pareja. El primer grupo contiene 27.545 matrimonios en los que ambas personas eran solteras. El segundo reúne 6.266 matrimonios en los que al menos una persona ya se había divorciado. Otros 1.179 matrimonios tienen otra condición o información incompleta y quedan fuera de esta comparación.

*Gráfico 5: Supervivencia según el estado civil anterior*

<img src="outputs/graphs/fig_km_prior_status.png" alt="Curvas de Kaplan-Meier para matrimonios entre dos personas solteras y matrimonios con al menos una persona previamente divorciada" style="width: 100%; height: auto;">

*Fuente: REMD 2020-2025, INEC. Elaboración propia.*

Entre las parejas formadas por dos personas solteras, 95,5% llega al quinto año sin un divorcio identificado. La proporción baja a 92,9% cuando al menos una persona ya se había divorciado. La diferencia es de 2,6 puntos porcentuales y la prueba de log-rank presenta un valor p menor a 0,001.

El antecedente de divorcio coincide con una mayor presencia en los registros posteriores. También resume diferencias en edad, experiencia de pareja y trayectoria familiar. Este análisis no permite atribuirle por sí solo una causa al resultado.

# Conclusiones

El estimador de Kaplan-Meier permitió seguir durante cinco años a los matrimonios inscritos en Ecuador en 2020. Entre los principales resultados tenemos:

1. De 34.990 matrimonios analizados, 1.714 tienen un divorcio vinculado dentro de cinco años. La estimación indica que 95,1% llega al final del seguimiento sin un divorcio identificado.

2. Los matrimonios con 0 hijos reconocidos presentan la menor proporción sin un divorcio vinculado. La estimación aumenta desde 94,0% con 0 hijos hasta 99,1% con 4 o más hijos.

3. Los matrimonios entre personas de distinta nacionalidad presentan una proporción similar. La estimación es 95,3%, frente a 95,1% entre personas de la misma nacionalidad.

4. Un divorcio anterior coincide con más divorcios vinculados durante el seguimiento. La proporción sin el evento es 92,9% cuando al menos una persona ya se había divorciado y 95,5% cuando ambas eran solteras.

Las pruebas de log-rank encuentran diferencias entre los grupos de hijos y estado civil anterior, pero no entre los grupos de nacionalidad. Estas comparaciones son descriptivas. No estiman el efecto causal de tener hijos, compartir nacionalidad o haber atravesado un divorcio anterior.

El límite decisivo está en el enlace. Los archivos publicados no ofrecen un identificador común para conectar directamente un matrimonio con su eventual divorcio. La fecha del matrimonio, el sexo y las fechas de nacimiento permiten aproximar esa conexión, pero pueden perder eventos por errores o datos faltantes y también pueden emparejar por coincidencia a personas distintas.

Por lo tanto, el 95,1% debe interpretarse como matrimonios sin un divorcio identificado en los registros durante cinco años. Las separaciones sin trámite legal, los divorcios posteriores y los eventos que no pudieron vincularse permanecen fuera del análisis.

# Notas metodológicas importantes

1. Antes de estimar las curvas, depuramos la cohorte. De los 38.938 matrimonios inscritos en 2020, 1.337 no tienen todos los datos necesarios para el enlace y 2.606 comparten la misma combinación con otro matrimonio. También excluimos cinco matrimonios adicionales cuya combinación se repite entre los registros de divorcio. La cohorte analítica queda en 34.990 matrimonios.

2. La cohorte contiene matrimonios inscritos durante 2020. La fecha inicial es la inscripción del matrimonio y la fecha del evento es la inscripción del divorcio. Ambas fechas representan el mismo tipo de acto administrativo.

3. El enlace utiliza la fecha exacta del matrimonio, el sexo y las fechas de nacimiento de los dos integrantes de la pareja. Solo se aceptan combinaciones completas y únicas en las bases de matrimonios y divorcios.

4. Cada matrimonio tiene una ventana individual de cinco años. Por esta razón, el seguimiento de un matrimonio inscrito en diciembre de 2020 termina en diciembre de 2025.

5. Los divorcios se distribuyen por año de inscripción de la siguiente forma: 22 en 2020, 230 en 2021, 372 en 2022, 367 en 2023, 465 en 2024 y 258 en 2025. El valor de 2025 es menor porque la ventana termina en el aniversario de cada matrimonio, no al cierre del año calendario.

6. La fecha exacta del matrimonio forma parte del enlace. Esto exige que la fecha registrada en la base de divorcios coincida con la fecha de inscripción que aparece en la base de matrimonios de 2020.

7. Las pruebas de log-rank comparan las curvas completas de cada grupo. No usamos estas comparaciones para sostener conclusiones causales.

8. Esta combinación de datos no equivale a un identificador administrativo común. La regla de unicidad reduce la ambigüedad, pero no elimina todos los errores de enlace.

# Referencias

- Clark, T., Bradburn, M., Love, S. et al. (2003). “Survival Analysis Part I: Basic concepts and first analyses”. *British Journal of Cancer*, 89, 232-238. <https://doi.org/10.1038/sj.bjc.6601118>

- Bewick, V., Cheek, L. y Ball, J. (2004). “Statistics review 12: survival analysis”. *Critical Care*, 8(5), 389-394. <https://doi.org/10.1186/cc2955>

- Gutiérrez Burbano, Álvaro Marcelo (2017). *Análisis de supervivencia de matrimonios del Ecuador en base a los datos publicados por el INEC desde 1997 hasta 2015*. Trabajo de Fin de Máster. <https://eprints.ucm.es/id/eprint/43956/>

- Instituto Nacional de Estadística y Censos (2020). “Registro Estadístico de Matrimonios y Divorcios 2020”. [Base de datos](https://anda.inec.gob.ec/anda5/index.php/catalog/892).

- Instituto Nacional de Estadística y Censos (2021). “Registro Estadístico de Matrimonios y Divorcios 2021”. [Base de datos](https://anda.inec.gob.ec/anda5/index.php/catalog/923).

- Instituto Nacional de Estadística y Censos (2022). “Registro Estadístico de Matrimonios y Divorcios 2022”. [Base de datos](https://anda.inec.gob.ec/anda5/index.php/catalog/972).

- Instituto Nacional de Estadística y Censos (2023). “Registro Estadístico de Matrimonios y Divorcios 2023”. [Base de datos](https://anda.inec.gob.ec/anda5/index.php/catalog/1038).

- Instituto Nacional de Estadística y Censos (2024). “Registro Estadístico de Matrimonios y Divorcios 2024”. [Base de datos](https://anda.inec.gob.ec/anda5/index.php/catalog/1134).

- Instituto Nacional de Estadística y Censos (2025). “Registro Estadístico de Matrimonios y Divorcios 2025”. [Base de datos](https://anda.inec.gob.ec/anda5/index.php/catalog/1315).

*Este artículo utiliza los registros REMD del INEC para matrimonios inscritos en 2020 y divorcios registrados entre 2020 y 2025. El código, las tablas y los gráficos utilizados en el análisis están disponibles en este repositorio.*

*Edición Julio-Diciembre 2026 | ISSN 2953-6456*
