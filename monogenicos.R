###Limpieza y organizacion del Dataset original--------------------------------

library(tidyverse)
library(janitor)

# 1. Cargar el dataset original y limpiar nombres de columnas
datos_raw <- read_csv("train_genetic_disordersR.csv", na = c("", "NA", "-")) %>%
  clean_names()

# 2. Eliminar variables irrelevantes, de varianza cero y síntomas (evitar data leakage)
datos_pulidos <- datos_raw %>%
  select(
    -patient_id,
    -patient_first_name,
    -family_name,
    -fathers_name,
    -institute_name,
    -location_of_institute,
    -parental_consent,
    -starts_with("test_"),    # Elimina test_1 a test_5 (varianza cero)
    -starts_with("symptom_")  # Elimina symptom_1 a symptom_5 (cribado presintomático)
  ) %>%
  # 3. Unificar categorías equivalentes a NA y convertir factores sin perder pacientes
  mutate(
    birth_asphyxia = na_if(birth_asphyxia, "Not available"),
    birth_asphyxia = na_if(birth_asphyxia, "No record"),
    
    # Pasar variables de texto a factor con nivel explícito "Desconocido" para los NA
    across(
      where(is.character) & !all_of(c("genetic_disorder", "disorder_subclass")),
      ~ fct_na_value_to_level(as.factor(.x), level = "Desconocido")
    ),
    
    # Variables objetivo como factor (conservando sus NA para filtrar según el modelo)
    genetic_disorder = as.factor(genetic_disorder),
    disorder_subclass = as.factor(disorder_subclass)
  ) %>%
  # 4. Eliminar SOLO los 266 pacientes que no tienen NI trastorno NI subclase
  filter(!(is.na(genetic_disorder) & is.na(disorder_subclass)))

# Verificación de dimensiones finales: 20.745 filas x 28 columnas
dim(datos_pulidos)






datos_pulidos
datos_mono <- datos_pulidos %>%
  # Recuperar el trastorno a partir de la subclase cuando falta
  mutate(
    genetic_disorder = case_when(
      !is.na(genetic_disorder) ~ as.character(genetic_disorder),
      disorder_subclass %in% c("Cystic fibrosis", "Tay-Sachs", "Hemochromatosis") ~
        "Single-gene inheritance diseases",
      TRUE ~ NA_character_
    )
  ) %>%
  # Quedarse solo con monogénicos que tengan subclase
  filter(genetic_disorder == "Single-gene inheritance diseases",
         !is.na(disorder_subclass)) %>%
  # La variable objetivo pasa a ser la subclase; genetic_disorder ya no aporta
  select(-genetic_disorder) %>%
  mutate(disorder_subclass = droplevels(factor(disorder_subclass)))
dim(datos_mono)

datos_mono %>% glimpse
vars <- datos_mono %>%
  select(-disorder_subclass) %>%
  names()

y <- datos_mono$disorder_subclass






