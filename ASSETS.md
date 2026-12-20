# Recursos del prototipo

El laboratorio, el portal, el cristal y el HUD se crean con primitivas de Roblox. No requieren modelos, imágenes, productos ni IDs externos.

## Audio pendiente

Faltan tres efectos originales o con licencia y permiso de uso en la experiencia. Los tres están vacíos. El cliente centraliza su reproducción 2D en `src/client/Audio.luau`.

| AudioPlayer | Sonido necesario | Cuándo debe oírse |
| --- | --- | --- |
| Pulse | Chispa eléctrica breve, hasta 0,2 s | Pulso confirmado sin extracción |
| Extract | Campanada cristalina de 0,5 a 0,8 s | Salida del cristal, también en automático |
| Upgrade | Barrido ascendente de 1 a 1,5 s | Compra confirmada |

1. En Studio importa o selecciona cada audio autorizado en el Administrador de recursos. Comprueba los permisos para esta experiencia y copia su ID real.
2. Fuera de Play abre `SoundService > PortalAudio` en Explorer. Selecciona cada AudioPlayer y establece `Asset` con el prefijo `rbxassetid://` seguido del ID. Deja `Looping` desactivado.
3. Prueba los tres eventos por separado. Una extracción sustituye al sonido del pulso. Guarda una copia del lugar si quieres conservar la prueba.
4. Rojo regenera el archivo de build. Para conservar la asignación en el proyecto, registra los valores reales de `Asset` en las propiedades de los AudioPlayer en `default.project.json` y vuelve a comprobar el build.

La música ambiental cósmica en bucle y la mezcla final quedan para la fase 9. No hay música configurada.
