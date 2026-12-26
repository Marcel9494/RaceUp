/// Dunkles Design für Google Maps, passend zu den Farben der App.
///
/// Aufbau: https://developers.google.com/maps/documentation/android-sdk/style-reference
const String darkMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [{"color": "#2a2a2a"}]
  },
  {
    "elementType": "labels.icon",
    "stylers": [{"visibility": "off"}]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#b3b3b3"}]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [{"color": "#121212"}]
  },
  {
    "featureType": "administrative",
    "elementType": "geometry.stroke",
    "stylers": [{"color": "#555555"}]
  },
  {
    "featureType": "poi",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [{"color": "#3a3a3a"}]
  },
  {
    "featureType": "transit",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [{"color": "#0c1f22"}]
  }
]
''';
