class ApiConfig {
  // ---------------------------------------------------------------------------
  // CONFIGURATION NOTES:
  // ---------------------------------------------------------------------------
  // 1. Android Emulator: Use "http://10.0.2.2:8000/api"
  // 2. iOS Simulator:    Use "http://127.0.0.1:8000/api"
  // 3. Web:              Use "http://127.0.0.1:8000/api"
  // 4. Physical Device:  Use your PC's LAN IP (e.g., "http://192.168.1.5:8000/api")
  // ---------------------------------------------------------------------------

  // Currently set for Android Emulator
  static const String baseUrl = "http://10.0.2.2:8000/api";

  static const Map<String, String> headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };
}