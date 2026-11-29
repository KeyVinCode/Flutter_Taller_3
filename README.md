# 📅 Planner — Gestor de Agenda

Aplicación móvil y web desarrollada en **Flutter** bajo **Clean Architecture**, con
persistencia en **Neon (PostgreSQL Serverless)** y trabajo colaborativo mediante
**GitFlow** para un equipo de 5 aprendices.

> **Taller 3 — Flutter “Gestor de Agenda”**
> Programa de formación SENA · Actividad 8

---

## 📌 Descripción

**Planner** permite gestionar una agenda personal: crear, editar, listar y
eliminar eventos, clasificarlos por categorías y consultarlos en un calendario
interactivo. La aplicación se ejecuta en **Android** y **Web** (las únicas
plataformas habilitadas para el taller).

Alcance funcional:

- Crear, actualizar y eliminar eventos (título, descripción, fecha/hora, categoría, estado y prioridad).
- Visualizar los eventos en un calendario mensual y en un listado filtrable por fecha, estado y prioridad.
- Organizar los eventos por categorías con color identificador.
- Sincronizar la información con la base de datos en Neon a través de una API REST.

---

## 🚦 Estado del proyecto

| Componente | Estado | Observaciones |
| --- | --- | --- |
| Estructura Clean Architecture (`lib/`) | ✅ Lista | Encarpetado completo del taller, con `.gitkeep` en carpetas vacías |
| Proyecto Flutter (Android + Web) | ✅ Listo | Proyecto y targets Android/Web creados |
| Capa `domain` (entidades, contratos, casos de uso) | ✅ Implementado | Entidades, contratos y casos de uso de eventos y categorías |
| Puente PostgREST (cliente, datasource y models) | ✅ Implementado | Usa JWT externo; falta configurar/desplegar la API y sus permisos |
| Capa `presentation` (bloc, pages, widgets) | ✅ Implementado | Bloc, formulario crear/editar, filtros por fecha/estado/prioridad, borrado con confirmación y snackbars |
| Tema y widgets reutilizables | ✅ Implementado | `AppTheme`, `PlannerCalendar`, `EventCard`, estados de carga/error/vacío, chips y editor de eventos |
| Esquema SQL en Neon | ⏳ Pendiente | Responsable: Tech Lead / DevOps |
| API REST desplegada | ⏳ Pendiente | — |
| Build Web desplegada | ⏳ Pendiente | — |

---

## 🔗 Enlaces de despliegue

<!-- Reemplaza cada valor entre <> cuando el despliegue esté disponible -->

| Recurso | URL | Estado |
| --- | --- | --- |
| 🌐 Web (Flutter Web) | `https://<tu-app>.web.app` | ⏳ Pendiente |
| 🔌 Neon Data API / PostgREST | `https://<endpoint-postgrest>` | ⏳ Pendiente |
| 🗄️ Consola Neon | `https://console.neon.tech/app/projects/<project-id>` | ⏳ Pendiente |
| 📦 Repositorio | `https://github.com/KeyVinCode/Flutter_Taller_3` |

---

## 👥 Equipo y ramas asignadas

| Rol | Aprendiz | Rama | Responsabilidad técnica |
| --- | --- | --- | --- |
| 1. Tech Lead / DevOps | `Kevin D. Patiño` | `develop` y `release/*` | Configuración del repo, protección de ramas, revisión de PR y despliegue del esquema SQL en Neon |
| 2. Backend & Data Engineer | `Camila Tobon` | `feature/neon-datasource` | Tablas en Neon, API REST (PostgREST/FastAPI), `data/datasources` y `data/models` |
| 3. Domain Architect | `Yilma López` | `feature/domain-layer` | Entidades `Evento` y `Categoria`, contratos de repositorio y casos de uso |
| 4. UI/UX & Core Widgets | `Sebastian Taborda` | `feature/ui-components` | `ThemeData`, widgets reutilizables, calendario interactivo y tarjetas de eventos |
| 5. State & Integration Dev | `Valery Vergara` | `feature/presentation-logic` | Bloc/Provider, pantallas (`pages/`) e inyección de dependencias con `get_it` |

---

## 🧰 Stack tecnológico

| Capa / Área | Tecnología | Uso |
| --- | --- | --- |
| Framework | Flutter `>= 3.24` (Dart `>= 3.5`) | UI multiplataforma (Android y Web) |
| Gestión de estado | `flutter_bloc` | Eventos, estados inmutables y `BlocListener` para feedback |
| Inyección de dependencias | `get_it` | Registra sesión, cliente, datasource, repositorio, casos de uso y bloc |
| Cliente HTTP | `http` | Consumo de PostgREST |
| Formato de fechas | Utilidades propias (`DateFormatters`) | Fechas y horas en español para `es_CO` |
| Backend | Neon Data API (PostgREST) | Acceso REST a PostgreSQL con JWT y RLS |
| Base de datos | Neon · PostgreSQL Serverless | Persistencia de eventos y categorías |

> Ninguna credencial de Neon se almacena en el cliente: la app solo conoce la URL
> pública de la API (`NeonDataApiConfig.baseUrl`).

---

## 🏗️ Arquitectura — Clean Architecture

El proyecto se organiza en tres capas con dependencias unidireccionales:
`presentation → domain ← data`. El dominio no conoce Flutter ni la base de datos.

```
lib/
├── core/
│   ├── constants/        # URLs de API, colores y tema
│   ├── di/               # Registro de dependencias con get_it
│   ├── errors/           # Manejo de excepciones y Failures
│   ├── network/          # Cliente HTTP (paquete http)
│   ├── session/          # Usuario y JWT leídos de --dart-define
│   ├── theme/            # Tema Material 3 claro/oscuro
│   └── utils/            # Formateadores de fecha, validadores
├── features/
│   └── planner/
│       ├── data/
│       │   ├── datasources/   # Conexión remota con Neon/PostgREST
│       │   ├── models/        # Mapeo JSON <-> Entidad (fromJson / toJson)
│       │   └── repositories/  # Implementación de los contratos de dominio
│       ├── domain/
│       │   ├── entities/      # Objetos de negocio puros (Evento, Categoria)
│       │   ├── repositories/  # Interfaces / Contratos abstractos
│       │   └── usecases/      # Casos de uso (CrearEvento, ListarEventos, etc.)
│       └── presentation/
│           ├── bloc/          # Gestión de estado (Bloc)
│           ├── pages/         # Pantallas completas (HomePage, FormPage)
│           └── widgets/       # Componentes reutilizables (EventCard, CustomInput)
└── main.dart
```

| Capa | Contenido | Regla de dependencia |
| --- | --- | --- |
| `core` | Configuración, errores, cliente HTTP, utilidades | Puede ser usado por cualquier capa |
| `domain` | Entidades, contratos de repositorio y casos de uso | **No** importa `data` ni `presentation` ni paquetes de UI |
| `data` | Models, datasources y repositorios | Implementa los contratos de `domain` |
| `presentation` | Bloc, pages y widgets | Consume casos de uso a través de `get_it` |

**Flujo de una acción (ejemplo: crear evento):**
`FormPage` → `EventoBloc` → caso de uso → `AgendaRepository` (contrato)
→ `AgendaRepositoryImpl` → `PlannerRemoteDataSource` → API REST → Neon.

`EventoModel` serializa el esquema SQL con `fromJson`/`toJson` y payloads separados para
inserción y actualización. El repositorio conserva los errores PostgREST y los clasifica como
errores de red, autenticación, SQLSTATE, API o formato para que presentación pueda manejarlos.

---

## 🎨 Tema y widgets reutilizables

La capa visual vive en `core/theme`, `core/constants`, `core/utils` y
`features/planner/presentation/widgets`. Todo widget consume `Theme.of(context)`
(Material 3), por lo que funciona en modo claro y oscuro sin valores de color fijos.

| Archivo | Propósito |
| --- | --- |
| `core/constants/app_colors.dart` | Paleta base (semillas, estados y fondos de snackbars) |
| `core/theme/app_theme.dart` | `AppTheme.light` / `AppTheme.dark` con `ColorScheme.fromSeed`, tipografía y estilos de tarjeta/input |
| `core/utils/color_utils.dart` | `colorCategoriaPorIndice` y `ColorEventoResolver` para asignar color por categoría |
| `core/utils/date_formatters.dart` | Fechas y horas en `es_CO` (`mesesLargos`, `formatearFechaLarga`, rangos) |
| `widgets/planner_calendar.dart` | Calendario mensual con inicio en lunes, navegación de mes, botón “Hoy”, puntos por día y selección controlada o autónoma |
| `widgets/event_card.dart` | Tarjeta de evento con borde de color por categoría, horario, ubicación, categoría, estado, prioridad y menú de acciones |
| `widgets/category_chip.dart` / `widgets/event_status_chip.dart` | Etiquetas de categoría (color), estado (pendiente/completado) y prioridad (baja/media/alta) |
| `widgets/section_header.dart` | Encabezado de sección con icono, subtítulo y acción opcional |
| `widgets/empty_state.dart` / `widgets/error_view.dart` / `widgets/loading_view.dart` | Estados vacío, error con reintento y carga |
| `widgets/app_snackbar.dart` | Notificaciones `info`, `exito`, `error` y `advertencia` con contraste accesible |
| `widgets/custom_button.dart` / `widgets/custom_input.dart` | Botón e input reutilizables para formularios |

`main.dart` configura `ThemeMode.system`, el locale `es_CO` con
`flutter_localizations` y expone `PlannerApp(home: ...)` para inyectar la pantalla
inicial en pruebas.

### Pruebas de la capa visual

```bash
flutter analyze
flutter test
```

`test/widget_test.dart` valida el arranque con un repositorio falso.
`test/features/planner/presentation/widgets/planner_widgets_test.dart` cubre
`EventCard`, `PlannerCalendar`, estados y `AppSnackBar`. Las pruebas de la fase 3 viven en
`test/features/planner/presentation/bloc/evento_bloc_test.dart`,
`test/features/planner/presentation/pages/evento_form_page_test.dart` y
`test/features/planner/presentation/pages/planner_home_page_test.dart` (carga, filtros,
crear/editar, confirmación de borrado, snackbars y navegación).

---

## 🧠 Lógica de presentación e integración

| Archivo | Propósito |
| --- | --- |
| `core/session/sesion_actual.dart` | Usuario y token de la sesión; lee `NEON_USUARIO_ID` y `NEON_ACCESS_TOKEN` hasta que exista login |
| `core/utils/error_messages.dart` | Traduce errores del repositorio a mensajes amigables y sin detalles internos |
| `presentation/bloc/evento_bloc.dart` | Carga con filtros, crear/actualizar/eliminar, recarga tras escrituras y estados de operación que conservan la lista |
| `presentation/pages/planner_home_page.dart` | Calendario + listado, FAB “Nuevo evento”, edición desde la tarjeta, confirmación de borrado, snackbars y recarga por mes |
| `presentation/pages/evento_form_page.dart` | Formulario crear/editar con `Validators`, selectores de fecha/hora, categorías, estado, prioridad y estado de envío |
| `domain/usecases/listar_categorias.dart` | Caso de uso de categorías consumido por el formulario |

El filtro mensual envía a PostgREST el rango del mes visible como **solapamiento**
(`fecha_fin >= desde` y `fecha_inicio <= hasta`), de modo que un evento que comienza en un mes
anterior y termina en el actual también se muestra. Los filtros de **estado** y **prioridad** se
aplican en la vista sobre los eventos del mes cargado. Al crear, editar o eliminar, el bloc recarga
la agenda con el último filtro mensual usado.

Los errores de escritura no reemplazan la pantalla con `ErrorView`: se emite
`EventoOperacionFallida` conservando los eventos previos y el `BlocListener` muestra un snackbar.
Al guardar desde el formulario, el resultado se devuelve con `Navigator.pop(mensaje)` para que el
home muestre el éxito una sola vez.

---

## 🗄️ Modelo de datos (Neon · PostgreSQL)

El puente Flutter se alinea con el esquema actual de [`database/schema.sql`](database/schema.sql).
Los identificadores son `BIGINT`, las fechas son `TIMESTAMP` y las tablas pertenecen a cada
usuario mediante `usuario_id`.

### Tabla `usuarios`

| Columna | Tipo | Restricciones |
| --- | --- | --- |
| `id` | `bigint` | PK, identity |
| `nombre` | `varchar(100)` | `NOT NULL` |
| `email` | `varchar(150)` | `NOT NULL`, `UNIQUE` |
| `password_hash` | `text` | `NOT NULL` |
| `created_at` | `timestamp` | `NOT NULL`, `DEFAULT now()` |

El cliente Flutter no consulta ni administra `usuarios`/`password_hash`. La autenticación debe
ser responsabilidad de un proveedor confiable que emita JWT; no implementes login comparando
contraseñas desde la app.

### Tabla `categorias`

| Columna | Tipo | Restricciones |
| --- | --- | --- |
| `id` | `bigint` | PK, identity |
| `usuario_id` | `bigint` | FK → `usuarios(id)`, `ON DELETE CASCADE` |
| `nombre` | `varchar(80)` | `NOT NULL` |
| `color_hex` | `char(7)` | `NOT NULL`, `DEFAULT '#2196F3'` |
| `created_at` | `timestamp` | `NOT NULL`, `DEFAULT now()` |

### Tabla `eventos`

| Columna | Tipo | Restricciones |
| --- | --- | --- |
| `id` | `bigint` | PK, identity |
| `usuario_id` | `bigint` | FK → `usuarios(id)`, `ON DELETE CASCADE` |
| `categoria_id` | `bigint` | FK → `categorias(id)`, `ON DELETE SET NULL` |
| `titulo` | `varchar(150)` | `NOT NULL` |
| `descripcion` | `text` | Nulo permitido |
| `ubicacion` | `varchar(200)` | Nulo permitido |
| `fecha_inicio`, `fecha_fin` | `timestamp` | `NOT NULL`, `fecha_fin >= fecha_inicio` |
| `estado` | `varchar(20)` | `NOT NULL`, `DEFAULT 'pendiente'`, valores `pendiente`/`completado` |
| `prioridad` | `varchar(10)` | `NOT NULL`, `DEFAULT 'media'`, valores `baja`/`media`/`alta` |
| `created_at`, `updated_at` | `timestamp` | `NOT NULL`, `DEFAULT now()` |

Si la tabla `eventos` ya existe en Neon, [`database/schema.sql`](database/schema.sql)
incluye al final la sentencia `ALTER TABLE` para agregar `estado` y `prioridad`.
Las fechas se envían en UTC (ISO 8601) y se convierten al tipo `timestamp` de PostgreSQL.

---

## 🔌 Puente Flutter → Neon Data API / PostgREST

`PlannerRemoteDataSource` consulta las tablas `eventos` y `categorias` de PostgREST. La URL
configurada debe ser la raíz de la API PostgREST de Neon e incluir el prefijo/versionado que
indique la consola de Neon. La capa envía un JWT como `Authorization: Bearer ...`. El token y el
usuario se obtienen de `SesionActual`, que hasta que exista login los lee de `--dart-define`
(`NEON_ACCESS_TOKEN` y `NEON_USUARIO_ID`); nunca deben escribirse en el código ni en el repo.

| Operación | Recurso PostgREST | Comportamiento |
| --- | --- | --- |
| Listar eventos | `GET /eventos` | Filtra por usuario; si se envían fechas, devuelve los eventos que se **solapan** con el rango (para el filtro mensual) y opcionalmente filtra por categoría |
| Crear evento | `POST /eventos` | Envía las columnas del esquema, incluidos `estado` y `prioridad`, y recibe la fila creada |
| Actualizar evento | `PATCH /eventos?id=eq.<id>&usuario_id=eq.<usuario>` | Actualiza campos, `estado`, `prioridad` y `updated_at` |
| Eliminar evento | `DELETE /eventos?id=eq.<id>&usuario_id=eq.<usuario>` | Elimina el evento del usuario |
| Listar categorías | `GET /categorias` | Filtra por usuario |

### Configurar y usar

> Para crear la base desde cero, habilitar la Data API y obtener el JWT, sigue
> la guía paso a paso: [`docs/neon-setup.md`](docs/neon-setup.md).

```powershell
# Web (Windows PowerShell: todo en una sola línea)
flutter run -d chrome --dart-define=NEON_DATA_API_URL=https://tu-endpoint-postgrest --dart-define=NEON_ACCESS_TOKEN=tu-jwt --dart-define=NEON_USUARIO_ID=1

# Android
flutter run -d android --dart-define=NEON_DATA_API_URL=https://tu-endpoint-postgrest --dart-define=NEON_ACCESS_TOKEN=tu-jwt --dart-define=NEON_USUARIO_ID=1
```

> `NEON_DATA_API_URL` es obligatoria y `NEON_ACCESS_TOKEN` también debe tener un JWT
> válido para que el cliente pueda consultar PostgREST. `NEON_USUARIO_ID` es opcional
> (por defecto `1`). Los `--dart-define` se aplican al compilar: si cambias alguno,
> detén la ejecución y vuelve a lanzar `flutter run`; un hot reload no los actualiza.

`NeonDataApiConfig.fromEnvironment()` lee la URL y `SesionActual` lee el usuario/token. Al
integrar el proveedor de autenticación real, reemplaza `SesionActual.desdeEntorno` por la sesión
del login; el resto de la aplicación no necesita cambios:

```dart
final client = PostgrestClient(
  config: NeonDataApiConfig.fromEnvironment(),
  accessTokenProvider: () async => sl<SesionActual>().accessToken,
);
final plannerDataSource = PlannerRemoteDataSource(client: client);
```

El datasource ofrece `listarEventos`, `crearEvento`, `actualizarEvento`, `eliminarEvento`
y `listarCategorias`. Las respuestas de PostgREST se validan y sus errores se propagan con
código y detalles; una respuesta sin JWT se rechaza antes de hacer la petición.

---

## 🚀 Puesta en marcha

### Requisitos previos

- Flutter SDK `>= 3.24` con Dart `>= 3.5` (`flutter doctor` sin errores críticos).
- Android Studio / SDK de Android para emulador o dispositivo.
- Chrome para el target web.
- Acceso al repositorio y a la base de datos en Neon.

### Creación del proyecto (solo Android y Web)

```bash
flutter create --platforms=android,web --org com.sena.planner .
flutter pub get
```

### Ejecución

```powershell
# Web: sustituye los valores por los de tu proyecto Neon
flutter run -d chrome --dart-define=NEON_DATA_API_URL=https://tu-endpoint-postgrest --dart-define=NEON_ACCESS_TOKEN=tu-jwt --dart-define=NEON_USUARIO_ID=1

# Android
flutter run -d android --dart-define=NEON_DATA_API_URL=https://tu-endpoint-postgrest --dart-define=NEON_ACCESS_TOKEN=tu-jwt --dart-define=NEON_USUARIO_ID=1

flutter build web --release --dart-define=NEON_DATA_API_URL=https://tu-endpoint-postgrest --dart-define=NEON_ACCESS_TOKEN=tu-jwt --dart-define=NEON_USUARIO_ID=1
flutter build apk --release --dart-define=NEON_DATA_API_URL=https://tu-endpoint-postgrest --dart-define=NEON_ACCESS_TOKEN=tu-jwt --dart-define=NEON_USUARIO_ID=1
```

Si ejecutas solo `flutter run` sin `--dart-define`, la aplicación se detiene al crear
`EventoBloc` con `ApiConfigurationException: Falta NEON_DATA_API_URL`. Es una validación
intencional de configuración, no un error del calendario ni del formulario.

La URL de Neon Data API se configura mediante `--dart-define=NEON_DATA_API_URL=...`, como se
describe en la sección del puente PostgREST. La URL es pública. El JWT de desarrollo también se
pasa por `--dart-define=NEON_ACCESS_TOKEN=...` y no debe escribirse en el código, en el README ni
en un archivo compartido del repositorio.

> La cadena `postgresql://usuario:password@host/base` y las variables `PGUSER`/`PGPASSWORD` son
> credenciales directas de PostgreSQL: sirven para `psql` o para un backend, **no** para Flutter.
> `NEON_DATA_API_URL` debe ser la URL HTTPS del Data API y `NEON_ACCESS_TOKEN` debe ser un JWT;
> nunca pases la contraseña de la base de datos a la aplicación.

---

## 🌿 GitFlow obligatorio

### Ramas

| Rama | Propósito | Origen | Destino del merge |
| --- | --- | --- | --- |
| `main` | Código en producción, etiquetado | — | — |
| `develop` | Integración continua del equipo | `main` | `release/*` |
| `feature/<nombre-tarea>` | Una funcionalidad por rama | `develop` | `develop` (vía PR) |
| `release/vX.0` | Pruebas de integración previas al despliegue | `develop` | `main` y `develop` |

### Reglas del equipo

1. **Prohibido** hacer `push` directo a `main` o `develop` (ramas protegidas en GitHub).
2. Toda funcionalidad nace de `develop`: `feature/nombre-tarea` en `kebab-case`.
3. Para integrar a `develop` se requiere **Pull Request aprobado por al menos 2 compañeros**, incluido el Tech Lead.
4. Al cerrar una fase se crea `release/vX.0`; tras validar se fusiona a `main` y se etiqueta (`git tag v1.0.0`).
5. Cada PR debe compilar (`flutter analyze` sin errores) y describir el cambio y cómo probarlo.

### Ramas del taller

`feature/neon-datasource` · `feature/domain-layer` · `feature/ui-components` ·
`feature/presentation-logic`

### Flujo resumido

```bash
git checkout develop
git pull origin develop
git checkout -b feature/nombre-tarea
# ... desarrollo ...
git push -u origin feature/nombre-tarea   # abrir PR hacia develop

# Cierre de fase
git checkout -b release/v1.0 develop
git checkout main
git merge --no-ff release/v1.0
git tag -a v1.0.0 -m "Primera versión estable"
git push origin main --tags
```

---

## 📝 Convenciones de código

- **Archivos y carpetas:** `snake_case` (`evento_form_page.dart`, `planner_bloc.dart`).
- **Clases:** `PascalCase` (`Evento`, `CategoriaModel`, `CrearEvento`).
- **Variables y métodos:** `camelCase`.
- **Sufijos por capa:** `Model` (data), nombre de acción (domain), `Bloc`/`Event`/`State` (presentation).
- **Commits (Conventional Commits):** `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`.
- **Idioma:** dominio y UI en español; infraestructura (`Model`, `DataSource`, `Repository`) en inglés.

---

## ✅ Lista de verificación de entrega

- [X] Proyecto Flutter creado únicamente con plataformas `android` y `web`.
- [X] Estructura de carpetas idéntica al encarpetado del taller.
- [X] Entidades `Evento` y `Categoria` sin dependencias de Flutter ni de la base de datos.
- [ ] Contrato `AgendaRepository` en `domain/repositories` e implementación en `data/repositories`.
- [ ] Casos de uso `CrearEvento`, `ListarEventos`, `ActualizarEvento`, `EliminarEvento`.
- [ ] Campos `estado` y `prioridad` persistidos y filtrables desde la agenda.
- [ ] `models` con `fromJson` / `toJson`.
- [ ] Inyección de dependencias con `get_it` registrada en un único punto.
- [ ] `ThemeData` propio, calendario interactivo y tarjetas de eventos.
- [ ] Esquema SQL creado en Neon y API REST desplegada.
- [ ] Build web publicada y APK generado.
- [ ] `README.md` actualizado con los enlaces reales de API y Web.
- [ ] Ramas `main`, `develop`, `release/v1.0` y tag `v1.0.0` creados; PRs aprobados por 2 compañeros.

---

## 🔐 Notas de seguridad

- La cadena de conexión de Neon y las credenciales de base de datos **nunca** se incluyen en el
  repositorio ni en Flutter. `NEON_DATA_API_URL` es solo la URL pública del endpoint; no es una
  credencial.
- Antes de exponer las tablas, habilita RLS y concede acceso solo al rol autenticado. Las
  políticas deben vincular `usuario_id` con un claim del JWT firmado por un proveedor confiable.
  Los filtros por usuario del cliente son conveniencia, no control de acceso.
- No uses una clave `service_role`, contraseña de base de datos ni JWT privilegiado en la app.
- Habilita CORS únicamente para el dominio de la app web.
- No subir `*.env`, `key.properties`, `google-services.json` ni archivos de firma (ver `.gitignore`).

---

## 📄 Licencia

Proyecto académico desarrollado con fines formativos en el **SENA**. Uso
educativo; no se autoriza su explotación comercial sin permiso del equipo autor.
