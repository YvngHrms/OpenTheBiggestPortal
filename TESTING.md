# Pruebas · fase 2, bloque 1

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
3. Compra potencia y vuelve a la estación azul. Debe dar 6 por pulso y mantener 2/s. Compra generación y verifica 3/s. Comprueba el gasto, el siguiente precio, el tope, el sonido, la animación y que no cambie la etapa.
4. Aléjate, reaparece y prueba también con dos clientes. Verifica cierre, rechazo a distancia, aislamiento, foco de mando, legibilidad móvil y ambos idiomas. El layout simulado aún no prueba la nueva ventana.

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
