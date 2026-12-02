# Script: 05_eda_poblaciones.R

# Cargar librerías (si no están cargadas en la sesión)
if (!exists("paquetes_proyecto")) {
  source(here::here("scripts", "01_cargar_librerias.R"))
}

# Crear carpetas de salida si no existen
dir.create(here("figuras"), showWarnings = FALSE, recursive = TRUE)
dir.create(here("tablas"), showWarnings = FALSE, recursive = TRUE)

# 1. Cargar los datos simulados procesados
ruta_procesados <- here("datos", "02_datos_procesados", "fmd_2001_simulado_completo.csv")
df <- read.csv(ruta_procesados, stringsAsFactors = FALSE)

df <- df %>%
  mutate(
    Fecha_Sospecha    = as.Date(Fecha_Sospecha),
    Fecha_Positividad = as.Date(Fecha_Positividad),
    Fecha_Sacrificio  = as.Date(Fecha_Sacrificio)
  )

casos <- df %>%
  filter(estatus == "caso")


# 2. ANÁLISIS EXPLORATORIO DE POBLACIONES PRE-BROTE


df_totales <- df %>%
  mutate(
    Bovinos  = Bovinos_Adultos + Bovinos_Jovenes,
    Ovinos   = Ovinos_Adultos + Ovinos_Jovenes,
    Porcinos = Porcinos_Adultos + Porcinos_Jovenes,
    Aves     = Aves,
    Equinos  = Equinos
  ) %>%
  select(estatus, Bovinos, Ovinos, Porcinos, Aves, Equinos)

df_largo <- df_totales %>%
  pivot_longer(cols = -estatus, names_to = "Especie", values_to = "Poblacion")

# Gráfico de violín y boxplot agrupando por Especie y Estatus (Figura 2 del README)
grafico_violines_todos <- ggplot(df_largo, aes(x = Especie, y = log1p(Poblacion), fill = estatus)) +
  geom_violin(alpha = 0.6, position = position_dodge(0.8), color = "black") +
  geom_boxplot(width = 0.1, position = position_dodge(0.8), color = "black", outlier.shape = NA) +
  scale_fill_manual(values = c("caso" = "#d95f02", "control" = "#7570b3")) +
  labs(
    title = "EDA Inicial: Distribución de Poblaciones Pre-Brote (Todas las Especies)",
    x = "Especie",
    y = "Población (Escala Logarítmica log1p)",
    fill = "Estatus"
  ) +
  theme_minimal() +
  theme(legend.position = "top")

print(grafico_violines_todos)

ggsave(
  filename = here("figuras", "02_violines_poblacion_prebrote.png"),
  plot     = grafico_violines_todos,
  width    = 9,
  height   = 5.5,
  dpi      = 300,
  bg       = "white"
)

# Tabla 1: Estadísticas descriptivas pre-brote
tabla_descriptiva <- df_largo %>%
  group_by(estatus, Especie) %>%
  summarise(
    Predios_Con_Animales = sum(Poblacion > 0),
    Media_Poblacion      = round(mean(Poblacion), 2),
    Desviacion_Estandar  = round(sd(Poblacion), 2),
    Minimo               = min(Poblacion),
    Mediana              = median(Poblacion),
    Maximo               = max(Poblacion),
    .groups              = "drop"
  ) %>%
  arrange(Especie, estatus)

print(as.data.frame(tabla_descriptiva), row.names = FALSE)

write.csv(
  tabla_descriptiva,
  here("tablas", "01_resumen_poblaciones_prebrote.csv"),
  row.names = FALSE
)


# 3. TABLAS DE MORBILIDAD (Rebaño y Especie)


# Tabla 2: Morbilidad de rebaños según orientación productiva
total_predios <- df %>%
  count(orientacion_productiva, name = "Total_Predios")

predios_afectados <- casos %>%
  count(orientacion_productiva, name = "Predios_Afectados")

tabla_rebano <- total_predios %>%
  left_join(predios_afectados, by = "orientacion_productiva") %>%
  mutate(
    Predios_Afectados = ifelse(is.na(Predios_Afectados), 0, Predios_Afectados),
    Morbilidad_Rebano = round(100 * Predios_Afectados / Total_Predios, 2)
  ) %>%
  arrange(desc(Morbilidad_Rebano))

write.csv(
  tabla_rebano,
  here("tablas", "02_morbilidad_orientacion_productiva.csv"),
  row.names = FALSE
)

# Tabla 3: Morbilidad según especie susceptible
morbilidad_especies <- tibble(
  Especie = c("Bovinos", "Ovinos", "Porcinos"),
  Poblacion = c(
    sum(df$Bovinos_Adultos + df$Bovinos_Jovenes),
    sum(df$Ovinos_Adultos + df$Ovinos_Jovenes),
    sum(df$Porcinos_Adultos + df$Porcinos_Jovenes)
  ),
  Afectados = c(
    sum(casos$Bovinos_Afectados),
    sum(casos$Ovinos_Afectados),
    sum(casos$Porcinos_Afectados)
  )
) %>%
  mutate(
    Morbilidad = round(100 * Afectados / Poblacion, 2)
  )

write.csv(
  morbilidad_especies,
  here("tablas", "03_morbilidad_especie.csv"),
  row.names = FALSE
)


# 4. EXPORTACIÓN DE FIGURAS RESTANTES PARA EL README


# Figura 1: Mapa espacial de casos y controles
fig_mapa_casos <- ggplot(df, aes(x = x, y = y, color = estatus)) +
  geom_point(size = 2, alpha = 0.7) +
  scale_color_manual(values = c("caso" = "red", "control" = "darkgray")) +
  coord_equal() +
  labs(
    title    = "Distribución espacial de establecimientos",
    subtitle = "Casos y controles (n = 2.276)",
    x        = "Coordenada X",
    y        = "Coordenada Y",
    color    = "Estatus"
  ) +
  theme_bw()

ggsave(
  filename = here("figuras", "01_mapa_casos_controles.png"),
  plot     = fig_mapa_casos,
  width    = 7,
  height   = 6,
  dpi      = 300,
  bg       = "white"
)

# Figura 3a: Curva epidémica general
epi_general <- casos %>%
  count(Fecha_Sospecha)

fig_epi_general <- ggplot(epi_general, aes(x = Fecha_Sospecha, y = n)) +
  geom_col(fill = "firebrick") +
  labs(
    title    = "Curva epidémica general",
    subtitle = "Todos los establecimientos afectados",
    x        = "Fecha de sospecha",
    y        = "Número de establecimientos"
  ) +
  theme_bw()

ggsave(
  filename = here("figuras", "03_curva_epidemica_general.png"),
  plot     = fig_epi_general,
  width    = 7,
  height   = 5,
  dpi      = 300,
  bg       = "white"
)

# Figura 3b: Panel combinado de curvas epidémicas por especie susceptible
p_bov <- casos %>%
  filter(Bovinos_Afectados > 0) %>%
  count(Fecha_Sospecha) %>%
  ggplot(aes(Fecha_Sospecha, n)) +
  geom_col(fill = "steelblue") +
  labs(title = "Bovinos", x = NULL, y = "Predios") +
  theme_bw()

p_ovi <- casos %>%
  filter(Ovinos_Afectados > 0) %>%
  count(Fecha_Sospecha) %>%
  ggplot(aes(Fecha_Sospecha, n)) +
  geom_col(fill = "darkgreen") +
  labs(title = "Ovinos", x = NULL, y = "Predios") +
  theme_bw()

p_por <- casos %>%
  filter(Porcinos_Afectados > 0) %>%
  count(Fecha_Sospecha) %>%
  ggplot(aes(Fecha_Sospecha, n)) +
  geom_col(fill = "darkorange") +
  labs(title = "Porcinos", x = "Fecha de sospecha", y = "Predios") +
  theme_bw()

fig_epi_especies <- (p_bov / p_ovi / p_por) +
  plot_annotation(title = "Curvas epidémicas por especie susceptible")

ggsave(
  filename = here("figuras", "04_curvas_epidemicas_especies.png"),
  plot     = fig_epi_especies,
  width    = 7,
  height   = 7.5,
  dpi      = 300,
  bg       = "white"
)

# Figura 4: Mapa de calor de densidad espacial de casos
fig_mapa_calor <- ggplot(casos, aes(x = x, y = y)) +
  stat_density_2d(
    aes(fill = after_stat(level)),
    geom  = "polygon",
    alpha = 0.6,
    color = NA
  ) +
  scale_fill_viridis_c(name = "Densidad") +
  coord_equal() +
  labs(
    title    = "Mapa de calor de establecimientos afectados",
    subtitle = "Densidad espacial de casos",
    x        = "Coordenada X",
    y        = "Coordenada Y"
  ) +
  theme_bw()

ggsave(
  filename = here("figuras", "05_mapa_calor_densidad.png"),
  plot     = fig_mapa_calor,
  width    = 7,
  height   = 6,
  dpi      = 300,
  bg       = "white"
)

message("✔ Análisis exploratorio completado: 3 tablas y 5 figuras exportadas a 300 dpi.")
