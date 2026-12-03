<a id="inicio"></a>

<div align="center">

# Análisis Descriptivo y Exploratorio de una Epidemia Simulada de Fiebre Aftosa (FMD)

**Proyecto Final del Curso Visualización y Análisis de Datos Medioambientales**

**Pontificia Universidad Católica de Chile**

**Programa:** Doctorado en Ingenieria y Ciencias con la Industria

**Autor:** José Herrera

**Fecha de elaboración:** 2 de diciembre de 2026

</div>

---

> ## :warning: AVISO SOBRE LOS DATOS Y ALCANCE DEL ANÁLISIS :warning:
> * **Sobre el repositorio:** Este repositorio corresponde al trabajo final del curso **AGP3141 - Visualización de Datos Medioambientales** (Pontificia Universidad Católica de Chile), profesora **[Sara Acevedo](https://github.com/Saryace)**.
> * **Sobre los datos:** **Los datos utilizados en este repositorio son simulados y tienen fines estrictamente metodológicos y didácticos.** Por razones de confidencialidad sanitaria, protección de datos prediales y bioseguridad, los datos reales de establecimientos pecuarios y movimientos animales no pueden ser publicados en un repositorio abierto de GitHub. Las conclusiones aquí expuestas ilustran el flujo de análisis en R y Quarto y **no constituyen evidencia epidemiológica real ni extrapolable**.

---

<a id="indice"></a>

## Índice

1. [Descripción y Justificación del Proyecto](#descripcion)
   - [1.1 ¿Por qué modelar enfermedades infecciosas?](#justificacion)
   - [1.2 Preguntas exploratorias y objetivos](#objetivos)
2. [Origen y Simulación de los Datos](#datos)
3. [Diccionario de Datos](#diccionario)
4. [Validación y Control de Calidad](#validacion)
5. [Metodología y Organización del Repositorio](#metodologia)
6. [Resultados Preliminares](#resultados)
   - [6.1 Estructura poblacional pre-brote por especie](#res1)
   - [6.2 Evolución temporal: curvas epidémicas](#res2)
   - [6.3 Morbilidad por orientación productiva y especie](#res3)
   - [6.4 Distribución espacial y mapas de densidad](#res4)
7. [Conclusiones y Próximos Pasos](#conclusiones)
8. [Reproducibilidad del Repositorio](#reproducibilidad)
9. [Declaración de Uso de Inteligencia Artificial](#ia)
10. [Agradecimientos](#agradecimientos)
11. [Referencias Bibliográficas](#referencias)

---

<a id="descripcion"></a>

## 1. Descripción y Justificación del Proyecto

<p align="justify">
Este repositorio contiene el desarrollo técnico, validación y análisis exploratorio de datos (EDA) orientado a la evaluación espacio-temporal de brotes epidémicos de Fiebre Aftosa (<em>Foot-and-Mouth Disease</em> - FMD) en poblaciones de animales domésticos (bovinos, ovinos y porcinos). Se trata del primer paso de análisis y constituye la vista inicial de datos.
</p>

<a id="justificacion"></a>

### 1.1 ¿Por qué utilizar modelos para evaluar enfermedades infecciosas?

<p align="justify">
Chile se declaró libre de Fiebre Aftosa sin vacunación el año 1981, se sufrieron dos reintroducciones de la enfermedad los año 1984 y 1987. Desde hace un poco más de 29 años nadie ha visto un caso de esta enfermedad en Chile. Sólo quedan documentos escritos ya que casi todos los funcionarios del Servicio Agrícola y Ganadero que vieron esta enfermedad han jubilado o se han muerto. El sistema ganadero de Chile ha tenido profundas modificaciones en todos estos años, lo que hace muy dificil utilizar las mismas estrategias de hace 30 años. 

La sóla idea de que aparezca esta enfermedad en el país debiese causar una profunda inquietud: es muy contagiosa, el virus tiene persistencia en medio ambiente, se transmite en forma muy efectiva por contacto directo, a través de fómites (materiales contaminados), productos pecuarios, movimientos de animales y está descrito que se transmite en forma efectiva por vía aérea en ciertas condiciones. Además si todo lo anterior no fuese suficiente son suscpetibles a esta enfermedad un amplio rango de especies: Bovinos, Ovinos, Caprinos y Porcinos. Su ingreso a un territorio conlleva no sólo el problema de sus efectos directos sino que demás hay con seguridad pérdidas de mercados de enfermedades.

Un brote sin control rápido, puede paralizar el comercio agropecuario, comprometer la seguridad alimentaria y generar pérdidas económicas masivas. En este escenario, experimentar estrategias de intervención directamente en terreno durante una emergencia sanitaria resulta inviable por razones éticas, logísticas, económicas y de bioseguridad.
</p>

<p align="justify">
Frente a este tipo de situaciones, los modelos epidemiológicos y de simulación estocástica son herramientas indispensables para la sanidad animal porque permiten:
</p>

* **Comprender la dinámica espacio-temporal:** Reconstruir la trayectoria de un brote, medir su velocidad de propagación mediante curvas epidémicas e identificar conglomerados espaciales de alto riesgo (*clusters*).
* **Evaluar escenarios contrafactuales sin riesgo sanitario:** Simular miles de iteraciones bajo distintos parámetros poblacionales, sistemas productivos (monoespecie vs. multiespecie) y redes de contacto para anticipar la magnitud potencial de una epidemia.
* **Optimizar la toma de decisiones de control:** Evaluar la efectividad comparativa de medidas sanitarias (como el sacrificio sanitario de predios afectados y contiguos, cuarentenas o restricciones de movimiento) antes de implementarlas en campo.

<p align="justify">
Dado que en el proyecto de tesis se proyecta generar y analizar <strong>varias decenas de miles de simulaciones</strong>, este trabajo establece un primer paso para establecer un esquema de trabajo (<em>pipeline</em>) reproducible de validación, resumen estadístico y visualización diagnóstica que servirá de base para procesar grandes volúmenes de salidas de modelación.
</p>

<p align="center">
  <img src="figuras/01_mapa_casos_controles.png" alt="Distribución espacial de establecimientos casos y controles" width="600">
</p>
<p align="center">
  <em>Figura 1. Distribución espacial anonimizada de los 2.276 establecimientos pecuarios (casos y controles) utilizados como base territorial del estudio.</em>
</p>



<a id="objetivos"></a>

### 1.2 Preguntas exploratorias y objetivos

**Preguntas exploratorias**
1. ¿Cómo se distribuyen las poblaciones animales pre-brote entre establecimientos `caso` y `control` según especie?
2. ¿Cuál es la evolución temporal del brote simulado a nivel general y por especie susceptible (bovinos, ovinos y porcinos)?
3. ¿Existen diferencias en la incidencia acumulada (morbilidad de rebaño y animal) según la orientación productiva y la especie?
4. ¿Qué patrones espaciales y zonas de mayor densidad de casos emergen en el territorio analizado?

**Objetivo general**
<p align="justify">
Desarrollar un flujo de trabajo reproducible en R y Quarto para la simulación, control de calidad y análisis exploratorio espacio-temporal de datos epidemiológicos de fiebre aftosa, sentando las bases visuales y analíticas para el procesamiento masivo de simulaciones de tesis.
</p>

**Objetivos específicos**
* Generar una base de datos sintética realista ampliando un conjunto de datos espaciales anonimizados de fiebre aftosa.
* Implementar un protocolo automatizado de diccionario de variables y validación de integridad lógica de los registros.
* Caracterizar la dinámica temporal, la morbilidad por rubro y los patrones espaciales de densidad mediante visualizaciones reproducibles.
* 

[Volver al índice](#indice)

---

<a id="datos"></a>

## 2. Origen y Simulación de los Datos

<p align="justify">
Los datos utilizados en este repositorio <strong>combinan una estructura espacial histórica anonimizada con atributos demográficos, clínicos y de red simulados</strong>, debido a que la información predial real está sujeta a restricciones de confidencialidad y no puede alojarse en GitHub.
</p>

| Aspecto | Detalle |
|---|---|
| **Base espacial original** | Dataset `fmd` del paquete `sparr` de R (brote de fiebre aftosa en Reino Unido, 2001; coordenadas $x, y$ transformadas/anonimizadas). |
| **Herramienta de simulación** | R (`scripts/03_generacion_datos_simulados.R`) estructurado con asistencia de **Google Gemini** (versión disponible en octubre de 2026). |
| **Reproducibilidad aleatoria** | Semilla fija `set.seed(2026)` |
| **Unidad de observación** | Establecimiento pecuario / predio (`ID_Predio`: `P0001` a `P2276`, total = **2.276 predios**). |
| **Archivo crudo base** | `datos/01_datos_crudos/fmd_completo.csv` (coordenadas y estatus original). |
| **Archivo procesado final** | `datos/02_datos_procesados/fmd_2001_simulado_completo.csv` (2.276 filas × 26 variables). |

**Criterios incorporados en el script de simulación (`03_generacion_datos_simulados.R`)**
* **Censos animales pre-brote:** Simulados mediante distribuciones log-normales (`rlnorm`) y uniformes (`runif`) para especies susceptibles (**bovinos, ovinos y porcinos**, diferenciados en adultos y jóvenes) y distribuciones log-normales / Poisson (`rpois`) para especies no susceptibles (**aves y equinos**).
* **Sistemas productivos:** Asignación probabilística de tipo de explotación (`Monoespecie` 40% vs. `Multiespecie` 60%) y derivación coherente de la `orientacion_productiva` según la especie dominante del predio. Garantía lógica de que todo predio `caso` posea al menos una especie susceptible.
* **Cronología epidemiológica:** Simulación de `Fecha_Sospecha` a partir del inicio del brote (`2001-02-15` + distribución gamma), `Fecha_Positividad` (1 a 4 días post-sospecha) y `Fecha_Sacrificio` (1 a 2 días post-confirmación para casos, más un 15% de controles sometidos a sacrificio preventivo contiguo).
* **Métricas de red de contactos:** Simulación de grados de entrada/salida (`In_Degree`, `Out_Degree`), cadenas de contacto (`Ingoing_Contact_Chain`, `Outgoing_Contact_Chain`) y medidas de centralidad (`Betweenness_Centrality`, `Closeness_Centrality`).

**Prompt / Instrucciones base utilizadas para el script de simulación:**
```text
<!-- Completar opcionalmente si conservas el prompt literal que le pediste a Gemini hace dos meses; si no, puedes eliminar este bloque de código -->
```

[Volver al índice](#indice)

---

<a id="diccionario"></a>

## 3. Diccionario de Datos

<p align="justify">
La base de datos procesada <code>fmd_2001_simulado_completo.csv</code> cuenta con 26 variables documentadas según su tipo, rango esperado y política de valores faltantes (<code>NA</code>):
</p>

| nombre_variable | etiqueta | descripcion | tipo_dato | valores_validos | valores_faltantes |
|---|---|---|---|---|---|
| `ID_Predio` | Identificador de predio | Código único del establecimiento pecuario | Texto (ID) | `P0001` – `P2276`, sin duplicados | No admite NA |
| `x`, `y` | Coordenadas espaciales | Coordenadas planas anonimizadas del predio (`sparr`) | Numérico | Coordenadas proyectadas | No admite NA |
| `estatus` | Estatus epidemiológico | Condición sanitaria del establecimiento | Categórico | `caso`; `control` | No admite NA |
| `Tipo_Explotacion` | Tipo de explotación | Composición de especies susceptibles en el predio | Categórico | `Monoespecie`; `Multiespecie` | No admite NA |
| `orientacion_productiva` | Orientación productiva | Rubro productivo principal según especie dominante | Categórico | `Bov_Carne`; `Bov_Leche`; `Bov_Mixto`; `Ovi_Carne`; `Ovi_Lana`; `Ovi_Mixto`; `Mixtos` | No admite NA |
| `Bovinos_Adultos` / `Jovenes` | Censo bovino | Número de bovinos adultos y jóvenes pre-brote | Numérico (entero) | $\ge 0$ | No admite NA |
| `Ovinos_Adultos` / `Jovenes` | Censo ovino | Número de ovinos adultos y jóvenes pre-brote | Numérico (entero) | $\ge 0$ | No admite NA |
| `Porcinos_Adultos` / `Jovenes` | Censo porcino | Número de porcinos adultos y jóvenes pre-brote | Numérico (entero) | $\ge 0$ | No admite NA |
| `Aves`, `Equinos` | Especies no susceptibles | Número de aves y equinos en el predio | Numérico (entero) | $\ge 0$ | No admite NA |
| `Fecha_Sospecha` | Fecha de sospecha | Fecha de notificación clínica del brote | Fecha (`Date`) | Formato ISO `YYYY-MM-DD` (desde `2001-02-15`) | Admite NA (en `control`) |
| `Fecha_Positividad` | Fecha de confirmación | Fecha de diagnóstico positivo | Fecha (`Date`) | 1 a 4 días después de sospecha | Admite NA (en `control`) |
| `Fecha_Sacrificio` | Fecha de sacrificio | Fecha de despoblamiento sanitario | Fecha (`Date`) | Posterior a positividad o sacrificio contiguo | Admite NA |
| `Bovinos_Afectados` | Bovinos afectados | Número de bovinos enfermos en el predio | Numérico (entero) | $\ge 0$ ($\le$ censo bovino) | No admite NA |
| `Ovinos_Afectados` | Ovinos afectados | Número de ovinos enfermos en el predio | Numérico (entero) | $\ge 0$ ($\le$ censo ovino) | No admite NA |
| `Porcinos_Afectados` | Porcinos afectados | Número de porcinos enfermos en el predio | Numérico (entero) | $\ge 0$ ($\le$ censo porcino) | No admite NA |
| `In_Degree` / `Out_Degree` | Grado de entrada/salida | Número de movimientos entrantes y salientes | Numérico (entero) | $\ge 0$ | No admite NA |
| `Ingoing_Contact_Chain` | Cadena entrante | Tamaño de la cadena de contacto hacia el predio | Numérico (entero) | $\ge 0$ | No admite NA |
| `Outgoing_Contact_Chain` | Cadena saliente | Tamaño de la cadena de contacto desde el predio | Numérico (entero) | $\ge 0$ | No admite NA |
| `Betweenness_Centrality` | Intermediación | Centralidad de intermediación en la red | Numérico | $0 - 1$ | No admite NA |
| `Closeness_Centrality` | Cercanía | Centralidad de cercanía en la red | Numérico | $0 - 1$ | No admite NA |

[Volver al índice](#indice)

---

<a id="validacion"></a>

## 4. Validación y Control de Calidad

<p align="justify">
Previo al análisis descriptivo, se implementó la función personalizada <code>validar_aftosa()</code> en el script <code>04_diccionario_validacion.R</code> (complementada con <code>dataMaid</code>) para verificar la integridad lógica y estructural de los 2.276 registros:
</p>

| Variable / Regla | Control aplicado | Criterio de aceptación | n revisados | Resultado |
|---|---|---|---|---|
| `estatus` | Categorías válidas | Solo `"caso"` o `"control"`, sin NA | 2.276 | **OK** |
| `Tipo_Explotacion` | Categorías válidas | Solo `"Monoespecie"` o `"Multiespecie"`, sin NA | 2.276 | **OK** |
| `Bovinos_Adultos` | No negatividad | Valores $\ge 0$ | 2.276 | **OK** |
| `Animales_Susceptibles` | Coherencia biológica | Suma de bovinos, ovinos y porcinos $> 0$ | 2.276 | **OK** |
| `ID_Predio` | Unicidad | Sin identificadores duplicados | 2.276 | **OK** |

[Volver al índice](#indice)

---

<a id="metodologia"></a>

## 5. Metodología y Organización del Repositorio

<p align="justify">
El procesamiento, validación y visualización se desarrollaron en <strong>R</strong> y <strong>Quarto</strong> dentro de un proyecto de RStudio (<code>.Rproj</code>), empleando rutas relativas mediante el paquete <code>here</code> y control de versiones de paquetes mediante <code>renv</code>.
</p>

### 5.1 Organización de carpetas y archivos

```text
Repo_trabajo_final/
├── datos/
│   ├── 01_datos_crudos/
│   │   └── fmd_completo.csv                       # Datos extraídos directamente desde sparr::fmd
│   └── 02_datos_procesados/
│       └── fmd_2001_simulado_completo.csv         # Base simulada final con 26 variables
├── diccionario_validacion/
│   ├── 01_diccionario_fmd.csv                     # Tabla del diccionario de variables
│   └── 02_validacion_aftosa.csv                   # Reporte de validación de calidad
├── scripts/
│   ├── 01_cargar_librerias.R                      # Carga de paquetes requeridos
│   ├── 02_extraccion_fmd_sparr.R                  # Extracción de casos y controles base
│   ├── 03_generacion_datos_simulados.R            # Simulación de censos, fechas y red de contactos
│   ├── 04_diccionario_validacion.R                # Función validar_aftosa() y control con dataMaid
│   └── 05_eda_poblaciones.R                       # Gráficos de violín (log1p) y estadísticas pre-brote
├── figuras/
│   ├── 01_mapa_casos_controles.png                # Distribución espacial general
│   ├── 02_violines_poblacion_prebrote.png         # Distribución poblacional por especie y estatus
│   ├── 03_curva_epidemica_general.png             # Curva epidémica diaria total
│   ├── 04_curvas_epidemicas_especies.png          # Curvas epidémicas por especie
│   └── 05_mapa_calor_densidad.png                 # Densidad espacial 2D de casos
├── tablas/
│   ├── 01_resumen_poblaciones_prebrote.csv        # Estadísticos descriptivos por especie
│   ├── 02_morbilidad_orientacion_productiva.csv   # Incidencia acumulada por rubro productivo
│   └── 03_morbilidad_especie.csv                  # Incidencia acumulada por especie susceptible
├── informe/
│   ├── Borrador_1_trabajo_final_jose_herrera.qmd  # Código fuente del reporte en Quarto
│   └── Borrador_1_trabajo_final_jose_herrera.html # Reporte HTML compilado
├── renv/                                          # Entorno aislado de paquetes de R
├── .Rprofile                                      # Activación automática de renv
├── .gitignore                                     # Exclusiones de Git
├── renv.lock                                      # Versiones exactas de los paquetes
├── Repo_trabajo_final.Rproj                       # Proyecto de RStudio
└── README.md                                      # Documentación general del repositorio
```

### 5.2 Paquetes utilizados

| Paquete | Función en el proyecto |
|---|---|
| `tidyverse` (`dplyr`, `tidyr`, `ggplot2`) | Manipulación, transformación, agrupación y visualización de datos. |
| `sparr` | Obtención del conjunto de datos espaciales base de fiebre aftosa (`data(fmd)`). |
| `rio` | Importación y exportación estandarizada de datos tabulares. |
| `lubridate` | Manejo y operaciones con fechas epidemiológicas. |
| `sf`, `leaflet`, `leaflet.extras` | Procesamiento y visualización espacial. |
| `gt`, `scales` | Formateo de tablas de resumen y escalas gráficas. |
| `dataMaid` | Auditoría y documentación automática de calidad de datos. |
| `here`, `renv` | Rutas relativas reproducibles y gestión de versiones de paquetes. |

[Volver al índice](#indice)

---

<a id="resultados"></a>

## 6. Resultados Preliminares

<p align="justify">
Los siguientes resultados corresponden al análisis exploratorio desarrollado en <code>scripts/05_eda_poblaciones.R</code> y en el informe Quarto <code>Borrador_1_trabajo_final_jose_herrera.qmd</code> sobre la base simulada de 2.276 establecimientos.
</p>

<a id="res1"></a>

### 6.1 Estructura poblacional pre-brote por especie

<p align="justify">
Se evaluó la distribución del tamaño poblacional pre-brote (transformado a escala logarítmica <code>log1p</code>) comparando predios <code>caso</code> y <code>control</code> tanto en especies susceptibles (bovinos, ovinos, porcinos) como no susceptibles (aves, equinos), mediante gráficos combinados de violín y diagramas de caja.
</p>

<p align="center">
  <img src="figuras/02_violines_poblacion_prebrote.png" alt="Distribución de poblaciones pre-brote por especie y estatus" width="650">
</p>
<p align="center">
  <em>Figura 2. Distribución logarítmica (<code>log1p</code>) de las poblaciones animales pre-brote según especie y estatus epidemiológico.</em>
</p>


<a id="res2"></a>

### 6.2 Evolución temporal: curvas epidémicas

<p align="justify">
Las curvas epidémicas construidas a partir de la <code>Fecha_Sospecha</code> permiten visualizar la progresión diaria del brote a nivel de establecimientos afectados, tanto de forma agregada como desagregada para bovinos, ovinos y porcinos.
</p>

<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="figuras/03_curva_epidemica_general.png" alt="Curva epidémica general" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="figuras/04_curvas_epidemicas_especies.png" alt="Curvas epidémicas por especie" width="100%">
    </td>
  </tr>
</table>
<p align="center">
  <em>Figura 3. Curva epidémica general de establecimientos sospechosos (izquierda) y desagregación por especie susceptible (derecha).</em>
</p>



<a id="res3"></a>

### 6.3 Morbilidad por orientación productiva y especie

<p align="justify">
Se calculó la incidencia acumulada para el período completo del brote tanto a nivel de rebaño (porcentaje de predios afectados según su <code>orientacion_productiva</code>) como a nivel poblacional por especie (porcentaje de animales afectados respecto del censo total de cada especie susceptible), junto con la relación lineal entre tamaño total del establecimiento y número de animales afectados.
</p>

<!-- Espacio reservado para insertar tabla resumen de morbilidad una vez compilado el Quarto -->

<a id="res4"></a>

### 6.4 Distribución espacial y mapas de densidad

<p align="justify">
Mediante estimación de densidad bidimensional (<code>stat_density_2d</code>), se identificaron las zonas de mayor concentración espacial de predios positivos, permitiendo distinguir áreas de alta intensidad de transmisión respecto de la distribución territorial por orientación productiva.
</p>

<p align="center">
  <img src="figuras/05_mapa_calor_densidad.png" alt="Mapa de calor de densidad espacial de casos" width="600">
</p>
<p align="center">
  <em>Figura 4. Mapa de calor de densidad espacial de establecimientos afectados durante el brote simulado.</em>
</p>



[Volver al índice](#indice)

---

<a id="conclusiones"></a>

## 7. Conclusiones y Próximos Pasos

* **Utilidad diagnóstica del flujo visual:** La combinación de gráficos de distribución pre-brote, curvas epidémicas estratificadas, tablas de incidencia acumulada y mapas de densidad permite caracterizar de manera integral la dinámica de un brote epidémico individual.
* **Escalamiento hacia simulaciones masivas de tesis:** Dado que el proyecto de tesis contemplará decenas de miles de iteraciones estocásticas, el siguiente paso metodológico consiste en diseñar métricas de resumen agregadas e intervalos de variabilidad que permitan sintetizar múltiples realizaciones sin perder resolución espacio-temporal.
* **Limitación cartográfica:** Al trabajar con coordenadas anonimizadas del paquete `sparr`, no es posible superponer cartografía administrativa real; en etapas posteriores se evaluará incorporar capas geográficas de referencia con fines exclusivamente ilustrativos.
* **Validez de los hallazgos:** Al tratarse de datos simulados, los patrones observados demuestran la funcionalidad del *pipeline* en R y Quarto y no deben interpretarse como inferencias epidemiológicas reales.

[Volver al índice](#indice)

---

<a id="reproducibilidad"></a>

## 8. Reproducibilidad del Repositorio

<p align="justify">
Este proyecto utiliza el paquete <code>renv</code> para registrar las versiones exactas de las librerías empleadas y garantizar que cualquier usuario pueda reproducir los resultados en otro equipo.
</p>

1. **Clonar el repositorio y abrir el proyecto:**
   ```bash
   git clone https://github.com/<!-- tu-usuario -->/Repo_trabajo_final.git
   ```
   Abrir el archivo `Repo_trabajo_final.Rproj` en RStudio.

2. **Restaurar el entorno de paquetes:**
   ```r
   install.packages("renv") # Solo si no está instalado
   renv::restore()
   ```

3. **Ejecutar los scripts en orden secuencial:**
   ```r
   source("scripts/01_cargar_librerias.R")
   source("scripts/02_extraccion_fmd_sparr.R")
   source("scripts/03_generacion_datos_simulados.R")
   source("scripts/04_diccionario_validacion.R")
   source("scripts/05_eda_poblaciones.R")
   ```
   Finalmente, renderizar el reporte `informe/Borrador_1_trabajo_final_jose_herrera.qmd` desde RStudio o mediante `quarto::quarto_render()`.

[Volver al índice](#indice)

---

<a id="ia"></a>

## 9. Declaración de Uso de Inteligencia Artificial

* **Google Gemini** (versión disponible en octubre de 2026): se utilizó como herramienta de apoyo para estructurar y escribir el script de simulación estocástica de datos (`scripts/03_generacion_datos_simulados.R`), definiendo las distribuciones estadísticas de censos animales, cronología clínica del brote y parámetros de redes de contacto.
* **Google Gemini** (diciembre de 2026): se utilizó como asistencia para la organización estructural del repositorio y la redacción y formateo final de la documentación en Markdown (`README.md`).

<p align="justify">
La definición de los criterios epidemiológicos, la revisión del código en R, la validación de los datos y la interpretación científica de los análisis son responsabilidad exclusiva del autor.
</p>

[Volver al índice](#indice)



<a id="agradecimientos"></a>

## 10. Agradecimientos

<p align="justify">
Agradezco a <strong>Sara Acevedo</strong> por en primer lugar hacer el curso, no hay muchos cursos como este en las Universidades, en segundo lugar porque en este curso se enseñaron materias que por lo general se dan por conocidas o se deben aprender en forma autónoma con el riesgo de que uno adquiera malas práctias, como me pasó a mi. Por eso agradezco a Sara por enseñar en forma muy entretenida: como programar en R, usar GitHub, entender la importancia de la reproducibilidad de los análisis, hablar de Quarto y de las herramientas que ayudan a llevar a cabo análisis de datos.

Agradezco tambien a mis compañeras de curso Danurys e Inés, quienes sin saberlo  me ayudaron mucho en el diseño y término de este repositorio, los repositorios de ellas fueron fuente de ideas que encontré muy buenas, recomiendo a todo el que lea este repositorio visite el de ellas y ahi verá la fuente de las mejores ideas de este repositorio:


Danurys

https://github.com/danurys/cobertura-terminacion-nitrogeno

Inés

https://github.com/inevilches/wue-lettuce-atacama-desert


</p>

<!-- Completar si deseas agregar otros agradecimientos personales o institucionales -->

[Volver al índice](#indice)

---

<a id="referencias"></a>

## 11. Referencias Bibliográficas

* Davies, T. M., Hazelton, M. L., & Marshall, J. C. (2011). `sparr`: Analyzing Spatial Relative Risk Using Fixed and Adaptive Kernel Density Estimation in R. *Journal of Statistical Software*, 39(1), 1–14. https://doi.org/10.18637/jss.v039.i01
* R Core Team. *R: A language and environment for statistical computing*. R Foundation for Statistical Computing, Viena, Austria. https://www.R-project.org/
* Ushey, K., & Wickham, H. *renv: Project Environments* [Paquete de R]. CRAN. https://doi.org/10.32614/CRAN.package.renv
* Wickham, H., Averick, M., Bryan, J., Chang, W., McGowan, L. D., François, R., et al. (2019). Welcome to the `tidyverse`. *Journal of Open Source Software*, 4(43), 1686. https://doi.org/10.21105/joss.01686

[Volver al índice](#indice)
