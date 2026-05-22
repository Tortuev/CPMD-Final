class AiConfig {
  /// Compile-time environment key
  static const String _envKey =
      String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');

  /// Returns API key or fallback test key
  static String getOpenAiApiKey() {
    if (_envKey.isNotEmpty) {
      return _envKey;
    }

    const testKey = 'YOUR_TEST_KEY';

    return testKey;
  }
}
