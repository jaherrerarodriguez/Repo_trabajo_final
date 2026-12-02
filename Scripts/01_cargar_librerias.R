
# Script: 01_cargar_librerias.R


# Lista de paquetes usados en el proyecto
paquetes_proyecto <- c(
  "tidyverse",      # Manipulación, transformación y visualización (dplyr, tidyr, ggplot2)
  "lubridate",      # Manejo de fechas epidemiológicas
  "sparr",          # Dataset base espacial de fiebre aftosa (data(fmd))
  "rio",            # Importación y exportación estandarizada de archivos
  "sf",             # Manejo de objetos espaciales
  "leaflet",        # Mapas interactivos
  "leaflet.extras", # Extensiones para mapas leaflet
  "gt",             # Tablas formateadas para el informe Quarto
  "scales",         # Escalas gráficas
  "dataMaid",       # Auditoría y control de calidad de datos
  "knitr",          # Renderizado de tablas en Markdown
  "patchwork",      # Composición de paneles multi-gráfico para el README
  "here",           # Construcción de rutas relativas a la raíz del proyecto
  "renv"            # Gestión de dependencias y reproducibilidad
)

# Verificar si falta algún paquete por instalar antes de cargarlo
paquetes_faltantes <- paquetes_proyecto[!(paquetes_proyecto %in% installed.packages()[, "Package"])]

if (length(paquetes_faltantes) > 0) {
  message("Instalando paquetes faltantes: ", paste(paquetes_faltantes, collapse = ", "))
  install.packages(paquetes_faltantes)
}

# Cargar todos los paquetes de forma limpia
invisible(lapply(paquetes_proyecto, library, character.only = TRUE))

message("✔ Todas las librerías del proyecto se han cargado correctamente.")
