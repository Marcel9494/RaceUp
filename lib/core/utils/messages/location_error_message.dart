import '../../../data/helper_models/exceptions/location_request_exception.dart';

/// Übersetzungsschlüssel der Fehlermeldung zu einem Standortfehler.
String locationErrorMessageKey(LocationErrorType type) {
  return switch (type) {
    LocationErrorType.accessDenied => 'location_denied_error',
    LocationErrorType.accessDeniedForever => 'location_denied_forever_error',
    LocationErrorType.accessImprecise => 'location_imprecise_error',
    LocationErrorType.serviceDisabled => 'location_service_disabled_error',
    LocationErrorType.unknown => 'location_unknown_error',
  };
}
