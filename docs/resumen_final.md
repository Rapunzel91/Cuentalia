# Cuentalia – Resumen final

Cuentos que cobran vida con tu voz.
Aplicación Android para niños de 3 a 7 años y sus familias, en español, que funciona sin internet.

## Qué incluye

### Libro abierto (Etapa 3)
- Lectura en horizontal (landscape) con dos páginas simultáneas
- Texto a la izquierda, ilustración a la derecha, pliegue central
- Flechas para avanzar/retroceder, indicador de progreso y número de página

### Cuentos iniciales (Etapa 5)
1. El conejito que no quería compartir – amistad
2. Ana y el jardín de las mariposas – letra A
3. El osito y los diez globos – números 1 al 10
4. El zorrito que aprendió a ayudar – empatía
5. La tortuga que tenía mucha prisa – paciencia y letra E

Cada cuento tiene 8 páginas breves.

### Narración con voces reales (Etapa 4)
- Grabación por página con la voz real de Mamá, Papá, Abuela, etc.
- Sin clonación de voz con IA
- Perfiles de narradores
- Reproducción automática en el libro, con pausar/reanudar, repetir y avance automático opcional
- Grabaciones guardadas privadas en el dispositivo

### Biblioteca (Etapa 5)
- Categorías, buscador, favoritos
- Continuar leyendo desde la última página visitada

### Editor de cuentos personalizados (Etapa 6)
- 7 plantillas, 8 personajes, 8 escenarios
- Editar título y textos, agregar/eliminar páginas
- Importar imágenes propias por página
- Guardar en “Mis cuentos” y previsualizar en el libro abierto

### Aprendizaje y animaciones (Etapa 7)
- Resaltado automático de la letra objetivo (A, E…)
- Sección educativa por edades 3-4, 5 y 6-7 años
- Animación ambiental suave en las ilustraciones
- Sonidos opcionales: pajaritos, lluvia y viento

### Seguridad (Etapa 8)
- Área de adultos protegida con operación matemática
- Sin chat, sin redes sociales, sin enlaces externos ni compras para el niño
- Micrófono solo al grabar, permiso `RECORD_AUDIO`
- Funciona offline

### Distribución (Etapa 9)
- Materiales para Google Play en `docs/store_listing.md`
- Política de privacidad en `docs/PRIVACY_POLICY.md`
- Workflow de compilación en la nube en `.github/workflows/build.yml`
- Checklist en `docs/distribution_checklist.md`

## Estructura del proyecto
```
cuentalia/
├── lib/
│   ├── main.dart
│   ├── theme/app_theme.dart
│   ├── models/story.dart, narrator.dart
│   ├── data/stories_data.dart, templates_data.dart
│   ├── services/narration_service.dart, library_service.dart, custom_stories_service.dart, ambient_sound_service.dart
│   ├── widgets/story_illustration.dart, story_card.dart, highlighted_text.dart
│   └── screens/home_screen.dart, library_screen.dart, reader_screen.dart,
│       recording_screen.dart, narrators_screen.dart, create_story_screen.dart,
│       learning_screen.dart, parental_gate_screen.dart, adults_area_screen.dart
├── assets/sounds/ (birds.wav, rain.wav, wind.wav)
├── android/
├── docs/
└── pubspec.yaml
```

## Cómo probarla en tu teléfono

### Opción recomendada: APK desde la nube (gratis)
1. Sube la carpeta `cuentalia` a un repositorio de GitHub
2. Ve a la pestaña **Actions** y ejecuta el workflow **Build Cuentalia**
3. Cuando termine, descarga el artefacto **cuentalia-debug-apk**
4. Pasa el archivo `app-debug.apk` a tu teléfono Android
5. Ábrelo e instala (permite “instalar apps desconocidas” si te lo pide)
6. Abre Cuentalia, entra a un cuento y gira el teléfono a horizontal para ver el libro abierto

### Opción local (si tienes Android Studio)
```
cd cuentalia
flutter pub get
flutter build apk --debug
```
El APK queda en `build/app/outputs/flutter-apk/app-debug.apk`

## Verificaciones realizadas
- `flutter analyze` – sin errores
- `flutter test` – All tests passed!
- Compilación local del APK en esta VM: bloqueada por error de Gradle/proxy del entorno, no del código. Por eso se recomienda la compilación en la nube.

## Pendientes para publicar en Google Play
- Icono definitivo estilo acuarela
- Capturas de pantalla reales
- AAB firmado con keystore propio
- Cuenta de desarrollador de Google Play y formularios de Data Safety / familias
