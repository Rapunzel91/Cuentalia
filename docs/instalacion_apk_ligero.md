# Cómo instalar la nueva versión de Cuentalia (APK ligero)

Preparado el 2026-12-04. La versión anterior pesaba ~192–205 MB y la instalación
fallaba con “No se instaló la app”. Esta versión ligera pesa mucho menos
(~25–30 MB) porque solo trae el código para tu tipo de teléfono.

## Antes de desinstalar nada (importante)

Desinstalar Cuentalia **borra las voces grabadas, los favoritos y la página
donde ibas**. Las grabaciones se guardan solo en el teléfono.

- Si todavía **no lograste grabar ninguna voz** (porque salía la pantalla roja),
  no pierdes nada: puedes desinstalar sin problema.
- Si ya grabaste alguna voz que quieras conservar, **no desinstales todavía**;
  avísanos primero y buscamos otra forma.

## Pasos

1. Mantén presionado el icono de **Cuentalia** y toca **Desinstalar**.
   (Solo si no tienes voces grabadas que conservar.)
2. Libera espacio en el teléfono (con el APK ligero basta con ~100 MB libres).
3. Abre el enlace de la compilación en GitHub (te lo pasa Muse) y baja hasta
   **Artifacts**.
4. Descarga **`cuentalia-debug-apk-ligero`** (viene en .zip) y descomprímelo.
5. Abre el archivo **`app-arm64-v8a-debug.apk`**.
   Ese es el que le sirve a tu teléfono (moto g60). No abras el .zip ni los
   otros dos APK (son para otros teléfonos).
6. Si te lo pide, activa **“Instalar apps desconocidas”** para tu navegador o
   administrador de archivos.
7. Toca **Instalar** y luego **Abrir**.

## Si vuelve a fallar

- Revisa que el archivo que abres sea el **.apk** (no el .zip).
- Revisa que haya espacio libre en el teléfono.
- Mándanos foto del mensaje exacto que salga y lo revisamos.

## Qué trae esta versión

- Pantalla inicial blureada con el botón **“¿Leemos un cuento?”**
- Menú principal en carrusel con botones de pincelada pastel
- “La pequeña ardilla y la semilla mágica” con ilustraciones completas,
  animaciones en loop y la letra “a” en naranja
- Música del menú y melodía distinta por cuento (activable en Ajustes)
- **Grabar narración**, **Yo puedo solo / Yo puedo sola** y
  **Mira las grabaciones** (hasta 3 voces por cuento)
- Deslizar el dedo para cambiar de página, además de las flechas

## Pendiente por verificar en tu teléfono

- Que la grabación de voces funcione sin pantalla roja. Si vuelve a salir,
  manda foto del código que se vea para corregir la causa exacta.
