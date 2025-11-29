# CONDURCIANTE

CONDURCIANTE - Entorno de desarrollo con Flutter

Siguiendo la arquitectura **MVVM (Model - View - ViewModel)** con manejo de estado mediante **Provider**.  

Entorno Flutter configurado para el desarrollo del CONDURCIANTE. 
Este sistema utiliza Flutter como framework frontend, Django API REST backend, Node.js API Rest para conectar MySQL como base de datos,
todo ejecutándose dentro de contenedores para facilitar la instalación y despliegue.


## Características
- Arquitectura **MVVM** (separación clara entre UI, lógica de presentación y datos).

- Manejo de estado con **Provider**.

## Requisitos previos
[Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.32.0

Android Studio

Git configurado con tu cuenta de GitLab

Docker Engine >= 20.10

Docker Compose >= 2.0


Verifica tu instalación con:
```bash
flutter doctor
```

Verifica que esté instalado correctamente; inicia desde una terminal o consola y teclea:
```bash
docker --version
```

- Estructura de carpetas organizada:
```bash
lib/
├─ models/ # modelos de datos
├─ viewmodels/ # Lógica de negocio
├─ views/ # Pantallas y widgets (las UI)
├─ services/ # Servicios externos (APIs, base de datos)
└─ main.dart # Punto de entrada
```

