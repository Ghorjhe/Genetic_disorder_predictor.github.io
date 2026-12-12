datos_pulidos
table(datos_pulidos$genetic_disorder, useNA = "ifany")



datos_binarios <- datos_pulidos %>%
  filter(!is.na(genetic_disorder)) %>%
  mutate(
    monogenica = ifelse(
      genetic_disorder == "Single-gene inheritance diseases",
      1, 0
    )
  )
3. Comprobar que está bien creado
table(datos_binarios$monogenica)

prop.table(table(datos_binarios$monogenica)) * 100

Deberíamos obtener:
  - 0: 11.671 pacientes.
- 1: 7.291 pacientes.


#Objetivo de clasificación definido
#Cuando me pases el resultado, continuaremos con la preparación de las variables predictoras y la división entre entrenamiento y prueba.

#División 80 % entrenamiento y 20 % prueba

set.seed(123)

datos_binarios <- datos_binarios %>%
  mutate(indice = row_number())

train <- datos_binarios %>%
  group_by(monogenica) %>%
  slice_sample(prop = 0.8) %>%
  ungroup()

test <- anti_join(
  datos_binarios,
  train,
  by = "indice"
)



Comprobar los porcentajes

prop.table(table(train$monogenica)) * 100

prop.table(table(test$monogenica)) * 100



Siguiente paso: preparar los datos para la regresión logística
Vamos a utilizar las variables predictoras disponibles, excluyendo:
  - genetic_disorder, porque hemos creado la variable objetivo a partir de ella.
- disorder_subclass, porque contiene información directamente relacionada con el diagnóstico que queremos predecir.
- indice, porque solo sirve para identificar las filas.


datos_modelo <- datos_binarios %>%
  select(
    -genetic_disorder,
    -disorder_subclass,
    -indice
  )
names(datos_modelo)


str(datos_modelo)
colSums(is.na(datos_modelo))


Para evitar perder muchos pacientes, vamos a sustituir los valores ausentes de las variables numéricas por su mediana.

La mediana es un valor central y resulta menos sensible a valores extremos que la media.

library(tidyr)
train <- train %>%
  mutate(
    patient_age = replace_na(patient_age, median(patient_age, na.rm = TRUE)),
    mothers_age = replace_na(mothers_age, median(mothers_age, na.rm = TRUE)),
    fathers_age = replace_na(fathers_age, median(fathers_age, na.rm = TRUE)),
    no_of_previous_abortion = replace_na(
      no_of_previous_abortion,
      median(no_of_previous_abortion, na.rm = TRUE)
    ),
    white_blood_cell_count_thousand_per_microliter =
      replace_na(
        white_blood_cell_count_thousand_per_microliter,
        median(white_blood_cell_count_thousand_per_microliter, na.rm = TRUE)
      )
  )


test <- test %>%
  mutate(
    patient_age = replace_na(patient_age, median(train$patient_age)),
    mothers_age = replace_na(mothers_age, median(train$mothers_age)),
    fathers_age = replace_na(fathers_age, median(train$fathers_age)),
    no_of_previous_abortion = replace_na(no_of_previous_abortion, median(train$no_of_previous_abortion)),
    white_blood_cell_count_thousand_per_microliter = replace_na(
      white_blood_cell_count_thousand_per_microliter,
      median(train$white_blood_cell_count_thousand_per_microliter)
    )
  )


sum(is.na(train))
sum(is.na(test))


hay valores perdidos 

train <- train %>%
  select(-disorder_subclass)

test <- test %>%
  select(-disorder_subclass)


modelo_logistico <- glm(
  monogenica ~ patient_age +
    genes_in_mothers_side +
    inherited_from_father +
    maternal_gene +
    paternal_gene +
    blood_cell_count_mc_l +
    mothers_age +
    fathers_age +
    status +
    respiratory_rate_breaths_min +
    heart_rate_rates_min +
    follow_up +
    gender +
    birth_asphyxia +
    autopsy_shows_birth_defect_if_applicable +
    place_of_birth +
    folic_acid_details_peri_conceptional +
    h_o_serious_maternal_illness +
    h_o_radiation_exposure_x_ray +
    h_o_substance_abuse +
    assisted_conception_ivf_art +
    history_of_anomalies_in_previous_pregnancies +
    no_of_previous_abortion +
    birth_defects +
    white_blood_cell_count_thousand_per_microliter +
    blood_test_result,
  data = train,
  family = binomial
)

summary(modelo_logistico)
