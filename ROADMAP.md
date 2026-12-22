# Roadmap

Una casilla marcada indica que existe evidencia en [TESTING.md](TESTING.md). Solo se trabaja en el bloque autorizado.

## 0. Infraestructura

- [x] Comprobar carpeta, origen Git y versión de Rojo.
- [x] Compilar Luau, generar el lugar y comprobar las rutas del servidor, cliente, evento y audio en el XML.
- [x] Ejecutar pruebas locales de lógica y distribución del HUD con Luau.
- [ ] Abrir el lugar en Studio y verificar la sincronización de un cambio de prueba con Rojo.

## 1. Prototipo vertical

Experiencia aprobada por el usuario. Las casillas pendientes conservan comprobaciones técnicas específicas.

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

### 2.1 Diseño económico

- [x] Documentar decisiones, fórmulas, límites y objetivos provisionales en [ECONOMY_DESIGN.md](ECONOMY_DESIGN.md).

### 2.2 Fundamentos económicos y números grandes · parcial

- [x] Centralizar configuraciones iniciales y verificar que se conserva la economía del tutorial.
- [x] Migrar saldos, cotizaciones y extracción. Probar precisión, exponentes, formato y serialización v1 en Luau.
- [ ] Verificar transporte y lectura de cifras extremas en Studio y dispositivos reales.

### 2.3 Sistema modular de mejoras · parcial

- [x] Probar dos ramas configurables por encima del nivel 5, costes iniciales, aislamiento y producción.
- [ ] Validar en Play terminal, proximidad, rechazos, controles y efectos de compra en ambos idiomas.
- [ ] Ampliar el catálogo y comprobar requisitos de mejoras únicas y permanentes cuando proceda.

### 2.4 Árboles tecnológicos y ramas estratégicas

- [ ] Probar dos rutas de inversión sin exclusiones permanentes.

### 2.5 Evoluciones del portal · parcial

- [x] Probar en Luau el coste doble, requisitos y beneficios del Portal experimental, sesión v2 y lectura de v1.
- [ ] Validar en Play marco, transformación, trayectoria, colisiones y sonido de la tercera etapa.
- [ ] Simular requisitos e integrar etapas 4–10 una por entrega.

### 2.6 Fabricación y utilidad de materia dimensional · parcial

- [x] Probar el consumo único de materia y la producción independiente del extractor en Luau.
- [ ] Validar en Play banco, indicaciones, montaje y funcionamiento tras reaparecer.
- [x] Probar tres recetas industriales y la asignación de bases en Luau (fase 3.1).
- [ ] Verificar la selección y montaje en Play.

### 2.7 Compras múltiples y máxima disponible · validación en Studio pendiente

- [x] Comparar ×1, ×10, ×100 y MAX con precios sucesivos, remanente y límites de saldo y nivel en Luau.
- [ ] Probar selector, previsualización, confirmación y audio únicos por compra en Play.

### 2.8 Simulación y equilibrio económico · parcial

- [x] Simular seis rutas desde cero hasta Portal experimental.

- [x] Comparar cuatro estrategias locales a 1,5 pulsos/s, de 5 min a 24 h. Medir esperas y amortización.
- [ ] Medir tiempo hasta la primera compra a distintas frecuencias y revisar progresión activa frente a pasiva.

## 3. Automatización · parcial

### 3.1 Expansión industrial · aprobación general del usuario

- [x] Probar recetas, seis órdenes, bases exclusivas, sinergias y mejoras ×1/×10/×100/MAX.
- [x] Verificar fracciones, saldos, compatibilidad de sesiones y siete rutas en Luau.
- [ ] Verificar catálogo, inspección, montaje, objetivos, conexiones, audio y rendimiento en Studio y dispositivos.
- [ ] Validar la primera máquina y la ampliación industrial con dos clientes.

### Revisión transversal · prompt 11 · en validación

- [x] Comprobar estados de presentación, requisitos separados, distribución y regresión económica en Luau.
- [ ] Observar a una persona nueva desde la aparición hasta el primer taller sin darle indicaciones.
- [ ] Revisar legibilidad, foco, efectos y recorridos con dispositivos reales. Mantener la revisión creativa de fase 11 como hito independiente.

### 3.2 Trabajadores · pendiente

- [ ] Asignar y retirar un trabajador y comprobar la diferencia de producción.

## 4. Mundo y dimensiones · parcial

### Extracción ambiental adelantada para preparar 3.2 · aprobación general del prompt 10

- [x] Probar en Luau fabricación, extracción de tres tipos, cancelación, cobro único, regeneración y sesiones v1–v4.
- [x] Simular seis rutas con desplazamientos, industria y exploración desde cero.
- [ ] Validar en Play herramienta R15, diez puntos, guía, efectos, controles y aislamiento entre parcelas.

### Mundo y acceso dimensional

- [ ] Conectar la zona central multijugador y dos parcelas personales. Verificar acceso y propiedad de estaciones físicas de mejora.
- [ ] Comprobar que la ampliación física del laboratorio de un propietario no altera la otra parcela.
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

## 11. Revisión creativa del desarrollador

- [ ] Recoger las propuestas personales reservadas por el desarrollador tras su aprobación general del prompt 8.

- [ ] Jugar sesiones extensas, registrar problemas y proponer mejoras propias.
- [ ] Evaluar cada propuesta, priorizar cambios y comprobar las correcciones antes del lanzamiento.

## 12. Publicación

- [ ] Verificar permisos de recursos, idiomas, fichas y dispositivos en una versión privada.
- [ ] Ensayar la restauración de la versión anterior.
- [ ] Publicar solo con autorización y comprobar acceso y primer ciclo en producción.
