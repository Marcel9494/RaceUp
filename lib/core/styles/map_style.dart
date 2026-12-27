/// Dunkles Design für Google Maps, passend zu den Farben der App.
///
/// Land in neutralem Grau, Wasser und wichtige Wege dezent in Richtung Cyan.
/// Aufbau: https://developers.google.com/maps/documentation/android-sdk/style-reference
const String darkMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [{"color": "#262c2e"}]
  },
  {
    "elementType": "labels.icon",
    "stylers": [{"visibility": "off"}]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#9fb0b3"}]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [{"color": "#121212"}]
  },
  {
    "featureType": "administrative",
    "elementType": "geometry.stroke",
    "stylers": [{"color": "#4d6b70"}]
  },
  {
    "featureType": "administrative.land_parcel",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "administrative.locality",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#e0e6e7"}]
  },
  {
    "featureType": "poi",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "poi.park",
    "elementType": "geometry",
    "stylers": [{"visibility": "on"}, {"color": "#1f3a34"}]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [{"color": "#3a4447"}]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry",
    "stylers": [{"color": "#46656a"}]
  },
  {
    "featureType": "transit",
    "stylers": [{"visibility": "off"}]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [{"color": "#08262b"}]
  },
  {
    "featureType": "water",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#4f8f98"}]
  }
]
''';
