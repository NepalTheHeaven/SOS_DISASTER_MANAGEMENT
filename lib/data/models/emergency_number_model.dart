import 'package:cloud_firestore/cloud_firestore.dart';

/// A single dialable emergency contact within a city document.
class EmergencyContact {
  const EmergencyContact({
    required this.label,
    required this.number,
    this.iconKey,
  });

  final String label;
  final String number;
  final String? iconKey;

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    return EmergencyContact(
      label: map['label'] as String? ?? '',
      number: map['number'] as String? ?? '',
      iconKey: map['iconKey'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'label': label,
        'number': number,
        'iconKey': iconKey,
      };
}

/// Maps to: emergencyNumbers/{cityId}  (Module 4 - Emergency Directory)
class EmergencyDirectoryModel {
  const EmergencyDirectoryModel({
    required this.cityId,
    required this.country,
    required this.city,
    required this.contacts,
  });

  final String cityId;
  final String country;
  final String city;
  final List<EmergencyContact> contacts;

  factory EmergencyDirectoryModel.fromMap(
      String cityId, Map<String, dynamic> map) {
    final rawContacts = (map['contacts'] as List<dynamic>?) ?? const [];
    return EmergencyDirectoryModel(
      cityId: cityId,
      country: map['country'] as String? ?? '',
      city: map['city'] as String? ?? '',
      contacts: rawContacts
          .map((e) => EmergencyContact.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
        'country': country,
        'city': city,
        'contacts': contacts.map((c) => c.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
