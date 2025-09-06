import 'package:geocoding_service_kit/src/domain/models/address_model.dart';
import 'package:geocoding/geocoding.dart' as gc;

class PlaceMarkToAddressMapper {
  static AddressModel fromGeocodingPlaceMark(gc.Placemark p) => AddressModel(
    name: p.name,
    street: p.street,
    thoroughfare: p.thoroughfare,
    subThoroughfare: p.subThoroughfare,
    locality: p.locality,
    subLocality: p.subLocality,
    administrativeArea: p.administrativeArea,
    subAdministrativeArea: p.subAdministrativeArea,
    postalCode: p.postalCode,
    country: p.country,
    isoCountryCode: p.isoCountryCode,
  );
}