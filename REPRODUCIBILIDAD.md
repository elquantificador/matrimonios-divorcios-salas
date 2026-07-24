# Plan de reproducibilidad para el artículo REMD

## Punto de referencia: el proyecto ENIGHUR

El artículo de ENIGHUR ofrece varias prácticas útiles para este análisis:

- separa `data/`, `scripts/`, `output/` y `report/`;
- numera los scripts según el orden de ejecución;
- concentra funciones compartidas en `scripts/utils.R`;
- centraliza la carga y validación de paquetes en `scripts/packages.R`;
- incluye `scripts/check.R` para comprobar rutas y dependencias;
- documenta insumos, rutas, comandos y salidas en el README;
- falla con mensajes explícitos cuando falta un dato o una figura;
- guarda figuras y tablas fuera del documento narrativo;
- incluye fuente y nota en cada gráfico;
- usa `references.bib`, CSL y metadatos editoriales;
- enlaza el artículo publicado con el repositorio de código.

El repositorio ENIGHUR todavía depende de paquetes instalados manualmente y no
muestra un archivo `renv.lock`. Para que el proyecto REMD sea reproducible en otra
computadora, conviene añadir control explícito de versiones y un comando único de
ejecución.

Referencia: [repositorio ENIGHUR](https://github.com/dsanchezp18/enighur-quantificador/).

## Estructura propuesta

```text
remd-matrimonios-divorcios/
├── README.md
├── remd-matrimonios-divorcios.Rproj
├── renv.lock
├── .gitignore
├── config/
│   └── data_sources.csv
├── data/
│   ├── raw/
│   ├── intermediate/
│   └── README.md
├── scripts/
│   ├── 00_check.R
│   ├── 01_download_data.R
│   ├── 02_clean_marriages_2014.R
│   ├── 03_clean_divorces_2014_2019.R
│   ├── 04_link_records.R
│   ├── 05_validate_linkage.R
│   ├── 06_survival_analysis.R
│   ├── 07_figures_tables.R
│   ├── packages.R
│   └── utils.R
├── output/
│   ├── figures/
│   ├── tables/
│   └── diagnostics/
├── report/
│   ├── article.qmd
│   ├── references.bib
│   └── images/
└── run_all.R
```

## Requisitos mínimos

### 1. Datos rastreables

`config/data_sources.csv` debe registrar para cada archivo:

- institución y nombre del conjunto;
- año;
- URL oficial o instrucción de acceso;
- nombre esperado;
- fecha de descarga;
- tamaño y hash SHA-256;
- licencia o restricción de redistribución.

Si el INEC permite descarga automática, `01_download_data.R` debe obtener los
archivos y comprobar sus hashes. Si los datos no pueden redistribuirse, el README
debe explicar exactamente dónde descargarlos y en qué ruta colocarlos.

No conviene depender de enlaces `github.com/.../blob/...?...raw=true`. Se deben usar
fuentes oficiales o URLs de descarga estables. Los archivos brutos permanecen sin
modificaciones dentro de `data/raw/`.

### 2. Entorno de R congelado

El proyecto debe usar `renv`:

```r
renv::init()
renv::snapshot()
```

El archivo `renv.lock` se versiona. Los scripts cargan paquetes y fallan con un
mensaje claro si falta alguno. No deben ejecutar `install.packages()` durante el
análisis o el render.

También se debe documentar:

- versión de R;
- versión de Quarto o R Markdown;
- sistema operativo probado;
- codificación de texto;
- zona horaria cuando afecte fechas.

### 3. Una sola entrada de ejecución

`run_all.R` debe ejecutar los scripts en orden desde la raíz del proyecto. Una
reproducción limpia debería requerir únicamente:

```text
Rscript -e "renv::restore()"
Rscript run_all.R
quarto render report/article.qmd
```

Cada script debe leer insumos declarados y escribir salidas declaradas. Ningún
resultado final debe depender de objetos dejados en el entorno global por una
sesión interactiva anterior.

### 4. Validación específica del enlace

`05_validate_linkage.R` es indispensable para este artículo. Debe producir una tabla
por año con:

- divorcios candidatos;
- enlaces únicos;
- enlaces múltiples;
- registros sin enlace;
- porcentaje enlazado;
- motivos de exclusión;
- distribución de campos faltantes.

También debe detener la ejecución cuando falle cualquiera de estas condiciones:

- las variables usadas en ambos lados no tienen la misma definición;
- una llave que se declara única aparece repetida;
- un divorcio se asigna a más de un matrimonio;
- la duración es negativa o supera el periodo de seguimiento;
- cambia inesperadamente el número de filas;
- el estado del evento no coincide con la tabla de enlaces.

### 5. Análisis de sensibilidad

Las salidas reproducibles deben comparar al menos:

1. estimación principal con enlaces únicos;
2. estimación excluyendo llaves con campos faltantes;
3. estimación excluyendo colisiones;
4. resultados bajo alternativas justificadas para la variable de fecha;
5. límites plausibles para eventos que podrían haberse perdido por falta de enlace.

Esto permite saber si la cifra a cinco años depende de una decisión particular de
limpieza o emparejamiento.

### 6. Resultados generados por código

Las cifras citadas en el artículo deben provenir de tablas generadas en
`output/tables/`. Los gráficos deben generarse en `output/figures/` y luego ser
consumidos por el documento. Las validaciones de enlace deben guardarse en
`output/diagnostics/`.

El artículo no debería contener números escritos manualmente cuando puedan insertarse
desde una salida calculada. Esto reduce discrepancias entre texto, tablas y gráficos.

### 7. Documentación y prueba rápida

El README debe explicar:

- pregunta y población del análisis;
- fuente y cobertura de los datos;
- definición de cohorte, evento, tiempo y censura;
- estructura del proyecto;
- requisitos de software;
- instrucciones de descarga;
- comando de reproducción;
- salidas esperadas;
- limitaciones conocidas.

`scripts/00_check.R` debe comprobar rápidamente dependencias, rutas, columnas y
archivos requeridos sin ejecutar todo el modelo. Es útil añadir una prueba automática
en GitHub Actions con datos sintéticos pequeños, ya que los microdatos completos
pueden ser demasiado grandes para CI.

### 8. Archivo y citación

Para cerrar el ciclo reproducible se recomienda:

- licencia para código y documentación;
- `CITATION.cff`;
- versión o etiqueta asociada a la publicación;
- DOI mediante Zenodo si el análisis se considera definitivo;
- fecha de acceso para las fuentes de datos;
- bibliografía en `references.bib`;
- enlace bidireccional entre artículo y repositorio.

## Criterio de finalización

El repositorio puede llamarse reproducible cuando una persona que no participó en
el análisis logra, desde una sesión limpia, obtener las mismas tablas, gráficos y
cifras del artículo siguiendo únicamente el README. Si los datos no pueden
redistribuirse, esa persona debe poder conseguirlos mediante instrucciones públicas
y verificables.

