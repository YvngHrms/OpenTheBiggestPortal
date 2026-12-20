# Roadmap

Una casilla marcada indica que existe evidencia en [TESTING.md](TESTING.md). Solo se trabaja en el bloque autorizado.

## 0. Infraestructura

- [x] Comprobar carpeta, origen Git y versión de Rojo.
- [x] Compilar Luau, generar el lugar y comprobar las rutas del servidor, cliente, evento y audio en el XML.
- [x] Ejecutar pruebas locales de lógica y distribución del HUD con Luau.
- [ ] Abrir el lugar en Studio y verificar la sincronización de un cambio de prueba con Rojo.

## 1. Prototipo vertical

### 1.1 Integración 3D

- [x] Verificar la economía de pulsos, extracción, compra única y producción en sesión con pruebas Luau.
- [x] Comprobar el aislamiento y la limpieza de dos sesiones con servicios simulados.
- [x] Comprobar las medidas del HUD reducido en ocho resoluciones.
- [x] Comprobar en Play la aparición R15, la cámara nativa, el desplazamiento programado y la reaparición.
- [x] Probar por código las estaciones, el rechazo a distancia, la rotación y la salida del primer cristal.
- [x] Medir en Play la compra, la escala del portal y cinco ciclos automáticos.
- [ ] Validar manualmente el recorrido, las colisiones, el salto y la alternancia entre caminar y correr.
- [ ] Revisar el encuadre, la lectura del HUD y la visibilidad de la extracción y la ampliación desde ambas estaciones.
- [ ] Probar los controles en PC, móvil y mando, y los textos en inglés y español.
- [ ] Repetir con dos clientes reales y confirmar saldos independientes.
- [ ] Asignar y escuchar los tres efectos de [ASSETS.md](ASSETS.md). Confirmar que no se duplican.

### 1.2 Reconstrucción visual

- [x] Comprobar en Play la aparición en la cuenca, los accesos, la extracción, el cambio de geometría y el generador.
- [x] Medir instancias iniciales y tras la compra.
- [x] Aprobación visual del usuario de 1.2 — paisaje, luz, recorrido, dos etapas, máquinas, extracción y HUD.
- [ ] Medir fluidez en móvil y validar con dos jugadores reales.

### 1.3 Identidad sonora

- [x] Asignar seis audios gratuitos y comprobar carga y reproducción local en Play.
- [x] Verificar exclusión de pulso y extracción, activación del generador y mezcla por canales.
- [x] Calidad auditiva aprobada por el usuario.
- [ ] Validar botones de audio por dispositivo y comprobar permisos en el universo de destino cuando exista.

### 1.4 Experiencia inicial y objetivos

- [x] Verificar en Luau el recorrido desde el primer pulso hasta el ciclo automático, acciones anticipadas y cierre automático.
- [x] Comprobar la distribución calculada con la guía en ocho resoluciones.
- [ ] Validar en Studio las indicaciones, la reaparición, las flechas en el suelo, los idiomas y controles con un jugador nuevo.
- [ ] Confirmar que al reabrir el build no reaparece el aviso de iluminación.

## 2. Economía y progresión

- [ ] Medir el tiempo hasta la primera compra con distintas frecuencias de pulso.
- [ ] Probar una primera rama de mejoras con dos elecciones y costes verificables.
- [ ] Ensayar cifras grandes y comprobar formato, límites y redondeo.
- [ ] Integrar las diez evoluciones una por entrega, validando umbral y silueta de cada una.

## 3. Automatización

- [ ] Fabricar una máquina con materia y verificar el gasto una sola vez.
- [ ] Asignar y retirar un trabajador y comprobar la diferencia de producción.

## 4. Mundo y dimensiones

- [ ] Conectar la zona central multijugador y dos parcelas personales. Verificar acceso y propiedad de estaciones físicas de mejora.
- [ ] Comprobar que la ampliación física del laboratorio de un propietario no altera la otra parcela.
- [ ] Extraer y recoger un recurso del entorno con una herramienta. Verificar que se acredita una vez.
- [ ] Impedir el cruce de un portal bloqueado y habilitarlo tras cumplir su requisito.
- [ ] Probar el recorrido laboratorio → primera dimensión → laboratorio.
- [ ] Incorporar las dimensiones 2 a 6 por separado, con acceso, extracción y regreso probados en cada entrega.

## 5. Persistencia

- [ ] Probar guardado y recuperación de una sesión y un fallo de lectura.
- [ ] Verificar una migración sin pérdida de recursos.
- [ ] Simular ausencias de 0, 1 y 25 horas. Limitar a 24 y evitar cobros repetidos.

## 6. Endgame y coleccionismo

- [ ] Validar una ascensión, su reinicio y la concesión única de esencia.
- [ ] Probar la compra de una mejora permanente y después el segundo prestigio.
- [ ] Registrar artefactos de diferente rareza y exhibirlos en el museo de artefactos de la zona central.
- [ ] Completar una misión y desbloquear un logro sin duplicar la recompensa.

## 7. Multijugador

- [ ] Sumar aportes de dos jugadores al megaportal cooperativo de la zona central y validar el reparto al desconectarse uno.
- [ ] Comparar el orden de una clasificación de la zona central con datos de control.

## 8. Monetización

- [ ] Abrir la interfaz comercial desde una tienda física y cerrarla al alejarse.
- [ ] Equipar y quitar un cosmético, verificando que la producción no cambia.
- [ ] Validar una compra de prueba y su reintento sin entrega duplicada.

## 9. Pulido integral

- [ ] Medir el rendimiento del portal con partículas en móvil.
- [ ] Probar música, efectos y ajustes de volumen con recursos autorizados.
- [ ] Revisar cada pantalla en ambos idiomas y con los tres tipos de control.

## 10. Validación comercial

- [ ] Observar dónde abandonan los jugadores antes de la primera ampliación.
- [ ] Comparar retorno y comprensión de la progresión entre dos pruebas acotadas.
- [ ] Revisar precios cosméticos y comprobar que la progresión gratuita se mantiene.

## 11. Publicación

- [ ] Verificar permisos de recursos, idiomas, fichas y dispositivos en una versión privada.
- [ ] Ensayar la restauración de la versión anterior.
- [ ] Publicar solo con autorización y comprobar acceso y primer ciclo en producción.
