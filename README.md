# DopAxis - Plataforma Educativa Médica

## Descripción

DopAxis es una plataforma educativa especializada para estudiantes de medicina que ofrece simuladores de exámenes, flashcards, escalas diagnósticas y material de estudio especializado. La aplicación está optimizada para iOS y Android con integración nativa de pagos.

## Características Principales

- **Simuladores de Exámenes**: 280 preguntas con retroalimentación detallada
- **Flashcards por Especialidad**: Contenido organizado por áreas médicas
- **Escalas Diagnósticas**: Criterios y herramientas de evaluación
- **Material de Estudio**: Guías de práctica clínica y recursos educativos
- **Pagos Nativos**: Integración con Apple Pay y Google Play Billing
- **Estadísticas de Progreso**: Seguimiento del aprendizaje del usuario
- **Interfaz Moderna**: Diseño elegante y profesional

## Estructura del Proyecto

```
dopAxis_final/
├── app/                    # Aplicación Flutter
│   ├── lib/               # Código fuente Dart
│   ├── android/           # Configuración Android
│   ├── ios/               # Configuración iOS
│   └── assets/            # Recursos (imágenes, iconos)
└── backend/               # Backend Strapi
    ├── src/               # Código fuente del backend
    └── config/            # Configuraciones
```

## Requisitos del Sistema

### Frontend (Flutter)
- Flutter SDK 3.2.3 o superior
- Dart SDK 3.2.3 o superior
- Android Studio / VS Code
- Xcode (para desarrollo iOS)

### Backend (Strapi)
- Node.js 18.x o superior
- npm 6.0.0 o superior
- MySQL 8.0 o SQLite

## Instalación y Configuración

### 1. Configuración del Backend

```bash
cd backend
npm install
npm run develop
```

El backend estará disponible en `http://localhost:1337`

### 2. Configuración del Frontend

```bash
cd app
flutter clean
flutter pub get
```

#### Para iOS:
```bash
cd ios
pod install
cd ..
```

#### Para Android:
```bash
flutter devices
```

### 3. Ejecutar la Aplicación

#### En Emulador Android:
```bash
flutter run -d emulator-5554
```

#### En Simulador iOS:
```bash
open -a Simulator
flutter run -d <device_id>
```

#### En Dispositivo Físico:
```bash
flutter run -d <device_id>
```

## Configuración de Pagos

### Apple Pay (iOS)
1. Configurar productos en App Store Connect
2. Verificar que los Product IDs coincidan con los definidos en `native_payments.dart`
3. Configurar certificados de sandbox y producción

### Google Play Billing (Android)
1. Configurar productos en Google Play Console
2. Verificar que los Product IDs coincidan con los definidos en `native_payments.dart`
3. Configurar licencias de prueba

## Productos de Suscripción

La aplicación incluye tres planes de suscripción:

1. **Mensual** (`monthly_subscription_1`)
   - Precio: $99.00 MXN
   - Duración: 30 días
   - Renovación automática

2. **3 Meses** (`three_months_subscription_3`)
   - Precio: $249.00 MXN
   - Duración: 90 días

3. **6 Meses** (`six_months_subscription_6`)
   - Precio: $499.00 MXN
   - Duración: 180 días

## Estructura de Carpetas

### Frontend (`app/`)
```
lib/
├── connections/           # Servicios de conexión
│   ├── auth.dart         # Autenticación
│   ├── native_payments.dart # Pagos nativos
│   └── ...
├── controllers/          # Controladores GetX
├── ui/                   # Interfaces de usuario
│   ├── auth/            # Pantallas de autenticación
│   ├── home/            # Pantalla principal
│   ├── widgets/         # Widgets reutilizables
│   └── ...
├── routes/              # Configuración de rutas
└── main.dart           # Punto de entrada
```

### Backend (`backend/`)
```
src/
├── api/                 # APIs de Strapi
│   ├── membresia/       # Gestión de membresías
│   ├── examen/          # Gestión de exámenes
│   └── ...
├── extensions/          # Extensiones personalizadas
└── index.js            # Punto de entrada
```

## Comandos Útiles

### Desarrollo
```bash
# Limpiar y reinstalar dependencias
flutter clean && flutter pub get

# Ejecutar análisis de código
flutter analyze

# Ejecutar tests
flutter test

# Generar iconos de la aplicación
flutter pub run flutter_launcher_icons
```

### Build para Producción
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

## Troubleshooting

### Problemas Comunes

1. **Error de NDK en Android**
   - Verificar configuración en `build.gradle.kts`

2. **Problemas de pagos**
   - Verificar configuración de productos en las tiendas
   - Revisar logs de debug en `native_payments.dart`

3. **Errores de compilación**
   - Ejecutar `flutter clean && flutter pub get`
   - Verificar versiones de Flutter y Dart

## Versión Actual

**Versión:** 1.0.12+12  
**Bundle ID:** com.dopaxis.enarm

## Soporte

Para soporte técnico o reportar problemas, contacta al equipo de desarrollo de DopAxis.

## Licencia

Este proyecto es propiedad de DopAxis y está protegido por derechos de autor.
