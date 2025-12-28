📦 Control de Inventario

Aplicación móvil desarrollada en Flutter para el monitoreo y control de equipamiento mediante códigos de barras, con almacenamiento y gestión de información en una base de datos local.

El objetivo de la app es facilitar el registro, la revisión y el seguimiento de activos de forma rápida y ordenada, especialmente en entornos con múltiples unidades, sectores u oficinas.

🚀 Funcionalidades principales

📷 Escaneo de códigos de barras

🗂️ Registro de equipamiento en base de datos

🏢 Organización por unidad, sector y oficina

🔍 Consulta y revisión de inventario

📊 Exportación de datos (CSV)

🧭 Flujo guiado para control y validación de activos

🛠️ Tecnologías utilizadas

Flutter / Dart

SQLite (almacenamiento local)

Mobile Scanner (lectura de códigos de barras)

Material Design

Arquitectura modular por pantallas y modelos

📱 Plataformas soportadas

✅ Android

⏳ iOS (estructura incluida, pendiente de pruebas finales)

⏳ Web / Desktop (estructura generada por Flutter)

⚙️ Instalación y ejecución

Clonar el repositorio:

git clone https://github.com/TUUSUARIO/control-de-inventario.git


Entrar al proyecto:

cd control-de-inventario


Obtener dependencias:

flutter pub get


Ejecutar la aplicación:

flutter run

📂 Estructura del proyecto
lib/
 ├── database/     # Acceso y lógica de base de datos
 ├── models/       # Modelos de datos
 ├── screens/      # Pantallas de la aplicación

🔐 Seguridad y buenas prácticas

✔️ Análisis estático (flutter analyze, dart analyze)

✔️ Escaneo de secretos con gitleaks

✔️ Exclusión de archivos sensibles mediante .gitignore

✔️ Uso seguro de BuildContext en operaciones async

🧩 Estado del proyecto

🟡 En desarrollo

Próximas mejoras previstas:

Sincronización remota

Historial de movimientos

Exportaciones avanzadas

Gestión de usuarios/roles

👨‍💻 Autor

Joaquín González
Desarrollador Full Stack / Flutter
📍 Uruguay