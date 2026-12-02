
# Script: 02_extraccion_fmd_sparr.R


# Cargar librerías centralizadas (si aún no están cargadas en la sesión)
if (!exists("paquetes_proyecto")) {
  source(here::here("scripts", "01_cargar_librerias.R"))
}

# 1. Cargar el set de datos de fiebre aftosa desde sparr
data(fmd)

# Inspeccionar el resumen espacial de casos y controles
summary(fmd$cases)
summary(fmd$controls)

# 2. Convertir los casos a data.frame y agregar la columna estatus
df_cases <- data.frame(
  x = fmd$cases$x,
  y = fmd$cases$y,
  estatus = "caso",
  stringsAsFactors = FALSE
)

# 3. Convertir los controles a data.frame y agregar la columna estatus
df_controls <- data.frame(
  x = fmd$controls$x,
  y = fmd$controls$y,
  estatus = "control",
  stringsAsFactors = FALSE
)

# 4. Unir ambos data.frames en uno solo (total = 2.276 predios)
fmd_completo <- rbind(df_cases, df_controls)

# Verificar dimensiones y distribución de estatus
head(fmd_completo)
table(fmd_completo$estatus)

# 5. Exportar archivo crudo base usando rutas relativas
dir.create(here("datos", "01_datos_crudos"), showWarnings = FALSE, recursive = TRUE)

ruta_salida <- here("datos", "01_datos_crudos", "fmd_completo.csv")
rio::export(fmd_completo, ruta_salida)

message("✔ Datos crudos extraídos con éxito en: ", ruta_salida,
        " (Total registros: ", nrow(fmd_completo), ")")
