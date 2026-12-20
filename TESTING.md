# Pruebas · integración 3D

## Resultados del 20 de diciembre de 2026

| Prueba | Resultado observado |
| --- | --- |
| Luau 0.751 y Rojo 7.8.1 | Compilación, análisis estricto de Economy, Layout y tests, build y sourcemap correctos. XML con R15, cámara Classic, zoom 5–22, siete módulos, un evento y tres AudioPlayer vacíos. |
| tests/economy.luau | Pasan límites, entradas inválidas, compra única, saldo insuficiente, extracción, remanente, tiempo transcurrido, aislamiento y reinicio. |
| tests/layout.luau | Pasan tamaños y separación del HUD, aviso y selector de paso en ocho resoluciones simuladas. El antiguo cálculo de cámara fija se retiró. |
| Play en Studio | Los siete scripts modificados en el lugar abierto coincidían con los locales. Apareció un R15 en Arrival sobre metal, cámara Custom siguiendo al Humanoid, zoom mínimo 5. Se desplazó con MoveTo hasta ambas estaciones. |
| Salto y reaparición | Asignar Jump desde la prueba no produjo elevación medible. Al simular el estado de salto subió 7,27 studs y aterrizó sobre metal. LoadCharacterAsync devolvió el R15 al punto inicial con cámara, HUD y saldo de sesión. Falta validar la entrada nativa. |
| Interacción por código | InputHoldBegin/End activó los avisos. Un pulso lejano, una cantidad adicional y una compra desde la estación equivocada no cambiaron el saldo. Cambió el ángulo del aro. En el pulso 5 había 10 de energía y 1 de materia, con un cristal en vuelo. En el 10 había 20 y 2. |
| Mejora | Tras comprar se observaron 0 de energía, escala 1,32, aviso de compra deshabilitado, pulso anunciado de +4 y tasa +2/s. Tras cinco ciclos había 10 de energía y 3 de materia. |
| Superficies | El servidor confirmó colisión en suelo, baranda y consolas. En una segunda instancia temporal a 512 studs se verificaron anclajes, punto de aparición y 20 rayos sobre los accesos. No se conectó un segundo jugador real. |
| Audio | Los tres Asset estaban vacíos. No hay música ni reproducción de efectos comprobada. |

Tamaños simulados de 320×568, 390×844, 568×320, 844×390, 1024×768, 1366×768, 1920×1080 y 2560×1080. Sin inspección visual. Play se ejecutó en la sesión abierta de Portal.rbxlx sincronizada por código. El archivo nuevo Portal3D.rbxlx se comprobó como XML, sin abrirlo por separado.

## Repetir desde la raíz en PowerShell

Para regenerar el lugar con la copia local de Rojo, fuera de Play y sin cambios manuales pendientes en el archivo generado, usa estos comandos.

```powershell
New-Item -ItemType Directory -Force -Path build | Out-Null
& '..\rojo-7.8.1-windows-x86_64\rojo.exe' build -o build/Portal3D.rbxlx
```

Para sincronización en directo, ejecuta `serve` en lugar de `build -o build/Portal3D.rbxlx` y conecta el complemento Rojo al proyecto local. Es opcional para abrir el build.

La CLI oficial de Luau se usó desde una carpeta temporal con SHA-256 verificado. Si tienes los ejecutables accesibles en PATH, repite las pruebas permanentes con estos comandos.

```powershell
luau tests/economy.luau tests/layout.luau
luau-analyze src/server/Economy.luau src/client/Layout.luau tests
luau-compile --null src tests
```

## Validación manual en Studio

1. Abre `build/Portal3D.rbxlx` o usa la sesión ya actualizada. Pulsa **Play (F5)** con Output abierto. El escenario se construye durante Play. Confirma la apariencia de tu avatar, gira la cámara, cambia el zoom y salta. Alterna caminar y correr con **Ctrl izquierdo**, **L3** o el botón de paso.
2. Recorre los dos espacios laterales, las barandas y la base del portal. Comprueba que no hay enganches ni caídas y que el aro permanece cerrado. Revisa la luz y las líneas de visión desde las consolas.
3. Acércate a la consola violeta sin saldo y comprueba el aviso. En la cian usa **E**, **X** de Xbox o toca el aviso. Haz diez pulsos espaciados al menos 0,3 s. Comprueba la trayectoria del cristal en los pulsos 5 y 10.
4. En la violeta usa **Q**, **Y** de Xbox o el aviso táctil. Verifica los resultados de la tabla y vuelve a la cian para probar el pulso mejorado. Al alejarte deben desaparecer los avisos. Confirma el reinicio al detener Play.
5. Prueba móvil vertical y horizontal, PC, mando, español e inglés. Revisa la legibilidad y el espacio para movimiento y salto. Repite con dos clientes reales en **Server & Clients** y verifica que solo progresa quien interactúa.
6. Comprueba la sincronización en vivo de Rojo si la usas. El build permite jugar sin el complemento. Prueba los efectos cuando se hayan asignado según [ASSETS.md](ASSETS.md).

Si falla alguna prueba, anota dispositivo, paso y primer error de Output.
