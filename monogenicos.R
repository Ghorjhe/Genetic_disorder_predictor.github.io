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
vars
vars() %>%  glimpse

#tenemos las variabels y las disordes separadas


#1. Seleccionar variables categoricas

vars_categoricas <- vars(C("genes_in_mother_s_side",
"inherited_from_father",
"maternal_gene",
"paternal_gene",
"birth_asphyxia",
"folic_acid_details_peri_conceptional",
"h_o_serious_maternal_illness",
"h_o_radiation_exposure_x_ray",
"h_o_substance_abuse",
"assisted_conception_ivf_art",
"history_of_anomalies_in_previous_pregnancies",
"birth_defects",
"blood_test_result"))
 
 #1. Seleccionar variables numéricas
vars_numericas <- vars(select( "blood_cell_count_mcl",
                               "white_blood_cell_count_thousand_per_microliter",
                               "mother_s_age",
                               "father_s_age",
                               "no_of_previous_abortion",
                               "patient_age",
                               "heart_rate_rates_min",
                               "respiratory_rate_breaths_min"))


# analisis de varribales categoricas con chi2 y kramer



# 1. Genes por parte materna
tabla1 <- table(datos_mono$genes_in_mothers_side, y)
chi1 <- chisq.test(tabla1)
chi1

# 2. Herencia por parte paterna
tabla2 <- table(datos_mono$inherited_from_father, y)
chi2 <- chisq.test(tabla2)
chi2

# 3. Gen materno
tabla3 <- table(datos_mono$maternal_gene, y)
chi3 <- chisq.test(tabla3)
chi3

# 4. Gen paterno
tabla4 <- table(datos_mono$paternal_gene, y)
chi4 <- chisq.test(tabla4)
chi4

# 5. Asfixia durante el nacimiento
tabla5 <- table(datos_mono$birth_asphyxia, y)
chi5 <- chisq.test(tabla5)
chi5

# 6. Ácido fólico
tabla6 <- table(datos_mono$folic_acid_details_peri_conceptional, y)
chi6 <- chisq.test(tabla6)
chi6

# 7. Enfermedades maternas graves
tabla7 <- table(datos_mono$h_o_serious_maternal_illness, y)
chi7 <- chisq.test(tabla7)
chi7

# 8. Exposición a radiación
tabla8 <- table(datos_mono$h_o_radiation_exposure_x_ray, y)
chi8 <- chisq.test(tabla8)
chi8

# 9. Consumo de sustancias
tabla9 <- table(datos_mono$h_o_substance_abuse, y)
chi9 <- chisq.test(tabla9)
chi9

# 10. Concepción asistida
tabla10 <- table(datos_mono$assisted_conception_ivf_art, y)
chi10 <- chisq.test(tabla10)
chi10

# 11. Anomalías en embarazos anteriores
tabla11 <- table(datos_mono$history_of_anomalies_in_previous_pregnancies, y)
chi11 <- chisq.test(tabla11)
chi11

# 12. Defectos congénitos
tabla12 <- table(datos_mono$birth_defects, y)
chi12 <- chisq.test(tabla12)
chi12

# 13. Resultado del análisis sanguíneo
tabla13 <- table(datos_mono$blood_test_result, y)
chi13 <- chisq.test(tabla13)
chi13

