### Predicción de la Proliferación de Algas en Ríos Europeos



Estudio estadístico y modelado predictivo en **R** sobre la concentración de algas dañinas en ríos europeos a partir de parámetros físico-químicos del agua y características hidrográficas.



📄 **\[Leer el informe completo (PDF)](docs/informe\_proliferacion\_algas.pdf)**



\---



#### Contexto y objetivo



La proliferación descontrolada de ciertas especies de algas degrada la calidad del agua y afecta al ecosistema fluvial. El objetivo de este proyecto es construir y validar modelos de regresión lineal múltiple capaces de predecir la concentración del tipo de alga más prolífero (`a1`), así como explorar su relación competitiva con el resto de especies (`a2`–`a7`).



Los datos provienen de la competición **UCI CoIL 1999** (paquete `DMwR` de R):

\- **Entrenamiento:** 200 muestras de agua tomadas durante un año en distintos ríos europeos.

\- **Validación (test):** 140 muestras adicionales para evaluar la capacidad predictiva fuera de muestra.

\- **Variables explicativas:** 3 factores (`season`, `size`, `speed`) y 8 concentraciones químicas (`mxPH`, `mnO2`, `Cl`, `NO3`, `NH4`, `oPO4`, `PO4`, `Chla`).



\---



#### Metodología aplicada



1\. **Preprocesamiento y análisis exploratorio (EDA):**

&#x20;  - Imputación de valores ausentes (`NA`) mediante la mediana por su robustez frente a valores extremos.

&#x20;  - Análisis descriptivo por estación, tamaño y velocidad del río, matrices de dispersión y correlaciones.

2\. **Transformaciones y validación de hipótesis:**

&#x20;  - El modelo lineal inicial incumplía linealidad, normalidad y homocedasticidad.

&#x20;  - Aplicación de transformaciones de la familia Yeo-Johnson (`powerTransform`) para abordar valores nulos y normalizar 	distribuciones.

&#x20;  - Verificación formal mediante los tests de RESET (linealidad), Shapiro-Wilk (normalidad), Breusch-Pagan (homocedasticidad), 	Bonferroni (atípicos) y VIF (colinealidad).

3\. **Selección y diagnóstico avanzado:**

&#x20;  - Selección paso a paso (\*stepwise\*) basada en el criterio \*\*AIC\*\*.

&#x20;  - Análisis de apalancamiento e influencia (\*hat-values\* y distancia de Cook) y tratamiento de la anomalía detectada en las observaciones con `a1 = 0`.

&#x20;  - Estudio de viabilidad de interacciones entre factores mediante tablas de contingencia.

4\. **Extensión del modelo (competencia entre algas):**

&#x20;  - Creación de la variable agregada `at` (suma de `a2` a `a7`) tras detectar correlación negativa generalizada con `a1`.

&#x20;  - Ajuste de un modelo conjunto para `a1` incorporando `at`.



\---



#### Resultados principales



| Modelo | $R^2$ | $R^2\_{\\textadj}}$ | RMSE (Entrenamiento) | RMSE (Validación) |

| :--- | :---: | :---: | :---: | :---: |

| **Modelo 2** (Yeo-Johnson completo) | 0.5366 | 0.4988 | — | — |

| **Modelo 3** (Selección AIC) | 0.5301 | 0.5104 | — | — |

| **Modelo 3 extendido** (Sin influyentes ni `a1 = 0`) | 0.5799 | 0.5573 | 20.606 | 21.117 |

| **Modelo 3 con `at`** (Modelo conjunto final) | 0.5795 | **0.5657** | **18.740** | **18.936** |



\- **Conclusión clave:** Incorporar la concentración del resto de algas (`at`) reduce el error predictivo (RMSE en test baja de `21.117` a `18.936`) y mejora el $R^2\_{\\text{adj}}$, confirmando el efecto de competencia biológica entre especies. La precisión es notablemente mayor en concentraciones bajas y medias que en episodios extremos debido a la escasez de muestras con concentraciones muy altas.



\---



#### Estructura del repositorio



```text

├── analisis\_algas.R                       # Script completo de análisis, modelado y validación en R

├── docs/

│   └── informe\_proliferacion\_algas.pdf    # Memoria completa del estudio (metodología, gráficas y conclusiones)

└── data/

&#x20;   ├── algae.RData                        # Conjunto de entrenamiento (200 muestras)

&#x20;   ├── testAlgae.Rdata                    # Variables predictoras del conjunto de test (140 muestras)

&#x20;   └── algaeSols.RData                    # Valores reales de validación

