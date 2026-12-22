# Plan por fases

Objetivo: una app Android que guarde localmente videos públicos propios o con permiso, sin cuentas ni servidor propio. La versión de PC queda fuera del alcance inicial.

## Fase 0: decisiones y preparación
- [ ] Confirmar el canal de distribución (GitHub, tienda u otro) y revisar sus políticas y las condiciones de cada plataforma; no prometer compatibilidad universal.
- [ ] Revisar las licencias y obligaciones de distribución de youtubedl-android, yt-dlp, FFmpeg y sus dependencias, incluidas las variantes realmente compiladas. Documentar fuentes, avisos y cambios exigidos antes de publicar.
- [x] Crear cuenta y repositorio público en GitHub.
- [ ] Definir versiones compatibles de Android, Flutter, Java y dependencias; fijarlas en el proyecto y en CI.
- [x] Crear un flujo de GitHub Actions que genere el proyecto Flutter, analice, pruebe y produzca un APK de prueba.
- [ ] Preparar la firma de producción: respaldar la clave fuera de GitHub y guardar clave y credenciales en Secrets. Nunca subirlas al repositorio. La firma de prueba no sustituye la de producción.
- [ ] Comprobar los requisitos vigentes de registro o verificación de Android para el canal y los dispositivos elegidos, antes de distribuir.
- **Listo cuando:** se instala y abre un APK de prueba en un dispositivo, CI pasa y las decisiones de distribución y licencias están documentadas.

## Fase 1: interfaz y flujo básico
- [x] Implementar pantallas iniciales de Bienvenida, Inicio, Historial y Ajustes con navegación adaptable; ajustes completos quedan pendientes.
- [ ] Definir estados vacíos, carga y error; validar enlaces sin acceder a cuentas.
- [ ] Crear una interfaz de descarga simulada para probar el recorrido sin depender todavía del motor.
- [x] Añadir pruebas básicas de navegación y validación.
- **Listo cuando:** se puede recorrer el flujo completo en el celular, incluidos errores y estados vacíos.

## Fase 2: prueba técnica y descargas
- [ ] Comprobar primero que las versiones elegidas de youtubedl-android, yt-dlp y FFmpeg funcionan juntas en los dispositivos y arquitecturas objetivo.
- Prototipo integrado con youtubedl-android y FFmpeg 0.18.1, para Android 10 o superior. Compilación, funcionamiento y compatibilidad en dispositivos aún por verificar.
- [ ] Diseñar el canal Flutter/Kotlin con comandos y eventos tipados: iniciar, progreso, cancelar y resultado/error.
- [ ] Guardar los archivos en Descargas mediante las API de almacenamiento apropiadas para cada versión de Android, evitando permisos amplios innecesarios.
- [ ] Ofrecer calidades realmente disponibles y comunicar fallos, cancelaciones y falta de espacio. No garantizar video sin marca de agua.
- [ ] Definir y probar el comportamiento al bloquear la pantalla, perder conexión, cerrar la app o reiniciar el dispositivo; usar las APIs de ejecución en segundo plano y notificaciones que correspondan.
- Implementado servicio de primer plano con notificación y cancelación; la reanudación automática y las pruebas en dispositivos siguen pendientes.
- [ ] Probar enlaces públicos autorizados y documentar resultados y restricciones por plataforma. No eludir DRM, autenticación ni controles de acceso.
- **Listo cuando:** una descarga autorizada funciona de extremo a extremo, se puede cancelar y su resultado se encuentra en Descargas; la compatibilidad por plataforma está registrada sin promesas generales.

## Fase 3: comodidad
- [ ] Recibir enlaces mediante el menú Compartir de Android y procesarlos sin copiar y pegar.
- [ ] Guardar historial local con estado, fecha y referencia al archivo; contemplar archivos movidos o eliminados.
- [ ] Incorporar mensajes de error comprensibles y opciones de reintento cuando corresponda.
- **Listo cuando:** se comparte un enlace desde otra app y se completa o informa claramente el resultado, que aparece en el historial.

## Fase 4: actualizaciones
- [ ] Evaluar el mecanismo de actualización del motor, su procedencia, integridad, compatibilidad y políticas del canal elegido. No ejecutar ni actualizar binarios descargados automáticamente hasta validarlo.
- [ ] Definir frecuencia y controles de actualización; evitar asumir que Android ejecutará una tarea exactamente una vez al día.
- [ ] Consultar versiones de GitHub Releases y avisar al usuario; explicar que la instalación de APK externos requiere intervención y autorización del usuario según Android.
- Implementada consulta manual de la última publicación estable en Ajustes; falta validar con versiones publicadas reales y firma estable.
- [ ] Verificar que una actualización firmada con la misma clave conserva los datos.
- **Listo cuando:** el mecanismo elegido está documentado y una actualización real conserva historial y ajustes.

## Fase 5: pruebas y entrega
- [ ] Probar varios dispositivos y versiones de Android, enlaces no compatibles, mala señal, cancelación, falta de espacio y archivos eliminados.
- [ ] Revisar accesibilidad, rendimiento, permisos, privacidad, licencias y documentación de instalación.
- [ ] Generar el APK de producción firmado, comprobar su instalación y publicar la versión 1.0 en el canal elegido.
- **Listo cuando:** la lista de pruebas y las obligaciones de distribución están completas y los fallos conocidos están documentados.

## Después
- Evaluar versión para PC y nuevas plataformas según resultados y permisos disponibles.
