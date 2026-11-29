# Configurar Neon desde cero

Guía para crear una base nueva en Neon, aplicar el esquema del Planner y dejarla
lista para que la app Flutter consuma la **Neon Data API**.

> **Importante:** la cadena `postgresql://...`, `PGUSER` y `PGPASSWORD` sirven
> para administrar PostgreSQL con `psql` o el SQL Editor. **No** se usan en
> Flutter. La app usa una URL HTTPS de la Data API y un JWT.

---

## 0. Antes de empezar

- Crea una cuenta en [console.neon.tech](https://console.neon.tech).
- Usa PostgreSQL **18 o anterior**. La Data API todavía no soporta PostgreSQL 19.
- No actives **IP Allow** ni **Private Networking** en el proyecto: la Data API
  no funciona con esas opciones.
- Ten a mano `database/schema.sql` y `database/neon_setup.sql`.
- No escribas contraseñas, cadenas de conexión ni JWT en el repositorio.

---

## 1. Crear el proyecto y la base de datos

En la consola de Neon:

1. Crea un proyecto nuevo, por ejemplo `planner-taller-3`.
2. Elige la región más cercana.
3. Usa la base de datos `neondb` o crea una con ese nombre.
4. Guarda la **cadena de conexión directa** (sin `-pooler`) para administrar la
   base. También puedes usar la conexión *pooled* para consultas normales, pero
   para crear el esquema es más segura la directa.

La cadena tiene esta forma:

```text
postgresql://USUARIO:PASSWORD@HOST/BASE?sslmode=require
```

> Si pegaste esta cadena en un chat, un issue o un archivo compartido, cambia la
> contraseña del rol en Neon.

---

## 2. Aplicar el esquema

### Opción recomendada: SQL Editor

1. Abre el proyecto en Neon.
2. Entra a **SQL Editor**.
3. Copia todo el contenido de `database/schema.sql`.
4. Ejecútalo.
5. Verifica que existan las tablas `usuarios`, `categorias` y `eventos`.

### Opción con `psql`

Si tienes `psql` instalado, en PowerShell:

```powershell
$env:DATABASE_URL = "postgresql://USUARIO:PASSWORD@HOST/BASE?sslmode=require"

psql "$env:DATABASE_URL" -c "select current_database(), current_user;"
psql "$env:DATABASE_URL" -f ".\database\schema.sql"
psql "$env:DATABASE_URL" -c "\dt"
```

Si no tienes `psql`, no hace falta instalarlo: usa el SQL Editor.

---

## 3. Habilitar la Data API

La Data API se habilita **por rama y por base de datos**.

1. En la consola de Neon, abre tu proyecto.
2. Ve a **Postgres database → Data API**.
3. Selecciona la rama correcta, normalmente `main` o `production`.
4. Selecciona la base de datos `neondb`.
5. Pulsa **Enable**.
6. En autenticación, marca **Use Neon Auth** para usar Managed Better Auth.
7. Copia la **Data API URL**. Tendrá una forma parecida a:

```text
https://ep-xxxxx.apirest.us-east-1.aws.neon.tech/neondb/rest/v1
```

> La URL debe ser la raíz de la API. **No** le agregues `/eventos`; la app lo
> agrega automáticamente. Tampoco uses una URL `postgresql://`.

---

## 4. Ejecutar el setup de datos y permisos

Después de habilitar la Data API, abre el **SQL Editor** y ejecuta completo:

```text
database/neon_setup.sql
```

Ese script:

- Crea el usuario demo con `id = 1`.
- Crea las categorías `Personal`, `Trabajo`, `Estudio` y `Salud`.
- Concede permisos al rol `authenticated`.
- Habilita RLS con políticas de demostración.

Si aparece un error como:

```text
El rol "authenticated" no existe...
```

significa que la Data API no está habilitada todavía o que debes volver a
ejecutar el script después de habilitarla.

### Verificar los datos

En el SQL Editor:

```sql
SELECT id, nombre, email FROM public.usuarios;
SELECT id, usuario_id, nombre, color_hex FROM public.categorias;
```

Debe existir el usuario con `id = 1`. Ese es el valor que usarás en
`NEON_USUARIO_ID=1`.

> La tabla `public.usuarios` **no** es la tabla de login. Neon Auth guarda sus
> usuarios en el esquema `neon_auth` y les asigna un UUID. La fila con `id = 1`
> solo existe para satisfacer las claves foráneas de la demo. Por eso el JWT
> puede tener un `sub` UUID distinto: las políticas de demostración no comparan
> ese valor con `usuario_id`.

---

## 5. Refrescar el schema cache

La Data API guarda en caché el esquema. Después de crear o modificar tablas:

- En **Data API → Settings**, usa la opción **Refresh schema cache**.
- O con Neon CLI:

```powershell
neon data-api refresh-schema --database neondb
```

Sin este paso es posible que la API responda que una tabla no existe aunque ya
la hayas creado.

---

## 6. Obtener el JWT de Neon Auth

La Data API necesita un JWT con el claim:

```json
{
  "role": "authenticated",
  "sub": "uuid-del-usuario"
}
```

> El campo **ROLE** que muestra Better Auth (por ejemplo `user`) es el rol de la
> aplicación, **no** el claim `role` del JWT. Neon Auth emite automáticamente
> `"role": "authenticated"` para la Data API; no cambies ese campo a
> `authenticated` en la pantalla del usuario.
>
> El **USER ID** que muestra esa pantalla es el UUID que viaja en el claim
> `sub`. En la demo no tiene que coincidir con `public.usuarios.id = 1`.

`PGUSER` y `PGPASSWORD` no sirven como token de la API.

> No confundas `NEON_AUTH_URL` con `NEON_DATA_API_URL`: la primera se usa para
> iniciar sesión y obtener el JWT; la segunda es la que consume Flutter.

### Obtener la URL de Auth

1. En Neon, abre **Better Auth**.
2. Si está deshabilitado, pulsa **Enable Auth**.
3. Ve a **Settings → Better Auth → Project Info**.
4. Copia la **Auth Base URL**. Tiene una forma parecida a:

```text
https://ep-xxxxx.neonauth.us-east-2.aws.neon.build/neondb/auth
```

### Dónde se asigna la contraseña

La columna `public.usuarios.password_hash` **no la usa Neon Auth**. Puedes
dejarla con `no-auth` o `demo-sin-login`; escribir una contraseña o un hash ahí
no habilita el inicio de sesión.

Neon Auth guarda las credenciales en el esquema `neon_auth`. Para asignar una
contraseña:

- Si el usuario ya existe y no tiene contraseña, elimínalo en
  **Auth → Users → Delete user** y créalo de nuevo con `sign-up/email`.
- Si ya tiene contraseña, no lo borres: usa `sign-in/email` directamente.

### Crear un usuario de prueba

En PowerShell:

```powershell
$env:NEON_AUTH_URL = "https://ep-xxxxx.neonauth.us-east-2.aws.neon.build/neondb/auth"
$env:NEON_EMAIL = "demo@example.com"
$env:NEON_PASSWORD = "Planner123!"

$signUp = @{
    name = "Demo Planner"
    email = $env:NEON_EMAIL
    password = $env:NEON_PASSWORD
} | ConvertTo-Json

try {
    Invoke-RestMethod -Method Post `
      -Uri "$env:NEON_AUTH_URL/sign-up/email" `
      -ContentType "application/json" `
      -Body $signUp
} catch {
    Write-Host "Si el usuario ya existe, continúa con el inicio de sesión."
    Write-Host $_.Exception.Message
}
```

`sign-up/email` es el paso que guarda la contraseña. Si el correo ya existe,
responde `USER_ALREADY_EXISTS`; en ese caso elimina el usuario en Neon Auth y
vuelve a ejecutar el registro, o usa otro correo. La contraseña debe tener entre
8 y 128 caracteres.

Si el usuario ya existe y ya tiene contraseña, sáltate el registro y pasa al
inicio de sesión.

### Iniciar sesión y copiar el JWT

```powershell
$login = @{
    email = $env:NEON_EMAIL
    password = $env:NEON_PASSWORD
} | ConvertTo-Json

$loginResponse = Invoke-WebRequest -UseBasicParsing -Method Post `
  -Uri "$env:NEON_AUTH_URL/sign-in/email" `
  -ContentType "application/json" `
  -Body $login `
  -SessionVariable authSession

$sessionResponse = Invoke-WebRequest -UseBasicParsing `
  -Uri "$env:NEON_AUTH_URL/get-session" `
  -WebSession $authSession

$jwt = @($sessionResponse.Headers["Set-Auth-Jwt"])[0]
if (-not $jwt) {
    $jwt = @($loginResponse.Headers["Set-Auth-Jwt"])[0]
}
$env:NEON_JWT = $jwt

if (-not $env:NEON_JWT) {
    Write-Host "No se encontró Set-Auth-Jwt. Revisa los encabezados:"
    $sessionResponse.Headers | Format-List
} else {
    "JWT cargado: $($env:NEON_JWT.Length) caracteres"
}
```

En la respuesta busca un encabezado parecido a:

```text
set-auth-jwt: eyJhbGciOi...
```

Copia el valor completo y guárdalo en una variable de la sesión de PowerShell:

```powershell
$env:NEON_JWT = "eyJhbGciOi..."
```

### Verificar los claims sin subir el token a internet

Este bloque decodifica el payload localmente. No publiques el JWT ni lo pegues
en `jwt.io` si contiene datos de tu proyecto.

```powershell
function Get-JwtPayload([string] $jwt) {
    $part = $jwt.Split('.')[1].Replace('-', '+').Replace('_', '/')
    switch ($part.Length % 4) {
        2 { $part += '==' }
        3 { $part += '=' }
    }
    $json = [Text.Encoding]::UTF8.GetString(
        [Convert]::FromBase64String($part)
    )
    $json | ConvertFrom-Json
}

$payload = Get-JwtPayload $env:NEON_JWT
$payload | Select-Object sub, role, exp

if ($payload.role -ne 'authenticated') {
    Write-Host "El JWT no trae role=authenticated. No uses este token."
}
```

Debes ver `role: authenticated` y el UUID de tu usuario en `sub`. El `sub` puede
ser distinto de `1`; eso es normal en esta demo.

> El JWT vence aproximadamente a los 15 minutos. Si la API responde
> `JWT token has expired`, vuelve a iniciar sesión y ejecuta Flutter con el token
> nuevo. El token se inyecta al compilar; un hot reload no lo actualiza.

---

## 7. Probar la API antes de Flutter

```powershell
$env:NEON_DATA_API_URL = "https://ep-xxxxx.apirest.us-east-1.aws.neon.tech/neondb/rest/v1"

curl.exe -i -H "Authorization: Bearer $env:NEON_JWT" `
  "$env:NEON_DATA_API_URL/eventos?select=id,titulo&limit=1"

curl.exe -i -H "Authorization: Bearer $env:NEON_JWT" `
  "$env:NEON_DATA_API_URL/categorias?select=id,nombre&limit=10"
```

Interpretación:

| Código | Significado |
| --- | --- |
| `200` | La API, el token y los permisos funcionan. Puede devolver `[]` si no hay filas. |
| `401` | JWT inválido, ausente o vencido. |
| `403` | Faltan `GRANT` o políticas RLS. |
| `404` | URL o ruta incorrecta, o schema cache desactualizado. |
| `500` | Revisa el SQL, los tipos de datos y el schema cache. |

Prueba también una inserción:

```powershell
$evento = @{
    usuario_id = 1
    titulo = "Evento de prueba"
    fecha_inicio = "2026-11-29T10:00:00Z"
    fecha_fin = "2026-11-29T11:00:00Z"
    estado = "pendiente"
    prioridad = "media"
} | ConvertTo-Json

Invoke-RestMethod -Method Post `
  -Uri "$env:NEON_DATA_API_URL/eventos" `
  -Headers @{
      Authorization = "Bearer $env:NEON_JWT"
      Prefer = "return=representation"
  } `
  -ContentType "application/json" `
  -Body $evento
```

Si la inserción responde `201` y devuelve la fila, la app podrá crear eventos.


---

## 8. Ejecutar Flutter

### Web

```powershell
flutter run -d chrome --web-port=8080 `
  --dart-define=NEON_DATA_API_URL="$env:NEON_DATA_API_URL" `
  --dart-define=NEON_ACCESS_TOKEN="$env:NEON_JWT" `
  --dart-define=NEON_USUARIO_ID=1
```

### Android

```powershell
flutter run -d android `
  --dart-define=NEON_DATA_API_URL="$env:NEON_DATA_API_URL" `
  --dart-define=NEON_ACCESS_TOKEN="$env:NEON_JWT" `
  --dart-define=NEON_USUARIO_ID=1
```

### Builds

```powershell
flutter build web --release `
  --dart-define=NEON_DATA_API_URL="$env:NEON_DATA_API_URL" `
  --dart-define=NEON_ACCESS_TOKEN="$env:NEON_JWT" `
  --dart-define=NEON_USUARIO_ID=1

flutter build apk --release `
  --dart-define=NEON_DATA_API_URL="$env:NEON_DATA_API_URL" `
  --dart-define=NEON_ACCESS_TOKEN="$env:NEON_JWT" `
  --dart-define=NEON_USUARIO_ID=1
```

Si Chrome muestra un error de CORS, en **Data API → Settings → CORS origins**
agrega el origen desde el que ejecutas la app, por ejemplo:

```text
http://localhost:8080
```

Para la web publicada agrega también su dominio real.

---

## 9. Problemas frecuentes

| Síntoma | Causa probable | Solución |
| --- | --- | --- |
| `Falta NEON_DATA_API_URL` | No se pasó el `--dart-define` | Reinicia Flutter con la variable |
| `401 Unauthorized` | JWT vencido o inválido | Inicia sesión otra vez y usa el token nuevo |
| `403 permission denied` | Faltan `GRANT` o RLS | Ejecuta `database/neon_setup.sql` |
| `404` en `/eventos` | URL incorrecta o schema cache | Copia la URL exacta y refresca el cache |
| La web falla por CORS | Origen no permitido | Agrega el origen en Data API Settings |
| El formulario no carga categorías | No se ejecutó el seed | Revisa `SELECT * FROM categorias` |
| Los eventos no aparecen | `usuario_id` distinto de 1 | Usa `NEON_USUARIO_ID=1` o ajusta el id |

---

## 10. Seguridad

- La cadena de conexión y `PGPASSWORD` son secretos de administración.
- `NEON_DATA_API_URL` es pública; el JWT es el que autoriza.
- No pongas el JWT en el README, en Git ni en un `.env` versionado.
- Las políticas de `database/neon_setup.sql` son de **demostración**: permiten a
  cualquier usuario autenticado acceder a todas las filas.
- Para producción, cambia `usuarios.id`/`usuario_id` a `TEXT` o `UUID`, usa
  `auth.user_id()` en las políticas y elimina el usuario fijo.
- Rota la contraseña de la base si estuvo expuesta en un chat.

---

## 11. Checklist

- [ ] Proyecto creado en Neon con PostgreSQL 18 o anterior.
- [ ] `database/schema.sql` ejecutado.
- [ ] Data API habilitada en la rama y base correctas.
- [ ] `database/neon_setup.sql` ejecutado.
- [ ] Schema cache refrescado.
- [ ] Usuario de Neon Auth creado e inicio de sesión exitoso.
- [ ] JWT copiado desde `Set-Auth-Jwt`.
- [ ] `curl` devuelve `200` en `/eventos` y `/categorias`.
- [ ] Flutter Web crea, edita, elimina y lista eventos.
- [ ] APK probado contra la misma API.


---

## 12. Nota importante para la entrega

El JWT se inyecta con `--dart-define` al compilar. Eso significa que queda
dentro del bundle web o del APK y **no se renueva solo**. Con Neon Auth caduca
en unos 15 minutos.

Para una demostración:

1. Obtén un JWT nuevo justo antes de presentar.
2. Recompila la web y el APK con ese token.
3. Verifica que la API responda `200` antes de entregar.

Para un enlace público permanente necesitas un login real en la app o un backend
que emita/renueve tokens; no publiques un JWT de larga duración ni credenciales
de PostgreSQL dentro del cliente.

