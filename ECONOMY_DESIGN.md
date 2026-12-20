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

## Implementado · fase 2, bloque 3

`Economy` mantiene sesiones y producción. `Rules/Pricing` define las dos ramas, desbloqueos y precios. La sesión empieza a cero. Cada pulso genera 2, con intervalo mínimo de 0,25 s. Cada 10 de producción bruta, manual o automática, conceden 1 de materia y conservan el remanente. Gastar energía no reduce el contador. La materia se usa para la fabricación y la tercera etapa.

La primera evolución cuesta 20 de energía. Distorsión da 4 por pulso y 2/s. Desbloquea dos mejoras independientes en la terminal violeta. La interfaz espera al cierre de la guía. El servidor comprueba jugador, laboratorio, vida, proximidad, acción, desbloqueo, saldo, intervalo, nivel y coste. Solo el servidor liquida segundos completos y calcula resultados. Sin guardado.

| Mejora repetible | Coste del nivel siguiente desde n = 0 | Incremento | Primeros cinco costes |
| --- | --- | --- | --- |
| Energy Power · Potencia energética | ceil(40 × 1,65ⁿ) | +2 por pulso | 40, 66, 109, 180, 297 |
| Generator Output · Producción del generador | ceil(55 × 1,70ⁿ) | +1/s | 55, 94, 159, 271, 460 |

Ambas superan el nivel 5 sin cambiar la evolución. Con niveles P y G se obtiene 4 + 2P por pulso y 2 + G por segundo. El generador paga los segundos completos anteriores a la subida a su tasa previa. La nueva tasa se aplica al siguiente ciclo.

### Fabricación y Portal experimental

[Progression](src/server/Rules/Progression.luau) configura etapas, receta y producción. Valores provisionales del bloque 3.

- Tras Distorsión, fabricar el extractor auxiliar consume 60 de materia y cero energía. Una unidad por laboratorio en este bloque. Produce 1 materia cada 5 s desde su instalación. La producción directa se suma aparte, sin generar energía ni tocar el contador de extracción del portal.
- La tercera etapa exige Distorsión, extractor instalado y saldo actual de 1 000 de energía y 250 de materia. Se consumen ambos recursos de una vez. Mantiene niveles, máquina, remanente y débitos. El pulso pasa a 8 + 2P, la tasa automática a 5 + G por segundo y el extractor a 2 cada 5 s. No hay requisito de inversión por rama.
- Cada operación única comprueba el saldo confirmado y liquida intervalos vencidos a la tasa anterior. Al evolucionar, el tiempo parcial de cada reloj se convierte en tiempo equivalente según tasa anterior / tasa nueva. El reloj de la máquina comienza al fabricar. Se agrupan los ciclos vencidos en el mismo paso del servidor.
- En las cinco simulaciones activas el extractor llega entre 45,3 y 79,3 s y la tercera etapa entre 138,7 y 329,3 s. El ahorro pasivo también llega. Se mantienen los valores iniciales hasta medir recorridos y decisiones reales. Véase [TESTING.md](TESTING.md).

### Representación económica

[Amount](src/server/Rules/Amount.luau) conserva el cero y los valores desde 10⁻⁶ hasta menos de 10¹⁵ como números nativos. Los enteros en ese intervalo son exactos, sin tablas por pulso. Las fracciones ordinarias tienen el redondeo binario de Luau. Fuera de ese intervalo usa dos enteros, `m × 10^(e−14)`, con 10¹⁴ ≤ m < 10¹⁵ y exponente decimal entero entre −100 000 000 y +100 000 000. Hay 15 cifras significativas de almacenamiento. Las potencias admiten exponentes enteros de igual límite absoluto y pueden acumular error. Para las curvas actuales, el mayor error relativo observado cerca del nivel técnico fue 5,12 × 10⁻⁹.

- Se comparan valores internos sin tolerancia. Diferencias de más de 16 órdenes se absorben al sumar o restar. Incluso con menos diferencia, una variación inferior a la resolución puede no mover el saldo. Si un cargo no lo mueve, se acumula como débito pendiente y participa en cada validación posterior. Es un importe sujeto a la misma precisión. Ante un empate aparente tras una compra se conserva lo que faltaba para pagar el nivel adicional.
- La extracción usa deltas enteros antes de redondear saldos. El servidor fracciona liquidaciones extensas para que producción más remanente sea menor que 10¹⁵. A nivel técnico, pulso y tasa siguen siendo enteros pequeños. Si en el futuro un solo evento supera ese rango habrá que separar el resto antes de redondear. Una ganancia diminuta puede dejar de cambiar los saldos gigantes, aunque siga contando para la extracción.
- Se rechazan importes negativos, NaN, infinitos, formatos no canónicos, divisiones por cero y resultados fuera del dominio. Las operaciones inválidas del módulo fallan con una aserción. El servidor filtra entradas de red antes de calcular y nunca acepta importes del jugador.
- La red lleva números o pares `{m,e}` y niveles confirmados. La versión 2 conserva saldos, débitos de ambos recursos, niveles, etapa, extractor y remanente. Se admite v1 convirtiendo su indicador de evolución a etapa 1 o 2 sin extractor. Se validan al recuperar y los relojes se reinician. Sin DataStore ni producción desconectado.
- `Amount.format` comparte abreviaturas en inglés y español. Usa K, M, B, T, Qa, Qi, Sx, Sp, Oc, No, Dc, Ud, Dd, Td, Qad y Qid hasta 10⁴⁸, con unas tres cifras y salto al sufijo siguiente al redondear. Desde 10⁵¹ usa notación científica. El modo detallado permite leer niveles y beneficios con más cifras. El texto nunca determina la solvencia.

### Compras repetibles

[Pricing](src/server/Rules/Pricing.luau) es la fuente común para terminal y servidor. El cliente solicita identificador y modo. El servidor recalcula y aplica una transacción sin esperas. ×1, ×10 y ×100 exigen el lote completo. MAX busca el mayor lote asequible por expansión al doble y búsqueda binaria, con una cotización por candidato. Hace O(log(k+1)) consultas para k niveles, cada potencia cuesta O(log nivel). El límite técnico configurable es de 100 000 000 niveles por rama, sin tope de diseño. Revisar dominio y deltas antes de cambiarlo.

El precio de k niveles desde n suma los techos individuales de n a n+k−1. Se precalculan las primeras tarifas con factores racionales de dos decimales y sumas prefijas exactas mientras quepan. La potencia conserva los precios individuales exactos hasta n=61 y el generador hasta n=57. Los lotes que cruzan el umbral añaden ese tramo y calculan el resto como F(fin) − F(inicio), con F(i) = base × crecimientoⁱ / (crecimiento − 1). Por encima de 10¹⁵ se pierde la precisión de unidades y se omite el techo individual en esa cola. No hay descuentos por modo. Con un saldo gigante justo, redondear cada resta puede impedir la última compra individual que entraba en el lote. Nunca se amplía el saldo por tolerancia.

A 1,5 pulsos/s, la estrategia alterna generó 195 663 en una hora y 7 154 098 en 24 horas continuas. Las tres estrategias de inversión acumularon su primera espera de cinco minutos entre los minutos 16 y 25. Los beneficios aditivos se estancan frente al coste exponencial. Las mediciones de [TESTING.md](TESTING.md) orientan futuros desbloqueos sin ajustar las curvas aprobadas.

## Referencia futura de cálculo

- Producción manual = base manual × mejora manual × tecnología × permanencia.
- Producción pasiva = producción de máquinas × eficiencia × tecnología × permanencia.
- Producción activa total por segundo = pasiva + aporte de las acciones por segundo. Para pulsos, multiplicar valor unitario por frecuencia efectiva.
- Coste repetible en nivel n = techo(base × crecimientoⁿ). Ajustar la curva por mejora y simular combinaciones antes de acumular multiplicadores. Se admiten incrementos aditivos.

Las repetibles podrán mejorar también extracción, eficiencia y procesamiento. Las únicas concederán máquinas, herramientas, tecnologías, evoluciones y capacidades. Las permanentes consumirán esencia o prestigios para multiplicadores, automatizaciones y configuraciones especiales.

## Sistemas de diseño pendientes

Fabricación directa con una o dos materias, coste y resultado visibles y requisito tecnológico solo cuando sea necesario. Evitar cadenas de intermediarios. La estrategia consiste en elegir máquina, momento, cantidad, ubicación, sinergias y eficiencia.

Orden de evoluciones — Grieta dimensional → Distorsión → Portal experimental → Puerta dimensional → Portal industrial → Vórtice gravitatorio → Portal colosal → Puerta planetaria → Nexo cósmico → Singularidad. Se han implementado las tres primeras. Cada salto mejorará o desbloqueará capacidades. Simular requisitos de energía, materia, tecnologías, máquinas, estabilidad y descubrimientos antes de fijar costes de las etapas 4–10.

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
