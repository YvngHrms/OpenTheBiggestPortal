# Pruebas

## Ejecución local · 20 de diciembre de 2026

| Prueba | Resultado | Alcance |
| --- | --- | --- |
| Git 2.54 y Rojo 7.8.1 | Pasa | Clon vacío en main, origin comprobado. Build XML y sourcemap generados. |
| Luau CLI 0.751 | Pasa | Compilación de src y tests. Análisis estricto de Economy, Layout y sus pruebas. |
| tests/economy.luau | Pasa | Datos inválidos y argumentos extra, frecuencia, saldo insuficiente, extracción y remanente, compra única, desfase de reloj, aislamiento y reinicio. |
| tests/layout.luau | Pasa | Ancho del HUD, botones de al menos 48 px, cámara y extremos del aro ampliado con margen superior simulado de 58 px. |
| Servidor con servicios simulados | Pasa | Ensayo temporal en Luau con el script real, dos jugadores ficticios, conexión, destino de respuestas, producción y salida. |
| Inspección XML | Pasa | Entradas de servidor y cliente, siete módulos, un RemoteEvent, tres AudioPlayer vacíos y sistema de acciones habilitado. |
| Play, dispositivos y audio | Pendiente | Studio no tenía un lugar abierto. No se comprobó ejecución en el motor, interacción, aspecto, rendimiento ni reproducción de sonido. |

Resoluciones simuladas de 320×568, 390×844, 568×320, 844×390, 1024×768, 1366×768, 1920×1080 y 2560×1080. La simulación solo comprueba geometría, sin renderizar.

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

## Validación pendiente en Roblox Studio

1. Abre `build/Portal.rbxlx` con Studio actualizado. Usa **Play (F5)**, con la ventana Output abierta. El laboratorio aparece en el cliente durante Play. En edición no hay escenario ni avatar.
2. Espera el HUD con energía y materia en cero. Intenta ampliar sin saldo. Debe indicar cuánto falta. Comprueba los anillos y la iluminación.
3. Pulsa **E** cinco veces, con al menos 0,3 s entre pulsos. Debes ver 10 de energía, 1 de materia y un cristal hacia el colector derecho. Repite otras cinco veces para llegar a 20 y 2.
4. Amplía con **Q**. Debes ver nivel 2, 0 de energía tras el gasto, 2 de materia y un portal mayor. Sin pulsar, espera cinco ciclos de +2/s. Debes llegar a 10 de energía y 3 de materia. El siguiente pulso suma 4. No debe permitir otra compra.
5. Comprueba los botones con clic y táctil. Prueba **X** para pulso e **Y** para ampliar en mando con distribución Xbox. Revisa orientación vertical y horizontal, cambios de entrada y textos en español e inglés.
6. Detén y repite. El saldo vuelve a cero. Prueba **Server & Clients** con dos clientes y compra solo en uno. El otro debe seguir en cero.
7. Para probar sonido, sigue [ASSETS.md](ASSETS.md). Sin IDs debe haber silencio y el juego debe seguir funcionando.

Registra el primer error de Output, el dispositivo y el paso que falla. No se necesitan credenciales de servicios, publicación ni DataStores.
