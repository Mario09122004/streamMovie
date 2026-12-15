# Implementaciones recientes

## Recuperación y cambio de contraseña

Se añadió un flujo completo para que los usuarios puedan recuperar y cambiar su contraseña.

### Backend

- Endpoint `POST /api/v1/auth/forgot-password`.
- Endpoint `POST /api/v1/auth/reset-password`.
- Tokens aleatorios de recuperación.
- Tokens almacenados como hash en la base de datos.
- Expiración del token después de 30 minutos.
- Invalidación del token después de utilizarlo.
- Respuesta genérica para no revelar si un correo está registrado.
- Validación de correo, token y nueva contraseña.
- Migración con los campos:
  - `password_reset_token_hash`
  - `password_reset_expires_at`

## Integración con Resend

El backend envía el correo de recuperación mediante la API de Resend.

Variables requeridas en `backend/.env`:

```env
MAIL_PROVIDER=resend
MAIL_API_KEY=tu_api_key
MAIL_FROM_EMAIL=onboarding@resend.dev
MAIL_FROM_NAME=CineHUB
FRONTEND_URL=http://localhost:8080
```

En producción, `MAIL_FROM_EMAIL` debe pertenecer a un dominio verificado en Resend.

El mensaje enviado incluye un enlace con el token de recuperación y una indicación de que expira en 30 minutos.

## Pantallas Flutter

Se añadieron las siguientes pantallas:

- `frontend/lib/views/auth/forgot_password_view.dart`
  - Permite introducir el correo electrónico.
  - Muestra confirmación después de enviar la solicitud.
  - No revela si la cuenta existe.

- `frontend/lib/views/auth/reset_password_view.dart`
  - Recibe el token desde el enlace del correo.
  - Permite establecer y confirmar la nueva contraseña.
  - Muestra errores de validación y de token expirado.

También se añadió el enlace **¿Olvidaste tu contraseña?** en la pantalla de inicio de sesión.

## Navegación

Flutter detecta el parámetro `resetToken` en la URL y abre automáticamente la pantalla de nueva contraseña.

Después de cambiar correctamente la contraseña, el usuario es redirigido a la pantalla de inicio de sesión.

## Verificaciones realizadas

- `npm run typecheck` del backend: correcto.
- Migraciones de base de datos aplicadas correctamente.
- `flutter analyze`: sin errores nuevos; permanecen avisos deprecated preexistentes de Flutter.

## Compartir películas

Se añadió la opción **Compartir película** en la ficha de cada película.

- Utiliza el menú nativo de compartir mediante `share_plus`.
- Comparte el título y la sinopsis.
- Incluye un enlace con el identificador de la película.
- Al abrir el enlace en la versión web, la aplicación conserva la película pendiente.
- Después de iniciar sesión, se abre automáticamente la ficha de la película compartida.
