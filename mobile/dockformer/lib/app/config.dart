/// Хардкод-конфигурация приложения. Чтобы переключиться на реальный бэкенд,
/// поставь [isMock] в `false`.
class AppConfig {
  AppConfig._();

  /// `true` — все репозитории берутся из памяти/моков.
  /// `false` — репозитории идут в реальный backend по [apiBaseUrl].
  static const bool isMock = false;

  /// Базовый URL backend API.
  /// `10.0.2.2` — это адрес хоста изнутри Android-эмулятора.
  /// Для iOS-симулятора используется `http://localhost:8000`.
  /// Для физического устройства — IP-адрес машины в локальной сети.
  // static const String apiBaseUrl = 'http://10.0.2.2:8000';
static const String apiBaseUrl = 'http://103.76.52.45:8000';
}
