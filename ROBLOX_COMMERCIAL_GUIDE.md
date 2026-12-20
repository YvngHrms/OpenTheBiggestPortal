# Guía comercial y de desarrollo para Roblox
## OPEN THE BIGGEST PORTAL! — Documento de investigación y decisiones propuestas
**Fecha de revisión:** 20 de diciembre de 2026  
**Finalidad:** referencia de dirección, no una orden de implementar todas las propuestas ni una modificación aprobada del roadmap.

### Método y límites
Se contrastaron documentación oficial de Roblox Creator Hub, anuncios de su Developer Forum, soporte oficial, entrevistas a creadores, prensa especializada y literatura sobre motivación en videojuegos. Las reglas de plataforma se distinguen de los resultados particulares de otros juegos y de las hipótesis para nuestro juego. Los casos de éxito tienen sesgo de supervivencia. No hay fórmula pública completa, porcentajes universales de retención ni garantías de ingresos. Revisar requisitos y políticas antes de publicar, comprar anuncios o habilitar monetización.

## 1. Descubrimiento: qué valora Roblox en diciembre de 2026

El cambio anunciado el 15 de junio de 2026 extendió la evaluación de varias señales de recomendación de 7 a 28 días y reemplazó el QPTR como señal central por PTR y abandono inicial separados. La documentación actual agrupa las señales así [1–3]:

| Prioridad relativa oficial | Señal | Aplicación al proyecto |
|---|---|---|
| Mayor | PTR (proporción de impresiones en Recommended for You que llevan a jugar) | Un concepto que se entiende al instante y una miniatura fiel al juego. |
| Mayor | Abandono en la primera partida (menos de 60 s; 61–180 s) | Aparecer cerca del portal, interactuar enseguida y producir una recompensa real. |
| Mayor | Días distintos de juego por usuario | Instalaciones persistentes, nuevas metas y actividades voluntarias para regresar. |
| Mayor | Tiempo de juego por usuario | Una progresión con decisiones y actividades diferentes; no alargar esperas artificiales. |
| Importante | Días de juego intencional con amigos | Visitar laboratorios, abrir el megaportal y cooperar voluntariamente. |
| Importante | Sesiones cualificadas por usuario | Cada regreso debe tener una actividad significativa. |
| Importante | Días con gasto en Robux | Catálogo de personalización atractivo y compras opcionales repetidas cuando exista valor nuevo. |
| Importante | Robux gastados por usuario | Diseños de calidad y precios adecuados a su valor. |

Varias señales se consideran en ventanas de día 1, días 2–7 y días 8–28. La señal de tiempo diario tiene un máximo de 60 minutos por usuario y juego al día; no es una orden de diseñar sesiones de una hora ni elimina valor jugable más allá de ese tiempo. Las métricas se obtienen de usuarios captados orgánicamente desde Home Recommendations. La posición también depende de la competencia y de cambios de plataforma; no hay pesos exactos publicados [1–3].

Roblox explora qué cohortes responden al juego y puede ampliar la distribución. Una actualización puede generar nuevas impresiones, sin garantía. No comprar likes, visitas, bots ni incentivar cuentas alternativas. La documentación indica que anuncios y recomendaciones orgánicas se evalúan por separado; usuarios adquiridos por anuncios no alimentan directamente esas señales, ni aunque regresen luego mediante Home. No comprar tráfico esperando comprar posicionamiento [1,2,4,19].

### Descubribilidad práctica
- Nombre estable, distintivo y descriptivo. Mantener el nombre provisional actual salvo decisión del usuario.
- Icono reconocible en tamaño pequeño; contraste de una grieta y un gran portal con avatar como referencia.
- Tres hipótesis de miniaturas para cuando las mecánicas existan: transformación, extracción espectacular, cooperación. Mostrar gameplay real; nada de promesas falsas, Robux gratis, filtraciones ni texto excesivo.
- Miniaturas 16:9, idealmente 1920 × 1080; icono cuadrado según especificaciones de Creator Hub. Comparar resultados con la personalización de miniaturas cuando esté disponible [5].
- Descripción breve con el verbo principal primero; después explicar exploración, automatización y cooperación solo cuando sean reales.
- Si se ofrece una demo limitada, no anunciar diez evoluciones o seis dimensiones hasta que estén disponibles.
- Localizar ficha e interfaz en inglés y español. Mantener la misma promesa en ambos idiomas.

## 2. Juego atractivo: calidad antes que métricas
La motivación sostenida se relaciona con autonomía, competencia y conexión social en investigaciones de videojuegos [6]. Es una orientación, no una validación de una mecánica específica de Roblox.

### Bucle central y diseño de la progresión
- Bucle corto: actuar → reacción visual/sonora → recompensa → siguiente decisión.
- Bucle medio: invertir → cambiar producción → desbloquear capacidad nueva → fabricar/automatizar.
- Bucle largo: investigar → explorar → transformar laboratorio → ascender → probar una estrategia nueva.
- Presentar objetivos próximos y lejanos a la vez, sin desplegar todas las opciones de golpe.
- Cada transformación importante debe cambiar algo que el avatar puede observar o utilizar.
- La automatización libera al jugador de las tareas antiguas. No introduce otras tareas idénticas con números mayores; abre extracción, exploración, optimización, investigación y cooperación. La progresión pasiva también es legítima.
- No hacer esperar deliberadamente al jugador hasta un umbral de monetización. No penalizar desconexiones ni ausencias. Producción offline hasta 24 h, según diseño aprobado, en lugar de exigir AFK permanente.
- Los números grandes dan escala, pero no sustituyen nuevos contenidos, decisiones ni metas.

### Primeros minutos: hipótesis comprobables
| Tiempo orientativo | Experiencia deseada |
|---|---|
| 0–10 s | Comprender de forma visual que debe alimentar una grieta; tener control inmediato. |
| 10–30 s | Primera interacción directa y respuesta audiovisual. |
| 30–60 s | Primera extracción reconocible; mostrar el siguiente objetivo. |
| 1–3 min | Automatización inicial que libera una tarea manual. |
| 3–5 min | Cambio de silueta y capacidad del portal. |
| 5–15 min | Primera dimensión visitable, si ya está implementada. |
| 25–35 min | Primera ascensión, si ya está disponible y el equilibrio lo permite. |

Son objetivos del diseño existente, no datos de mercado. Si los usuarios llegan antes o después, revisar por qué. La primera transformación real puede ocurrir antes de 3 minutos sin que sea un problema. Roblox aconseja mostrar temprano el gameplay principal, minimizar fricciones y medir la caída entre pasos del onboarding [7].

### Mejoras de satisfacción y accesibilidad
- Feedback inmediato a acciones válidas, sin duplicar efectos sonoros al comprar múltiples niveles.
- Sonidos agradables y diferenciados, cambios de iluminación suaves; limitar destellos intensos, cámara temblorosa y partículas que oculten el juego.
- Lectura mediante siluetas y etiquetas, no solo colores; texto y controles grandes en móvil; navegación de mando clara.
- Acciones repetitivas opcionales, con automatización desbloqueable. No exigir pulsación constante para seguir jugando a nivel avanzado.
- Recetas de fabricación: uno o dos recursos, requisitos comprensibles, resultado visible, sin cadenas tediosas.
- Las rarezas de artefactos se obtienen jugando o mediante recetas; respetar la decisión de no añadir cajas de pago.

## 3. Retención por horizontes

| Horizonte | Pregunta de diseño | Aplicación |
|---|---|---|
| Primera sesión | ¿Se entiende y resulta agradable sin ayuda? | Primer portal, guía física, cristal, generador. |
| D1 | ¿Qué me apetece hacer al volver? | Guardado, producción offline y siguiente objetivo alcanzable. |
| D7 | ¿Sigo descubriendo posibilidades? | Fábricas, estrategias de inversión, dimensiones y ascensiones. |
| D30 | ¿Sigue existiendo variedad? | Trascendencia, variantes, artefactos, optimización y cooperación. |

D1/D7/D30 indican retornos de cohortes tras la primera visita; no confundir con las ventanas de ranking de RFY. Medir también sesiones, tiempo y días distintos. La documentación de Roblox conecta D1 con core loop, onboarding y rendimiento; objetivos medianos y endgame ayudan a interpretar retención posterior [7–9].

Evitar tareas diarias obligatorias, rachas que se pierden por faltar, ofertas con presión e incentivos para mantener la app abierta. Usar actividades flexibles, misiones semanales acumulables, descubrimientos y novedades que no excluyan a quien vuelve tarde. Estas son recomendaciones para un juego de público general, no señales oficiales adicionales.

## 4. Cooperación y comunidad

La cooperación intencional es una señal de recomendación; tener un servidor lleno de extraños no equivale automáticamente a jugar deliberadamente con amigos [1,3].
- Laboratorios visitables y comparación visual de progreso. Evitar acoso, robos y sabotaje.
- Megaportal con contribuciones individuales verificadas, reparto justo y objetivos que funcionen incluso con pocas personas.
- Eventos escalables: no exigir que todos los jugadores se conecten a una hora concreta ni bloquear la progresión individual.
- Invitaciones nativas voluntarias desde un contexto útil; nunca exigir invitar amigos para desbloquear contenido. El juego debe ser comprensible sin chat [10].
- Clasificaciones con categorías diversas según la progresión; considerar logros personales para que principiantes tengan metas relevantes. No vender posiciones competitivas.
- Actualizaciones anunciadas con las herramientas nativas de eventos y actualizaciones [11]. Priorizar una cadencia sostenible (p.ej., un pequeño ajuste cuando haya evidencia y una actualización de contenido mensual si es viable). No intentar reproducir el ritmo semanal de estudios con equipos grandes.

## 5. Monetización sostenible

Roblox distingue passes de compra única, productos de desarrollador repetibles, suscripciones, servidores privados, publicidad y Creator Rewards [12]. El diseño aprobado de OPEN THE BIGGEST PORTAL! prioriza cosméticos, sin mascotas, cajas aleatorias de pago ni ventajas competitivas de pago. Mantenerlo salvo autorización del usuario.

### Catálogo de lanzamiento propuesto
Precios originales orientativos, no mediciones de disposición a pagar ni precios que deban programarse todavía:

| Producto | Precio de lista orientativo | Valor real |
|---|---:|---|
| Aura del avatar | 25–49 R$ | Personalización visible, con intensidad controlable. |
| Apariencia de máquina | 49–99 R$ | Silueta, materiales y animación propia. |
| Efecto de ascensión | 49–99 R$ | Celebración distinta, sin alterar recompensa. |
| Apariencia del portal | 49–149 R$ | Núcleo, geometría, flujo y estilo alternativos. |
| Diseño de laboratorio | 99–199 R$ | Arquitectura, decoración y materiales coherentes. |
| Pack temático | 199–299 R$ | Combinación clara de cosméticos complementarios. |

Comenzar con pocos productos de calidad, previsualizaciones de 3D y un catálogo mantenible. Un cosmético adquirido debe seguir siendo atractivo cuando evoluciona la instalación. Ofrecer alternativas gratuitas mediante juego normal; el valor de pago será personalización, no solucionar fricciones creadas artificialmente. Horarios de actualización y ofertas sin temporizadores engañosos, urgencia ficticia ni compra automática.

La tienda debe permitir ver, comparar, comprar, cancelar, equipar y desequipar, y conservar las compras tras reconectar. Evitar ventanas de compra al aparecer o cuando el usuario falla. No probar técnicas de presión sobre menores. Las compras contextuales deben ser opt-in, relevantes y no interrumpir el juego.

### Modelo técnico y comercial
- Passes para propiedad permanente cuando encajen. Developer Products únicamente si el producto es genuinamente repetible; entrega confirmada por ProcessReceipt, idempotencia persistente y pruebas de reintento [13].
- Los precios visibles deben consultarse en tiempo de ejecución, no codificarse como constantes en la UI. Gestionar precios regionales mediante Managed Pricing; evaluar Price Optimization oficial cuando haya suficiente volumen [14].
- Suscripción solo si podemos garantizar valor recurrente sin mantenimiento excesivo. No es requisito de lanzamiento [15].
- Servidores privados: evaluar tras comprobar la utilidad de la cooperación; no fragmentar una comunidad pequeña. No añadir publicidad al prototipo; si se considera posteriormente, usar únicamente opciones autorizadas y elegibles, respetar edades, y medir si daña la experiencia [16].
- No incluir cajas aleatorias de pago; la plataforma impone reglas específicas de divulgación de probabilidades y restricciones por usuario, pero este proyecto opta por evitarlas [17].
- Medir conversión, ARPDAU (ingreso por activo diario), ARPPU (ingreso por pagador), compra repetida, productos equipados, cancelaciones y retorno. No mejorar ingresos a costa de retención, confianza o accesibilidad.

### Creator Rewards y conversión a dinero
A fecha de revisión, Daily Engagement Rewards paga 5 R$ por jugador elegible y día cuando un Active Spender (entre otros requisitos, gasto de al menos 9,99 USD en 60 días) juega al menos 10 minutos y se cumplen las condiciones de primeras tres experiencias cualificadas. No se aplica a todos los jugadores. Audience Expansion Rewards contempla el 35% de los primeros 100 USD de compras cualificadas de nuevos/reactivados atribuidos, bajo requisitos adicionales que incluyen media de 100 DAU durante 60 días [19]. No diseñar esperas obligatorias para cumplir umbrales, ni intentar generar actividad artificial.

El mínimo oficial de DevEx es 30.000 Earned Robux, sujeto a elegibilidad. La tasa estándar documentada es 0,0038 USD por Earned Robux elegible (30.000 = 114 USD antes de impuestos); ciertos ingresos de juegos elegibles de usuarios verificados de 18+ en EE. UU. pueden tener otra tasa. No aplicar esa excepción por defecto ni confundir ventas brutas con saldo elegible [20]. Comprobar tasas antes de proyectar ingresos.

## 6. Analíticas desde el diseño, no al final

Roblox ofrece AnalyticsService para embudos, economía y eventos personalizados, y Experiments para ensayos controlados [8,21–23]. Instrumentar pocos eventos de alto valor y sin datos personales. No emitir cada pulsación como evento; usar agregados y registrar compras confirmadas, no solicitudes fallidas como ventas.

### Embudo inicial propuesta
| Paso | Evento lógico (nombre ilustrativo) | Momento |
|---|---|---|
| 1 | OnboardingStarted | Jugador y estado inicial preparados. |
| 2 | FirstPulse | Primer pulso confirmado. |
| 3 | FirstExtraction | Primera recompensa dimensional confirmada. |
| 4 | FirstEvolution | Primera compra/evolución confirmada. |
| 5 | FirstAutomation | Automatización efectiva. |
| 6 | FirstRepeatableUpgrade | Primera inversión repetible. |
| 7 | FirstCraft | Primera máquina fabricada (futuro). |
| 8 | FirstDimension | Entrada a primera dimensión (futuro). |
| 9 | FirstAscension | Primera ascensión (futuro). |

Los pasos dependientes de sistemas futuros quedan planificados, no programados anticipadamente. Si el primer generador y la evolución ocurren en la misma transacción, agruparlos o conservarlos como hitos diagnósticos sin inventar independencia. Definir cohortes, semántica y deduplicación. No reiniciar un embudo de primera visita en cada respawn. Una vez exista persistencia, guardar hitos duraderos de forma segura.

### Cuadro de mando
- Adquisición: impresiones y PTR por fuente y miniatura; no mezclar tráfico de anuncios y orgánico.
- Inicio: abandonos de menos de 60 s y 61–180 s; pasos de tutorial; tiempo a primera extracción.
- Retención: D1/D7/D30, días de juego, sesiones y duración; comparar cohortes por dispositivo e idioma.
- Economía: producción, gasto, proporción de jugadores que compran cada mejora, tiempo al siguiente hito, puntos donde dejan de progresar.
- Social: contribuciones, visitas voluntarias, días de juego con amigos.
- Monetización: gasto neto acreditado, conversiones y compatibilidad entre gasto y retención.
- Técnico: tiempo de carga, FPS, memoria, errores y crashes por dispositivo.

El dashboard de benchmarks compara con juegos de audiencia similar; la documentación indica disponibilidad de puntuaciones comparables a partir de 100 DAU [8]. No fijar una retención única como requisito universal de éxito. Usar el percentil 50 de juegos comparables como referencia inicial; aspirar a mejorarlo y evaluar por cohorte, tamaño de muestra y estacionalidad.

### Consideración específica del módulo de números grandes
Las funciones de AnalyticsService que registran importes reciben números convencionales. No convertir 1e1000 a number ni enviar infinito/NaN. Para magnitudes fuera de rango, planificar eventos de progreso con buckets de exponente, niveles y otros valores finitos (etiquetados como aproximaciones, no enviados como importes monetarios falsos). Limitar cardinalidad de campos. La telemetría no debe bloquear transacciones ni modificar balances [21,22].

### Experimentos
Definir hipótesis, métrica principal, métricas de protección (retención, rendimiento, quejas y equidad), muestra razonable y duración antes de iniciar. No terminar por observar una variación favorable temprana. No ejecutar diez cambios simultáneos. Antes de tráfico suficiente, priorizar observación cualitativa y pruebas técnicas. Ejemplos:
1. Primera extracción más cercana al primer pulso vs ritmo actual: abandono y siguiente objetivo.
2. Costo de una mejora vs costo actual: tiempo al siguiente hito, retención y variedad de estrategias.
3. Claridad de selector MAX: compras válidas, cancelaciones y comprensión.
4. Cooperación: acceso claro al megaportal vs señalización habitual.
5. Previsualización de cosméticos: compra informada, uso real y satisfacción.
6. Dos miniaturas fieles: PTR y calidad de la sesión posterior.

## 7. Técnica, calidad visual y móvil

Roblox recomienda diseñar pensando en móviles y probar en hardware de referencia real [24,25].
- Elegir al menos un móvil modesto, uno medio, PC y mando/consola; probar orientación vertical y horizontal cuando corresponda.
- Registrar FPS, memoria y tiempo de entrada. Objetivos internos provisionales: control estable cerca de 30 FPS o mejor en móvil modesto y 60 FPS donde sea viable; ajustar según hardware real. No son umbrales del algoritmo.
- Geometría modular, decoraciones sin colisión innecesaria, animación visual local, límites de partículas, distancia y calidad configurable. Reducir detalle sin ventajas económicas.
- Evaluar StreamingEnabled cuando las parcelas y dimensiones crezcan; comprobar que objetos de interacción y referencias sobreviven a streaming.
- Pruebas Luau de números grandes, MAX, compras, servidor autoritativo, entradas inválidas y aislamiento; Rojo para builds reproducibles. Pruebas manuales para todos los dispositivos, colisiones y calidad visual/audio. No marcar aprobado lo que no se ha probado.
- Persistencia con recuperación y migraciones, protección de duplicados y entrega durable de compras antes de liberar tráfico.
- Seguridad y rendimiento son condiciones de publicación, no tareas decorativas. Nunca utilizar scripts desconocidos ni recursos sin permiso.

## 8. Lanzamiento, políticas y crecimiento

El marco Kids/Select actual exige para llegar a menores de 16 años, entre otros requisitos: cuenta verificada (ID en adultos; método indicado para menores), 2FA, edad de contenido adecuada, suscripción Roblox Plus/Premium activa durante dos meses consecutivos o tarifa reembolsable, y evaluación que incluye 100 partidas únicas de usuarios verificados por edad con actividad cualificada dentro de 60 días. La fase de prueba empieza en usuarios verificados 16+, salvo vías de revisión aplicables; los detalles pueden cambiar. Para Kids 5–8, aspirar a rating Minimal o Mild. Revisar el estado exacto en Creator Hub > Publish Settings > Manage Audience [26]. Chat, anuncios y características sociales pueden estar limitados según edad y país; diseñar cooperación sin depender de ellas.

### Secuencia de validación propuesta
1. Vertical slice jugable: probar tareas fundamentales, primer ciclo y evolución con personas ajenas al diseño.
2. Antes de betas públicas: guardado, pruebas de pérdida de conexión, dos o más clientes, controles, permisos de assets, recuperación de versión.
3. Beta controlada: observar jugadores sin explicarles cómo jugar; anotar bloqueo de primer minuto, dudas, disfrute y errores. Una muestra pequeña sirve para descubrir problemas, no medir fiablemente tasas de retención.
4. Revisión personal de Abraham: fase expresamente aprobada, jugar como usuario normal, priorizar errores, mejoras y propuestas. No sustituirla por una auditoría automatizada.
5. Acceso inicial conforme a las reglas Kids/Select, ampliar audiencia cuando sea elegible.
6. Publicación gradual: resolver abandonos, medir cohortes, retención y estabilidad. No esperar a tener una cantidad arbitraria de contenido si el núcleo no es divertido; tampoco lanzar sin sistemas esenciales del diseño.
7. Promoción con clips reales de transformaciones, extracción o fabricación, según las funcionalidades disponibles. Usar enlaces compartibles oficiales para atribución; no prometer recompensas inexistentes.
8. Ads opcionales con presupuesto acotado tras validar experiencia y si se decide usarlos. Separar adquisición de pago, promoción orgánica y resultados del algoritmo. Calcular coste por jugador que vuelve y ganancias reales atribuibles; no comprar visitas sin aprender nada.
9. Actualizaciones mantenibles, con configuraciones, pruebas y seguimiento de regresiones. No introducir recompensas por estar conectado sin jugar ni recompensas por faltas de asistencia.

## 9. Qué aprendemos de juegos existentes

- Grow a Garden (GamesBeat, entrevista a Jandel de 2025; GameDiscoverCo): una idea fácil de entender, cambio visible al volver y actualizaciones regulares contribuyeron a su crecimiento. No demuestra que copiar su diseño o cadencia garantice resultados. Nuestro equivalente original: una instalación que crece mientras el usuario está fuera y nuevas posibilidades al regresar; los portales, no jardines [27,28].
- RIVALS (relato de Roblox, diciembre de 2026): lanzamiento reducido, observación de embudos, arreglos de ubicación inicial y pequeños ensayos de captación. Enseñanza: medir y corregir una fricción a la vez; no escalar promoción hasta que la experiencia retenga [29].
- Experiments (Developer Forum, 2026): Build a Crazy Tower reportó +50% de conversión de pagadores y +10% de sesión media al probar dificultad; Flight World reportó +8,2% de tiempo y +23% de ingresos con controles móviles modificados. Resultados relativos particulares, no pronósticos para portales. También se reportaron experimentos positivos con recompensas gratuitas, lo que cuestiona que cobrar por todo mejore ingresos [30].
- No buscar clonar juegos existentes ni introducir mecánicas populares por moda (mascotas, cajas de pago, PvP). Aprender de claridad, feedback, retorno y operaciones, respetando la identidad original.

## 10. Aplicación inmediata al roadmap y a Codex

No cambiar automáticamente el alcance del prompt 7 (números grandes, compras y simulaciones) ni interrumpir el prototipo aprobado. Aún no se ha auditado el código fuente actual desde este documento.

| Momento | Acción recomendada |
|---|---|
| Prompt 7 ya preparado | Mantener alcance matemático. Tener presente formato numérico, interfaz móvil y telemetría finita en diseño; no construir analíticas completas ahora. |
| Siguiente bloque de contenido | Tercera evolución, primera utilidad tangible de materia, máquina con receta simple; aportar actividad visible nueva. Medir tiempo hasta el hito en pruebas/simulaciones. |
| Antes de beta | Diseñar un pequeño bloque de instrumentación nativa del embudo, economía, adquisición y rendimiento. Probar sin reescribir sistemas. |
| Automatización/persistencia | Guardado fiable, offline 24 h, nuevas acciones activas, recuperación de sesiones. |
| Mundo/multijugador | Visitas y mega portal sin dependencia de chat. |
| Monetización | Catálogo cosmético transparente, pruebas de compras y precios reales, validación de permisos. |
| Calidad comercial | Revisar embudos, accesibilidad, dispositivos, material promocional fiel. |
| Revisión personal | Jugar y corregir con las propuestas de Abraham. |
| Publicación | Comprobar edad, requisitos, clasificación, recursos, marketing y rollback. |

### Regla breve para futuros prompts (propuesta; incorporar solo con aprobación)
Consultar esta guía y la documentación de diseño aplicable cuando la tarea afecte a crecimiento, monetización o experiencia inicial. No implementar sistemas futuros por anticipado. Cada entrega debe preservar la jugabilidad y aportar valor observable, con hipótesis de mejora, pruebas pertinentes, y pendientes explícitos. Priorizar lógica local cuando permita validar la funcionalidad; las pruebas artísticas, de entrada y de hardware corresponden al usuario. Mantener la autoridad económica del servidor, accesibilidad, localización y compras claras. No usar Computer Use ni agentes secundarios. Mantener configuraciones y documentación concisas. Revalidar reglas externas en la fecha efectiva de lanzamiento.

## Fuentes consultadas

Las siguientes fuentes enlazan a la documentación y a los estudios/entrevistas originales. Las cifras de casos son reportadas por esas fuentes y no deben extrapolarse a nuestro proyecto. Fecha de última consulta: 20/12/2026.

1. Roblox Creator Hub, Discovery — https://create.roblox.com/docs/discovery
2. Roblox Creator Hub, Discovery FAQ — https://create.roblox.com/docs/discovery-faq
3. Roblox Developer Forum, Recommended For You Algorithm Improvements That Better Value Long-Term Retention (15/06/2026) — https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575
4. Roblox Creator Hub, Ads Manager — https://create.roblox.com/docs/production/promotion/ads-manager
5. Roblox Creator Hub, Thumbnails / icons / metadata — https://create.roblox.com/docs/production/publishing/thumbnails ; https://create.roblox.com/docs/production/publishing/experience-icons ; https://create.roblox.com/docs/production/publishing/publish-games-and-places
6. Ryan, Rigby y Przybylski (2006), The Motivational Pull of Video Games: A Self-Determination Theory Approach, DOI 10.1007/s11031-006-9051-8 — https://selfdeterminationtheory.org/SDT/documents/2006_RyanRigbyPrzybylski_MandE.pdf
7. Roblox Creator Hub, Onboarding / Core loops — https://create.roblox.com/docs/production/game-design/onboarding ; https://create.roblox.com/docs/production/game-design/core-loops
8. Roblox Creator Hub, Analytics / analytics dashboard — https://create.roblox.com/docs/production/analytics ; https://create.roblox.com/docs/production/analytics/analytics-dashboard
9. Roblox Creator Hub, Retention / Engagement — https://create.roblox.com/docs/production/analytics/retention ; https://create.roblox.com/docs/production/analytics/engagement
10. Roblox Creator Hub, Player invite prompts — https://create.roblox.com/docs/production/promotion/invite-prompts
11. Roblox Creator Hub, Experience events and updates — https://create.roblox.com/docs/production/promotion/experience-events
12. Roblox Creator Hub, Monetization foundations / How do I make money? / Monetization analytics — https://create.roblox.com/docs/production/game-design/monetization-foundations ; https://create.roblox.com/docs/get-started/monetization ; https://create.roblox.com/docs/production/analytics/monetization
13. Roblox Creator Hub, Passes / Developer Products / Player data and purchasing — https://create.roblox.com/docs/production/monetization/passes ; https://create.roblox.com/docs/production/monetization/developer-products ; https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
14. Roblox Creator Hub, Regional pricing / Price optimization — https://create.roblox.com/docs/production/monetization/regional-pricing ; https://create.roblox.com/docs/production/monetization/price-optimization
15. Roblox Creator Hub, Subscription design — https://create.roblox.com/docs/production/game-design/subscription-design
16. Roblox Creator Hub, Rewarded video ads / Ad integrations — https://create.roblox.com/docs/production/promotion/rewarded-video-ads ; https://create.roblox.com/docs/production/promotion/ad-integrations
17. Roblox Creator Hub, Paid random items — https://create.roblox.com/docs/production/monetization/paid-random-items
18. Roblox Creator Hub, Balance virtual economies — https://create.roblox.com/docs/production/game-design/balance-virtual-economies
19. Roblox, Creator Rewards — https://create.roblox.com/docs/creator-rewards
20. Roblox Support, DevEx eligibility and rates — https://en.help.roblox.com/hc/en-us/articles/27954482561300-DevEx-Eligibility-General-Questions
21. Roblox Creator Hub, Funnel events / Event types — https://create.roblox.com/docs/production/analytics/funnel-events ; https://create.roblox.com/docs/production/analytics/event-types
22. Roblox Creator Hub, AnalyticsService / Economy events — https://create.roblox.com/docs/reference/engine/classes/AnalyticsService ; https://create.roblox.com/docs/production/analytics/economy-events
23. Roblox Creator Hub, Experiments — https://create.roblox.com/docs/production/experiments
24. Roblox Creator Hub, Design for Roblox / Cross-platform development — https://create.roblox.com/docs/production/game-design/design-for-roblox ; https://create.roblox.com/docs/projects/cross-platform
25. Roblox Creator Hub, Design for performance / Test on hardware — https://create.roblox.com/docs/performance-optimization/design ; https://create.roblox.com/docs/performance-optimization/test-on-hardware
26. Roblox Creator Hub, Roblox Kids and Select — https://create.roblox.com/docs/production/publishing/kids-and-select
27. GamesBeat, How Grow a Garden took off on Roblox (07/09/2025) — https://gamesbeat.com/janzen-madsen-interview/
28. GameDiscoverCo, What Grow A Garden's 8.9 million CCU tells us about game discovery (2025) — https://newsletter.gamediscover.co/p/what-grow-a-gardens-89-million-ccu
29. Roblox Newsroom, Publish, Listen, Improve: The Feedback Loop Behind Creator Success (diciembre de 2026) — https://about.roblox.com/newsroom/2026/12/publish-listen-improve-the-feedback-loop-behind-creator-success
30. Roblox Developer Forum, Running Successful Experiments: Insights from Top Creators (2026) — https://devforum.roblox.com/t/running-successful-experiments-insights-from-top-creators/4549276
