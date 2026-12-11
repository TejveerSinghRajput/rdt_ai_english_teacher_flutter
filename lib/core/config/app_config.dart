class AppConfig {
  static const localOrigin = String.fromEnvironment('API_ORIGIN', defaultValue: 'http://10.0.2.2:8081');
  static const uatOrigin = 'https://portal-uat.rdtventures.com';
  static const prodOrigin = 'https://portal.rdtventures.com';

  static String get origin {
    const env = String.fromEnvironment('APP_ENV', defaultValue: 'uat');
    if (env == 'uat') return uatOrigin;
    if (env == 'prod') return prodOrigin;
    return localOrigin;
  }

  static String get authBase => '$origin/api/v1/auth';
  static String get coachBase => '$origin/api/english-coach';
}
