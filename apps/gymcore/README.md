<div align="center">

# GymCore

### Gestión de gimnasios desde una aplicación Flutter

![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Plataforma-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![SQLite](https://img.shields.io/badge/Datos-SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Status](https://img.shields.io/badge/Estado-Prototipo%20funcional%20parcial-orange?style=for-the-badge)

**Primer prototipo móvil del ecosistema TECHNOVA.**

</div>

---

## 📌 Descripción

GymCore es un prototipo de aplicación Android desarrollado con Flutter y Dart. Su propósito es apoyar la administración diaria de un gimnasio mediante la configuración del establecimiento, el registro de socios, la creación de planes de membresía y la administración de usuarios con permisos diferenciados.

Esta versión utiliza una base de datos SQLite local mediante `sqflite`. En el código revisado no se identificó una API remota ni sincronización con la nube; por ello, debe entenderse como un prototipo de operación local y no como un SaaS multi-sucursal terminado.

## ✅ Módulos implementados en el código

| Módulo | Alcance encontrado |
|:--|:--|
| **Configuración inicial** | Alta del propietario y asistente de configuración del gimnasio. |
| **Autenticación local** | Inicio de sesión y creación de cuentas locales. |
| **Panel principal** | Dashboard de resumen. |
| **Socios** | Consulta, alta y administración de socios. |
| **Membresías** | Planes y suscripciones de los socios. |
| **Configuración** | Perfil del gimnasio, apariencia y preferencias. |
| **Usuarios y permisos** | Administración de empleados y permisos por rol. |

### Roles definidos

- **OWNER:** propietario principal con acceso total protegido.
- **ADMIN:** administración general.
- **RECEPTIONIST:** socios, membresías y control de accesos según los permisos configurados.
- **SELLER:** operaciones de venta, inventario y caja según los permisos configurados.

## 🚧 Módulos pendientes

La navegación incluye entradas para Punto de venta, Inventario, Caja, Accesos y Reportes. En el código actual estas secciones muestran pantallas de estado vacío o marcadores de posición; no deben presentarse todavía como funciones terminadas.

La configuración permite seleccionar métodos de pago, incluido Mercado Pago Point, pero la propia interfaz indica **“No conectado”**. No hay procesamiento de pagos conectado en esta versión.

## 🧰 Tecnologías y dependencias

| Tecnología | Uso |
|:--|:--|
| **Flutter / Dart** | Interfaz y lógica de la aplicación. |
| **SQLite / sqflite** | Persistencia local de perfiles, usuarios, socios y membresías. |
| **shared_preferences** | Preferencias locales. |
| **path / path_provider** | Rutas y almacenamiento local. |
| **image_picker** | Selección de imagen para el logotipo del gimnasio. |
| **cryptography (Argon2id)** | Derivación y verificación de contraseñas con sal aleatoria. |

La versión de base de datos definida en el código es **4** y el archivo local se denomina `gymcore.db`.

## 🖥️ Requisitos previos

Antes de ejecutar el proyecto, instala y configura:

1. **Flutter SDK**, agregado a la variable de entorno `PATH`.
2. **Android Studio**, con el complemento de Flutter y Dart.
3. **Android SDK** y Android SDK Platform-Tools desde Android Studio → SDK Manager.
4. Un **emulador Android** configurado o un teléfono Android con depuración USB habilitada.
5. Un SDK de Dart compatible con la restricción declarada en `pubspec.yaml`: `^3.13.4`.
6. Java 17 para la compilación Android; el proyecto declara compatibilidad de compilación con Java 17.

Comprueba el entorno desde una terminal:

```bash
flutter --version
flutter doctor -v
```

Si Flutter reporta licencias pendientes de Android, acepta las que correspondan:

```bash
flutter doctor --android-licenses
```

Vuelve a ejecutar `flutter doctor -v` y atiende cualquier requisito pendiente del entorno Android.

## 📥 Obtener el proyecto

Clona el repositorio:

```bash
git clone https://github.com/ManuFortnite2007/TECHNOVA-Website.git
```

Entra a la carpeta independiente de GymCore:

```bash
cd TECHNOVA-Website/apps/gymcore
```

> **Importante:** abre `apps/gymcore` como proyecto Flutter. No abras únicamente la carpeta `lib` ni ejecutes comandos Flutter desde la raíz del sitio web.

## ▶️ Ejecutar desde Android Studio

1. Inicia Android Studio.
2. Selecciona **File → Open**.
3. Busca la carpeta clonada `TECHNOVA-Website/apps/gymcore` y selecciónala.
4. Espera a que Android Studio detecte Flutter y termine de sincronizar el proyecto.
5. Abre `pubspec.yaml` y selecciona **Pub get** cuando Android Studio lo solicite, o ejecuta `flutter pub get) desde la terminal integrada.
6. Inicia un emulador desde **Tools → Device Manager**, o conecta un dispositivo Android con depuración USB.
7. Selecciona el dispositivo en la barra superior.
8. Abre `lib/main.dart` y pulsa **Run ▶**.

La primera ejecución puede tardar más porque Flutter descarga las dependencias y prepara la compilación de Android.

## ⚙️ Ejecutar desde la terminal

Todos estos comandos deben ejecutarse desde `TECHNOVA-Website/apps/gymcore`.

### 1. Descargar dependencias

```bash
flutter pub get
```

### 2. Revisar el código

```bash
flutter analyze
```

### 3. Ejecutar las pruebas incluidas

```bash
flutter test
```

### 4. Ejecutar en un emulador o teléfono conectado

Comprueba los dispositivos disponibles:

```bash
flutter devices
```

Inicia la aplicación:

```bash
flutter run
```

## 📦 Compilar la aplicación Android

Los siguientes comandos también se ejecutan desde `apps/gymcore`.

### APK de depuración (debug)

Útil para pruebas y revisión del prototipo:

```bash
flutter build apk --debug
```

Archivo generado:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

### APK de distribución (release)

Genera una compilación optimizada para pruebas de distribución:

```bash
flutter build apk --release
```

Archivo generado:

```text
build/app/outputs/flutter-apk/app-release.apk
```

> Esta compilación release todavía utiliza la configuración de firma de depuración del proyecto. Antes de distribuirla públicamente debe configurarse una llave de firma propia y protegerla fuera del repositorio.

### Android App Bundle (AAB)

Para generar un paquete Android App Bundle:

```bash
flutter build appbundle --release
```

Archivo generado:

```text
build/app/outputs/bundle/release/app-release.aab
```

Los directorios `build/` son artefactos locales y están excluidos de Git. No es necesario subir el APK/AAB al repositorio para que otra persona pueda reconstruir el proyecto.

## 🧪 Pruebas y validación

La carpeta `test/` incluye pruebas de los permisos predeterminados de los roles OWNER, RECEPTIONIST y SELLER. Para ejecutarlas:

```bash
flutter test
```

La revisión estática se realiza con:

```bash
flutter analyze
```

La ejecución satisfactoria de estos comandos debe comprobarse en el equipo que tenga instalado el SDK de Flutter. La documentación del repositorio no sustituye esa validación local.

## 🗂️ Estructura del proyecto

```text
gymcore/
├── android/
│   ├── app/
│   └── gradle/
├── lib/
│   ├── core/
│   │   ├── auth/
│   │   ├── database/
│   │   ├── security/
│   │   ├── services/
│   │   ├── theme/
│   │   └── widgets/
│   ├── features/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── members/
│   │   ├── memberships/
│   │   ├── settings/
│   │   ├── setup/
│   │   └── shell/
│   ├── app.dart
│   └── main.dart
├── test/
├── pubspec.yaml
└── pubspec.lock
```

## 🔐 Alcance de seguridad y limitaciones

- Las credenciales se gestionan localmente; el código utiliza Argon2id con una sal aleatoria para derivar y verificar hashes de contraseña.
- Los roles y permisos se aplican dentro de la aplicación.
- No se encontró sincronización remota, API de backend ni control de sesiones entre dispositivos.
- Los datos locales requieren una estrategia de exportación y respaldo antes de cualquier uso productivo.
- Los métodos de pago son preferencias de configuración; no se observó una pasarela conectada.
- El identificador Android permanece como `com.example.gymcore_admin` y debe revisarse antes de distribuir una versión pública.
- El proyecto necesita pruebas funcionales en un dispositivo real, revisión de seguridad y validación de recuperación de datos antes de producción.

> **Estado:** prototipo funcional parcial. Los apartados pendientes se desarrollarán por etapas y no se consideran implementados hasta contar con código y pruebas verificables.

## 🗺️ Roadmap propuesto

- [x] Configuración inicial del gimnasio y cuenta OWNER.
- [x] Inicio de sesión local y roles.
- [x] Gestión de socios y membresías.
- [x] Configuración visual y administración de usuarios.
- [ ] Completar punto de venta.
- [ ] Implementar inventario y caja.
- [ ] Implementar control de accesos y reportes.
- [ ] Diseñar backend/API y sincronización segura.
- [ ] Integrar pagos reales mediante un proveedor autorizado.
- [ ] Definir respaldos, recuperación y despliegue productivo.

## 🔗 Relación con TECHNOVA

GymCore se integra en el repositorio principal como una aplicación independiente dentro de `apps/gymcore/`. El sitio comercial TECHNOVA permanece en la raíz del repositorio. Ambos proyectos comparten la identidad TECHNOVA, pero conservan sus propias tecnologías, dependencias y ciclos de desarrollo.

[← Volver al README principal de TECHNOVA](../../README.md)
