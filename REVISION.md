# Revisión del borrador REMD

## Veredicto

El artículo requiere una revisión importante antes de publicarse. La pregunta es
pertinente y el uso de una cohorte matrimonial durante cinco años puede producir
un artículo valioso. Sin embargo, la construcción del identificador y el tratamiento
de los enlaces fallidos pueden alterar la estimación central.

Esta revisión aplica la skill `el-quanti-voice`. La referencia editorial principal
es el artículo de ENIGHUR de 2026. Los textos escritos por integrantes del grupo
`quantificador` tienen mayor peso que los textos de `trainees`.

## Hallazgos críticos

### 1. El enlace usa dos fechas con significados diferentes

La llave de la cohorte de matrimonios se construye con `fecha_insc`, la fecha de
inscripción. Las llaves de divorcios usan `fecha_mat`, la fecha de celebración del
matrimonio. Esto aparece, por ejemplo, en las líneas 210 y 281 del archivo original.

La metodología del INEC define ambas variables por separado. El texto, en cambio,
afirma que se utiliza la misma fecha en los dos registros. Antes de interpretar las
curvas se debe:

1. identificar la fecha comparable disponible en cada año;
2. reconstruir la llave con campos equivalentes;
3. documentar cualquier cambio de nombres o definiciones entre años;
4. volver a calcular todas las tasas de enlace y resultados.

Fuente: [Metodología del Registro Estadístico de Matrimonios y Divorcios 2018](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Poblacion_y_Demografia/Matrimonios_Divorcios/2018/Metodologia_MYD_2018.pdf).

### 2. Un divorcio no enlazado puede tratarse como censura

En la línea 351 todos los matrimonios reciben inicialmente
`evento_divorcio = 0`. El valor cambia a uno únicamente cuando la llave aparece en
los registros de divorcios.

Los conteos anotados en el propio borrador muestran 3.349 enlaces frente a 4.149
divorcios que reportan 2014 como año de matrimonio, una correspondencia aproximada
de 80,7%. No todos los 800 registros restantes pertenecen necesariamente a la
cohorte, pero se debe caracterizarlos. Cuando un divorcio real de la cohorte falla
el enlace, el modelo lo cuenta como un matrimonio sin divorcio observado y puede
sobreestimar la permanencia.

La corrección requiere una tabla de flujo con:

- matrimonios originales de 2014;
- exclusiones por campos faltantes o inválidos;
- llaves únicas y duplicadas;
- divorcios candidatos por año;
- enlaces únicos, múltiples y fallidos;
- cohorte analítica final.

### 3. La llave compuesta no identifica siempre un matrimonio único

El análisis encuentra 35 identificadores duplicados. En la línea 668 se reconoce
un caso donde dos matrimonios diferentes comparten la llave y ambos conservan
`evento_divorcio = 1`. La regla basada en `%in%` asigna el evento a todas las filas
que comparten el identificador.

Se deben resolver o excluir estas colisiones. Después hay que comparar el resultado
principal con y sin esos casos para mostrar su efecto.

### 4. La conclusión confunde estimación, comparación y generalización

La línea 1009 indica que log-rank o Cox son necesarios para hacer inferencia o
generalizaciones. Conviene distinguir sus funciones:

- Kaplan-Meier estima la proporción que permanece sin el evento y puede incluir
  intervalos de confianza;
- log-rank compara las curvas completas entre grupos;
- Cox estima asociaciones, incluidas comparaciones ajustadas;
- la generalización depende de la población cubierta, la calidad del registro, el
  enlace y los datos faltantes.

Los análisis por hijos, nacionalidad y estado civil previo son comparaciones sin
ajuste. Deben presentarse como asociaciones descriptivas y no como efectos.

## Hallazgos metodológicos importantes

### Definición del evento

El resultado observable es la ausencia de un **divorcio registrado y enlazado**.
Los datos no identifican separaciones, migración, muerte ni todos los motivos por
los que una convivencia puede terminar. El texto debe usar expresiones como
`continuó sin un divorcio registrado` y definir la población y el periodo.

### Escala temporal

La duración representa años transcurridos desde el matrimonio. En la línea 743 se
interpreta la curva como años calendario. Debe decir `al cumplir un año`, `al
cumplir dos años` y así sucesivamente.

Asignar una duración de cinco años a los matrimonios sin evento es válido únicamente
si se documenta la censura administrativa al quinto aniversario y si todos los
miembros de la cohorte tuvieron la misma oportunidad de seguimiento.

### Incertidumbre y presentación gráfica

Las figuras omiten los intervalos de confianza y usan un eje vertical reducido,
aproximadamente entre 94% y 100%. Esa escala amplía visualmente diferencias pequeñas.
Se recomienda incluir:

- intervalos de confianza;
- número de matrimonios en riesgo en cada periodo;
- tamaño de cada grupo;
- una nota explícita sobre la escala;
- magnitudes absolutas y diferencias en puntos porcentuales.

### Códigos faltantes

Los códigos de `sin información`, como el valor 9 en nacionalidad y el 999 en edad,
deben convertirse en datos faltantes antes de construir categorías. De otro modo,
una pareja puede clasificarse erróneamente como de nacionalidad igual o diferente.

### Comparaciones entre grupos

La presencia de hijos, la nacionalidad y el estado civil previo están relacionadas
con otras características, entre ellas edad, duración previa de la relación y
territorio. Las curvas sin ajuste sirven para describir diferencias. Si el artículo
quiere interpretar asociaciones netas, debe definir un modelo de Cox, justificar
sus controles y comprobar el supuesto de riesgos proporcionales.

## Hallazgos editoriales de la skill `el-quanti-voice`

### Título y apertura

`Artículo 3. REMD.` no comunica la pregunta ni el hallazgo. Un título provisional,
que sigue siendo válido mientras se revisan los resultados, es:

> ¿Qué matrimonios llegan a los cinco años sin un divorcio registrado?

La apertura debe presentar durante los primeros párrafos:

- la pregunta pública;
- la cohorte de matrimonios registrados en 2014;
- el seguimiento hasta 2019;
- la fuente administrativa del INEC;
- la definición precisa del evento;
- el principal límite del enlace.

### Estructura por hallazgos

Los encabezados actuales, como `Introducción`, `Resumen descriptivo`, `Análisis de
supervivencia` y `Conclusiones`, tienen forma de informe académico. Después de
validar los cálculos, se propone esta estructura:

1. `Seguimos durante cinco años los matrimonios registrados en 2014`
2. `[Hallazgo validado sobre la permanencia al quinto aniversario]`
3. `Las diferencias asociadas con hijos, nacionalidad y estado civil previo`
4. `Qué pueden decir estos registros`
5. `Qué todavía no permiten concluir`
6. `¿Y ahora qué?`

### Voz y explicación

Se deben reemplazar repeticiones de `podemos observar`, `cabe recalcar` y
`en conclusión` por afirmaciones directas. Cada figura necesita una introducción
que diga qué pregunta responde y un párrafo posterior que seleccione uno a tres
resultados relevantes.

Los términos técnicos deben explicarse al aparecer. Por ejemplo:

> El estimador de Kaplan-Meier calcula qué proporción de la cohorte continúa sin
> un divorcio registrado a medida que transcurren los años desde el matrimonio.

### Frontmatter y publicación

Antes de mover una versión corregida a `content/post/` hacen falta, como mínimo:

- título y fecha editorial;
- `authors: [christian-salas]`;
- categoría coherente con la taxonomía vigente;
- descripción, slug y etiquetas;
- miniatura local válida;
- bibliografía y CSL;
- nota final con datos, código y alcance de la reproducción.

## Detalles menores

- Escribir `Kaplan-Meier` con guion.
- Usar coma decimal en porcentajes en español.
- Corregir erratas como `matrimonos` y concordancias como `los parejas`.
- Reducir bloques de código inactivos y comentarios de exploración.
- Eliminar la descarga de bases de matrimonios que no participan en la cohorte.
- Evitar instalar paquetes durante la ejecución del artículo.

## Orden recomendado de corrección

1. Auditar definiciones y nombres de variables para cada año.
2. Reconstruir y validar el enlace.
3. Generar el flujo de casos y las pruebas de sensibilidad.
4. Volver a estimar curvas, intervalos y comparaciones.
5. Decidir qué resultados están suficientemente respaldados.
6. Reescribir el artículo con la voz editorial de El Quantificador.
7. Completar metadatos, referencias, miniatura y nota reproducible.

