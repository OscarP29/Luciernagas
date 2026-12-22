# Luciernagas

Prototipo Android para guardar localmente contenido propio o autorizado. El alcance y las fases están en [CONTEXTO.md](CONTEXTO.md) y [PLAN.md](PLAN.md).

## Compilación sin instalar Flutter en la PC

El flujo `.github/workflows/android.yml` genera un proyecto Flutter Android temporal en GitHub Actions, copia el código de `lib/` y las pruebas de `test/`, ejecuta el análisis y las pruebas, y compila un APK de depuración. Flutter está fijado a la versión 3.27.4 y Java a la versión 17. El proyecto generado no se guarda en el repositorio; por ahora, cualquier nueva dependencia o configuración Android debe incorporarse explícitamente al flujo o migrarse a un proyecto Flutter completo versionado.

1. Sube estos archivos al repositorio de GitHub.
2. Abre la pestaña **Actions** y selecciona **Android de prueba**.
3. Abre una ejecución completada correctamente y descarga el artefacto **luciernagas-apk-prueba**. Descomprime el ZIP e instala `app-debug.apk` en el dispositivo.
4. Para ejecutar el flujo manualmente, selecciona **Run workflow** en la página del flujo.

El artefacto se conserva 14 días y no es una publicación de GitHub Releases. El APK está firmado con una clave de depuración temporal del entorno de compilación: sirve para pruebas, no para distribuir la versión final ni garantizar actualizaciones entre ejecuciones. El identificador Android acordado es `com.oscarp29.luciernagas`; no coincide con el de APK anteriores, por lo que Android los tratará como otra aplicación.

## APK firmado manual

El flujo **APK firmado de prueba** se ejecuta manualmente y no publica un Release. Requiere los secretos de repositorio `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` y `ANDROID_KEY_PASSWORD`. La clave debe mantenerse respaldada fuera de GitHub; nunca guardarla en el repositorio. El flujo comprueba la firma y conserva el APK como artefacto durante siete días. Un APK firmado no significa que las pruebas o la revisión de licencias estén completas.

La aplicación integra experimentalmente youtubedl-android 0.18.1 y FFmpeg para Android 10 (API 29) o posterior. Permite intentar una descarga por vez, elegir un límite de calidad, cancelarla, guardar en `Descargas/Luciernagas`, consultar el historial y recibir enlaces compartidos. Un servicio en primer plano muestra una notificación durante la descarga; en Android 13 o posterior se solicita permiso para mostrar notificaciones. El sistema puede detener la tarea y no se reanuda automáticamente tras un cierre forzado o reinicio. Estas funciones requieren verificación en dispositivos y no garantizan compatibilidad con plataformas o enlaces concretos.

Los intentos fallidos y cancelados guardan el enlace localmente para permitir un reintento manual; no se envía a un servidor propio. La bienvenida se recuerda en el almacenamiento privado de la app y vuelve a aparecer si se borran sus datos. En Ajustes se puede consultar manualmente la última publicación estable de GitHub Releases; la consulta contacta a GitHub y solo compara etiquetas `vX.Y.Z` o `X.Y.Z`. La descarga e instalación de una actualización requieren intervención del usuario. El motor no se actualiza automáticamente.

El motor, las dependencias y la política de cada plataforma deben revisarse antes de publicar. youtubedl-android distribuye su código bajo GPL-3.0; también hay que verificar las licencias y fuentes correspondientes de yt-dlp, FFmpeg y todas las dependencias efectivamente incluidas. La presencia de este repositorio público, por sí sola, no demuestra cumplimiento. No publicar hasta completar esa revisión.

La configuración nativa, incluido el icono, se aplica al proyecto temporal desde `android-assets/`. El código es un prototipo no verificado en un teléfono; el resultado de Actions debe comprobarse antes de instalar.
