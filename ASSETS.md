# Recursos · fase 1.3

Los seis audios figuran como gratuitos en Creator Store. Se verificaron los ID, el creador, la carga y la reproducción en Play local mediante IsReady e IsPlaying. Se usan por referencia dentro de Roblox bajo las [condiciones de su biblioteca de audio](https://create.roblox.com/docs/audio/assets). No se descargaron archivos ni se presupone licencia de redistribución externa. La experiencia local carece de universo publicado. Queda comprobar acceso en el destino definitivo y aprobar la mezcla de oído.

| Canal | Recurso e ID | Creador | Volumen | Uso |
| --- | --- | --- | --- | --- |
| Music | [Ambient Electronica · 1839824120](https://create.roblox.com/store/asset/1839824120) | APMOfficial | 0,20 | Bucle de 123 s |
| Pulse | [Blip Tone Single High Pitch Synth Blip Stacc · 9125397351](https://create.roblox.com/store/asset/9125397351) | ProSoundEffects | 0,35 | 0–0,18 s |
| Extract | [Synth Sparkle Tone High Pitch Bell Tone Ding · 9126073001](https://create.roblox.com/store/asset/9126073001) | ProSoundEffects | 0,45 | 0,13–0,91 s |
| Upgrade | [Synth Power Up Multi Tone Wind Ups Rise 2 · 9119816710](https://create.roblox.com/store/asset/9119816710) | ProSoundEffects | 0,60 | 0,34–1,83 s |
| Portal | [Metallic Glow Constant Deep Ticking Bassy Hu · 9125674129](https://create.roblox.com/store/asset/9125674129) | ProSoundEffects | 0,15 | Bucle 13,51 s en Seal, hasta 32 studs |
| Generator | [Machine Hum · 1842359866](https://create.roblox.com/store/asset/1842359866) | APMOfficial | 0,12 | Bucle 40,53 s en AutoCore, hasta 22 studs |

Los ID están en `default.project.json` bajo SoundService → PortalAudio. Volúmenes, regiones, bucles y distancias en `src/client/Audio.luau`. Si un recurso deja de estar disponible, selecciona un audio autorizado en Creator Store, copia su ID en Asset dentro del proyecto Rojo, comprueba los recortes y repite las pruebas. No se requieren modelos ni texturas externas.

El extractor portátil reutiliza Pulse al iniciar, Generator durante el haz y Extract al absorber. Son copias locales independientes bajo Efectos, con velocidades 1,38 / 1 / 0,72 para fragmento, cristal e inestable. Sin IDs adicionales. Quedan pendientes en Play la mezcla, el corte al cancelar y el contraste entre tipos.
