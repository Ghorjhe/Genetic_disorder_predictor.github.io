Predictor de Desórdenes Genéticos
================
Jorge Pérez Soriano, Miguel Prior Membrives y Jose Manuel Marente Mesa
2026-12-16

<img src="logo_uco.png" style="width:50.0%" /> <style> body { font-size:
15px; line-height: 1.65; color: \#2c3e50; } h1, h2, h3 { font-weight:
600; color: \#1a252f; } h1 { border-bottom: 2px solid \#18bc9c;
padding-bottom: 6px; margin-top: 36px; } .box-bio { background-color:
\#f4fbf9; border-left: 5px solid \#18bc9c; padding: 14px 18px; margin:
18px 0; border-radius: 0 6px 6px 0; } .box-ext { background-color:
\#fef9f3; border-left: 5px solid \#e67e22; padding: 12px 18px; margin:
16px 0; border-radius: 0 6px 6px 0; font-size: 14px; } .table {
font-size: 14px; } .table thead th { background-color: \#2c3e50; color:
\#ffffff; } </style>

# Introducción y Diseño Metodológico

Un **trastorno genético** es una afección médica originada por
mutaciones en el ADN o alteraciones en el número y la estructura de los
cromosomas; muchas de estas patologías hereditarias están vinculadas
directamente a variantes génicas que a menudo pasan desapercibidas en
etapas tempranas. En un contexto de crecimiento demográfico en el que se
registra una carga creciente de enfermedades de base genética, la falta
de concienciación sobre el diagnóstico precoz dificulta la intervención
clínica oportuna. Dado que numerosos trastornos presentan un impacto
severo o letal en la población pediátrica, resulta fundamental impulsar
el **cribado genético temprano y prenatal** para respaldar decisiones
orientadas a la prevención, la detección presintomática y el tratamiento
dirigido.

En este estudio se parte de una cohorte original de **22.083 registros
pediátricos** (`train_genetic_disorder.csv`), clasificados en **0
familias genéticas** (*Mitochondrial*, *Single-gene* y *Multifactorial*)
y **0 subclases diagnósticas**, sobre la que posteriormente se aplicará
un proceso de depuración.

# Limpieza de Datos, Procesamiento y Planteamiento de Hipótesis

## Justificación del Uso del Dataset `train`

El conjunto de datos original del estudio se distribuía en dos archivos
(`train` y `test`). Pero para este proyecto se trabaja exclusivamente
con el conjunto **`train`** (`train_genetic_disordersR.csv`), dado que
el archivo `test` original **carece de las variables objetivo**
(`genetic_disorder` y `disorder_subclass`) y está destinado únicamente a
generar predicciones ciegas de competición. Sin etiquetas diagnósticas
reales no es posible ejecutar pruebas estadísticas concluyentes.

## Limpieza de Datos y Criterios de Exclusión de Variables

Para garantizar el rigor clínico y la interpretabilidad biológica del
estudio, se depuraron las **45 variables originales** del dataset
`train` excluyendo 17 columnas:

- **Identificadores y datos administrativos sin valor biológico (7
  variables):** códigos de paciente (`patient_id`), nombres propios
  (`patient_first_name`, `family_name`), apellidos paternos
  (`fathers_name`), nombres o direcciones de centros hospitalarios
  (`institute_name`, `location_of_institute`) y registros de
  consentimiento (`parental_consent`).
- **Variables sin anotación clínica especificada (`Symptom 1–5`) y
  variables de varianza cero (`Test 1–5`):** aunque los indicadores
  sintomáticos anonimizados concentran un peso estadístico elevado en
  entornos de competición, carecen de definición médica explícita y no
  permiten formular ni contrastar hipótesis fisiopatológicas
  interpretables.

De forma complementaria, se aplicaron transformaciones sobre la tabla de
datos, para su depuración y estandarización:

- **Estandarización de valores desconocidos:** Construcción de una misma
  regla para los registros de las variables con valores desconocidos.
  Utilizando el valor `Unknonw` en variables categóricas y `NA` para
  variables numéricas. Con la excepción de nuestras variables respuesta
  `genetic_disorder` y `disorder_subclass`, que deben ser calsificadas
  con el registro `NA`, de otra forma estariamos creando una enfermedad
  nueva a ojos del lenguaje estadístico.

- **Filtrado de objetivos vacíos:** Eliminación exclusiva de los
  registros sin diagnóstico en ninguna de las dos variables objetivo
  (`is.na(genetic_disorder) & is.na(disorder_subclass)`), descartando
  las filas vacías y los 266 pacientes sin etiqueta.

Conseguimos asi el Dataset con los datos pulido (`datos_pulidos.rds`):

### Variables Objetivo

| Variable en R | Tipo | Valores / Categorías | Descripción clínica |
|:---|:---|:---|:---|
| `genetic_disorder` | Categórica (3) | *Mitochondrial*, *Single-gene*, *Multifactorial* | Familia principal de herencia genética (diana primaria del estudio). |
| `disorder_subclass` | Categórica (9) | *Leigh syndrome*, *Mitochondrial myopathy*, *Cystic fibrosis*, *Tay-Sachs*, *Diabetes*, *Hemochromatosis*, *LHON*, *Alzheimer’s*, *Cancer* | Patología específica diagnosticada (diana secundaria del estudio). |

Tabla 1: Descripción de las variables objetivo del estudio.

### Herencia Genética

| Variable en R | Tipo | Valores / Categorías | Descripción clínica |
|:---|:---|:---|:---|
| `genes_in_mothers_side` | Binaria | `Yes`, `No` | Antecedentes de genes o trastornos hereditarios en la rama familiar materna. |
| `inherited_from_father` | Categórica | `Yes`, `No`, `Unknown` | Constancia de herencia genética transmitida desde la rama familiar paterna. |
| `maternal_gene` | Categórica | `Yes`, `No`, `Unknown` | Indicación de variante o gen alterado de origen materno en el registro del paciente. |
| `paternal_gene` | Binaria | `Yes`, `No` | Indicación de variante o gen alterado de origen paterno en el registro del paciente. |

Tabla 2: Descripción de los indicadores de herencia genética.

### Analítica Sanguínea

| Variable en R | Tipo | Valores / Rango | Descripción clínica |
|:---|:---|:---|:---|
| `blood_cell_count_mc_l` | Numérica | Continua (mcL) | Recuento de glóbulos rojos (eritrocitos) por microlitro de sangre. |
| `white_blood_cell_count_thousand_per_microliter` | Numérica | Continua (miles/$\mu$L) | Recuento de glóbulos blancos (leucocitos) en miles por microlitro. |
| `blood_test_result` | Categórica | `normal`, `slightly abnormal`, `abnormal`, `inconclusive`, `Unknown` | Valoración clínica global del hemograma de laboratorio. |

Tabla 3: Descripción de las variables de analítica sanguínea.

### Constantes y Clínica

| Variable en R | Tipo | Valores / Categorías | Descripción clínica |
|:---|:---|:---|:---|
| `patient_age` | Numérica | Entera (0 a 14 años) | Edad del paciente pediátrico en el momento del registro. |
| `gender` | Categórica | `Male`, `Female`, `Ambiguous`, `Unknown` | Sexo biológico registrado en la historia clínica. |
| `respiratory_rate_breaths_min` | Categórica | `Normal (30-60)`, `Tachypnea`, `Unknown` | Frecuencia respiratoria: normal o taquipnea. |
| `heart_rate_rates_min` | Categórica | `Normal`, `Tachycardia`, `Unknown` | Frecuencia cardíaca: normal o taquicardia. |
| `birth_asphyxia` | Categórica | `Yes`, `No`, `Unknown` | Presencia de hipoxia o asfixia perinatal en el parto. |
| `birth_defects` | Categórica | `Singular`, `Multiple`, `Unknown` | Malformaciones congénitas detectadas al nacer. |
| `follow_up`\* | Categórica | `High`, `Low`, `Unknown` | Nivel de seguimiento clínico (excluida de modelos presintomáticos). |
| `status`\* | Binaria | `Alive`, `Deceased` | Estado vital en el último registro (excluida de modelos presintomáticos). |
| `autopsy_shows_birth_defect_if_applicable`\* | Categórica | `Yes`, `No`, `None`, `Not applicable`, `Unknown` | Hallazgo en autopsia (excluida de modelos presintomáticos). |

Tabla 4: Descripción de las constantes vitales y variables clínicas.

### Antecedentes Prenatales

| Variable en R | Tipo | Valores / Rango | Descripción clínica |
|:---|:---|:---|:---|
| `mothers_age` | Numérica | Entera (18 a 51 años) | Edad de la madre en el momento de la gestación. |
| `fathers_age` | Numérica | Entera (20 a 64 años) | Edad del padre en el momento de la gestación. |
| `place_of_birth` | Categórica | `Institute`, `Home`, `Unknown` | Lugar del nacimiento: centro hospitalario o domicilio. |
| `folic_acid_details_peri_conceptional` | Categórica | `Yes`, `No`, `Unknown` | Suplementación materna con ácido fólico periconcepcional. |
| `h_o_serious_maternal_illness` | Categórica | `Yes`, `No`, `Unknown` | Historial (*History Of*) de enfermedades maternas graves durante el embarazo. |
| `h_o_radiation_exposure_x_ray` | Categórica | `Yes`, `No`, `Not applicable`, `Unknown` | Exposición materna a radiación ionizante (rayos X). |
| `h_o_substance_abuse` | Categórica | `Yes`, `No`, `Not applicable`, `Unknown` | Antecedentes maternos de consumo de sustancias tóxicas. |
| `assisted_conception_ivf_art` | Categórica | `Yes`, `No`, `Unknown` | Concepción mediante técnicas de reproducción asistida (FIV / TRA). |
| `history_of_anomalies_in_previous_pregnancies` | Categórica | `Yes`, `No`, `Unknown` | Antecedentes de anomalías congénitas en embarazos previos. |
| `no_of_previous_abortion` | Numérica | Entera (0 a 4) | Número de abortos espontáneos o interrupciones previas. |

Tabla 5: Descripción de los antecedentes prenatales y parentales.

A continuación se documenta el script reproducible de limpieza
(`Limpieza_de_DATASET.R`) ejecutado en la fase previa para generar el
archivo `datos_pulidos.rds`:

## Procesamiento Analítico del Dataset depurado

Ya tenemos nuestros datos limpios para su procesamiento analítico,
constituidos por **20.745 pacientes × 28 variables**

Se siguieron 4 criterios para el procesamiento analítico del Dataset

- Se reconstruyeron de forma determinista las 1.783 etiquetas ausentes
  de `genetic_disorder` a partir de `disorder_subclass` utilizando un
  mapa determinista.

- Se aplicó `droplevels()` para depurar niveles de factor vacíos (como
  `"Unknown"` sin observaciones en `genes_in_mothers_side` y
  `paternal_gene`) que producirían indeterminaciones en `chisq.test()`.

- Para cada familia se reordenó la referencia con `relevel()` de modo
  que los modelos logísticos estimen directamente la probabilidad de
  presencia del trastorno.

- Creción de una nueva variable `carga_genetica`, la cual suma las 4
  variables de antecendentes hereditarios, que será muy útil en análisis
  posteriores.

## Hipótesis fundamentales del Estudio

- **$H_P$ (Viabilidad predictiva global):** Las variables clínicas,
  hematológicas, prenatales y de antecedentes hereditarios permiten
  clasificar las 3 familias (`genetic_disorder`) y las 9 subclases
  (`disorder_subclass`) con una precisión fuera de muestra superior a la
  del clasificador mayoritario (*baseline*).
- **$H_{E1}$ (Trastornos mitocondriales):** Los indicadores de
  transmisión materna (`genes_in_mothers_side`, `maternal_gene`) se
  asociarán positivamente con los trastornos mitocondriales (*Leigh
  syndrome*, *Mitochondrial myopathy*, *LHON*), reflejándose en *Odds
  Ratios* superiores a 1.
- **$H_{E2}$ (Trastornos monogénicos):** La discriminación de las
  enfermedades monogénicas (*Cystic fibrosis*, *Tay-Sachs*,
  *Hemochromatosis*) dependerá tanto de los antecedentes hereditarios
  parentales como de parámetros clínicos y hematológicos.
- **$H_{E3}$ (Trastornos multifactoriales):** La prevalencia del grupo
  multifactorial (*Diabetes*, *Alzheimer’s*, *Cancer*) aumentará de
  forma aditiva conforme se acumulen antecedentes positivos
  (`carga_genetica` de 0 a 4).
- **$H_{E4}$ (Estructura jerárquica del error):** En la clasificación
  global de las 9 subclases, los errores tenderán a concentrarse dentro
  de la misma familia genética en mayor proporción que la esperable por
  azar.

# Desequilibrio de clases

## Bondad de Ajuste ($\chi^2$ de una variable)

Contrastamos si las categorías diagnósticas se distribuyen de manera
equiparable en la cohorte:

- **$H_0$:** La muestra se ajusta a una distribución teórica uniforme
  ($p = 1/3$ en 3 familias; $p = 1/9$ en 9 subclases).
- **$H_1$:** La muestra no se ajusta a la distribución uniforme (existe
  desequilibrio de clases).

| Familia                                      | Pacientes | Porcentaje |
|:---------------------------------------------|----------:|:-----------|
| Mitochondrial genetic inheritance disorders  |     10622 | 51%        |
| Multifactorial genetic inheritance disorders |      2165 | 10%        |
| Single-gene inheritance diseases             |      7958 | 38%        |

Tabla 6: Distribución de las 3 familias genéticas en la cohorte
consolidada (N = 20.745).

<img src="index_files/figure-gfm/chi1_familias_y_subclases-1.png" alt="" style="display: block; margin: auto;" />

    ## 
    ##  Chi-squared test for given probabilities
    ## 
    ## data:  table(gd_pr$genetic_disorder)
    ## X-squared = 5407.4, df = 2, p-value < 2.2e-16

<img src="index_files/figure-gfm/chi1_familias_y_subclases-2.png" alt="" style="display: block; margin: auto;" />

    ## 
    ##  Chi-squared test for given probabilities
    ## 
    ## data:  table(gd_sub$disorder_subclass)
    ## X-squared = 11785, df = 8, p-value < 2.2e-16

Se rechaza $H_0$ en ambos niveles ($\chi^2 = 5407.4$ en familias y
$\chi^2 = 11785.5$ en subclases, $p < 2{,}2 \times 10^{-16}$): la
cohorte presenta un marcado desequilibrio, con la familia mitocondrial
superando el 51 % y subclases minoritarias como *Cancer* (`n = 92`) o
*Alzheimer’s* (`n = 148`) por debajo del 1 %.

------------------------------------------------------------------------

# Trastornos Mitocondriales ($H_{E1}$)

## Pruebas de Independencia en Entrenamiento: Chi-cuadrado y t-test (Mitocondrial vs. No Mitocondrial)

- **$H_0$:** Los predictores categóricos y numéricos son independientes
  de pertenecer a la familia mitocondrial.
- **$H_1$:** Existe asociación significativa entre al menos un predictor
  (en particular los indicadores de herencia materna
  `genes_in_mothers_side` y `maternal_gene`) y el diagnóstico
  mitocondrial.

Para evitar fuga de datos (*data leakage*) en la selección de variables,
la partición aleatoria 80 % entrenamiento (`tr_gd`) / 20 % prueba
(`te_gd`) se realiza **antes** de lanzar las pruebas de independencia,
calculando todos los contrastes $\chi^2$ y *t-test* exclusivamente sobre
`tr_gd`.

| Variable categórica          | X-squared |  df | p-value  |
|:-----------------------------|----------:|----:|:---------|
| paternal_gene                |     12.28 |   1 | 0.000459 |
| genes_in_mothers_side        |      7.15 |   1 | 0.007486 |
| inherited_from_father        |      4.90 |   2 | 0.086300 |
| blood_test_result            |      7.09 |   4 | 0.130967 |
| respiratory_rate_breaths_min |      3.71 |   2 | 0.156324 |
| maternal_gene                |      3.48 |   2 | 0.175914 |
| status                       |      1.61 |   1 | 0.205133 |
| assisted_conception_ivf_art  |      2.29 |   2 | 0.317479 |

Tabla 7: Top 8 pruebas Chi-cuadrado en entrenamiento (80 %):
Mitocondrial vs. No Mitocondrial.

<img src="index_files/figure-gfm/mito_independencia-1.png" alt="" style="display: block; margin: auto;" />

| Variable | Media_No_Mito | Media_Mito | t_value | p_value |
|:---|---:|---:|---:|:---|
| patient_age | 6.984 | 6.991 | -0.105 | 0.916 |
| blood_cell_count_mc_l | 4.897 | 4.899 | -0.643 | 0.521 |
| mothers_age | 34.456 | 34.522 | -0.365 | 0.715 |
| fathers_age | 41.968 | 41.757 | 0.891 | 0.373 |
| no_of_previous_abortion | 1.997 | 2.014 | -0.737 | 0.461 |
| white_blood_cell_count_thousand_per_microliter | 7.503 | 7.508 | -0.111 | 0.912 |
| carga_genetica | 1.942 | 1.863 | 4.864 | \<0.0001 |

Tabla 8: Pruebas t de Welch en entrenamiento (80 %) para variables
numéricas (Mitocondrial vs. No Mitocondrial).

<img src="index_files/figure-gfm/mito_independencia-2.png" alt="" style="display: block; margin: auto;" />

**Lectura del cribado (en entrenamiento, $n = 16.596$):**

- **Variables categóricas ($\chi^2$) y magnitud real del efecto:** Al
  realizar 20 pruebas $\chi^2$ simultáneas al nivel $\alpha = 0{,}05$
  cabe esperar alrededor de un falso positivo por azar, por lo que
  asociaciones marginales como `blood_test_result` (`p = 0.131`) deben
  interpretarse con cautela. Incluso en las variables hereditarias con
  menor *p*-valor, las diferencias absolutas son muy reducidas: en
  `genes_in_mothers_side`, la proporción de `"Yes"` cambia apenas
  **-2.05 puntos porcentuales** (58.44 % en mitocondriales frente a
  60.49 % en no mitocondriales), y en `maternal_gene` la diferencia es
  de **-1.43 puntos porcentuales**.
- **Biomarcadores numéricos frente a `carga_genetica` (*t-test*):**
  Ninguno de los seis biomarcadores numéricos biológicos presenta
  diferencias significativas ($p > 0{,}15$). En cambio, el índice
  compuesto **`carga_genetica`** sí resulta altamente significativo
  ($t = 4.864$, $p = 1.16e-06$): los pacientes mitocondriales acumulan
  una media **menor** de antecedentes genéticos positivos (**1.863**
  frente a **1.942** en no mitocondriales). Aunque la brecha absoluta es
  pequeña ($\approx 0{,}08$ indicadores sobre 4), su signo contrario al
  esperado es el resultado exploratorio que contradice más directamente
  a $H_{E1}$ y refleja la mayor concentración de antecedentes positivos
  en el grupo multifactorial.

## Modelos GLM Incrementales (Mitocondrial vs. No Mitocondrial)

Para contrastar de forma explícita **las dos variables maternas
planteadas en $H_{E1}$** (`genes_in_mothers_side` y `maternal_gene`), se
ajustan cinco modelos logísticos incrementales sobre `tr_gd` y se
evalúan fuera de muestra en `te_gd` (20 %):

| Modelo   | Variables explicativas            | Precisión (test) | AIC (train) |
|:---------|:----------------------------------|:-----------------|------------:|
| Modelo 1 | paternal_gene                     | 50.7%            |     22990.2 |
| Modelo 2 | \+ inherited_from_father          | 52.5%            |     22990.7 |
| Modelo 3 | \+ genes_in_mothers_side          | 52.9%            |     22985.3 |
| Modelo 4 | \+ maternal_gene (4 hereditarias) | 53.2%            |     22986.9 |
| Modelo 5 | \+ blood_test_result              | 52.5%            |     22988.1 |

Tabla 9: Comparativa de precisión (test 20 %) y AIC (entrenamiento) —
Trastornos Mitocondriales.

| term                         | estimate | p.value   |    OR | Cambio_pct |
|:-----------------------------|---------:|:----------|------:|-----------:|
| (Intercept)                  |   0.1878 | \< 0.0001 | 1.207 |      20.66 |
| paternal_geneYes             |  -0.1048 | 0.000883  | 0.900 |      -9.95 |
| inherited_from_fatherYes     |  -0.0590 | 0.066171  | 0.943 |      -5.73 |
| inherited_from_fatherUnknown |  -0.0536 | 0.697905  | 0.948 |      -5.22 |
| genes_in_mothers_sideYes     |  -0.0812 | 0.010679  | 0.922 |      -7.80 |
| maternal_geneYes             |  -0.0506 | 0.132132  | 0.951 |      -4.94 |
| maternal_geneUnknown         |  -0.0087 | 0.862908  | 0.991 |      -0.86 |

Tabla 10: Coeficientes y Odds Ratios (%) del Modelo 4 con los 4
indicadores hereditarios (Mitocondrial vs. Resto).

|                 | No Mitocondrial | Mitocondrial |
|:----------------|----------------:|-------------:|
| No Mitocondrial |             674 |         1337 |
| Mitocondrial    |             604 |         1534 |

Tabla 11: Matriz de confusión en prueba del Modelo 4 (umbral 0,5).

**Interpretación frente a $H_{E1}$:**

- **Ambas variables maternas contradicen $H_{E1}$:** En el Modelo 4,
  tanto `genes_in_mothers_sideYes` ($\text{OR} = 0.922$, cambio = -7.8
  %, $p = 0.010679$) como `maternal_geneYes` ($\text{OR} = 0.951$,
  cambio = -4.94 %, $p = 0.132132$) presentan **dirección negativa** (y
  añadir `blood_test_result` en el Modelo 5 apenas altera el AIC ni la
  precisión).
- **Magnitud del efecto y utilidad predictiva nula:** Aunque la
  dirección de ambos coeficientes y del *t-test* de `carga_genetica`
  **refuta $H_{E1}$** a escala familiar, el tamaño de la diferencia es
  mínimo ($\approx 2$ puntos porcentuales) y carece de utilidad
  predictiva práctica: la precisión en prueba del Modelo 4 (53%)
  prácticamente iguala al *baseline* mayoritario (52%).

## Análisis Intrafamiliar Mitocondrial: *LHON* frente a *Leigh* y *Miopatía*

Restringiendo el análisis a los pacientes mitocondriales con subclase
confirmada (`n = 9.702`), realizamos de nuevo la partición 80/20
(`tr_mi_sub` / `te_mi_sub`) **antes** del cribado estadístico y
evaluamos si los indicadores hereditarios separan internamente sus tres
patologías:

| Variable              | X_squared |  df | p_value  |
|:----------------------|----------:|----:|:---------|
| genes_in_mothers_side |     80.55 |   2 | 3.23e-18 |
| inherited_from_father |     89.19 |   4 | 1.96e-18 |
| maternal_gene         |    100.19 |   4 | 8.97e-21 |
| paternal_gene         |     89.74 |   2 | 3.26e-20 |

Tabla 12: Pruebas Chi-cuadrado (entrenamiento 80 %) de las variables
hereditarias entre las 3 subclases mitocondriales.

<img src="index_files/figure-gfm/mito_intrafamiliar-1.png" alt="" style="display: block; margin: auto;" />

    ## 
    ##  Welch Two Sample t-test
    ## 
    ## data:  tr_mi_sub$carga_genetica by tr_mi_sub$es_lhon
    ## t = -17.735, df = 564.02, p-value < 2.2e-16
    ## alternative hypothesis: true difference in means between group Otra_Mitocondrial and group LHON is not equal to 0
    ## 95 percent confidence interval:
    ##  -0.8610747 -0.6893628
    ## sample estimates:
    ## mean in group Otra_Mitocondrial              mean in group LHON 
    ##                        1.816994                        2.592213

| term                         | estimate | p.value   |   OR | Cambio_pct |
|:-----------------------------|---------:|:----------|-----:|-----------:|
| (Intercept)                  |   -4.645 | 8.48e-206 | 0.01 |      -99.0 |
| genes_in_mothers_sideYes     |    0.888 | 9.65e-16  | 2.43 |      143.1 |
| inherited_from_fatherYes     |    0.734 | 2.71e-14  | 2.08 |      108.4 |
| inherited_from_fatherUnknown |   -0.370 | 5.35e-01  | 0.69 |      -30.9 |
| maternal_geneYes             |    0.926 | 6.17e-16  | 2.52 |      152.3 |
| maternal_geneUnknown         |    0.502 | 3.26e-03  | 1.65 |       65.2 |
| paternal_geneYes             |    0.832 | 1.76e-17  | 2.30 |      129.8 |

Tabla 13: Odds Ratios (%) del GLM binario para LHON frente a Leigh y
Miopatía.

> **Efecto del umbral de decisión en clases minoritarias:** Con el
> umbral estándar `0,5`, la probabilidad máxima estimada para *LHON* es
> 0.22, por lo que el clasificador no predice ningún caso positivo
> (precisión aparente = 94%, sensibilidad = 0 %). Al situar el umbral en
> la prevalencia de entrenamiento (6%), el modelo identifica **80 de los
> 119 casos reales de LHON** (67% de sensibilidad).

> **Lectura biológica (Mitocondriales):** Dentro de la familia
> mitocondrial la señal hereditaria es marcada:
> `genes_in_mothers_sideYes` incrementa los *odds* de *LHON* en un
> **+143.1 %** ($\text{OR} = 2.43$) y `maternal_geneYes` en un **+152.3
> %**. Sin embargo, `paternal_geneYes` (+129.8 %) e
> `inherited_from_fatherYes` (+108.4 %) ejercen un efecto comparable en
> una enfermedad clásicamente matrilineal del ADN mitocondrial,
> confirmando el componente sintético de los datos.

------------------------------------------------------------------------

# Trastornos Monogénicos ($H_{E2}$)

## Pruebas de Independencia: Chi-cuadrado y t-test (Monogénica vs. No Monogénica)

| Variable categórica   | X-squared |  df | p-value   |
|:----------------------|----------:|----:|:----------|
| genes_in_mothers_side |     29.76 |   1 | \< 0.0001 |
| inherited_from_father |     30.07 |   2 | \< 0.0001 |
| maternal_gene         |     22.30 |   2 | \< 0.0001 |
| paternal_gene         |      9.39 |   1 | 0.00219   |
| blood_test_result     |     13.16 |   4 | 0.01052   |
| place_of_birth        |      2.94 |   2 | 0.22972   |
| follow_up             |      2.86 |   2 | 0.23958   |
| birth_defects         |      2.69 |   2 | 0.26080   |

Tabla 14: Top 8 pruebas Chi-cuadrado: Monogénica vs. No Monogénica.

| Variable | Media_No_Mono | Media_Mono | t_value | p_value |
|:---|---:|---:|---:|:---|
| patient_age | 6.962 | 6.990 | -0.446 | 0.656 |
| blood_cell_count_mc_l | 4.900 | 4.898 | 0.533 | 0.594 |
| mothers_age | 34.504 | 34.551 | -0.286 | 0.775 |
| fathers_age | 41.896 | 42.016 | -0.552 | 0.581 |
| no_of_previous_abortion | 2.014 | 1.977 | 1.763 | 0.0779 |
| white_blood_cell_count_thousand_per_microliter | 7.481 | 7.497 | -0.407 | 0.684 |
| carga_genetica | 1.951 | 1.825 | 8.486 | \<0.0001 |

Tabla 15: Pruebas t de Welch para variables numéricas (Monogénica vs. No
Monogénica).

## Modelos GLM Incrementales Inter-familiares (Monogénica vs. Resto)

| Modelo   | Variables                | acc_05 |     AIC |
|:---------|:-------------------------|:-------|--------:|
| Modelo 1 | genes_in_mothers_side    | 62%    | 22072.2 |
| Modelo 2 | \+ inherited_from_father | 62%    | 22047.7 |
| Modelo 3 | \+ maternal_gene         | 62%    | 22037.9 |
| Modelo 4 | \+ paternal_gene         | 62%    | 22035.6 |

Tabla 16: Modelos GLM incrementales (Monogénica vs. No Monogénica,
umbral 0,5 en prueba).

|               | No Monogénica | Monogénica |
|:--------------|--------------:|-----------:|
| No Monogénica |          1428 |       1124 |
| Monogénica    |           844 |        753 |

Tabla 17: Matriz de confusión en prueba del Modelo 4 con umbral por
prevalencia (0.383).

Con umbral `0,5`, la probabilidad máxima estimada es 0.449, por lo que
el modelo predice sistemáticamente `"No Monogénica"` (sensibilidad = 0
%). Al ajustar el umbral a la prevalencia (0.383), la precisión en
prueba apenas alcanza **53%**, mostrando que a escala inter-familiar el
grupo monogénico se solapa con el resto.

## Análisis Intrafamiliar Monogénico: *Cystic fibrosis*, *Tay-Sachs* y *Hemochromatosis*

Al analizar exclusivamente los pacientes monogénicos con subclase
confirmada (`n = 7.258`), las cuatro variables hereditarias muestran
asociaciones muy intensas ($\chi^2$ entre 241 y 384, todos
$p < 10^{-50}$), mientras que ningún parámetro clínico o hematológico
resulta significativo. Al construir la secuencia incremental de modelos
GLM para **Fibrosis Quística (*Cystic fibrosis*)** frente al resto de
monogénicas, sí se obtiene una ganancia clara incluso con umbral `0,5`:

| Variable              | X_squared |  df | p_value  |
|:----------------------|----------:|----:|:---------|
| genes_in_mothers_side |    383.50 |   2 | 5.29e-84 |
| inherited_from_father |    332.04 |   4 | 1.32e-70 |
| maternal_gene         |    293.57 |   4 | 2.64e-62 |
| paternal_gene         |    241.75 |   2 | 3.20e-53 |

Tabla 18: Pruebas Chi-cuadrado de los 4 indicadores hereditarios entre
las 3 subclases monogénicas.

<img src="index_files/figure-gfm/mono_intrafamiliar-1.png" alt="" style="display: block; margin: auto;" />

| Modelo   | Variables                | acc   |    AIC |
|:---------|:-------------------------|:------|-------:|
| Modelo 1 | genes_in_mothers_side    | 60.5% | 7707.1 |
| Modelo 2 | \+ inherited_from_father | 62.9% | 7457.0 |
| Modelo 3 | \+ maternal_gene         | 65.7% | 7295.9 |
| Modelo 4 | \+ paternal_gene         | 66.9% | 7132.0 |

Tabla 19: Evolución de precisión (test 20 %, umbral 0,5) y AIC para
Cystic fibrosis vs. Resto Monogénico.

| term                         | estimate | p.value   |   OR | Cambio_pct |
|:-----------------------------|---------:|:----------|-----:|-----------:|
| (Intercept)                  |   -1.814 | 1.81e-151 | 0.16 |      -83.7 |
| genes_in_mothers_sideYes     |    0.917 | 3.35e-55  | 2.50 |      150.2 |
| inherited_from_fatherYes     |    0.885 | 2.97e-50  | 2.42 |      142.4 |
| inherited_from_fatherUnknown |    0.459 | 6.16e-02  | 1.58 |       58.2 |
| maternal_geneYes             |    0.781 | 9.68e-37  | 2.18 |      118.3 |
| maternal_geneUnknown         |    0.476 | 2.44e-07  | 1.61 |       60.9 |
| paternal_geneYes             |    0.739 | 2.10e-37  | 2.09 |      109.3 |

Tabla 20: Odds Ratios (%) del Modelo 4 para Cystic fibrosis frente a
Tay-Sachs y Hemochromatosis.

|                 | Otra_Monogenica | Cystic_fibrosis |
|:----------------|----------------:|----------------:|
| Otra_Monogenica |             668 |             139 |
| Cystic_fibrosis |             342 |             303 |

Tabla 21: Matriz de confusión en prueba del Modelo 4 para Cystic
fibrosis (umbral 0,5).

| Subclase                             | Prevalencia_test | acc   |    AIC |
|:-------------------------------------|:-----------------|:------|-------:|
| Cystic fibrosis (umbral 0,5)         | 44.4%            | 66.9% | 7132.0 |
| Tay-Sachs (umbral 0,5)               | 37.2%            | 61.3% | 7379.0 |
| Hemochromatosis (umbral 0,5)         | 18.4%            | 81.6% | 5148.8 |
| Hemochromatosis (umbral prevalencia) | 18.4%            | 65.1% | 5148.8 |

Tabla 22: Resumen de modelos GLM binarios intrafamiliares en Trastornos
Monogénicos (test 20 %).

> **Lectura biológica (Monogénicas — $H_{E2}$):** Se confirma
> parcialmente $H_{E2}$ en el plano hereditario intrafamiliar: con las
> cuatro variables familiares, el GLM de *Cystic fibrosis* alcanza un
> **67%** de precisión fuera de muestra con umbral `0,5` (más de 11
> puntos por encima del *baseline*) y reduce el AIC en más de 590 puntos
> respecto al modelo de una sola variable. Sin embargo, ninguna variable
> clínica ni hematológica aporta capacidad discriminativa, y la clase
> minoritaria *Hemochromatosis* (17,8 %) requiere ajustar el umbral por
> prevalencia para ser detectada.

------------------------------------------------------------------------

# Trastornos Multifactoriales

Tras recuperar los **180 registros** multifactoriales que carecían de
etiqueta en `genetic_disorder` pero disponían de subclase confirmada, la
cohorte consolidada alcanza **20.745 pacientes**, de los cuales **2.165
(10.44%)** corresponden a trastornos multifactoriales. Constituyen así
la familia minoritaria frente a los grupos mitocondrial y monogénico.

## Cribado Exploratorio: Variables Asociadas ($\chi^2$)

Para identificar qué variables categóricas o antecedentes familiares
distinguen a los pacientes multifactoriales del resto de familias
genéticas, se aplicó la prueba de independencia *χ²*:

| Variable categórica                          |  Chi²  | gl  | p-valor  |
|:---------------------------------------------|:------:|:---:|:--------:|
| genes_in_mothers_side                        | 188.85 |  1  | \<0.0001 |
| inherited_from_father                        | 179.96 |  2  | \<0.0001 |
| paternal_gene                                | 109.85 |  1  | \<0.0001 |
| maternal_gene                                | 114.90 |  2  | \<0.0001 |
| blood_test_result                            | 11.43  |  4  |  0.0221  |
| gender                                       |  6.95  |  3  |  0.0737  |
| birth_defects                                |  4.88  |  2  |  0.0873  |
| history_of_anomalies_in_previous_pregnancies |  3.90  |  2  |  0.1424  |
| h_o_serious_maternal_illness                 |  3.66  |  2  |  0.1604  |
| place_of_birth                               |  3.25  |  2  |  0.1966  |

Tabla 23: Top 10 variables categóricas más asociadas en la prueba Chi²
(Multifactorial).

## Efecto Poligénico Inter-familiar (Carga Genética 0–4)

- **Hipótesis Nula (***H0***):** La prevalencia de trastornos genéticos
  multifactoriales es independiente de la carga hereditaria acumulada
  (tener 0, 1, 2, 3 o 4 antecedentes familiares positivos produce la
  misma proporción de casos multifactoriales).
- **Hipótesis Alternativa (***H1***):** La prevalencia de trastornos
  multifactoriales depende de la carga hereditaria acumulada (aumenta
  significativamente al sumarse factores genéticos maternos y paternos).

| Carga genética (0–4) | Total pacientes | Casos Multifactorial | Prevalencia (%) |
|:--------------------:|:---------------:|:--------------------:|:---------------:|
|          0           |      1801       |          68          |      3.78       |
|          1           |      5588       |         335          |      5.99       |
|          2           |      7415       |         746          |      10.06      |
|          3           |      4712       |         745          |      15.81      |
|          4           |      1229       |         271          |      22.05      |

Tabla 24: Prevalencia de trastornos multifactoriales según la carga
hereditaria acumulada.

<img src="index_files/figure-gfm/grafico_trastornos_multifactoriales-1.png" alt="" style="display: block; margin: auto;" />

    ## 
    ##  Pearson's Chi-squared test
    ## 
    ## data:  table(datos_multi$carga_genetica, datos_multi$multi_etiqueta)
    ## X-squared = 527.49, df = 4, p-value < 2.2e-16

**Interpretación:** El análisis descriptivo muestra que la prevalencia
de trastornos multifactoriales pasa del 3.78 % en pacientes sin
antecedentes familiares positivos (`carga_genetica = 0`) al 22.05 %
cuando se acumulan los cuatro factores hereditarios
(`carga_genetica = 4`), lo que supone multiplicar el riesgo por 5.8.
Además, dado que el estadístico χ² (527.49) tiene un p-valor asociado
menor a 0.05 (p \< 0.001), se rechaza la hipótesis nula de independencia
y se confirma estadísticamente un efecto poligénico aditivo en este
grupo.

## Modelización Binaria Inter-familiar (GLM)

Siguiendo la metodología de regresión logística binomial
(`family = "binomial"`, con `"No Multifactorial"` como categoría de
referencia), se ajustaron dos modelos incrementales para predecir la
pertenencia al grupo multifactorial: el **Modelo 1** con el predictor
individual más significativo (`inherited_from_father`) y el **Modelo 2**
con el índice acumulado `carga_genetica` (0 a 4). Para este último se
comparan dos umbrales de clasificación: el corte estándar de **0,5 (50
%)** y el corte ajustado a la **prevalencia real del trastorno
(10.44%)**:

|                   | No Multifactorial | Multifactorial |
|:------------------|------------------:|---------------:|
| No Multifactorial |             18580 |              0 |
| Multifactorial    |              2165 |              0 |

Tabla 25: Matriz de confusión del Modelo 2 con umbral estándar (p \>=
0,50).

|                   | No Multifactorial | Multifactorial |
|:------------------|------------------:|---------------:|
| No Multifactorial |             13655 |           4925 |
| Multifactorial    |              1149 |           1016 |

Tabla 26: Matriz de confusión del Modelo 2 con umbral ajustado a la
prevalencia (p \>= 0.104).

| Modelo                                  | Precision |   AIC   |
|:----------------------------------------|:---------:|:-------:|
| Modelo 0 (Nulo)                         |  89.56%   | 13883.1 |
| Modelo 1 (inherited_from_father)        |  89.56%   | 13710.9 |
| Modelo 2 (carga_genetica, umbral 0,50)  |  89.56%   | 13371.4 |
| Modelo 2 (carga_genetica, umbral 0.104) |  70.72%   | 13371.4 |

Tabla 27: Comparativa de precisión (Accuracy) y AIC entre modelos GLM y
umbrales.

**Interpretación del modelo:**

- **Impacto estadístico (*Odds Ratio* y AIC):** Cada factor hereditario
  adicional aumenta las *odds* de padecer un trastorno multifactorial en
  un **66.2 %** (`p < 0,001`), y el **AIC se reduce en 511.6 puntos**
  respecto al modelo nulo (de 13883.1 a 13371.4), demostrando que la
  carga genética mejora significativamente el ajuste.
- **Comparativa de umbrales (Tabla 25 vs. Tabla 26):** Con el umbral
  clásico de **0,50** (Tabla 1), la precisión global es del **89.56%**,
  pero ningún paciente supera ese corte y no se detecta ningún caso
  positivo (`0` verdaderos positivos). Al ajustar el umbral a la
  prevalencia poblacional de **0.104** (Tabla 2), el modelo logra
  detectar al **46.9%** de los pacientes multifactoriales (sensibilidad)
  manteniendo un **73.5%** de especificidad, asumiendo una reducción
  esperada en la precisión global (70.72%) por el aumento de falsos
  positivos.

## Contraste de Hipótesis: Subclases Multifactoriales

- **Hipótesis Nula (***H0***):** La distribución de las subclases
  específicas dentro de los trastornos multifactoriales (*Diabetes*,
  *Alzheimer’s* y *Cancer*) es **independiente** del grado de carga
  hereditaria acumulada (0 a 4 factores positivos).
- **Hipótesis Alternativa (***H1***):** La distribución de las subclases
  multifactoriales **depende** significativamente de la carga
  hereditaria acumulada, mostrando perfiles de agregación familiar
  diferenciados entre patologías.

| Carga genética (0–4) | Total subgrupo | Alzheimer’s |   Cancer    |   Diabetes   |
|:--------------------:|:--------------:|:-----------:|:-----------:|:------------:|
|          0           |       66       |   0% (0)    |  50% (33)   |   50% (33)   |
|          1           |      308       |  2.92% (9)  | 15.58% (48) | 81.49% (251) |
|          2           |      684       | 5.12% (35)  | 1.46% (10)  | 93.42% (639) |
|          3           |      670       | 9.85% (66)  |  0.15% (1)  |  90% (603)   |
|          4           |      255       | 14.9% (38)  |   0% (0)    | 85.1% (217)  |

Tabla 28: Distribución de subclases multifactoriales según la carga
hereditaria acumulada.

<img src="index_files/figure-gfm/grafico_trastornos_multifactoriales_subclases-1.png" alt="" style="display: block; margin: auto;" />

    ## 
    ##  Pearson's Chi-squared test with simulated p-value (based on 5000
    ##  replicates)
    ## 
    ## data:  table(df_sub_multi$carga_genetica, df_sub_multi$disorder_subclass)
    ## X-squared = 485.73, df = NA, p-value = 0.0002

**Interpretación:** El análisis dentro del grupo multifactorial revela
un comportamiento inverso entre *Cancer* y *Alzheimer’s* según la
acumulación de antecedentes hereditarios: cuando no existe ningún factor
genético positivo (`carga_genetica = 0`), *Cancer* representa el 50 % de
los casos frente a un 0 % de *Alzheimer’s*; por el contrario, con los
cuatro factores positivos (`carga_genetica = 4`), *Cancer* desaparece
(`0` %) mientras *Alzheimer’s* alcanza su máximo peso relativo (14.9 %),
manteniéndose *Diabetes* como subclase mayoritaria en todos los niveles.
Dado que el test χ² (485.73) arroja un p-valor asociado menor a 0.05 (p
\< 0.001), se rechaza la hipótesis nula de independencia y se demuestra
estadísticamente que la carga genética discrimina el perfil de subclase
en fase presintomática.

> **Explicación Biológica y Clínica de los Trastornos
> Multifactoriales:** Los resultados obtenidos tienen sentido desde el
> punto de vista médico, los trastornos multifactoriales surgen cuando
> la suma de múltiples variantes genéticas de bajo impacto procedentes
> de ambas ramas parentales supera un umbral crítico de susceptibilidad.
> Esto explica el incremento de la prevalencia global conforme aumenta
> la carga hereditaria acumulada. Dentro de este espectro, la
> distribución de las tres subclases depende de cuánto pesa la herencia
> familiar frente a las mutaciones somáticas o ambientales en cada
> patología: - **Cáncer (concentrado en carga 0 o 1):** La mayoría de
> los cánceres no se heredan directamente de los progenitores, sino que
> surgen por **mutaciones esporádicas (somáticas)** acumuladas a lo
> largo de la vida. Su caída al 0 % en el nivel 4 de esta muestra
> responde además al reducido tamaño muestral de la subclase (`n = 87`)
> y al patrón sintético con el que se generaron los datos. - **Alzheimer
> (concentrado en cargas 2, 3 y 4):** Presenta un **fuerte componente de
> agregación familiar poligénica**; requiere la concurrencia de varios
> alelos de susceptibilidad procedentes de madre y padre, motivo por el
> cual no aparecen casos sin antecedentes y su peso relativo crece
> conforme se acumulan factores. - **Diabetes (mayoritaria en todos los
> niveles):** Constituye la patología compleja más prevalente de las
> tres y posee una **base poligénica ampliamente extendida**, dominando
> en todos los estratos de carga (80–94 %).

------------------------------------------------------------------------

# Modelo Global (3 Familias y 9 Subclases) y Contraste de $H_{E4}$

## Clasificador Global de 3 Familias y 9 Subclases

|                | Mitocondrial | Monogénica | Multifactorial |
|:---------------|-------------:|-----------:|---------------:|
| Mitocondrial   |         2138 |          0 |              0 |
| Monogénica     |         1597 |          0 |              0 |
| Multifactorial |          414 |          0 |              0 |

Tabla 29: Matriz de confusión global de 3 familias en prueba (test 20
%).

| Nivel predictivo (test 20 %)         | Precisión Baseline | Precisión GLM |
|:-------------------------------------|:-------------------|:--------------|
| 3 Familias (3 GLMs con ifelse)       | 51.5%              | 51.5%         |
| 3 Familias (derivado de 9 subclases) | 50.4%              | 50.0%         |
| 9 Subclases (9 GLMs binomiales)      | 25.5%              | 25.6%         |

Tabla 30: Rendimiento global en validación independiente (80/20).

|  | Leigh syndrome | Mitochondrial myopathy | Leber’s hereditary optic neuropathy | Cystic fibrosis | Tay-Sachs | Hemochromatosis | Diabetes | Alzheimer’s | Cancer |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Leigh syndrome | 599 | 314 | 0 | 52 | 0 | 0 | 0 | 0 | 0 |
| Mitochondrial myopathy | 496 | 298 | 0 | 34 | 0 | 0 | 0 | 0 | 0 |
| Leber’s hereditary optic neuropathy | 77 | 14 | 0 | 26 | 0 | 0 | 0 | 0 | 0 |
| Cystic fibrosis | 480 | 121 | 0 | 73 | 0 | 0 | 0 | 0 | 0 |
| Tay-Sachs | 260 | 244 | 0 | 18 | 0 | 0 | 0 | 0 | 0 |
| Hemochromatosis | 132 | 133 | 0 | 6 | 0 | 0 | 0 | 0 | 0 |
| Diabetes | 260 | 40 | 0 | 59 | 0 | 0 | 0 | 0 | 0 |
| Alzheimer’s | 27 | 2 | 0 | 5 | 0 | 0 | 0 | 0 | 0 |
| Cancer | 3 | 16 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

Tabla 31: Matriz de confusión global 9×9 en prueba (test 20 %).

<img src="index_files/figure-gfm/global_glm_3_y_9-1.png" alt="" style="display: block; margin: auto;" />

Para evaluar la capacidad predictiva global (**$H_P$**) empleando
únicamente modelos logísticos binomiales
(`glm(..., family = "binomial")`), se combinan las probabilidades
predichas asignando a cada paciente del conjunto de prueba (20 %) la
categoría con mayor probabilidad estimada:

- **Nivel de 3 familias:** se reutilizan directamente los tres modelos
  de 4 variables hereditarias ya ajustados sobre `tr_gd` en los Bloques
  1, 2 y 3 (`m4_mito`, `m4_mono` y `mu4`) y se selecciona la familia de
  mayor probabilidad mediante `ifelse()` anidado.
- **Nivel de 9 subclases:** sobre los pacientes con subclase confirmada
  (partición 80/20 `tr_9` / `te_9`), se ajusta un `glm` binomial por
  cada subclase usando los 4 indicadores hereditarios y se elige la
  categoría ganadora. A partir de esta predicción también se deriva la
  familia padre mediante el mapeo determinista 1 a 1.

## Contraste de $H_{E4}$: Estructura de los Errores ($\chi^2$ de Independencia)

Para contrastar **$H_{E4}$**, se filtran exclusivamente las
observaciones mal clasificadas en el modelo de 9 subclases
(`sub_real != sub_pred`) y se aplica una **prueba $\chi^2$ de
independencia de dos variables** entre la **familia real** y la
**familia predicha**:

- **$H_0$:** En los casos mal clasificados, la familia predicha es
  independiente de la familia real (la proporción de errores
  intrafamiliares no supera la esperable a partir de las frecuencias
  marginales del propio modelo).
- **$H_1$:** Existe asociación entre la familia real y la familia
  predicha en los errores, concentrándose los fallos dentro de la misma
  familia por encima de lo esperado bajo independencia.

|                | Mitocondrial | Monogénica |
|:---------------|-------------:|-----------:|
| Mitocondrial   |          901 |        112 |
| Monogénica     |         1370 |         24 |
| Multifactorial |          348 |         64 |

Tabla 32: Errores del clasificador de 9 subclases: familia real frente a
familia predicha.

<img src="index_files/figure-gfm/contraste_he4_chi2-1.png" alt="" style="display: block; margin: auto;" />

| Errores totales | Intrafamiliares observados | Esperado bajo independencia | X-squared | p-value |
|---:|:---|:---|:---|:---|
| 2819 | 33% | 37% | 129.69 | \<0.0001 |

Tabla 33: Resumen del contraste Chi-cuadrado de independencia para H_E4.

Al evaluar los **2.819 errores** del clasificador de 9 subclases, la
proporción de fallos intrafamiliares observada (**33%**) **no supera**
la esperada bajo independencia a partir de las frecuencias marginales
predichas por el propio modelo (**37%**; $\chi^2 = 129.69$,
$p = <0.0001$). Como el propio test $\chi^2$ de dos variables incorpora
las marginales de predicción en sus frecuencias esperadas, queda patente
que la concentración de errores en la familia mitocondrial obedece al
sesgo hacia las subclases mayoritarias y no a una verdadera estructura
jerárquica aprendida por el modelo.

# Síntesis Final y Balance de Hipótesis

| Hipótesis | Evidencia empírica obtenida (validación 80/20) | Veredicto |
|:---|:---|:---|
| **$H_P$ (Viabilidad predictiva global)** | En 3 familias, el esquema GLM *One-vs-Rest* iguala exactamente al *baseline* (52%). En 9 subclases mejora en torno a 1 punto porcentual (26% frente a 26%). | **No confirmada en 3 familias; mejora mínima en 9 subclases** |
| **$H_{E1}$ (Mitocondriales)** | Entre familias, tanto `genes_in_mothers_side` como `maternal_gene` muestran OR \< 1 (efecto mínimo, $\approx 2$ pp), `carga_genetica` es menor en mitocondriales y la precisión (53%) iguala al *baseline* (utilidad predictiva nula). Dentro de la familia sí discrimina *LHON*, pero con igual peso paterno y materno. | **Refutada a nivel familiar (efecto mínimo) / artefacto sintético intrafamiliar** |
| **$H_{E2}$ (Monogénicas)** | Ninguna variable clínica ni hematológica resulta significativa. Intrafamiliarmente, los 4 predictores hereditarios logran 67% de precisión en *Cystic fibrosis* con umbral `0,5`. | **Parcialmente confirmada (solo herencia, sin clínica)** |
| **$H_{E3}$ (Multifactoriales)** | Cada factor genético adicional aumenta los *odds* en un **+66.2 %** (prevalencia 3.78 % $\to$ 22.05 %) y separa de forma opuesta *Alzheimer’s* (hasta 14.9 % en carga 4) y *Cancer* (de 50 % en carga 0 a 0 %). | **Confirmada** |
| **$H_{E4}$ (Errores intrafamiliares)** | En los errores de 9 subclases, el 33% intrafamiliar observado no supera el 37% esperado bajo independencia en `chisq.test()` ($p = <0.0001$). | **Refutada (sesgo hacia las clases mayoritarias)** |

Tabla 34: Resumen final y resultado de hipótesis

> **Conclusión global:** El análisis sistemático mediante pruebas de
> bondad de ajuste e independencia (`chisq.test`), contrastes de medias
> (`t.test`) y modelos lineales generalizados binomiales (`glm`)
> demuestra que, sobre las **26 variables explicativas** conservadas
> tras excluir los síntomas anonimizados, únicamente los **4 indicadores
> de herencia familiar** contienen señal discriminante consistente. Las
> **22 variables clínicas, hematológicas y prenatales restantes**
> carecen de efecto práctico relevante para orientar el diagnóstico, lo
> que fija un techo predictivo bajo en la clasificación global
> (prácticamente equivalente al *baseline* mayoritario) y explica que
> los errores multiclase respondan al desequilibrio muestral y no a una
> estructura jerárquica biológica. Esta ausencia generalizada de señal
> clínica, unida a inconsistencias fisiopatológicas como el peso
> equivalente de los antecedentes paternos y maternos en una enfermedad
> estrictamente matrilineal (*LHON*), evidencia el carácter parcialmente
> sintético de la cohorte y limita la traslación directa de estos
> modelos al cribado pediátrico real.

------------------------------------------------------------------------

# Reproducibilidad de los datos

    ## R version 4.6.1 (2026-06-24 ucrt)
    ## Platform: x86_64-w64-mingw32/x64
    ## Running under: Windows 11 x64 (build 26300)
    ## 
    ## Matrix products: default
    ##   LAPACK version 3.12.1
    ## 
    ## locale:
    ## [1] LC_COLLATE=Spanish_Spain.utf8  LC_CTYPE=Spanish_Spain.utf8   
    ## [3] LC_MONETARY=Spanish_Spain.utf8 LC_NUMERIC=C                  
    ## [5] LC_TIME=Spanish_Spain.utf8    
    ## 
    ## time zone: Europe/Madrid
    ## tzcode source: internal
    ## 
    ## attached base packages:
    ## [1] stats     graphics  grDevices utils     datasets  methods   base     
    ## 
    ## other attached packages:
    ## [1] readr_2.2.0   janitor_2.2.1 knitr_1.52    scales_1.4.0  ggplot2_4.0.3
    ## [6] tidyr_1.3.2   dplyr_1.2.1

# Bibliografía y Referencias

**Fuente de datos:** *Predict the Genetic Disorders*
(`train_genetic_disorders.csv`). Conjunto de datos clínicos y
hereditarios pediátricos disponible en Kaggle.
<https://www.kaggle.com/datasets/aibuzz/predict-the-genetic-disorders-datasetof-genomes/data>.
