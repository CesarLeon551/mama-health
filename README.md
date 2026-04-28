# 🤱 MamaHealth

> App Android/iOS de seguimiento de embarazo con control de glucosa
> y presión arterial. Construida con Flutter y arquitectura offline-first.

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-blue?logo=dart)
![License](https://img.shields.io/badge/license-MIT-green)
![Status](https://img.shields.io/badge/status-Beta%201-orange)

## 📱 Capturas de Pantalla

| Dashboard | Glucosa | Historial | Gráficas |
|-----------|---------|-----------|----------|
| 🏠        | 💉      | 📋        | 📊       |

## ✨ Funcionalidades

- 💉 **Registro de glucosa** con clasificación automática (ADA gestacional)
- 🫀 **Presión arterial** con detección de preeclampsia
- 🟢🟡🔴 **Semáforo de salud** en tiempo real
- ⚠️ **Alertas inteligentes** — tendencias, valores críticos y repetidos
- 📋 **Historial filtrable** con búsqueda y eliminación por swipe
- 📊 **Gráficas de tendencias** con líneas de referencia médica
- 📄 **Exportación PDF** profesional para consultas médicas
- 🍽️ **Registro de alimentos** con nivel de carbohidratos
- 🔔 **Recordatorios inteligentes** basados en rutina
- ☁️ **Sincronización Firebase** opcional (offline-first)

## 🛠️ Tecnologías

| Capa | Tecnología |
|------|-----------|
| UI | Flutter + Material 3 |
| Estado | Riverpod 2 |
| Base de datos | Drift (SQLite) |
| Navegación | GoRouter |
| Gráficas | fl_chart |
| PDF | pdf + printing |
| Backend opcional | Firebase Firestore |
| Recordatorios | WorkManager + flutter_local_notifications |

## 🏗️ Arquitectura

lib/
├── core/          # Providers, motores de clasificación y alertas
├── data/          # DAOs, entidades Drift, repositorios, Firebase
├── domain/        # Modelos de negocio, enums médicos
└── ui/            # Pantallas y notifiers (MVVM con Riverpod)

## 🚀 Instalación

```bash
# Clonar el repo
git clone https://github.com/TuUsuario/mama-health.git
cd mama-health

# Instalar dependencias
flutter pub get

# Generar código Drift
dart run build_runner build --delete-conflicting-outputs

# Correr la app
flutter run
```

> **Nota:** Para usar Firebase, agrega tu `google-services.json`
> y corre `flutterfire configure`.

## 📋 Estado del Proyecto

| Módulo | Estado |
|--------|--------|
| Glucosa | ✅ Completo |
| Presión arterial | ✅ Completo |
| Dashboard | ✅ Completo |
| Historial | ✅ Completo |
| Gráficas | ⚠️ En progreso |
| PDF Export | ✅ Completo |
| Recordatorios | 🔜 Próximamente |
| Firebase Sync | 🔜 Próximamente |

## 👨‍💻 Autor

**Cesar Ignacio Leon Vargas**

## 📄 Licencia

MIT License — libre para usar como referencia o portafolio.
