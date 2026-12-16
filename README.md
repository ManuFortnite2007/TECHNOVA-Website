<div align="center">

<img src="docs/technova-banner.svg" alt="TECHNOVA — Software que ordena tu negocio" width="100%">

### Tecnología para negocios que quieren crecer con control.

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=19&pause=1100&color=35D9D0&center=true&vCenter=true&width=760&lines=Software+que+ordena+tu+negocio;Soluciones+digitales+para+MiPyMEs;Tecnolog%C3%ADa+con+visi%C3%B3n+de+crecimiento" alt="TECHNOVA typing animation">
</p>

**Sitio web comercial de TECHNOVA** · Presentación de soluciones, TECHNOVA POS y captación demostrativa de prospectos.

<p>
  <img src="https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white" alt="HTML5">
  <img src="https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white" alt="CSS3">
  <img src="https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=111111" alt="JavaScript">
  <img src="https://img.shields.io/badge/Responsive-Design-08AEB7?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Responsive design">
  <img src="https://img.shields.io/badge/Status-Frontend%20Prototype-0B8F75?style=for-the-badge" alt="Frontend prototype">
</p>

[Ver características](#-qué-es-technova) · [Instalación](#-ejecución-local) · [Publicar](#-publicación-en-github-pages) · [Roadmap](#-roadmap)

</div>

---

## ✨ ¿Qué es TECHNOVA?

TECHNOVA es una propuesta empresarial de desarrollo de software y soluciones tecnológicas para **micro, pequeñas y medianas empresas (MiPyMEs)**. Su objetivo es ayudar a los negocios a organizar sus operaciones, consultar información clara y trabajar con mayor control.

Este repositorio contiene el **sitio web público/comercial** de la empresa. La página presenta la marca, explica sus servicios, muestra el producto inicial **TECHNOVA POS** y permite explorar planes y solicitar una demostración.

> [!IMPORTANT]
> Este repositorio contiene un **prototipo frontend estático**. No representa todavía una plataforma SaaS productiva ni procesa pagos o solicitudes reales.

## 🚀 ¿Qué encontrarás?

| Sección | Descripción |
|:--|:--|
| 🏠 **Inicio** | Presentación de TECHNOVA y su propuesta de valor. |
| 🧩 **Soluciones** | Desarrollo de software, implementación, capacitación y soporte. |
| 🧾 **TECHNOVA POS** | Presentación del sistema de punto de venta, ventas, inventario, caja y reportes. |
| 📦 **Planes** | Planes Inicio, Negocio y Multi-sucursal, sin precios inventados. |
| 🏢 **Nosotros** | Identidad y enfoque de la empresa. |
| ❓ **Preguntas frecuentes** | Información general para clientes potenciales. |
| ✉️ **Contacto** | Formulario demostrativo para solicitudes de información y demostración. |

## 🧠 Arquitectura del flujo

<div align="center">
  <img src="docs/architecture.svg" alt="Diagrama de arquitectura del sitio comercial TECHNOVA" width="100%">
</div>

La experiencia actual se ejecuta en el navegador. El formulario valida los campos y muestra una confirmación local, pero **no transmite ni almacena los datos**. La conexión con una API, CRM y pasarela de pago forma parte de una etapa posterior.

## 🧰 Tecnologías

| Tecnología | Uso en el proyecto |
|:--|:--|
| **HTML5** | Estructura semántica y contenido del sitio. |
| **CSS3** | Identidad visual, componentes, animaciones y diseño adaptable. |
| **JavaScript (Vanilla)** | Menú móvil, interacción, formulario demostrativo, modal y navegación activa. |
| **SVG** | Favicon, recursos gráficos y logotipo de TECHNOVA. |
| **GitHub Pages** | Opción de publicación estática, una vez habilitada. |

**No requiere frameworks, gestor de paquetes ni instalación de dependencias** para ejecutarse localmente.

## 📂 Estructura del proyecto

```text
TECHNOVA-Website/
│
├── index.html                # Página principal
├── styles.css                # Estilos y diseño responsive
├── script.js                 # Interacciones del sitio
├── .nojekyll                 # Publicación directa en GitHub Pages
│
├── assets/
│   ├── logo-technova.svg     # Logotipo corporativo
│   └── favicon.svg           # Icono del sitio
│
└── docs/
    ├── technova-banner.svg  # Banner visual del repositorio
    └── architecture.svg     # Diagrama del flujo del sitio
```

## ⚡ Ejecución local

### Opción 1. Abrir directamente

1. Descarga o clona este repositorio.
2. Abre `index.html` en Chrome, Edge, Firefox o Brave.

### Opción 2. Servidor local recomendado

Desde la carpeta raíz del proyecto ejecuta:

```bash
python -m http.server 8000
```

Después abre en el navegador:

```text
http://localhost:8000
```

Para detener el servidor, utiliza `Ctrl + C` en la terminal.

## 🌐 Publicación en GitHub Pages

Cuando el repositorio esté creado y los archivos estén en la rama `main`:

1. Entra a **Settings → Pages**.
2. En **Build and deployment**, selecciona **Deploy from a branch**.
3. Selecciona la rama `main` y la carpeta `/ (root)`.
4. Guarda los cambios y espera a que GitHub Pages complete la publicación.

El sitio podrá consultarse en una dirección con este formato:

```text
https://<usuario>.github.io/TECHNOVA-Website/
```

La URL definitiva aparecerá en **Settings → Pages** después de habilitar el servicio.

## 🔐 Alcance actual y seguridad

| Función | Estado |
|:--|:--|
| Navegación adaptable a móvil y escritorio | ✅ Incluida |
| Catálogo de soluciones y planes | ✅ Incluido |
| Presentación de TECHNOVA POS | ✅ Incluida |
| Validación local del formulario | ✅ Incluida |
| Envío real de solicitudes | ⏳ Pendiente de backend |
| Base de datos y persistencia | ⏳ Pendiente |
| CRM conectado | ⏳ Pendiente |
| Inicio de sesión y portal de clientes | ⏳ Pendiente |
| Checkout y pasarela de pagos | ⏳ Pendiente |

**Consideraciones importantes:**

- Las cifras visibles en el panel ilustrativo son datos ficticios de demostración.
- Los planes no incluyen precios porque todavía no se han aprobado tarifas comerciales.
- El formulario no envía, guarda ni comparte información personal.
- No deben añadirse claves API, contraseñas ni credenciales al código frontend.
- Antes de recibir datos reales deberán integrarse backend HTTPS, aviso de privacidad, controles anti-spam y almacenamiento seguro.

## 🗺️ Roadmap

- [x] Definir identidad visual azul marino y turquesa.
- [x] Construir landing page comercial responsive.
- [x] Presentar TECHNOVA POS y servicios de la empresa.
- [x] Añadir planes, FAQ y formulario demostrativo.
- [x] Preparar documentación y recursos gráficos del repositorio.
- [ ] Diseñar API y backend de contacto.
- [ ] Integrar PostgreSQL y CRM.
- [ ] Implementar autenticación y portal de clientes.
- [ ] Integrar pasarela de pago y flujo de contratación.
- [ ] Publicar dominio y monitoreo de producción.

## 🤝 Desarrollo y colaboración

Este proyecto forma parte del proyecto integrador **TECHNOVA**, desarrollado para la asignatura *Administración de Centros de Información* de la Universidad del Sur (UNISUR).

Las mejoras futuras deberán mantener coherencia con el documento técnico integrador: arquitectura, modelo SaaS B2B, seguridad, privacidad y escalabilidad.

## 📄 Licencia y uso

Proyecto académico y demostrativo. No se concede una licencia de reutilización o distribución hasta que se incorpore un archivo de licencia formal.

---

<div align="center">

<img src="assets/logo-technova.svg" alt="TECHNOVA" width="300">

**TECHNOVA**  
*Software que ordena tu negocio.*

<sub>Construido con visión, tecnología y enfoque en las MiPyMEs.</sub>

</div>