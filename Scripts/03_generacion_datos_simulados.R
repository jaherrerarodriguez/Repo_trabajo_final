
# Script: 03_generacion_datos_simulados.R


# Cargar librerías centralizadas (si aún no están cargadas en la sesión)
if (!exists("paquetes_proyecto")) {
  source(here::here("scripts", "01_cargar_librerias.R"))
}

# Configurar semilla fija para garantizar reproducibilidad exacta
set.seed(2026)

# 1. Leer archivo crudo base (2.276 predios)
ruta_crudos <- here("datos", "01_datos_crudos", "fmd_completo.csv")
df_original <- read.csv(ruta_crudos, stringsAsFactors = FALSE)

# Estandarizar la columna estatus a minúsculas para evitar errores de escritura
df_original <- df_original %>%
  mutate(estatus = tolower(trimws(estatus)))

n_registros <- nrow(df_original)

# 2. Simulación demográfica, tipo de explotación y orientación productiva
df_simulado <- df_original %>%
  mutate(
    # Crear ID Único (P0001 - P2276)
    ID_Predio = sprintf("P%04d", row_number()),

    # Tipo de explotación: Monoespecie (40%) o Multiespecie (60%)
    Tipo_Explotacion = sample(
      c("Monoespecie", "Multiespecie"),
      n_registros,
      replace = TRUE,
      prob = c(0.4, 0.6)
    ),

    # Simulación de censos pre-brote de especies susceptibles
    Bovinos_Adultos  = round(rlnorm(n_registros, meanlog = 3.5, sdlog = 1.0)),
    Bovinos_Jovenes  = round(Bovinos_Adultos * runif(n_registros, 0.4, 0.8)),

    Ovinos_Adultos   = round(rlnorm(n_registros, meanlog = 4.5, sdlog = 1.2)),
    Ovinos_Jovenes   = round(Ovinos_Adultos * runif(n_registros, 0.6, 1.2)),

    Porcinos_Adultos = round(rlnorm(n_registros, meanlog = 2.5, sdlog = 1.5)),
    Porcinos_Jovenes = round(Porcinos_Adultos * runif(n_registros, 2.0, 5.0)),

    # Especies NO susceptibles
    Aves    = round(ifelse(runif(n_registros) > 0.7, rlnorm(n_registros, 5, 2), 0)),
    Equinos = round(ifelse(runif(n_registros) > 0.5, rpois(n_registros, lambda = 3), 0))
  ) %>%
  # Coherencia biológica: todo predio "caso" debe tener especies susceptibles
  mutate(
    Bovinos_Adultos = ifelse(
      estatus == "caso" & (Bovinos_Adultos + Ovinos_Adultos + Porcinos_Adultos) == 0,
      sample(20:100, 1),
      Bovinos_Adultos
    ),
    Bovinos_Jovenes = ifelse(
      estatus == "caso" & Bovinos_Adultos > 0 & Bovinos_Jovenes == 0,
      round(Bovinos_Adultos * 0.5),
      Bovinos_Jovenes
    )
  ) %>%
  # Identificar especie dominante para predios Monoespecie y Orientación Productiva
  rowwise() %>%
  mutate(
    tot_bov = Bovinos_Adultos + Bovinos_Jovenes,
    tot_ovi = Ovinos_Adultos + Ovinos_Jovenes,
    tot_por = Porcinos_Adultos + Porcinos_Jovenes,

    Especie_Principal = case_when(
      tot_bov >= tot_ovi & tot_bov >= tot_por ~ "Bovinos",
      tot_ovi >= tot_bov & tot_ovi >= tot_por ~ "Ovinos",
      TRUE ~ "Porcinos"
    )
  ) %>%
  ungroup() %>%
  mutate(
    # Si es Monoespecie, conservar solo la especie principal
    Bovinos_Adultos  = ifelse(Tipo_Explotacion == "Monoespecie" & Especie_Principal != "Bovinos", 0, Bovinos_Adultos),
    Bovinos_Jovenes  = ifelse(Tipo_Explotacion == "Monoespecie" & Especie_Principal != "Bovinos", 0, Bovinos_Jovenes),
    Ovinos_Adultos   = ifelse(Tipo_Explotacion == "Monoespecie" & Especie_Principal != "Ovinos", 0, Ovinos_Adultos),
    Ovinos_Jovenes   = ifelse(Tipo_Explotacion == "Monoespecie" & Especie_Principal != "Ovinos", 0, Ovinos_Jovenes),
    Porcinos_Adultos = ifelse(Tipo_Explotacion == "Monoespecie" & Especie_Principal != "Porcinos", 0, Porcinos_Adultos),
    Porcinos_Jovenes = ifelse(Tipo_Explotacion == "Monoespecie" & Especie_Principal != "Porcinos", 0, Porcinos_Jovenes)
  ) %>%
  # Asignar Orientación Productiva coherente con la especie principal
  mutate(
    orientacion_productiva = case_when(
      (Bovinos_Adultos + Bovinos_Jovenes) > 0 & Especie_Principal == "Bovinos" ~
        sample(c("Bov_Carne", "Bov_Leche", "Bov_Mixto"), n(), replace = TRUE, prob = c(0.4, 0.4, 0.2)),
      (Ovinos_Adultos + Ovinos_Jovenes) > 0 & Especie_Principal == "Ovinos" ~
        sample(c("Ovi_Carne", "Ovi_Lana", "Ovi_Mixto"), n(), replace = TRUE, prob = c(0.5, 0.3, 0.2)),
      TRUE ~ "Mixtos"
    )
  ) %>%
  select(-tot_bov, -tot_ovi, -tot_por, -Especie_Principal)

# 3. Simulación de cronología epidemiológica y animales afectados
fecha_inicio_brote <- as.Date("2001-02-15")

df_simulado <- df_simulado %>%
  mutate(
    Fecha_Sospecha = as.Date(
      ifelse(estatus == "caso", fecha_inicio_brote + round(rgamma(n_registros, shape = 4, scale = 10)), NA),
      origin = "1970-01-01"
    ),
    Fecha_Positividad = as.Date(
      ifelse(estatus == "caso", Fecha_Sospecha + sample(1:4, n_registros, replace = TRUE), NA),
      origin = "1970-01-01"
    ),
    Sacrificio_Contiguo = ifelse(estatus == "control" & runif(n_registros) < 0.15, TRUE, FALSE),
    Fecha_Sacrificio = as.Date(
      case_when(
        estatus == "caso" ~ Fecha_Positividad + sample(1:2, n_registros, replace = TRUE),
        Sacrificio_Contiguo ~ fecha_inicio_brote + sample(20:60, n_registros, replace = TRUE),
        TRUE ~ NA
      ),
      origin = "1970-01-01"
    ),
    Bovinos_Afectados  = ifelse(estatus == "caso" & (Bovinos_Adultos + Bovinos_Jovenes) > 0,
                                round((Bovinos_Adultos + Bovinos_Jovenes) * runif(n_registros, 0.1, 0.6)), 0),
    Ovinos_Afectados   = ifelse(estatus == "caso" & (Ovinos_Adultos + Ovinos_Jovenes) > 0,
                                round((Ovinos_Adultos + Ovinos_Jovenes) * runif(n_registros, 0.05, 0.3)), 0),
    Porcinos_Afectados = ifelse(estatus == "caso" & (Porcinos_Adultos + Porcinos_Jovenes) > 0,
                                round((Porcinos_Adultos + Porcinos_Jovenes) * runif(n_registros, 0.2, 0.8)), 0)
  ) %>%
  select(-Sacrificio_Contiguo)

# 4. Simulación dde red de contactos
df_simulado <- df_simulado %>%
  mutate(
    In_Degree  = round(rlnorm(n_registros, meanlog = 1.2, sdlog = 0.6) + (estatus == "caso") * runif(n_registros, 1, 5)),
    Out_Degree = round(rlnorm(n_registros, meanlog = 1.1, sdlog = 0.6) + (estatus == "caso") * runif(n_registros, 1, 6)),

    Ingoing_Contact_Chain  = round(In_Degree * runif(n_registros, 2, 8)),
    Outgoing_Contact_Chain = round(Out_Degree * runif(n_registros, 2, 10)),

    Betweenness_Centrality = round(runif(n_registros, 0, 0.05) + (estatus == "caso") * runif(n_registros, 0, 0.25), 5),
    Closeness_Centrality   = round(runif(n_registros, 0.1, 0.4) + (estatus == "caso") * runif(n_registros, 0, 0.2), 5)
  ) %>%
  mutate(
    Betweenness_Centrality = pmin(Betweenness_Centrality, 1),
    Closeness_Centrality   = pmin(Closeness_Centrality, 1)
  )

# 5. Exportar archivo procesado final
dir.create(here("datos", "02_datos_procesados"), showWarnings = FALSE, recursive = TRUE)

ruta_procesados <- here("datos", "02_datos_procesados", "fmd_2001_simulado_completo.csv")
write.csv(df_simulado, ruta_procesados, row.names = FALSE)

message("✔ Simulación completada con éxito en: ", ruta_procesados,
        " (", nrow(df_simulado), " filas x ", ncol(df_simulado), " columnas)")
