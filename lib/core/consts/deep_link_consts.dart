// Deep Links, über die Supabase aus dem Browser zurück in die App leitet.
//
// Müssen mit den Intent-Filtern in der AndroidManifest.xml und den
// Redirect URLs in Supabase übereinstimmen.

/// Nach der Anmeldung mit Google und dem Bestätigen einer neuen
/// E-Mail-Adresse.
const String loginRedirectUrl = 'raceup://login-callback';

/// Nach dem Klick auf den Link zum Zurücksetzen des Passworts.
const String passwordResetRedirectUrl = 'raceup://password-reset-callback';
