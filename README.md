name: pos_app
description: Multi-tenant POS mobile client (Flutter + Firebase)
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.3.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6

  # Firebase
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
  cloud_functions: ^5.1.4

  # State management
  provider: ^6.1.2

  # Utilities
  intl: ^0.19.0
  uuid: ^4.5.1
  fl_chart: ^0.69.0

  # Security
  local_auth: ^2.3.0             # biometric app-lock
  flutter_secure_storage: ^9.2.2  # encrypted local key/value storage

  # Modern UI polish
  google_fonts: ^6.2.1
  shimmer: ^3.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  flutter_launcher_icons: ^0.14.1
  flutter_native_splash: ^2.4.1

flutter:
  uses-material-design: true
  assets:
    - assets/icon/

flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/icon/icon.png"
  min_sdk_android: 23

flutter_native_splash:
  color: "#4F46E5"
  image: assets/icon/icon.png
  android_12:
    image: assets/icon/icon.png
    color: "#4F46E5"
