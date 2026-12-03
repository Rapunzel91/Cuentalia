# Checklist de distribución – Cuentalia Etapa 9

## Hecho en esta etapa
- [x] Nombre de la app corregido a "Cuentalia" en AndroidManifest
- [x] Permiso de micrófono declarado solo para grabación
- [x] Materiales de Google Play redactados (store_listing.md)
- [x] Política de privacidad redactada (PRIVACY_POLICY.md)
- [x] Workflow de GitHub Actions para compilar APK/AAB en la nube (.github/workflows/build.yml)
- [x] Verificación de código: flutter analyze y flutter test en verde

## Pendiente para publicar (requiere cuenta de desarrollador y archivos finales)
- [ ] Generar APK de prueba desde GitHub Actions (Actions > Build Cuentalia > descargar artefacto cuentalia-debug-apk)
- [ ] Generar AAB firmado para Play Store (requiere keystore de firma; no subir keystore al repositorio)
- [ ] Icono definitivo estilo acuarela 1024x1024
- [ ] Capturas de pantalla reales desde un teléfono/emulador
- [ ] Completar el formulario Data Safety en Play Console con las respuestas propuestas
- [ ] Completar el cuestionario de clasificación de contenido y de app dirigida a familias
- [ ] Subir política de privacidad a una URL pública
- [ ] Pruebas en dispositivos reales Android de gama baja/media

## Cómo generar el APK de prueba en la nube (recomendado)
1. Sube este proyecto a un repositorio de GitHub
2. Ve a la pestaña Actions
3. Ejecuta el workflow "Build Cuentalia"
4. Descarga el artefacto "cuentalia-debug-apk" y ábrelo en tu teléfono Android para instalarlo

## Cómo compilar localmente (si tienes Android Studio)
```
flutter pub get
flutter build apk --debug
```
El APK queda en: build/app/outputs/flutter-apk/app-debug.apk
