# Estado · 20 de diciembre de 2026

**Fase 1 · 1.1 Integración 3D en validación.** La infraestructura local está operativa. Queda comprobar la sincronización en directo con Rojo. El repositorio ya tenía el commit inicial en main. Esta revisión queda local.

- Antes, el servidor desactivaba el avatar, el cliente fijaba la cámara y las piezas carecían de colisión. Ahora se usa el avatar R15, la cámara nativa y un laboratorio transitable por jugador.
- `src/server` mantiene la economía, asigna el laboratorio y valida vida y distancia. `src/shared` proporciona Lab y Geometry. `src/client` controla el HUD, los avisos de proximidad, la presentación del portal y el audio. `tests` contiene las pruebas de economía y distribución.
- Se probaron en Play por código la aparición, el desplazamiento, la reaparición, la rotación, la extracción, la compra y la producción automática. Resultados y límites en [TESTING.md](TESTING.md).
- Se actualizaron los scripts en la sesión abierta de Studio. El build nuevo es `build/Portal3D.rbxlx`. Se conservó en disco el archivo anterior `Portal.rbxlx`.
- Falta revisar a mano la apariencia personal, los controles y cambios de paso, el salto por entrada nativa, el recorrido, la composición visual, ambos idiomas y dos clientes reales. Sin música ni efectos asignados. No hay guardado, herramientas portátiles, viajes ni zona central.

**Siguiente tarea** — Probar manualmente el recorrido desde la aparición hasta las dos estaciones, con salto y cambio de paso. Registrar el resultado antes de cerrar 1.1. Esperar aprobación para continuar.
