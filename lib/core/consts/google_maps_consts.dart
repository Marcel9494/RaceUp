/// Ob ein API-Schlüssel für Google Maps hinterlegt ist.
///
/// `GOOGLE_MAPS_KEY` steht in der Datei für `--dart-define-from-file`. Von dort
/// übernimmt ihn die android/app/build.gradle.kts in die AndroidManifest.xml.
/// Ohne Schlüssel kann Google Maps die App zum Absturz bringen, daher wird dann
/// keine Karte geöffnet.
const bool isGoogleMapsConfigured =
    String.fromEnvironment('GOOGLE_MAPS_KEY') != '';
