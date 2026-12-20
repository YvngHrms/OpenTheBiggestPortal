# Economía y progresión

## Decisiones aprobadas

Tres recursos con utilidad duradera. Añadir monedas requiere autorización. Las fuentes y usos de esta tabla describen el destino del diseño. El alcance actual figura más abajo.

| Recurso | Fuentes | Usos |
| --- | --- | --- |
| Energy · Energía | Pulsos, generadores, reactores, automatización, actividades dimensionales | Aumentar producción, ampliar portales, tecnologías y alimentación de sistemas avanzados |
| Dimensional Matter · Materia dimensional | Extracción, exploración, recolección, extractores y procesamiento | Fabricar máquinas, construir instalaciones, mejorar industria y desbloquear tecnologías |
| Essence · Esencia | Principalmente ascensiones | Mejoras y multiplicadores permanentes, tecnologías avanzadas, variantes y prestigios |

Cuatro ejes de progreso conectados.

- Dimensional. Tamaño, potencia, estabilidad, extracción y acceso a dimensiones.
- Industrial. Generadores, extractores, refinerías, trabajadores, reactores y automatización.
- Tecnológico. Eficiencia, multiplicadores, capacidades, sinergias y especialización.
- Permanente. Ascensión, trascendencia, esencia, tecnologías y variantes dimensionales.

Las mejoras importantes deben cambiar la instalación y las posibilidades de juego. Habrá ramas de energía, extracción, automatización, industria, tecnología dimensional y exploración. El orden de inversión puede diferenciar instalaciones, sin excluir ramas irreversiblemente. Todas serán alcanzables.

### Automatización y actividad

Todo trabajo manual repetitivo importante debe poder automatizarse. Al liberar tiempo se abre otra actividad relevante. La generación da paso a generadores, la extracción a extractores, la exploración a recolección con trabajadores y la fabricación a automatización industrial. Después ganan peso la manipulación dimensional, investigación y optimización. Las acciones antiguas pueden seguir siendo opcionales.

Objetivo provisional de progreso activo entre 3 y 5 veces el pasivo con instalaciones comparables. Depende de inversión y actividad. Sin detección artificial de actividad ni penalización por inactividad. La producción pasiva debe mantener utilidad avanzada. Producción desconectado futura limitada a 24 horas.

## Implementado · fase 2, bloque 1

Valores provisionales centralizados en `src/server/Economy.luau`. La sesión empieza a cero. Cada pulso genera 2, con intervalo mínimo de 0,25 s. Cada 10 de producción bruta, manual o automática, conceden 1 de materia y conservan el remanente. Gastar energía no reduce el contador. La materia se acumula sin uso por ahora.

La única evolución cuesta 20 de energía. Distorsión da 4 por pulso y 2/s. Desbloquea dos mejoras independientes en la terminal violeta. La interfaz espera al cierre de la guía. Cada solicitud válida compra un nivel. El servidor comprueba jugador, laboratorio, vida, proximidad, acción, desbloqueo, saldo, intervalo, nivel y coste. Solo el servidor liquida segundos completos y calcula resultados. Sin guardado.

| Mejora repetible | Coste del nivel siguiente desde n = 0 | Incremento | Costes de los cinco niveles de prueba |
| --- | --- | --- | --- |
| Energy Power · Potencia energética | ceil(40 × 1,65ⁿ) | +2 por pulso | 40, 66, 109, 180, 297 |
| Generator Output · Producción del generador | ceil(55 × 1,70ⁿ) | +1/s | 55, 94, 159, 271, 460 |

Tope provisional de 5 por rama. Ninguna cambia la evolución. Con niveles P y G se obtiene 4 + 2P por pulso y 2 + G por segundo. El generador paga los segundos completos anteriores a la subida a su tasa previa. La nueva tasa se aplica al siguiente ciclo.

## Referencia futura de cálculo

- Producción manual = base manual × mejora manual × tecnología × permanencia.
- Producción pasiva = producción de máquinas × eficiencia × tecnología × permanencia.
- Producción activa total por segundo = pasiva + aporte de las acciones por segundo. Para pulsos, multiplicar valor unitario por frecuencia efectiva.
- Coste repetible en nivel n = techo(base × crecimientoⁿ). Ajustar la curva por mejora y simular combinaciones antes de acumular multiplicadores. Se admiten incrementos aditivos.

Las repetibles podrán mejorar también extracción, eficiencia y procesamiento. Las únicas concederán máquinas, herramientas, tecnologías, evoluciones y capacidades. Las permanentes consumirán esencia o prestigios para multiplicadores, automatizaciones y configuraciones especiales.

### Cantidades grandes

Por ahora se usan enteros pequeños de Luau y niveles acotados. La producción, saldos, gastos, remanentes y precios se concentran en Economy. Los snapshots llevan cifras al HUD y a la terminal. Antes de superar el rango entero exacto de 2⁵³ − 1, dedicar un bloque a representación por magnitud y precisión, comparación, redondeo, serialización, migración y pruebas de umbrales. Separar visualización de cálculo. Prever K, M, B, T, Qa, Qi, sufijos adicionales y notación científica. Nunca calcular una compra desde un valor abreviado.

## Sistemas de diseño pendientes

Fabricación directa con una o dos materias, coste y resultado visibles y requisito tecnológico solo cuando sea necesario. Evitar cadenas de intermediarios. La estrategia consiste en elegir máquina, momento, cantidad, ubicación, sinergias y eficiencia.

Orden de evoluciones — Grieta dimensional → Distorsión → Portal experimental → Puerta dimensional → Portal industrial → Vórtice gravitatorio → Portal colosal → Puerta planetaria → Nexo cósmico → Singularidad. Solo existen las dos primeras. Cada salto mejorará o desbloqueará capacidades. Simular requisitos de energía, materia, tecnologías, máquinas, estabilidad y descubrimientos antes de fijar costes de las etapas 3–10.

Ascender reiniciará parte del progreso ordinario y concederá esencia según el avance de esa partida. Conservar cosméticos, colecciones, logros, tecnologías y elementos expresamente permanentes. Evaluar la recompensa por tiempo para evitar que los reinicios ultracortos dominen. La trascendencia abrirá variantes dimensionales, tecnología avanzada, configuraciones, estrategias y capacidades exclusivas. Ambas fórmulas quedan pendientes.

## Hitos orientativos sin validar

| Tiempo | Objetivo |
| --- | --- |
| 0–10 s / 10–30 s / 30–60 s | Comprender el objetivo / primera interacción importante / primera extracción |
| 1–3 / 3–5 min | Primera automatización / primera transformación visual importante |
| 5–15 / 25–35 min | Primera dimensión / primera ascensión |
| 1 / 5 / 10 h | Instalación industrial inicial / especialización / instalación avanzada |
| 25 / 50 / más de 100 h | Progreso cósmico / posible primera trascendencia / optimización, prestigios, colecciones y desafíos |

Hoy automatización y transformación coinciden en la primera compra. Se conserva la experiencia aprobada. Revisar tiempos con sesiones reales y simulaciones cuando existan las mecánicas. Ver [TESTING.md](TESTING.md) para el ensayo inicial.
