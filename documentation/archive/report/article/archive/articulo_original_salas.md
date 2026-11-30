---
title: "Matrimonios y divorcios en Ecuador: un análisis de supervivencia"
author: "Christian Javier Salas Marquez"
date: "2022"
---

> Versión de lectura del archivo `Draft_Articulo3_LIDE_REMD_original.Rmd`. Conserva el texto narrativo y los resultados del original de Salas, pero retira el código R para que el artículo sea fácil de leer y editar. Los gráficos originales se generan desde el Rmd fuente. Esta versión corresponde al análisis de los matrimonios de 2014 y no contiene la actualización de 2020-2025.

## Introducción

Para investigar la situación de los matrimonios y divorcios en el Ecuador, en este artículo se presenta un análisis de supervivencia considerando como tiempo de estudio el periodo de tiempo entre 2014 y 2019, es decir, tomando como punto de inicio los matrimonios que comenzaron en 2014. En pocas palabras, un análisis de supervivencia permite estimar la probabilidad de que sobreviva un evento, en este caso un matrimonio. Para lograr ejecutar este análisis, utilizamos las bases de datos de matrimonios y divorcios del 2014 al 2019 proporcionadas por el Instituto Nacional de Estadística y Censos INEC.

Para realizar un análisis de supervivencia en este contexto, es necesario disponer de la duración del matrimonio y una variable que indique si el divorcio ocurrió o no. Para lograrlo, construimos un identificador de código único para cada matrimonio, para posteriormente emparejar la base de datos de matrimonios del 2014 con los matrimonios que acabaron en divorcio que están presentes en las bases de datos de divorcios del 2014 al 2019. El identificador está basado en la fecha de matrimonio, la fecha de nacimiento del esposo y la fecha de nacimiento de la esposa.

Para ejecutar este análisis de supervivencia, consideramos la base de datos de matrimonios del 2014 junto a las bases de datos de divorcios de los años 2014, 2015, 2016, 2017, 2018 y 2019. Por otro lado, es importante definir que el *estimador de Kaplan Meier* es un modelo estadístico utilizado para estimar la probabilidad de supervivencia en el tiempo.

## Resumen descriptivo

Dado que tomamos como base los matrimonios del año 2014, revisemos qué ocurre con las edades del novio y de la novia en ese año.

> **Gráfico original 1. Edad del novio y edad de la novia de los matrimonios del 2014 en Ecuador.** Se genera en el Rmd fuente con un diagrama de densidad de puntos. Fuente: Base de datos de Matrimonios 2014, INEC.

Este gráfico muestra un diagrama de dispersión junto a un código de color que indica cuántos matrimonios ocurrieron en la cercanía de cada punto. Este tipo de diagrama es necesario dado que la base de datos de matrimonios del 2014 tiene 60315 matrimonios. Es decir, en este gráfico tenemos 60315 puntos. Cada punto es coloreado por el número de puntos vecinos. De esta forma, nos damos cuenta que la mayoría de matrimonios fueron de parejas cuyas edades estaban entre los 20 y 30 años.

## Análisis de supervivencia

### Estimador de Kaplan Meier

Para fines de visualización, todas las escalas comienzan de tal forma que permitan observar a detalle los valores estimados (usualmente de 90% a 100%). En realidad, la escala que debería utilizarse es de 0% a 100%, pero esto no permitiría observar las estimaciones en este caso y bajo el tiempo de estudio de este análisis.

> **Gráfico original 2. Gráfica de supervivencia de Kaplan-Meier para los matrimonios.** Fuente: Bases de datos de Matrimonios y Divorcios de 2014 a 2019, INEC.

En esta primera visualización, se presenta el gráfico de Kaplan Meier para todos los matrimonios. La gráfica de Kaplan Meier se interpreta de la siguiente forma: En el año 2014, el 99.8% de los matrimonios continúan. Para el 2015, el 99.2% de los matrimonios sobrevivieron. Para el 2016, sobrevive el 97.7% de los matrimonios. Para el 2017, el 96.3% de los matrimonios continúan. Para el 2018, el 94.9% de los matrimonios sobreviven. Finalmente, para el año 2019, el 94.4% de los matrimonios sobreviven. En otras palabras, el 94.9% de los matrimonios de 4 años sobrevive. Cabe recalcar que la duración 0 es para los parejas que se casaron en 2014 y se divorciaron en ese mismo año.

> **Gráfico original 3. Gráfica de supervivencia de Kaplan-Meier según hijos reconocidos.** Fuente: Bases de datos de Matrimonios y Divorcios de 2014 a 2019, INEC.

La gráfica mostrada anteriormente corresponde a la estimación de Kaplan Meier considerando los hijos reconocidos del matrimonio (al momento del registro) como categorías. Con esta estimación, podemos observar que los matrimonios que tuvieron 0 hijos reconocidos al casarse, fueron los que menor probabilidad de supervivencia tuvieron. Además, podemos ver la tendencia de que entre más hijos tenía la pareja, menos probable era que se divorcien. En otras palabras, los matrimonios con al menos 1 hijo reconocido o más, sobrevivieron por más tiempo que los matrimonios con 0 hijos reconocidos. Por ejemplo, el 97.6% de los matrimonios de 5 años con 2 hijos reconocidos al momento del matrimonio sobreviven; el 95% de los matrimonios de 5 años con 1 hijo reconocido sobreviven; y el 93.6% de los matrimonios de 5 años con 0 hijos al momento del matrimonio sobreviven.

> **Gráfico original 4. Gráfica de supervivencia de Kaplan-Meier según nacionalidad de la pareja.** Fuente: Bases de datos de Matrimonios y Divorcios de 2014 a 2019, INEC.

En este caso, podemos ver que los matrimonios de diferentes nacionalidades tienen menos probabilidad de supervivencia en todos los años analizados. A partir del año 1, la diferencia en la probabilidad de supervivencia es más marcada y va aumentando progresivamente. En particular, el 94.5% de los matrimonios de 5 años con contrayentes que tienen la misma nacionalidad sobreviven, y el 92.3% de matrimonios de 5 años con contrayentes de diferentes nacionalidades sobreviven.

Por otro lado, cabe resaltar que dentro de los matrimonios en el año 2014, 1163 fueron matrimonios de parejas con diferentes nacionalidades y 59152 matrimonios fueron con parejas de misma nacionalidad.

> **Gráfico original 5. Gráficas de supervivencia de Kaplan-Meier según el estado civil anterior del novio y de la novia.** Fuente: Bases de datos de Matrimonios y Divorcios de 2014 a 2019, INEC.

Finalmente, en esta última visualización, se comparan las gráficas de Kaplan Meier de los matrimonios considerando por grupos de *Estado Civil Anterior del Novio* y *Estado civil anterior de la novia*. Podemos observar que tanto para las estimaciones de Kaplan Meier para el estado civil anterior del novio como para el estado civil anterior de la novia, se tiene que los matrimonos que menos sobrevivieron fueron los que el novio ya era divorciado y la novia ya era divorciada.

Para el primer gráfico, el 94.8% de matrimonios de 5 años en donde el estado civil anterior del novio fue de *Soltero* sobreviven, mientras que el 91.6% de los matrimonios de 5 años en donde el estado civil anterior del novio fue de *Divorciado* sobreviven. Análogamente, para el segundo gráfico, el 94.7% de los matrimonios de 5 años en donde el estado civil anterior de la novia fue de *Soltera* sobreviven, mientras que el 90.9% de los matrimonios de 5 años en donde el estado civil anterior de la novia fue de *Divorciada* sobreviven.

## Conclusiones

En conclusión, el modelo de Kaplan Meier permitió estimar la probabilidad de supervivencia en el tiempo de los matrimonios considerando como intervalo de tiempo los años transcurridos desde 2014 a 2019. Cabe recalcar que, para poder hacer inferencia sobre las probabilidades de supervivencia, es necesario utilizar una prueba de hipótesis de Log-rank u otros modelos estadísticos como la regresión de Cox. La prueba de Log-rank compara las probabilidades de supervivencia entre dos grupos. Es importante especificar que para hacer generalizaciones para toda la población, sería necesario ejecutar pruebas de hipótesis y hacer un ajuste con los modelos mencionados.

Entre los principales resultados obtenidos tenemos:

- Los matrimonios con 0 hijos reconocidos al momento de casarse, fueron los que menor probabilidad de supervivencia tuvieron. Además, existe una tendencia de que mientras más hijos tenía la pareja de esposos, mayor era la probabilidad de supervivencia. En otras palabras, los matrimonios con al menos 1 hijo reconocido o más, sobrevivieron por más tiempo que los matrimonios con 0 hijos reconocidos.

- Los matrimonios de esposos de diferentes nacionalidades tienen menor probabilidad de supervivencia en todos los años analizados comparado con los matrimonios de esposos de misma nacionalidad. Sin embargo, para verificar si la diferencia es significativa o no, es necesario realizar pruebas de hipótesis.

- Los matrimonos en donde el estado civil anterior del novio y de la novia eran de *Divorciado* y *Divorciada*, respectivamente, fueron los que menos sobrevivieron, comparado con los matrimonios en donde el estado civil anterior del novio y de la novia eran de *Soltero* y *Soltera*, respectivamente.

Para más información y para obtener resultados de una prueba de hipótesis de Log-rank, puedes revisar el código en nuestro repositorio de [GitHub](https://github.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/blob/main/Articulo3_LIDE/Draft_Articulo3_LIDE_REMD.Rmd).

## Notas metodológicas importantes

1. Para construir el identificador o código único para emparejar los matrimonios con los divorcios, se utilizó la fecha del matrimonio, fecha de nacimiento del contrayente y fecha de nacimiento de la contrayente (en la base de datos de matrimonios del 2014). Para crear el identificador en las bases de datos de divorcio de 2014 a 2019, se utilizaron las variables de la fecha del matrimonio, fecha de nacimiento del divorciado y fecha de nacimiento de la divorciada.

2. No se consideró el año 2020 dado que, debido a la pandemia, los matrimonios y divorcios disminuyeron drásticamente en comparación con años anteriores.

3. Existieron divorcios que no fueron emparejados dado que no existían en la base de matrimonios del 2014 (a pesar de que los divorcios fueron filtrados considerando que el año de matrimonio sea 2014). Además, no se garantiza un emparejamiento total dado que las variables para crear el código único de matrimonio utilizadas (fechas de nacimiento) podrían estar sujetas a errores de tipeo o presentar datos faltantes en algunos casos.

4. Para fines de visualización, todas las escalas de los gráficos de Kaplan Meier comienzan de tal forma que permitan observar a detalle los valores estimados (usualmente de 90% a 100%). En realidad, la escala que debería utilizarse es de 0% a 100%. Pero en este caso, si se utilizara la escala de 0% a 100%, esto no permitiría observar las estimaciones con claridad.

5. Para poder hacer inferencia sobre las probabilidades de supervivencia, es necesario utilizar pruebas de hipótesis, tales como la prueba de Log-rank y otros modelos estadísticos utilizados en el análisis de supervivencia, tales como la regresión de Cox.

## Referencias

- Clark, T., Bradburn, M., Love, S. et al. Survival Analysis Part I: Basic concepts and first analyses. *Br J Cancer* 89, 232-238 (2003). <https://doi.org/10.1038/sj.bjc.6601118>

- Bewick, V., Cheek, L., & Ball, J. (2004). Statistics review 12: survival analysis. *Critical Care (London, England)*, 8(5), 389-394. <https://doi.org/10.1186/cc2955>

- Gutiérrez Burbano, Álvaro Marcelo (2017). *Análisis de supervivencia de matrimonios del Ecuador en base a los datos publicados por el INEC desde 1997 hasta 2015*. [Trabajo Fin de Máster]. <https://eprints.ucm.es/id/eprint/43956/>

- Instituto Nacional de Estadística y Censos INEC. (2014). “Estadística de Matrimonios y Divorcios 2014” [Base de datos]. <https://www.ecuadorencifras.gob.ec//estadistica-de-matrimonios-y-divorcios-2014/>

- Instituto Nacional de Estadística y Censos INEC. (2015). “Estadística de Matrimonios y Divorcios 2015” [Base de datos]. <https://www.ecuadorencifras.gob.ec/matrimonios-y-divorcios-2015/>

- Instituto Nacional de Estadística y Censos INEC. (2016). “Estadística de Matrimonios y Divorcios 2016” [Base de datos]. <https://www.ecuadorencifras.gob.ec/estadistica-de-matrimonios-y-divorcios-2016/>

- Instituto Nacional de Estadística y Censos INEC. (2017). “Estadística de Matrimonios y Divorcios 2017” [Base de datos]. <https://www.ecuadorencifras.gob.ec/estadistica-de-matrimonios-y-divorcios-2017/>

- Instituto Nacional de Estadística y Censos INEC. (2018). “Registro Estadístico de Matrimonios y Divorcios 2018” [Base de datos]. <https://www.ecuadorencifras.gob.ec/matrimonios-y-divorcios-2018/>

- Instituto Nacional de Estadística y Censos INEC. (2019). “Registro Estadístico de Matrimonios y Divorcios 2019” [Base de datos]. <https://www.ecuadorencifras.gob.ec/matrimonios-y-divorcios-2019/>

- Instituto Nacional de Estadística y Censos INEC. (2020a). “Registro Estadístico de Matrimonios y Divorcios 2020” [Base de datos]. <https://www.ecuadorencifras.gob.ec/matrimonios-y-divorcios-2020/>

- Instituto Nacional de Estadística y Censos INEC. (2020b). *Boletín Técnico N.° 01-2020-REMD. Registro Estadístico de Matrimonios y Divorcios, 2019*. Ecuador. <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Poblacion_y_Demografia/Matrimonios_Divorcios/2019/Boletin_tecnico_MYD_2019.pdf>
