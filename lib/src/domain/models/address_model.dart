
class AddressModel {
  final String? name;
  final String? street;
  final String? thoroughfare;
  final String? subThoroughfare;
  final String? locality; // city
  final String? subLocality;
  final String? administrativeArea; // state or province
  final String? subAdministrativeArea;
  final String? postalCode;
  final String? country;
  final String? isoCountryCode;

  const AddressModel({
    this.name,
    this.street,
    this.thoroughfare,
    this.subThoroughfare,
    this.locality,
    this.subLocality,
    this.administrativeArea,
    this.subAdministrativeArea,
    this.postalCode,
    this.country,
    this.isoCountryCode,
  });

  String formatForDisplay({bool compact = true}) {
    final parts = <String?>[
      if (name != null && !compact) name,
      if (street != null) street,
      if (!compact) thoroughfare,
      if (!compact) subThoroughfare,
      locality,
      if (!compact) subLocality,
      administrativeArea,
      postalCode,
      country,
    ].where((e) => e != null && e.trim().isNotEmpty).cast<String>().toList();
    return parts.join(compact ? ', ' : '');
    }
}