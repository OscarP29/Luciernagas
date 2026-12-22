# Luciernagas

Prototipo Android para guardar localmente contenido propio o autorizado. El alcance y las fases están en [CONTEXTO.md](CONTEXTO.md) y [PLAN.md](PLAN.md).

## Compilación sin instalar Flutter en la PC

El flujo `.github/workflows/android.yml` genera un proyecto Flutter Android temporal en GitHub Actions, copia el código de `lib/` y las pruebas de `test/`, ejecuta el análisis y las pruebas, y compila un APK de depuración. Flutter está fijado a la versión 3.27.4 y Java a la versión 17. El proyecto generado no se guarda en el repositorio; por ahora, cualquier nueva dependencia o configuración Android debe incorporarse explícitamente al flujo o migrarse a un proyecto Flutter completo versionado.

1. Sube estos archivos al repositorio de GitHub.
2. Abre la pestaña **Actions** y selecciona **Android de prueba**.
3. Abre una ejecución completada correctamente y descarga el artefacto **luciernagas-apk-prueba**. Descomprime el ZIP e instala `app-debug.apk` en el dispositivo.
4. Para ejecutar el flujo manualmente, selecciona **Run workflow** en la página del flujo.

El artefacto se conserva 14 días y no es una publicación de GitHub Releases. El APK está firmado con una clave de depuración temporal del entorno de compilación: sirve para pruebas, no para distribuir la versión final ni garantizar actualizaciones entre ejecuciones. La firma estable de producción se configurará por separado. El identificador Android `com.example.bajavid` es provisional y debe decidirse antes de publicar.

La interfaz actual incluye bienvenida, navegación y validación básica de enlaces, pero todavía no descarga videos. La bienvenida aparece cada vez que se abre la aplicación; recordar que ya se completó queda pendiente. El icono Android se incorpora al proyecto temporal desde `android-assets/`.
