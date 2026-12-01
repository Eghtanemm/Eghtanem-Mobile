/// Web OAuth client used as `serverClientId` so Android returns a Google ID
/// token that Firebase Auth can exchange.
///
/// Filled from `google-services.json` (`client_type` 3) after Google Sign-In
/// is enabled on the Firebase project.
class GoogleAuthConfig {
  static const String serverClientId =
      '522059150818-ltegdqsisckc0rodkl7a7v93fh9bqj3g.apps.googleusercontent.com';
}
