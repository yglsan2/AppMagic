/// Variante de build.
///
/// La version « lite » est compilée avec
/// `flutter build apk --flavor lite --dart-define=MTG_LITE=true`
/// et n’embarque ni `assets/vfx/` ni `assets/sfx/` : pas d’animations
/// filmées, pas de sons, APK nettement plus petit.
const bool kLiteMode = bool.fromEnvironment('MTG_LITE', defaultValue: false);
