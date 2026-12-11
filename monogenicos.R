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
datos_mono <- datos_mono %>%
  mutate(
    heart_rate_rates_min = datos_pulidos$heart_rate_rates_min[
      match(rownames(datos_mono), rownames(datos_pulidos))
    ]
  )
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

vars_numericas <- datos_mono %>%
  select(where(is.numeric)) %>%
  names()

vars_numericas <- vars_numericas[!is.na(vars_numericas)]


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
 

# vamos con la numericas
# 1. Recuento de células sanguíneas
kw1 <- kruskal.test(datos_mono[[vars_numericas[1]]] ~ y)
kw1


# 1. Recuento de células sanguíneas
kw1 <- kruskal.test(datos_mono[[vars_numericas[1]]] ~ y)
kw1

# 2. Recuento de glóbulos blancos
kw2 <- kruskal.test(datos_mono[[vars_numericas[2]]] ~ y)
kw2

# 3. Edad de la madre
kw3 <- kruskal.test(datos_mono[[vars_numericas[3]]] ~ y)
kw3

# 4. Edad del padre
kw4 <- kruskal.test(datos_mono[[vars_numericas[4]]] ~ y)
kw4

# 5. Número de abortos anteriores
kw5 <- kruskal.test(datos_mono[[vars_numericas[5]]] ~ y)
kw5

# 6. Edad del paciente
kw6 <- kruskal.test(datos_mono[[vars_numericas[6]]] ~ y)
kw6







# Valores p de Chi-cuadrado
p_chi <- c(
  chi1$p.value, chi2$p.value, chi3$p.value,
  chi4$p.value, chi5$p.value, chi6$p.value,
  chi7$p.value, chi8$p.value, chi9$p.value,
  chi10$p.value, chi11$p.value, chi12$p.value,
  chi13$p.value
)

# Valores p de Kruskal-Wallis
p_kw <- c(
  kw1$p.value, kw2$p.value, kw3$p.value,
  kw4$p.value, kw5$p.value, kw6$p.value
)

# Mostrar resultados
p_chi
p_kw


tabla1
chi1$expected
chi1$parameter

tabla4
chi4$expected
chi4$parameter


# ya sabemos quienes quienes tienen asociacion . vamos a mirar cuanta



tabla2 <- table(datos_mono$inherited_from_father, y)

chi2 <- chisq.test(tabla2)

V2 <- sqrt(
  as.numeric(chi2$statistic) /
    (sum(tabla2) * min(nrow(tabla2)-1, ncol(tabla2)-1))
)

V2

tabla3 <- table(datos_mono$maternal_gene, y)

chi3 <- chisq.test(tabla3)

V3 <- sqrt(
  as.numeric(chi3$statistic) /
    (sum(tabla3) * min(nrow(tabla3)-1, ncol(tabla3)-1))
)

V3

# modelizacion

datos_modelo <- datos_mono %>%
  select(
    disorder_subclass,
    inherited_from_father,
    maternal_gene
  ) %>%
  na.omit() %>%
  mutate(
    disorder_subclass = factor(disorder_subclass),
    inherited_from_father = factor(inherited_from_father),
    maternal_gene = factor(maternal_gene)
  )
table(datos_modelo$disorder_subclass)




#  set.seed(123)

indices <- split(
  seq_len(nrow(datos_modelo)),
  datos_modelo$disorder_subclass
)

indices_train <- unlist(
  lapply(indices, function(x) {
    sample(x, size = floor(0.8 * length(x)))
  })
)

train <- datos_modelo[indices_train, ]
test <- datos_modelo[-indices_train, ]

install.packages("nnet")
library("nnet")
#Modelo 1: enfermedad frente a herencia paterna
model1 <- multinom(
  disorder_subclass ~ inherited_from_father,
  data = train,
  trace = FALSE
)

summary(model1)

aic1 <- AIC(model1)
aic1


# modelo 2
model2 <- multinom(
  disorder_subclass ~ maternal_gene,
  data = train,
  trace = FALSE
)

summary(model2)

aic2 <- AIC(model2)
 # modelo 3
model3 <- multinom(
  disorder_subclass ~ inherited_from_father + maternal_gene,
  data = train,
  trace = FALSE
)

summary(model3)

aic3 <- AIC(model3)


#predicion de modelo 1
pred1 <- predict(model1, newdata = test)

table(
  observado = test$disorder_subclass,
  predicho = pred1
)

acc1 <- mean(pred1 == test$disorder_subclass)
acc1
#predict modelo 2


pred2 <- predict(model2, newdata = test)

table(
  observado = test$disorder_subclass,
  predicho = pred2
)

acc2 <- mean(pred2 == test$disorder_subclass)

acc2

# modelo 3
pred3 <- predict(model3, newdata = test)

table(
  observado = test$disorder_subclass,
  predicho = pred3
)

acc3 <- mean(pred3 == test$disorder_subclass)
acc3

resultados_modelos <- data.frame(
    modelo = c("Modelo 1", "Modelo 2", "Modelo 3"),
   AIC = c(aic1, aic2, aic3),
    precision = c(acc1, acc2, acc3)
   )
resultados_modelos %>%
     mutate(
         precision = scales::percent(precision, accuracy = 0.1)
       )

#Comprobar la matriz de confusión del modelo 3
table(
  observado = test$disorder_subclass,
  predicho = pred3
)

install.packages("caret")
library(caret)

confusionMatrix(
  pred3,
  test$disorder_subclass
)
# porque no detecta la hemacritosis

# Distribución en entrenamiento
table(train$disorder_subclass)

prop.table(table(train$disorder_subclass)) * 100

# Distribución en prueba
table(test$disorder_subclass)

prop.table(table(test$disorder_subclass)) * 100



#Paso 1. Comprobar la distribución de las variables

table(
  train$inherited_from_father,
  train$disorder_subclass                        
)


table(
  train$maternal_gene,
  train$disorder_subclass
)

prop.table(
  table(train$inherited_from_father,
        train$disorder_subclass),
  margin = 2
) * 100




# tarea 3

m
