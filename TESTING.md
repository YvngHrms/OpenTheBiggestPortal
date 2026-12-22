# Prompt 11 · aprendizaje visual · pendiente de validación humana

## Evidencia local

- Pasaron los 15 archivos de pruebas Luau. Se conservaron las 95 filas de resultados tabulares anteriores, incluidas las seis rutas ambientales. Regresión de economía inicial, tutorial, compras múltiples, fabricación, automatización, sesiones v1–v4, extracción, entradas inválidas y aislamiento.
- Análisis estricto de Rules, Economy, Harvest, Onboarding, Layout y tests. Compilación completa de src y tests. Rojo generó `build/Portal.rbxlx`. Se cotejaron los scripts cliente y ambas copias de las cinco reglas con sus fuentes XML, filtrando por clase para distinguir el módulo Portal del audio homónimo. Siguen un RemoteEvent y seis AudioPlayer.
- [layout.luau](tests/layout.luau) comprueba ocho resoluciones, dos requisitos independientes, regeneración y límites de las tarjetas. Con 568×320 y 58 px de margen superior simulado, el taller pasa de 500×442 a 752×326 unidades en dos columnas. El selector portátil pasa de 28 a 37 px de alto. En 320×568 sigue en unos 30 px.
- Dobles temporales de Luau ejercitaron el HUD antes y después de descubrir materia, ambos costes de evolución (249 y 250 de materia con energía suficiente), compra del auxiliar, taller ES/EN, titularidad, cancelación, cierre y limpieza del aviso ambiental, fin del montaje lejos de cámara, Sync sin repetir montaje, dos parcelas y recuperación tras muerte.
- En el mismo montaje simulado de dos HUD, uno inicial y otro en Distorsión, se contaron 135 → 247 instancias incluyendo soportes de prueba y excluyendo paneles externos. Entorno local 121 → 128 al crearse y 131 con el primer símbolo. Herramienta 47 → 47. Por construcción, el portal añade 3 trazos de transferencia y 12 segmentos de onda reutilizados. Sin mediciones reales de FPS, memoria o renderizado.

## Prueba principal en Play

1. Abrir la partida desde cero y entregar el control a alguien que desconozca el juego. No explicar las teclas ni señalar estaciones. Anotar dónde duda, si pide ayuda y qué intenta hacer.
2. Observar si encuentra Pulso, identifica el primer cristal, amplía el portal y reconoce que sigue produciendo al dejar de pulsar. Preguntar qué puede fabricar después y dónde, sin sugerir la respuesta.
3. En una segunda pasada comprobar objetivos y señales al gastar una de las dos monedas, el cierre y foco de paneles, lotes, selección de base, montaje, oleada de evolución y extracción. Cancelar, reaparecer, salir del radio y volver tras la regeneración. Confirmar que no quedan señales atascadas.
4. Revisar ES/EN, móvil pequeño vertical y horizontal, tablet, teclado, mando, foco y zonas seguras. Probar sin audio y con gráficos bajos. Comprobar contraste, colisiones visuales con avisos nativos, mezcla de los seis audios, rendimiento y dos clientes. Mantener las comprobaciones anteriores pendientes.

## Historial del prompt 10 · aprobación general del desarrollador

**Verificación local.** Pasaron los 15 archivos de `tests` con Luau, incluido el historial anterior. Análisis estricto de Rules, Economy, Harvest, Onboarding, Layout y tests. Compilado todo src y tests con luau-compile. Rojo generó exclusivamente `build/Portal.rbxlx`. XML revisado con cinco reglas compartidas idénticas en ambas ubicaciones, un evento remoto, seis AudioPlayer, un Script y un LocalScript.

- [harvest.luau](tests/harvest.luau) prueba costes exactos e insuficientes, etapa, duplicados, importes gigantes, límite, tres botines y plazos, simultaneidad, cancelación, vida, conexión, equipo, alcance, identificadores, agotamiento, salida y regeneración. Compara dos sesiones con y sin extracción para comprobar carga y producción industrial. Verifica migración v1–v3 y recuperación o rechazo de v4. Los diez centros están dentro de 50 studs, fuera de las bases y separados por más de dos radios de alcance.
- [layout.luau](tests/layout.luau) comprueba ocho tamaños de 320×568 a 2560×1080, incluidos 568×320 y 844×390. El taller cabe con margen. En 568×320 el selector portátil queda en unos 111×28 px, pendiente de valorar al tacto.
- Dobles locales temporales de servicios e instancias probaron dos parcelas, reaparición, limpieza, taller ES/EN, confirmación única, aviso, haz, barra, regeneración y parada del bucle sin afectar al generador. El constructor creó 47 instancias por herramienta (23 piezas, 22 uniones, un emisor de haz como Attachment y la Tool) y 121 locales para los diez puntos, incluidos un Beam y un ProximityPrompt compartidos. El audio añade hasta tres copias y tres conexiones Wire. Son recuentos de construcción, sin medir FPS, memoria ni replicación real. Se retiraron tres piezas centrales superpuestas del instrumento.

## Seis rutas simuladas desde cero

[survey_sim.luau](tests/survey_sim.luau) avanza a intervalos de 1/6 s. Estima la distancia entre centros con un 20 % de desvío, 12 studs/s, 2 s por compra, 8 s tras Distorsión, 1,5 s de búsqueda por hallazgo y duración configurada más 0,1 s redondeada al siguiente paso. Respeta regeneración y desplazamientos. No modela colisiones, latencia ni errores humanos.

Las rutas activas pulsan a 1,5/s mientras no viajan ni tienen herramienta y alternan potencia y generación hasta 2/2. Se prioriza fabricar el auxiliar al poder pagarlo. Tras fabricar la herramienta se explora en vez de pulsar. Se elige el punto disponible más cercano. Las rutas 3 y 4 ponderan la distancia al tipo preferido por 0,32. Las mejoras industriales son individuales y cíclicas tras instalar las tres máquinas adicionales. Códigos 1 auxiliar, 2 generador, 3 refinería, 4 estabilizador.

| Ruta | Estrategia | Orden de instalación | Ciclo de mejora |
|---|---|---|---|
| 1 | Industria con pulsos, sin herramienta | 234 | 1234 |
| 2 | Herramienta inmediata, solo montar | 234 | — |
| 3 | Herramienta inmediata, buscar energía | 243 | 22431 |
| 4 | Herramienta inmediata, buscar materia | 324 | 33124 |
| 5 | Generador antes de herramienta, explorar e invertir | 234 | 1234 |
| 6 | Solo producción pasiva tras Distorsión, sin potencia ni generación repetibles | 234 | 1234 |

Segundos desde el inicio salvo recuperación, que mide cuánto tarda el botín bruto en cubrir **ambos** costes desde la compra. No mide el coste de oportunidad.

| Ruta | Portal experimental | Herramienta | Primera extracción | Instalación completa | Recuperación |
|---|---:|---:|---:|---:|---:|
| 1 | 225.7 | — | — | 440.3 | — |
| 2 | 225.7 | 265.7 | 270.8 | 434.7 | 48.3 |
| 3 | 225.7 | 265.7 | 270.8 | 524.0 | 478.0 |
| 4 | 225.7 | 265.7 | 272.3 | 646.2 | 183.5 |
| 5 | 225.7 | 294.3 | 299.5 | 410.8 | 31.0 |
| 6 | 935.0 | — | — | 1446.2 | — |

Acumulados al corte. F/C/I son fragmentos, cristales e inestables. E/M indica energía y materia. El total bruto incluye el entorno. Niveles en orden 1/2/3/4, guion si falta instalar. Tasas automáticas instantáneas medias, incluida la materia del portal y del auxiliar.

| Ruta | Min | F/C/I | Viaje s | Entorno E/M | Bruto E/M | Gasto E/M | Niveles | E/s | M/s |
|---|---:|---|---:|---|---|---|---|---:|---:|
| 1 | 5 | 0/0/0 | 31 | 0/0 | 5032/561 | 2775/410 | 0/0/-/- | 22.00 | 2.60 |
| 1 | 10 | 0/0/0 | 88 | 0/0 | 19255/3189 | 17700/2569 | 4/3/3/3 | 51.80 | 11.48 |
| 1 | 15 | 0/0/0 | 138 | 0/0 | 45461/9201 | 39680/8261 | 6/6/6/5 | 78.00 | 19.74 |
| 1 | 30 | 0/0/0 | 174 | 0/0 | 151848/36685 | 151126/22317 | 8/8/8/8 | 102.30 | 28.13 |
| 1 | 60 | 0/0/0 | 198 | 0/0 | 413870/110887 | 282767/62218 | 10/10/10/9 | 122.40 | 36.60 |
| 2 | 5 | 3/2/0 | 42 | 692/100 | 4737/562 | 3575/510 | 0/0/-/- | 22.00 | 2.60 |
| 2 | 10 | 25/18/3 | 185 | 12701/2268 | 24253/3979 | 11075/1040 | 0/0/0/0 | 27.50 | 4.72 |
| 2 | 15 | 48/37/5 | 322 | 25670/4909 | 45472/8037 | 11075/1040 | 0/0/0/0 | 27.50 | 4.72 |
| 2 | 30 | 117/92/12 | 734 | 65507/12761 | 110059/20142 | 11075/1040 | 0/0/0/0 | 27.50 | 4.72 |
| 2 | 60 | 255/202/26 | 1560 | 145181/28465 | 239233/44351 | 11075/1040 | 0/0/0/0 | 27.50 | 4.72 |
| 3 | 5 | 4/0/0 | 49 | 796/0 | 4766/455 | 2075/410 | 0/-/-/- | 7.00 | 1.10 |
| 3 | 10 | 37/1/0 | 215 | 12021/97 | 23845/1696 | 16785/1525 | 1/4/2/2 | 56.70 | 10.66 |
| 3 | 15 | 69/2/0 | 387 | 36608/288 | 73729/7112 | 63626/3406 | 4/9/4/4 | 97.15 | 20.74 |
| 3 | 30 | 174/4/0 | 926 | 131031/738 | 270380/30556 | 235522/8361 | 6/12/6/6 | 127.10 | 30.05 |
| 3 | 60 | 391/4/0 | 2031 | 348440/738 | 735115/89635 | 587969/13597 | 7/14/7/7 | 147.20 | 36.34 |
| 4 | 5 | 0/3/0 | 46 | 0/150 | 3970/605 | 2075/410 | 0/-/-/- | 7.00 | 1.10 |
| 4 | 10 | 7/28/0 | 218 | 2150/2133 | 10230/3351 | 6075/690 | 0/0/0/- | 22.00 | 3.90 |
| 4 | 15 | 12/50/0 | 379 | 5280/5565 | 25709/9672 | 18500/6429 | 3/3/6/3 | 51.80 | 12.98 |
| 4 | 30 | 32/126/0 | 888 | 21239/20779 | 94281/39456 | 25208/27030 | 4/4/9/4 | 60.90 | 17.50 |
| 4 | 60 | 70/280/0 | 1916 | 55076/55185 | 253237/111959 | 36811/75652 | 5/5/11/5 | 70.50 | 21.97 |
| 5 | 5 | 1/0/0 | 37 | 294/0 | 5134/542 | 3575/510 | 0/0/-/- | 22.00 | 2.60 |
| 5 | 10 | 22/13/1 | 170 | 12615/1831 | 29204/4768 | 27432/3999 | 5/5/4/4 | 68.15 | 15.61 |
| 5 | 15 | 43/26/4 | 311 | 35396/5478 | 75256/14208 | 62948/13597 | 7/7/7/6 | 88.35 | 23.40 |
| 5 | 30 | 110/76/12 | 732 | 118252/20964 | 250465/55474 | 168408/37277 | 9/9/9/8 | 110.55 | 31.81 |
| 5 | 60 | 247/184/25 | 1560 | 303242/57280 | 664262/161226 | 482375/104524 | 11/11/11/10 | 134.75 | 41.79 |
| 6 | 5 | 0/0/0 | 3 | 0/0 | 596/59 | 20/0 | -/-/-/- | 2.00 | 0.20 |
| 6 | 10 | 0/0/0 | 5 | 0/0 | 1196/177 | 20/60 | 0/-/-/- | 2.00 | 0.40 |
| 6 | 15 | 0/0/0 | 5 | 0/0 | 1796/297 | 20/60 | 0/-/-/- | 2.00 | 0.40 |
| 6 | 30 | 0/0/0 | 10 | 0/0 | 26494/5247 | 26377/3899 | 5/5/4/4 | 65.25 | 15.06 |
| 6 | 60 | 0/0/0 | 10 | 0/0 | 185053/48208 | 167353/37177 | 9/9/9/8 | 107.25 | 31.02 |

A una hora la ruta 5 produce 3,59 veces la energía y 3,34 veces la materia de la 6. La 1 consigue 2,24 y 2,30 veces respectivamente. Son estrategias con inversiones distintas. La 3 tarda casi ocho minutos en recuperar la materia por concentrarse en fragmentos. La 2 pierde terreno a largo plazo sin mejorar máquinas. Revisar la visibilidad de los cristales y la facilidad de alternar recursos antes de cambiar precios.

## Pendiente en Studio · prompt 10

1. Abrir `build/Portal.rbxlx` en Play. Llegar a Portal experimental sin montar las tres máquinas extra. En el taller abrir **Extractor portátil** y comprobar saldo insuficiente, pago único de 800/100 y estado en propiedad. Alternar con mejoras industriales.
2. Equipar desde la mochila. Revisar mano R15, orientación del emisor, tamaño, cámara y movilidad. Seguir las flechas al primer fragmento. Usar R, Y o el aviso táctil/clicable. Verificar barra, fragmentos atraídos, sonido y saldo. Tras el primer éxito no debe guiar hacia cada recurso.
3. Recorrer los diez puntos. Probar los tres tipos y su regeneración incluso sin mirar. Salir del radio y volver. Contrastar cobros con [ECONOMY_DESIGN.md](ECONOMY_DESIGN.md) separando la producción automática. El botín no carga el portal.
4. Repetir la acción, alejarse, desequipar y morir durante extracciones distintas. Sin pago ni zumbido residual. Reaparecer con una herramienta gratis. Revisar mezcla con Efectos a cero, generador y música.
5. Con dos clientes comprobar parcela ajena, independencia y salida durante extracción. Revisar controles, lectura ES/EN, táctil pequeño, mando y coste de animación en dispositivo modesto.

## Historial de fase 3, bloque 1 · aprobación general del usuario

**Evidencia local.** Pasaron los 13 archivos Luau, el análisis estricto de reglas, Economy, Layout, Onboarding y pruebas, la compilación y el build. El XML contiene las cuatro reglas compartidas idénticas a los originales en ambos lados, Factory, IndustryPanel, IndustryEffects, un RemoteEvent y seis AudioPlayer. No se abrió Studio.

- `tests/industry.luau` cubre bloqueo, los seis órdenes, recursos exactos y falta de cada uno, duplicados, espacios ocupados e incompatibles, argumentos adicionales, aislamiento, mejoras en las dos monedas y cuatro modos, pagos gigantes, límites, tasas combinadas y parciales, migración v2 y recuperación v3. La suite anterior cubre v1. Se rechazan ubicaciones duplicadas, máquinas desconocidas, niveles y fracciones inválidos.
- En la primera ejecución la prueba de guía comparaba tablas clonadas por identidad y la prueba extrema dejó ciclos sin liquidar. Se comparan ahora todas las claves y valores. La liquidación agrupa periodos completos que conservan las fracciones. A niveles máximos se comparó una hora acumulada con 3 600 pasos. Remanentes exactos, diferencia relativa de saldos inferior a 10⁻¹⁰. Sin tolerancia para compras.
- Pruebas adicionales de consola con servicios y objetos simulados. El manejador rechazó parcela ajena, muerte, distancia, argumentos alterados y solicitudes consecutivas. Aceptó mejoras en máquina y banco, y limpió sesión, parcela y temporizador al salir. El panel simuló fondos insuficientes, idiomas, selección C, inspección, ×10 y bloqueo de espacio ocupado.
- El recuento instrumental de constructores con objetos simulados dio 54 instancias de ampliación, 36 del generador, 26 de refinería y 53 de estabilizador, **169** al completar, sin GUI local ni prompts locales. En la CLI, 10 000 pasos de producción a niveles técnicos máximos tardaron unos 18 ms. Medianas de 87 ms para 200 cálculos MAX y 98 ms para 200 transacciones MAX de potencia. No son mediciones de cliente móvil, renderizado o red.

Desde la raíz, con las CLI disponibles en PATH, se pueden repetir las pruebas mantenidas.

```powershell
$cases = Get-ChildItem -LiteralPath tests -Filter '*.luau'
luau $cases.FullName
luau-analyze src/server/Rules src/server/Economy.luau src/client/Onboarding.luau src/client/Layout.luau tests
luau-compile --null src tests
rojo build -o build/Portal.rbxlx
```

## Siete rutas desde cero

`tests/industrial_sim.luau` aplica Economy cada tercio de segundo. Un pulso cada dos pasos salvo si se compra en ese paso o ya se juega pasivamente. Omite las distancias, lectura de menús, red y espera de cierre de la guía. Se compra Distorsión, extractor y Portal experimental en cuanto se pueden pagar, antes de otras inversiones. Las compras son ×1. Cada ruta espera al siguiente elemento de su propia secuencia, incluso si hay alternativas asequibles.

P = potencia, O = producción inicial, X = extractor, G = generador avanzado, R = refinería, S = estabilizador. Tras la inversión inicial se construyen las tres máquinas en el orden indicado, y después se repite el ciclo de mejoras.

| Ruta | Inversión inicial | Montaje | Ciclo |
|---|---|---|---|
| 1 Manual | PPPOPP | SGR | PPSXGR |
| 2 Automática | OOOPOO | GSR | OGGSXR |
| 3 Materia | POPO | RGS | RXRGPS |
| 4 Equilibrada | POPOPO | GRS | POXGRS |
| 5 Ahorro | Ninguna | GRS | Acumular |
| 6 Pasiva desde Distorsión | Ninguna | GRS | OGXRS |
| 7 Pasiva desde generador avanzado | POPO | GRS | GOGXRS |

### Hitos y amortización en segundos

X y Portal son tiempos desde aparición. El último de G, R y S marca la instalación completa. Pausa mide el mayor intervalo antes de completar sin **ninguna** compra asequible, no la espera por la siguiente inversión elegida. Retorno G/R/S estima segundos para recuperar los costes con la ganancia marginal observada a igual actividad (pasiva en la transición de la ruta 7). Si ambas producciones crecen se usa el mayor plazo de las dos monedas. R solo recupera directamente su materia, no sus 2 500 de energía. Las últimas cuatro columnas miden la primera mejora de cada máquina en su moneda de pago. Son plazos a tasa constante, sin nuevas inversiones. El extractor original mantiene su retorno inicial de 300 s si se mantiene la tasa de Distorsión.

| Ruta | X | Portal | G | R | S | Pausa | Ret. G | Ret. R | Ret. S | Mej. X | Mej. G | Mej. R | Mej. S |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 45.7 | 143.0 | 297.0 | 339.0 | 260.0 | 6.7 | 80.0 | 56.3 | 606.1 | 266.7 | 46.2 | 181.4 | 370.4 |
| 2 | 61.0 | 202.0 | 237.0 | 410.3 | 360.0 | 6.7 | 100.0 | 66.7 | 500.0 | 266.7 | 48.0 | 207.5 | 392.2 |
| 3 | 49.7 | 189.0 | 287.0 | 251.7 | 412.0 | 6.7 | 100.0 | 124.1 | 500.0 | 250.0 | 48.0 | 277.8 | 416.7 |
| 4 | 47.7 | 161.7 | 192.3 | 233.0 | 346.3 | 8.7 | 100.0 | 75.0 | 454.5 | 266.7 | 48.0 | 207.6 | 377.4 |
| 5 | 79.7 | 329.7 | 378.3 | 428.3 | 585.0 | 6.7 | 100.0 | 100.0 | 625.0 | — | — | — | — |
| 6 | 297.0 | 922.0 | 1056.0 | 1181.0 | 1431.0 | 19.7 | 100.0 | 150.0 | 1000.0 | 266.7 | 48.0 | 389.6 | 769.2 |
| 7 | 49.7 | 189.0 | 223.7 | 295.7 | 522.7 | 6.7 | 100.0 | 138.5 | 909.1 | 266.7 | 48.0 | 317.5 | 606.1 |

### Producción y gasto

Niveles en orden P/O/X/G/R/S. Guion indica ausencia. Energía y materia son totales generados/gastados desde cero. El saldo es la diferencia. Pulso/auto expresa energía por acción y energía por segundo. Materia/s es la tasa media teórica de cierre según la actividad vigente. Pausa se acumula hasta cada corte.

| Ruta | Min | Niveles | Energía | Materia | Pulso/auto | Materia/s | Pausa s |
|---|---:|---|---:|---:|---:|---:|---:|
| 1 | 5 | 5/1/0/0/-/0 | 8474/8267 | 928/760 | 22.50/26.25 | 6.40 | 6.7 |
| 1 | 10 | 11/1/3/3/3/3 | 33910/32629 | 5315/2209 | 42.00/50.40 | 22.21 | 6.7 |
| 1 | 15 | 13/1/4/4/4/4 | 69532/65497 | 12316/3306 | 49.30/59.45 | 27.63 | 6.7 |
| 1 | 30 | 15/1/5/5/5/5 | 198465/148321 | 39540/5152 | 57.00/69.00 | 33.70 | 6.7 |
| 1 | 60 | 17/1/6/6/6/6 | 498079/362299 | 106299/8261 | 65.10/79.05 | 40.47 | 6.7 |
| 2 | 5 | 1/5/0/0/-/- | 6218/3599 | 687/410 | 10.00/25.00 | 4.40 | 6.7 |
| 2 | 10 | 1/8/2/5/2/2 | 24984/23399 | 3664/1557 | 13.50/71.55 | 16.97 | 6.7 |
| 2 | 15 | 1/9/4/8/4/4 | 57052/55371 | 9923/3306 | 14.50/100.05 | 25.42 | 6.7 |
| 2 | 30 | 1/11/5/11/5/5 | 180027/170909 | 36223/5152 | 15.00/129.00 | 33.10 | 6.7 |
| 2 | 60 | 1/12/6/13/6/6 | 474696/402370 | 103042/8261 | 15.50/150.35 | 39.82 | 6.7 |
| 3 | 5 | 2/2/0/0/0/- | 5812/5275 | 733/590 | 12.00/22.00 | 6.60 | 6.7 |
| 3 | 10 | 4/2/2/2/5/2 | 22825/14109 | 4023/3981 | 21.60/43.20 | 16.72 | 6.7 |
| 3 | 15 | 5/2/3/3/6/3 | 47758/18286 | 9769/6329 | 25.20/51.80 | 20.92 | 6.7 |
| 3 | 30 | 6/2/5/4/9/4 | 137144/25484 | 32818/27523 | 29.00/60.90 | 28.42 | 6.7 |
| 3 | 60 | 7/2/6/5/11/5 | 346182/37895 | 91692/76531 | 33.00/70.50 | 35.36 | 6.7 |
| 4 | 5 | 3/3/0/0/0/- | 8501/5543 | 1087/590 | 14.00/23.00 | 7.20 | 8.7 |
| 4 | 10 | 8/8/5/4/4/4 | 34621/32880 | 6197/3899 | 34.80/69.60 | 25.80 | 8.7 |
| 4 | 15 | 10/9/6/6/6/6 | 76796/74227 | 15784/8261 | 43.40/91.45 | 36.24 | 8.7 |
| 4 | 30 | 12/12/9/9/9/8 | 239127/238057 | 56297/37177 | 52.80/127.05 | 54.78 | 8.7 |
| 4 | 60 | 14/14/11/10/10/10 | 639761/636838 | 165143/74184 | 63.00/147.00 | 66.88 | 8.7 |
| 5 | 5 | 0/0/0/-/-/- | 2366/20 | 280/60 | 4.00/2.00 | 1.00 | 6.7 |
| 5 | 10 | 0/0/0/0/0/0 | 10629/10020 | 1532/940 | 10.00/25.00 | 6.60 | 6.7 |
| 5 | 15 | 0/0/0/0/0/0 | 22629/10020 | 3512/940 | 10.00/25.00 | 6.60 | 6.7 |
| 5 | 30 | 0/0/0/0/0/0 | 58629/10020 | 9452/940 | 10.00/25.00 | 6.60 | 6.7 |
| 5 | 60 | 0/0/0/0/0/0 | 130629/10020 | 21332/940 | 10.00/25.00 | 6.60 | 6.7 |
| 6 | 5 | 0/0/0/-/-/- | 606/20 | 60/60 | 4.00/2.00 | 0.40 | 19.7 |
| 6 | 10 | 0/0/0/-/-/- | 1206/20 | 180/60 | 4.00/2.00 | 0.40 | 19.7 |
| 6 | 15 | 0/0/0/-/-/- | 1806/20 | 300/60 | 4.00/2.00 | 0.40 | 19.7 |
| 6 | 30 | 0/5/5/5/5/4 | 29251/27416 | 5794/5152 | 11.60/72.50 | 17.30 | 19.7 |
| 6 | 60 | 0/9/9/9/9/8 | 212787/176595 | 54689/37177 | 13.20/122.10 | 34.58 | 19.7 |
| 7 | 5 | 2/2/0/0/0/- | 5370/5275 | 613/590 | 12.00/22.00 | 3.90 | 6.7 |
| 7 | 10 | 2/3/1/3/1/1 | 13231/13046 | 2010/1170 | 15.60/49.40 | 8.86 | 6.7 |
| 7 | 15 | 2/6/3/7/3/3 | 33770/32666 | 6050/2209 | 16.80/85.40 | 17.17 | 6.7 |
| 7 | 30 | 2/7/5/10/5/5 | 126441/102399 | 26054/5152 | 18.00/115.50 | 25.90 | 6.7 |
| 7 | 60 | 2/8/6/12/6/6 | 360311/239978 | 79798/8261 | 18.60/136.40 | 32.00 | 6.7 |

La ruta manual termina antes la instalación. La equilibrada lidera en generación acumulada a la hora. La automática alcanza la mayor tasa energética pasiva. Elegir siempre la misma secuencia puede dejar recursos sin invertir. El primer montaje equilibrado se adelanta a los cuatro minutos. Se mantienen los valores para medir primero tiempos reales de recorrido y decisión.

## Comprobar en Studio

1. Reabrir `build/Portal.rbxlx`, F5, recorrer la guía y las tres etapas. Verificar que la expansión izquierda y las mejoras industriales solo aparecen con el Portal experimental.
2. En el banco derecho, usar F, X de mando o el aviso táctil. Seleccionar una máquina, cambiar de base sin pagar y confirmar. Comparar señal A/B/C, descuento único, activación y sentido de los conductos. Repetir en otro orden en una sesión nueva.
3. Inspeccionar físicamente las cuatro máquinas y probar los modos, también desde el banco. Alejarse, morir y reaparecer. Verificar cierre, continuidad, rechazo sin efectos, confirmación y sonido únicos por lote, volumen, hitos y retirada de flechas.
4. Sin niveles adicionales, las cuatro máquinas al nivel 0 deben dar 10 por pulso y 25/s. En 10 s sin pulsos y con remanentes iniciales a cero, esperar 250 de energía y 43 de materia con media unidad pendiente. Verificar en ventanas de ciclos completos.
5. Con dos clientes comprobar aislamiento, salida y reutilización de parcela. Revisar ES/EN, navegación con mando, escalado táctil y tablet, colisiones, cámara, claridad de flujos, FPS e instancias reales en dispositivos. Cronometrar los hitos.

## Historial de fase 2 · bloque 3 · aprobación general del usuario

**Local** — Pasaron `luau tests/crafting.luau tests/experiment.luau` y los nueve archivos del bloque 2. Los 24 cortes anteriores de progresión conservaron sus resultados. Análisis estricto de módulos puros y pruebas, compilación de src y tests y build Rojo correctos. En el XML se verificaron las dos copias de Amount, Pricing y Progression contra los originales, un RemoteEvent y seis AudioPlayer.

- Se probaron la etapa previa, identificadores y argumentos incorrectos, falta de materia, saldo exacto, duplicados, liquidación de varios ciclos, extractor obligatorio, falta de cada recurso por separado, descuento conjunto, niveles, remanente, débitos gigantes, cambio de tasas con ciclos parciales, modos de compra tras evolucionar, aislamiento, versiones 1 y 2 y datos corruptos.
- Comprobaciones adicionales en consola con dobles de prueba. El manejador de servidor rechazó solicitudes a distancia, desde otro laboratorio, sin vida, manipuladas y duplicadas. Se comprobó limpieza al salir. El panel con objetos simulados alternó estaciones, bloqueó compras sin fondos, cerró al confirmar y mantuvo MAX. Estas pruebas no ejecutan el motor.

## Simulación desde cero

Una acción de producción cada 2/3 s y decisión cada 1/3 s. Se evoluciona y fabrica en cuanto se alcanza el coste, con prioridad sobre las mejoras. Una compra por decisión. Los planes 1–5 mantienen 1,5 pulsos/s. El 1 alterna potencia y generador hasta 2/2 y ahorra. El 2 repite tres potencias y un generador, el 3 invierte en orden inverso y el 4 alterna sin límite. Esperan la siguiente compra de su secuencia. El 5 ahorra sin repetibles. El 6 hace lo mismo y deja de pulsar tras Distorsión. Se omiten desplazamientos, consulta de menús y espera de cierre de la guía.

Tiempos en segundos desde aparición. E y M muestran producción bruta/gasto hasta la evolución, incluida la primera. Directa es la materia adicional del extractor. P/G son niveles. Pausa es el mayor tramo tras Distorsión sin ninguna compra asequible, aunque el plan decida esperar más. La última columna compara energía/s activa a 1,5 pulsos/s y pasiva para la instalación resultante.

| Plan | Distorsión | Fabricación | Portal | E | M | Directa | P/G | Pausa | Activa/pasiva |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 6.7 | 49.3 | 188.7 | 2832/1275 | 310/310 | 27 | 2/2 | 7.0 | 25.0/7 |
| 2 | 6.7 | 45.3 | 138.7 | 3170/3159 | 335/310 | 18 | 7/2 | 5.7 | 40.0/7 |
| 3 | 6.7 | 60.7 | 197.0 | 2951/2946 | 322/310 | 27 | 2/6 | 5.0 | 29.0/11 |
| 4 | 6.7 | 47.3 | 191.3 | 4845/4830 | 512/310 | 28 | 7/6 | 28.3 | 44.0/11 |
| 5 | 6.7 | 79.3 | 329.3 | 2600/1020 | 310/310 | 50 | 0/0 | 5.0 | 17.0/5 |
| 6 | 6.7 | 296.7 | 922.0 | 1850/1020 | 310/310 | 125 | 0/0 | 19.7 | 17.0/5 |

La ruta 2 llega antes, la 4 termina con más producción activa y la 3 con más pasiva. Las rutas rápidas adelantan los hitos orientativos. Se mantienen los precios hasta medir el recorrido en Play. La máquina sola recuperaría sus 60 de materia en 300 s a la tasa inicial o 150 s a la mejorada. También permite la evolución. No se simuló producción desconectado.

## Pendiente en Studio · bloque 3

1. Reabrir `build/Portal.rbxlx` desde disco, F5 y completar la primera guía. Revisar controles, extracción y compras anteriores. Cronometrar desde aparición.
2. Seguir las flechas al módulo derecho. Probar F, X de mando o aviso táctil. Verificar receta con 59 y 60 de materia, cierre por distancia o muerte, gasto único, montaje y ausencia de duplicados. Aislar el incremento directo de 1 cada 5 s del producido por energía. Reaparecer y comprobar continuidad.
3. Probar la terminal violeta con Q, Y o toque antes y después de instalar. Probar falta de cada recurso y compra con ambos saldos. Verificar una sola transformación y sonido, accesos, centro cerrado, visibilidad desde ambos lados, fragmento y llegada al colector. Confirmar niveles y cuatro modos, +4 por pulso y +3/s respecto a antes, y 2 de materia directa cada 5 s.
4. Revisar español e inglés, móvil, tablet, teclado, mando, foco, cámara y rendimiento. Probar dos clientes, rechazo de interacción ajena, limpieza al salir y ausencia de celebración al reaparecer. Revisar consola. Sin Studio durante este bloque.

## Historial de fase 2, bloque 2 · aprobado por el usuario

**Comprobado localmente** con Luau 0.751 y Rojo 7.8.1. Sin abrir ni controlar Studio.

- Pasaron los nueve archivos de pruebas, el análisis de módulos puros y pruebas, la compilación, el mapa de fuentes y el build. El XML de `build/Portal.rbxlx` contiene un RemoteEvent, seis AudioPlayer, los programas de servidor y cliente y copias idénticas a los originales de Amount y Pricing en ambos lados.
- Aritmética, dominios inválidos, normalización, formato, comparación, serialización, suma y resta a escalas distintas. Se probaron magnitudes de cero a 10^100000000, incluidos 10¹⁵, 10³⁰, 10¹⁰⁰, 10³⁰⁰, 10⁵⁰⁰, 10¹⁰⁰⁰ y 10¹⁰⁰⁰⁰, y exponentes negativos. Enteros iniciales exactos. Tolerancia relativa inferior a 10⁻¹² solo en pruebas de resultados aproximados. Las compras usan comparaciones estrictas.
- Economía inicial, diez precios de referencia, tutorial, extracción y remanente, producción, sesiones independientes, datos corruptos, bloqueos, modos, niveles y argumentos inválidos, solicitudes consecutivas y saldo insuficiente, exacto y cero. Layout matemático en ocho resoluciones.
- ×10 desde nivel cero cuesta 9 146 en potencia y 15 765 en generación. Coincide con diez ×1. ×100 cuesta aproximadamente 3,44779 × 10²³ y 8,71278 × 10²⁴. Se compararon lotes y compras individuales con capital suficiente, también en la transición entre escalas. MAX se probó con 0, 1, 10, 100, 5 000, un millón y 100 millones de niveles.
- Pruebas complementarias en consola. El manejador real con servicios y distancias simulados rechazó peticiones de otro laboratorio, fuera de alcance, sin vida, manipuladas y tras desconexión. En 1 210 casos justo por debajo del coste de un lote, MAX seguido de ×1 dejó el nivel adicional sin comprar. Se corrigieron empates aparentes por redondeo, con regresiones en `bulk.luau`.
- En una muestra de 90 combinaciones de rama, nivel de partida y lote, la desviación relativa máxima entre suma de precios y lote fue 1,89 × 10⁻¹⁵. Partiendo exactamente del precio agrupado, en 10 combinaciones gigantes la última compra individual quedó corta por redondeos acumulados. Se mantiene el rechazo estricto. Comprobación independiente con productos decimales de 55 posiciones de precisión y factores 165/100 y 170/100 en niveles 100, 10 000, 1 000 000 y 99 999 999. El mayor error relativo de precio individual fue 5,12 × 10⁻⁹ en el último nivel.

Para repetir las pruebas mantenidas desde la raíz con las CLI en PATH, usa

```powershell
luau tests/amount.luau tests/economy.luau tests/upgrades.luau tests/bulk.luau tests/onboarding.luau tests/layout.luau tests/investment.luau tests/progression.luau tests/performance.luau
luau-analyze src/server/Rules src/server/Economy.luau src/client/Onboarding.luau src/client/Layout.luau tests
luau-compile --null src tests
rojo build -o build/Portal.rbxlx
```

## Simulación de progresión

Partida continua tras pagar la primera evolución, con energía, materia y remanente a cero. La simulación omite el coste inicial, los desplazamientos y el tiempo del tutorial. Se usa la economía real con un pulso cada 2/3 s y producción automática cada segundo. Se compra ×1 en cuanto alcance para el siguiente paso de la secuencia, como máximo una vez cada 1/3 s. Si falta saldo se espera aunque otra rama sea asequible.

A repite tres compras de potencia (P) y una de generador (G). B repite tres G y una P. C alterna P y G. D acumula sin comprar. Todas mantienen 1,5 pulsos/s. Cada fila es acumulada hasta ese minuto. Producción indica aporte manual + pasivo por segundo al cierre. La amortización marginal del siguiente nivel en segundos divide el coste entre la ganancia de 3/s para P o 1/s para G.

| Plan | Min | Generada | Gastada | Saldo | Nv. P/G | Producción/s | Materia | Próxima P/G | Amortización P/G (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A | 5 | 9201 | 5828 | 3373 | 9/3 | 33 + 5 | 920 | 3626/271 | 1208.7/271.0 |
| A | 15 | 36008 | 25580 | 10428 | 12/4 | 42 + 6 | 3600 | 16288/460 | 5429.3/460.0 |
| A | 30 | 82292 | 68744 | 13548 | 14/4 | 48 + 6 | 8229 | 44345/460 | 14781.7/460.0 |
| A | 60 | 184402 | 113549 | 70853 | 15/5 | 51 + 7 | 18440 | 73168/781 | 24389.3/781.0 |
| A | 300 | 1150153 | 836103 | 314050 | 19/6 | 63 + 8 | 115015 | 542320/1328 | 180773.3/1328.0 |
| A | 1440 | 6529106 | 6187208 | 341898 | 23/7 | 75 + 9 | 652910 | 4019673/2257 | 1339891.0/2257.0 |
| B | 5 | 5224 | 3254 | 1970 | 2/7 | 12 + 9 | 522 | 109/2257 | 36.3/2257.0 |
| B | 15 | 20200 | 15980 | 4220 | 3/10 | 15 + 12 | 2020 | 180/11088 | 60.0/11088.0 |
| B | 30 | 45146 | 27068 | 18078 | 3/11 | 15 + 13 | 4514 | 180/18850 | 60.0/18850.0 |
| B | 60 | 103380 | 78143 | 25237 | 4/13 | 18 + 15 | 10338 | 297/54476 | 99.0/54476.0 |
| B | 300 | 641866 | 382958 | 258908 | 5/16 | 21 + 18 | 64186 | 490/267637 | 163.3/267637.0 |
| B | 1440 | 3654011 | 3194437 | 459574 | 6/20 | 24 + 22 | 365401 | 808/2235328 | 269.3/2235328.0 |
| C | 5 | 9195 | 8727 | 468 | 8/8 | 30 + 10 | 919 | 2198/3837 | 732.7/3837.0 |
| C | 15 | 37097 | 30894 | 6203 | 11/10 | 39 + 12 | 3709 | 9872/11088 | 3290.7/11088.0 |
| C | 30 | 85915 | 70704 | 15211 | 12/12 | 42 + 14 | 8591 | 16288/32045 | 5429.3/32045.0 |
| C | 60 | 195663 | 145913 | 49750 | 14/13 | 48 + 15 | 19566 | 44345/54476 | 14781.7/54476.0 |
| C | 300 | 1241629 | 1155507 | 86122 | 18/17 | 60 + 19 | 124162 | 328679/454983 | 109559.7/454983.0 |
| C | 1440 | 7154098 | 5464685 | 1689413 | 21/20 | 69 + 22 | 715409 | 1476464/2235328 | 492154.7/2235328.0 |
| D | 5 | 2400 | 0 | 2400 | 0/0 | 6 + 2 | 240 | 40/55 | 13.3/55.0 |
| D | 15 | 7200 | 0 | 7200 | 0/0 | 6 + 2 | 720 | 40/55 | 13.3/55.0 |
| D | 30 | 14400 | 0 | 14400 | 0/0 | 6 + 2 | 1440 | 40/55 | 13.3/55.0 |
| D | 60 | 28800 | 0 | 28800 | 0/0 | 6 + 2 | 2880 | 40/55 | 13.3/55.0 |
| D | 300 | 144000 | 0 | 144000 | 0/0 | 6 + 2 | 14400 | 40/55 | 13.3/55.0 |
| D | 1440 | 691200 | 0 | 691200 | 0/0 | 6 + 2 | 69120 | 40/55 | 13.3/55.0 |

La primera pausa de 300 s sin comprar se cumplió a los 16 min 23 s en A, 17 min 24 s en B y 24 min 46 s en C. D no invierte por definición. C lideró en producción bruta a partir del corte de 15 minutos. A las 24 h, la siguiente potencia de C tarda unos 5,7 días en amortizarse al mismo ritmo. Son proyecciones de juego continuo, sin ingresos desconectado ni evidencia de retención.

## Rendimiento local

Medianas aproximadas de tres series con calentamiento, usando `os.clock` en la CLI. A escala 8,75 × 10¹⁰⁰⁰⁰, 50 000 ciclos de suma, resta y comprobación tardaron 137 ms, 100 000 comparaciones 53 ms y 50 000 formatos 46 ms. En niveles superiores a 10 000, 10 000 precios de ×100 tardaron 290 ms. Con el saldo gigante, 200 consultas MAX tardaron 100 ms y 200 transacciones MAX completas 105 ms. Las cifras excluyen red, renderizado y rendimiento real en móvil.

## Pendiente en Studio · bloque 2

1. Reabrir `build/Portal.rbxlx` desde disco, F5 y completar la guía. Comprobar la terminal violeta antes y después de evolucionar. Usar Q, Y del mando o aviso táctil. Verificar los dos precios iniciales y los beneficios de ×1.
2. Con 40–54 de energía sin gastos previos en repetibles, potencia MAX debe ofrecer un nivel y generador ninguno. Con menos de 9 146 desde nivel cero, ×10 de potencia debe quedar deshabilitado. Verificar que cambiar modo no gasta energía. Comprar MAX, superar nivel 5 y comprobar previsión, gasto, producción y continuidad del remanente.
3. Para probar ×100 sin esperar, en una sesión local de edición sin Rojo conectado, insertar temporalmente `state.energy = require(script.Parent.Rules.Amount).new(1, 30)` dentro de la rama de compra confirmada `if action == "Upgrade" then` en `ServerScriptService.PortalServer.main`, antes de enviar el estado. Ejecutar F5 y evolucionar. Comprobar ×10, ×100 y MAX, incluido el rechazo de ×1 tras agotar el saldo asequible. Descartar la edición sin guardar ni publicar. El build entregado no incluye ese saldo.
4. Confirmar un único aviso, animación y sonido por lote, ninguno ante rechazo. Revisar iconos, tarjetas, sufijos, cifras largas, extracción y avisos agrupados en español e inglés. Verificar navegación con mando, móvil, tablet y PC, cierre por distancia o muerte, dos clientes, replicación, rendimiento y errores de consola.

## Historial de fase 2, bloque 1 · aprobado por el usuario

Pasaron pruebas Luau de economía inicial, onboarding, layout anterior, compras e inversión. Análisis estricto de módulos puros y pruebas, compilación y build Rojo correctos. XML con Economy, UpgradePanel, GroundGuide, Onboarding, un RemoteEvent y seis AudioPlayer. Sin ejecución de Studio.

Repetir con `luau tests/economy.luau tests/upgrades.luau tests/investment.luau tests/onboarding.luau tests/layout.luau`. Las pruebas cubren bloqueo previo, las diez cotizaciones, fondos exactos e insuficientes, cantidades extra, identificadores inválidos, compras simultáneas, tope, separación de estados, producción anterior a una subida pendiente de liquidar y remanente de materia.

## Inversión simulada

Mismo capital de 2000 tras evolucionar. Preparación sin producción y 120 s posteriores con 180 pulsos. P/G indica niveles manual y automático. Neto excluye capital inicial y descuenta las compras. Recuperación = inversión dividida entre producción extra por segundo frente a 0/0. Sin desplazamientos ni tiempo para reunir el capital.

| P/G | Manual/s | Pasiva/s | Total/s | Coste | Bruta 120 s | Neta 120 s | Recuperación |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0/0 | 6 | 2 | 8 | 0 | 960 | 960 | — |
| 5/0 | 21 | 2 | 23 | 692 | 2760 | 2068 | 46,13 s |
| 0/5 | 6 | 7 | 13 | 1039 | 1560 | 521 | 207,80 s |
| 3/3 | 15 | 5 | 20 | 523 | 2400 | 1877 | 43,58 s |

La razón entre producción activa total y pasiva para la misma instalación es 4, 11,5, 1,86 y 4 respectivamente. Las especializaciones se alejan del objetivo orientativo 3–5. Sin pulsos la potencia no se amortiza. Los costes difieren y la tasa de energía no mide el tiempo real de progresión. No se reequilibró.

## Pendiente en Studio

1. Reabre desde disco `build/Portal.rbxlx`. Con F5 completa el tutorial. Antes de evolucionar verifica que no se ofrecen las dos compras.
2. Espera al cierre de la guía y usa Q, Y del mando o el aviso táctil en la terminal violeta. Comprueba los precios 40 y 55. Con saldo insuficiente no debe sonar una compra.
3. Compra potencia y vuelve a la estación azul. Debe dar 6 por pulso y mantener 2/s. Compra generación y verifica 3/s. Comprueba el gasto, el siguiente precio, el paso del nivel 5, el sonido, la animación y que no cambie la etapa.
4. Aléjate, reaparece y prueba también con dos clientes. Verifica cierre, rechazo a distancia, aislamiento, foco de mando, legibilidad móvil y ambos idiomas. La simulación de tamaños no comprueba el renderizado.

## Historial de fase 1.4

- Pasaron `luau tests/onboarding.luau tests/layout.luau`, análisis estricto de módulos puros y pruebas, compilación Luau y build con Rojo. El test de objetivos usa instantáneas congeladas de Economy y cubre bienvenida, pulso, descubrimiento único, ahorro, energía suficiente y sobrante, compra inmediata, ciclo automático confirmado, resincronización y cierre automático sin tocar recursos.
- Se calcularon posiciones de los controles con y sin guía en ocho tamaños. No se renderizó la interfaz ni se inició Play. El XML incluye Voxel y Retro, el módulo de guía, los seis audios y un solo RemoteEvent.

## Pendiente en Studio

1. Reabre desde disco `build/Portal.rbxlx`. Comprueba si desaparece el aviso de migración y si la iluminación conserva su aspecto.
2. Pulsa F5. Recorre libremente el laboratorio, aléjate y vuelve. Comprueba el resaltado azul, la carga, el cristal al quinto pulso y la explicación del uso futuro de la materia. Reaparece durante el recorrido y comprueba que la guía conserva el progreso.
3. Al décimo pulso prueba una compra inmediata en la terminal violeta. En otra sesión sigue generando antes de comprar. Revisa transformación, potencia, tasa automática, combinación con pulsos y retirada de la guía unos segundos después del primer ciclo.
4. Comprueba las flechas al alejarte, cambiar de estación y reaparecer. Deben ocultarse al llegar, volver al alejarte y desaparecer definitivamente tras comprar. El generador no requiere desplazamiento.
5. Cambia el idioma de la experiencia entre español e inglés. Comprueba legibilidad, foco de mando, pantalla táctil, teclado, audio y espacio libre para la cámara y controles. Observa si alguien nuevo puede hacerlo sin ayuda.

## Historial de fase 1.3

- Compilación Luau, análisis de los módulos puros y pruebas de economía y layout anteriores superados. Rojo generó el XML con los seis ID comprobados. El test de layout aún no mide el panel de audio.
- Play en Studio con scripts y pistas sincronizados. La primera ejecución detectó llegada tardía de Seal. Tras esperar los componentes, el arranque mostró seis IsReady, música y portal en reproducción, dos emisores y generador parado. Sin errores nuevos en la consola de esa ejecución.
- Diez acciones de proximidad por código dieron 20 de energía, ocho Pulse y dos Extract. Una compra activó Upgrade y Generator una sola vez. Se observó extracción automática sin Pulse. Se mantuvieron seis reproductores y seis cables en LabOutput, más el enlace del oyente. Se comprobó la curva del portal a 4 y 32 studs.
- Una prueba local temporal del módulo activo silenció música, bajó efectos al 50 % y después a cero. La energía siguió aumentando. Se restauró el volumen. No se operaron botones físicos ni se escuchó el resultado.

## Escucha aprobada por el usuario · controles y permisos aún pendientes

1. Abre `build/Portal.rbxlx` y pulsa F5. Comprueba que entra la música, que el portal se atenúa al alejarte y que el generador empieza apagado.
2. Usa E diez veces junto a la estación azul. Los pulsos 5 y 10 deben sonar cristalinos sin doble golpe. Compra con Q junto a la violeta y compara barrido, motor y extracción automática.
3. En Audio pulsa Música o Efectos para recorrer 100, 75, 50, 25 y 0 %. Cierra con ×. Comprueba silencio, recuperación y navegación con mando, ratón y táctil en ambos idiomas.
4. Escucha más de 123 segundos para valorar empalmes, fatiga, mezcla y sincronía. Probar también en el universo de destino cuando exista.

## Historial de fase 1.2

## Comprobaciones automáticas

- Luau 0.751 compiló src y tests. Pasaron análisis estricto de Economy, Layout y pruebas, economía y ocho tamaños simulados de HUD. Rojo 7.8.1 generó Portal.rbxlx y sourcemap. XML comprobado con ocho módulos, R15, cámara Classic, evento y tres pistas vacías.
- En Play de Studio con scripts sincronizados por código se observó R15 en Arrival, cámara Custom sobre el Humanoid y HUD. MoveTo alcanzó ambas estaciones. El salto simulado subió 6,96 studs y aterrizó. La acción de paso seguía habilitada.
- Los avisos activados por código dieron 10 de energía y 1 de materia al quinto pulso, 20 y 2 al décimo. Cristal en vuelo con estela. Un pulso lejano, argumentos adicionales y una compra a distancia no cambiaron el saldo.
- Tras pagar quedaron 0 y 2. Aparecieron estabilizadores, cambió el ancho del núcleo, se desactivó la compra y giró el generador. Tasa +2/s, pulso anunciado +4. En la repetición final se observaron 20 y 4 tras producción automática.
- Segunda parcela temporal separada 512 studs, cierre independiente y 20 rayos sobre accesos despejados. Colisiones presentes en suelo, estaciones, pilares, cristaleras y cubiertas. Se desambiguaron copas y cubiertas y se repitió la comprobación. Sin errores nuevos observados en consola.
- Descendientes de Lab y LabEffects en cliente, sin avatar ni HUD. Antes 101 + 75 = 176. Ahora 254 + 77 = 331, con distorsión 254 + 112 = 366. El cristal reutilizado añade 12 durante el vuelo. Estos recuentos no miden FPS ni memoria.

No se abrió el archivo generado por separado. Sin capturas ni evaluación artística. Faltan pruebas manuales y rendimiento en dispositivos reales.

## Corrección de orilla y entrada

En una parcela temporal de Studio, las 46 piezas de orilla tenían colisión y 23 de 23 rayos verticales detectaron el césped. Las laderas se alejaron del recorrido. Pasaron compilación, pruebas locales y build. Falta recorrer la orilla y revisar la entrada visualmente en el build actualizado.

## Repetir desde la raíz en PowerShell

Para regenerar el lugar con la copia local de Rojo, fuera de Play y sin cambios manuales pendientes en el archivo generado, usa estos comandos.

```powershell
New-Item -ItemType Directory -Force -Path build | Out-Null
& '..\rojo-7.8.1-windows-x86_64\rojo.exe' build -o build/Portal.rbxlx
```

Para sincronización en directo, ejecuta `serve` en lugar de `build -o build/Portal.rbxlx` y conecta el complemento Rojo al proyecto local. Es opcional para abrir el build.

La CLI oficial de Luau se usó desde una carpeta temporal con SHA-256 verificado. Si tienes los ejecutables accesibles en PATH, repite las pruebas permanentes con estos comandos.

```powershell
luau tests/economy.luau tests/layout.luau
luau-analyze src/server/Economy.luau src/client/Layout.luau tests
luau-compile --null src tests
```

## Validación manual en Studio

1. Abre `build/Portal.rbxlx`. Pulsa **Play (F5)** con Output abierto. El escenario se construye durante Play. Confirma la apariencia de tu avatar, gira la cámara, cambia el zoom y salta. Alterna caminar y correr con **Ctrl izquierdo**, **L3** o el botón de paso.
2. Recorre los dos espacios laterales, la orilla y la base del portal. Comprueba que no hay enganches ni caídas y que el aro permanece cerrado. Revisa la luz y las líneas de visión desde las consolas.
3. Acércate a la consola violeta sin saldo y comprueba el aviso. En la azul usa **E**, **X** de Xbox o toca el aviso. Haz diez pulsos espaciados al menos 0,3 s. Comprueba la trayectoria del cristal en los pulsos 5 y 10.
4. En la violeta usa **Q**, **Y** de Xbox o el aviso táctil. Verifica la nueva silueta, los estabilizadores y el rotor automático y vuelve a la cian para probar el pulso mejorado. Al alejarte deben desaparecer los avisos. Confirma el reinicio al detener Play.
5. Revisa la grieta por delante, detrás y de lado, la luz exterior, la trayectoria y el destello de recepción. Prueba móvil vertical y horizontal, PC, mando, español e inglés. Revisa la legibilidad y el espacio para movimiento y salto. Repite con dos clientes reales en **Server & Clients** y verifica que solo progresa quien interactúa.
6. Comprueba la sincronización en vivo de Rojo si la usas. El build permite jugar sin el complemento. Prueba los efectos cuando se hayan asignado según [ASSETS.md](ASSETS.md).

Si falla alguna prueba, anota dispositivo, paso y primer error de Output.
