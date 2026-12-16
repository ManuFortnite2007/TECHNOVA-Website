<!--
  TECHNOVA | README principal del monorepo
  Proyectos independientes en una sola rama main.
-->
<div align="center">

<img src="docs/technova-banner.svg" alt="TECHNOVA — Software que ordena tu negocio" width="100%">

### Tecnología para negocios que quieren crecer con control.

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=19&pause=1100&color=35D9D0&center=true&vCenter=true&width=760&lines=Software+que+ordena+tu+negocio;Soluciones+digitales+para+MiPyMEs;Sitio+comercial+%2B+aplicaciones+m%C3%B3viles" alt="TECHNOVA typing animation">
</p>

<p>
  <img src="https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white" alt="HTML5">
  <img src="https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white" alt="CSS3">
  <img src="https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=111111" alt="JavaScript">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite">
</p>

**Ecosistema de soluciones de TECHNOVA** · Sitio comercial y prototipos de productos digitales.

[🌐 Sitio web](#-sitio-web-comercial) · [📱 GymCore](#-gymcore) · [🧰 Tecnologías](#-tecnologías) · [🗺️ Roadmap](#-roadmap)

</div>

---

## ✨ ¿Qué es TECHNOVA?

TECHNOVA es una propuesta empresarial de desarrollo de software y soluciones tecnológicas para **micro, pequeñas y medianas empresas (MiPyMEs)**. Su objetivo es ayudar a los negocios a organizar sus operaciones, consultar información clara y trabajar con mayor control.

Este repositorio funciona como un **monorepo**: concentra proyectos independientes bajo una sola rama principal (`main`). Cada aplicación conserva su propia carpeta, dependencias y documentación para evitar mezclar sus archivos fuente.

## 🧩 Proyectos del repositorio

| Proyecto | Ubicación | Tecnología | Estado |
|:--|:--|:--|:--|
| **Sitio web comercial TECHNOVA** | Raíz del repositorio | HTML5, CSS3, JavaScript | Prototipo frontend estático |
| **GymCore** | [`apps/gymcore/`](apps/gymcore/) | Flutter, Dart, SQLite | Prototipo Android funcional parcial |

### 🌐 Sitio web comercial

La página pública presenta la marca, explica sus servicios, muestra el producto inicial **TECHNOVA POS**, permite explorar planes y ofrece un formulario demostrativo para solicitar información.

> [!IMPORTANT]
> El sitio es un prototipo frontend estático. El formulario valida datos localmente, pero no transmite ni almacena solicitudes. No procesa pagos ni tiene todavía un backend conectado.

**Secciones disponibles:** inicio, soluciones, TECHNOVA POS, planes, nosotros, preguntas frecuentes y contacto.

<div align="center">
  <img src="docs/architecture.svg" alt="Diagrama de arquitectura del sitio comercial TECHNOVA" width="100%">
</div>

#### Tecnologías del sitio

| Tecnología | Uso |
|:--|:--|
| **HTML5** | Estructura semántica y contenido. |
| **CSS3** | Identidad visual, componentes, animaciones y diseño responsive. |
| **JavaScript (Vanilla)** | Menú móvil, interacción, modal, navegación y formulario demostrativo. |
| **SVG** | Logotipo, favicon, banner y diagramas. |
| **GitHub Pages** | Publicación estática desde la raíz del repositorio. |

#### Ejecución local del sitio

Desde la raíz del repositorio:

```bash
python -m http.server 8000
```

Después abre `http://localhost:8000` en tu navegador. También puedes abrir `index.html` directamente.

### 📱 GymCore

GymCore es el primer prototipo móvil vinculado al ecosistema TECHNOVA. Está desarrollado con Flutter y Dart para Android, con almacenamiento local mediante SQLite.

**Funciones presentes en esta versión:**

- Configuración inicial del gimnasio y creación de la cuenta OWNER.
- Inicio de sesión local y administración de usuarios.
- Roles OWNER, ADMIN, RECEPTIONIST y SELLER con permisos diferenciados.
- Panel principal, gestión de socios y planes/suscripciones de membresía.
- Configuración del perfil del gimnasio, apariencia y preferencias de métodos de pago.

**Módulos pendientes:** Punto de venta, inventario, caja, control de accesos y reportes aparecen en la navegación, pero todavía son pantallas de marcador de posición. Mercado Pago Point aparece como “No conectado”; no existe procesamiento de cobros integrado.

> [!NOTE]
> GymCore utiliza SQLite local y no se identificó un backend ni sincronización en la nube. Es un prototipo parcial de operación local, no un SaaS multi-sucursal terminado.

📖 **[Documentación técnica y guía de ejecución de GymCore](apps/gymcore/README.md)**

#### Ejecutar GymCore

Requiere Flutter, Android Studio y Android SDK. Desde la carpeta del proyecto:

```bash
cd apps/gymcore
flutter pub get
flutter run
```

Para generar el APK de depuración:

```bash
flutter build apk --debug
```

La guía de GymCore explica cómo abrirlo en Android Studio, ejecutar las pruebas y generar APK/AAB de distribución.

## 🧰 Tecnologías

| Componente | Tecnologías |
|:--|:--|
| Sitio web | HTML5, CSS3, JavaScript |
| Aplicación móvil GymCore | Flutter, Dart |
| Persistencia de GymCore | SQLite / sqflite |
| Plataforma Android | Android SDK, Gradle, Kotlin (MainActivity) |
| Documentación | Markdown, SVG |
| Publicación web | GitHub Pages |

## 🗂️ Estructura del repositorio

```text
TECHNOVA-Website/
│
├── index.html
├── styles.css
├── script.js
├── .nojekyll
├── README.md
├── .gitignore
│
├── assets/
│   ├── logo-technova.svg
│   └── favicon.svg
│
├── docs/
│   ├── technova-banner.svg
│   └── architecture.svg
│
└── apps/
    └── gymcore/
        ├── android/
        ├── lib/
        ├── test/
        ├── pubspec.yaml
        ├── pubspec.lock
        └── README.md
```

## 🌐 Publicación en GitHub Pages

GitHub Pages publica **únicamente el sitio web estático de la raíz**; la carpeta `apps/gymcore/` permanece como código fuente móvil independiente.

Configuración: **Settings → Pages → Deploy from a branch → `main` → `/ (root)`**.

Dirección prevista:

```text
https://manufortnite2007.github.io/TECHNOVA-Website/
```

La dirección estará disponible después de habilitar Pages y completar el despliegue.

## 🔐 Alcance, seguridad y estado

| Componente | Incluido | Pendiente |
|:--|:--|:--|
| Sitio comercial | Presentación, catálogo de servicios y formulario local. | Backend, CRM, envío de prospectos y pasarela de pagos. |
| GymCore | Autenticación local, roles, socios, membresías y configuración. | POS, inventario, caja, accesos, reportes, API y sincronización. |

- No se deben subir contraseñas, tokens, claves API, keystores ni archivos `local.properties`.
- Los datos de GymCore se guardan localmente; antes de producción se requieren respaldos, gestión segura de claves y pruebas de recuperación.
- Los datos de demostración del sitio son ficticios.
- El proyecto no incluye todavía una licencia formal de distribución.

## 🧭 Roadmap

- [x] Construir el sitio web comercial responsive.
- [x] Preparar documentación y recursos gráficos.
- [x] Incorporar el prototipo Flutter GymCore en `apps/gymcore/`.
- [x] Documentar ejecución, pruebas y compilación Android.
- [ ] Diseñar e implementar el backend/API compartido.
- [ ] Conectar el formulario comercial con CRM.
- [ ] Completar POS, inventario, caja, accesos y reportes de GymCore.
- [ ] Implementar autenticación y sincronización segura en la nube.
- [ ] Integrar pagos reales y probar en dispositivos físicos.
- [ ] Preparar despliegue productivo y monitoreo.

## 🤝 Desarrollo

Este repositorio forma parte del proyecto integrador **TECHNOVA**, desarrollado para la asignatura *Administración de Centros de Información* de la Universidad del Sur (UNISUR).

Los proyectos permanecen separados por carpeta para facilitar su mantenimiento, pruebas y evolución independiente dentro del mismo ecosistema.

## 📄 Licencia y uso

Proyecto académico y demostrativo. No se incorpora una licencia de reutilización o distribución hasta que se apruebe una licencia formal.

---

<div align="center">

<img src="assets/logo-technova.svg" alt="TECHNOVA" width="300">

**TECHNOVA**  
*Software que ordena tu negocio.*

<sub>Construido con visión, tecnología y enfoque en las MiPyMEs.</sub>

</div>
