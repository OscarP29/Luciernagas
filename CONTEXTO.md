# Luciernagas: contexto

## Objetivo
App Android para guardar videos de TikTok, Instagram, Facebook y YouTube, propios o con permiso. La versión de PC va después.

## Tecnologías
- Flutter (Dart) para la interfaz.
- Kotlin + platform channel para conectar el motor.
- youtubedl-android (yt-dlp + FFmpeg). Revisar su licencia (GPL-3.0) antes de distribuir.
- GitHub Actions para compilar y GitHub Releases para publicar. No se instala nada en la PC.

## Reglas
- Todo se descarga en el celular, sin servidor propio.
- Sin contraseñas de redes sociales; solo contenido público.
- "Sin marca de agua" depende de que la plataforma ofrezca la versión limpia.
- APK firmado siempre con la misma clave, guardada en GitHub Secrets (nunca en el código).

## Diseño
- Estilo plano, tarjetas y botones muy redondeados.
- Identidad: luciérnaga con luz central; animaciones suaves y breves inspiradas en la fluidez de Apple, respetando la preferencia de movimiento reducido.
- Fondo #F2FBE3, lima #B4CC5C, negro #111311, blanco.
- Tipografía Inter o la del sistema.
- Pantallas: Bienvenida, Inicio, Historial, Ajustes.
