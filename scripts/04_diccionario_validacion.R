
# Script: 04_diccionario_validacion.R


library(tidyverse)
library(here)
library(knitr)

# 1. Cargar datos procesados (ruta relativa a la raíz del proyecto)
ruta_datos <- here("datos", "02_datos_procesados", "fmd_2001_simulado_completo.csv")
# Si aún lo tienes en la raíz del proyecto, usa:
# ruta_datos <- here("fmd_simulado_completo.csv")

datos <- read.csv(ruta_datos, stringsAsFactors = FALSE)


# 2. GENERACIÓN DEL DICCIONARIO DE DATOS


diccionario_fmd <- tibble(
  nombre_variable = c(
    "ID_Predio",
    "x",
    "y",
    "estatus",
    "Tipo_Explotacion",
    "orientacion_productiva",
    "Bovinos_Adultos",
    "Bovinos_Jovenes",
    "Ovinos_Adultos",
    "Ovinos_Jovenes",
    "Porcinos_Adultos",
    "Porcinos_Jovenes",
    "Aves",
    "Equinos",
    "Fecha_Sospecha",
    "Fecha_Positividad",
    "Fecha_Sacrificio",
    "Bovinos_Afectados",
    "Ovinos_Afectados",
    "Porcinos_Afectados",
    "In_Degree",
    "Out_Degree",
    "Ingoing_Contact_Chain",
    "Outgoing_Contact_Chain",
    "Betweenness_Centrality",
    "Closeness_Centrality"
  ),
  etiqueta = c(
    "Identificador de predio",
    "Coordenada espacial X",
    "Coordenada espacial Y",
    "Estatus epidemiológico",
    "Tipo de explotación",
    "Orientación productiva",
    "Censo bovinos adultos",
    "Censo bovinos jóvenes",
    "Censo ovinos adultos",
    "Censo ovinos jóvenes",
    "Censo porcinos adultos",
    "Censo porcinos jóvenes",
    "Censo aves",
    "Censo equinos",
    "Fecha de sospecha",
    "Fecha de confirmación",
    "Fecha de sacrificio",
    "Bovinos afectados",
    "Ovinos afectados",
    "Porcinos afectados",
    "Grado de entrada (In-Degree)",
    "Grado de salida (Out-Degree)",
    "Cadena de contacto entrante",
    "Cadena de contacto saliente",
    "Centralidad de intermediación",
    "Centralidad de cercanía"
  ),
  descripcion = c(
    "Código único del establecimiento pecuario",
    "Coordenada plana X anonimizada del predio (sparr)",
    "Coordenada plana Y anonimizada del predio (sparr)",
    "Condición sanitaria del establecimiento",
    "Composición de especies susceptibles en el predio",
    "Rubro productivo principal según especie dominante",
    "Número de bovinos adultos pre-brote",
    "Número de bovinos jóvenes pre-brote",
    "Número de ovinos adultos pre-brote",
    "Número de ovinos jóvenes pre-brote",
    "Número de porcinos adultos pre-brote",
    "Número de porcinos jóvenes pre-brote",
    "Número de aves (especie no susceptible) en el predio",
    "Número de equinos (especie no susceptible) en el predio",
    "Fecha de notificación clínica del brote",
    "Fecha de diagnóstico positivo confirmado",
    "Fecha de despoblamiento sanitario",
    "Número de bovinos enfermos en el predio",
    "Número de ovinos enfermos en el predio",
    "Número de porcinos enfermos en el predio",
    "Número de movimientos entrantes al predio en la red",
    "Número de movimientos salientes desde el predio en la red",
    "Tamaño de la cadena de contacto hacia el predio",
    "Tamaño de la cadena de contacto desde el predio",
    "Centralidad de intermediación en la red de contactos",
    "Centralidad de cercanía en la red de contactos"
  ),
  tipo_dato = c(
    "Texto (ID)",
    "Numérico",
    "Numérico",
    "Categórico",
    "Categórico",
    "Categórico",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Fecha (Date)",
    "Fecha (Date)",
    "Fecha (Date)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico (entero)",
    "Numérico",
    "Numérico"
  ),
  valores_validos = c(
    "P0001 - P2276, sin duplicados",
    "Coordenadas proyectadas",
    "Coordenadas proyectadas",
    "caso; control",
    "Monoespecie; Multiespecie",
    "Bov_Carne; Bov_Leche; Bov_Mixto; Ovi_Carne; Ovi_Lana; Ovi_Mixto; Mixtos",
    ">= 0",
    ">= 0",
    ">= 0",
    ">= 0",
    ">= 0",
    ">= 0",
    ">= 0",
    ">= 0",
    "Formato ISO YYYY-MM-DD (desde 2001-02-15)",
    "1 a 4 días después de sospecha",
    "Posterior a positividad o sacrificio contiguo",
    ">= 0 (<= censo bovino)",
    ">= 0 (<= censo ovino)",
    ">= 0 (<= censo porcino)",
    ">= 0",
    ">= 0",
    ">= 0",
    ">= 0",
    "0 - 1",
    "0 - 1"
  ),
  valores_faltantes = c(
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "Admite NA (en control)",
    "Admite NA (en control)",
    "Admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA",
    "No admite NA"
  )
)

# Mostrar diccionario en formato Markdown
print(kable(diccionario_fmd, format = "markdown"))


# 3. FUNCIÓN DE VALIDACIÓN Y CONTROL DE CALIDAD


validar_aftosa <- function(df) {
  n_total <- nrow(df)

  # 1. Validación de categorías y ausencia de NA en estatus
  estatus_ok <- !any(is.na(df$estatus)) && all(df$estatus %in% c("caso", "control"))

  # 2. Validación de categorías y ausencia de NA en Tipo_Explotacion
  explotacion_ok <- !any(is.na(df$Tipo_Explotacion)) &&
    all(df$Tipo_Explotacion %in% c("Monoespecie", "Multiespecie"))

  # 3. Validación de no negatividad y ausencia de NA en Bovinos_Adultos
  bovinos_ok <- !any(is.na(df$Bovinos_Adultos)) && all(df$Bovinos_Adultos >= 0)

  # 4. Coherencia biológica: suma de animales susceptibles > 0 en cada predio
  susceptibles <- df$Bovinos_Adultos + df$Bovinos_Jovenes +
    df$Ovinos_Adultos + df$Ovinos_Jovenes +
    df$Porcinos_Adultos + df$Porcinos_Jovenes
  susceptibles_ok <- !any(is.na(susceptibles)) && all(susceptibles > 0)

  # 5. Unicidad y ausencia de NA en ID_Predio
  id_ok <- !any(is.na(df$ID_Predio)) && (length(unique(df$ID_Predio)) == n_total)

  # Construir tabla exacta de resultados de validación
  tabla_validacion <- tibble(
    `Variable / Regla` = c(
      "estatus",
      "Tipo_Explotacion",
      "Bovinos_Adultos",
      "Animales_Susceptibles",
      "ID_Predio"
    ),
    `Control aplicado` = c(
      "Categorías válidas",
      "Categorías válidas",
      "No negatividad",
      "Coherencia biológica",
      "Unicidad"
    ),
    `Criterio de aceptación` = c(
      "Solo \"caso\" o \"control\", sin NA",
      "Solo \"Monoespecie\" o \"Multiespecie\", sin NA",
      "Valores >= 0",
      "Suma de bovinos, ovinos y porcinos > 0",
      "Sin identificadores duplicados"
    ),
    `n revisados` = rep(n_total, 5),
    Resultado = ifelse(
      c(estatus_ok, explotacion_ok, bovinos_ok, susceptibles_ok, id_ok),
      "OK",
      "FALLA"
    )
  )

  return(tabla_validacion)
}

# Ejecutar validación
resultados_validacion <- validar_aftosa(datos)

# Mostrar tabla de validación en formato Markdown (idéntica al README)
print(kable(resultados_validacion, format = "markdown"))


# 4. EXPORTAR TABLAS A CSV EN diccionario_validacion/


dir.create(here("diccionario_validacion"), showWarnings = FALSE, recursive = TRUE)

write.csv(
  diccionario_fmd,
  here("diccionario_validacion", "01_diccionario_fmd.csv"),
  row.names = FALSE
)

write.csv(
  resultados_validacion,
  here("diccionario_validacion", "02_validacion_aftosa.csv"),
  row.names = FALSE
)
