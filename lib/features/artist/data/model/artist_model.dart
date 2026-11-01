import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entity/artist.dart';

/// Field names of an `artists/{id}` document, and of the service and working
/// hours maps inside it. Keep in sync with `firestore.rules` and
/// `docs/firestore-schema.md`.
class ArtistFields {
  ArtistFields._();

  static const String name = 'name';
  static const String bio = 'bio';
  static const String city = 'city';
  static const String imageUrl = 'imageUrl';
  static const String legacyImage = 'image';
  static const String legacyPrice = 'price';
  static const String rating = 'rating';
  static const String reviewCount = 'reviewCount';
  static const String serviceModes = 'serviceModes';
  static const String services = 'services';
  static const String isActive = 'isActive';
  static const String providerId = 'providerId';
  static const String workingHours = 'workingHours';
  static const String weeklyOffDays = 'weeklyOffDays';
  static const String bufferMinutes = 'bufferMinutes';
  static const String travelBufferMinutes = 'travelBufferMinutes';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
}

/// Field names inside one entry of `services`.
class ServiceFields {
  ServiceFields._();

  static const String id = 'id';
  static const String name = 'name';
  static const String price = 'price';
  static const String durationMinutes = 'durationMinutes';
  static const String kind = 'kind';
  static const String maxQuantity = 'maxQuantity';
  static const String allowOnSpot = 'allowOnSpot';
}

/// Field names inside `workingHours`.
class WorkingHoursFields {
  WorkingHoursFields._();

  static const String startMinute = 'startMinute';
  static const String endMinute = 'endMinute';
}

/// Single place that knows how an [Artist] is stored in Firestore. Both the
/// customer app (reads) and the admin panel (writes) go through it.
class ArtistModel {
  static Artist fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return fromMap(doc.id, doc.data() ?? {});
  }

  /// Parses an `artists/{id}` document. Tolerates the original prototype
  /// schema (`image`, `price`, string-only `services`) and documents written
  /// before availability existed, so old data keeps loading.
  static Artist fromMap(String id, Map<String, dynamic> map) {
    final legacyPrice =
        (map[ArtistFields.legacyPrice] as num?)?.toDouble() ?? 0;

    final services = <ArtistService>[];
    final rawServices = map[ArtistFields.services] as List<dynamic>? ?? [];
    for (var i = 0; i < rawServices.length; i++) {
      final raw = rawServices[i];
      if (raw is Map) {
        services.add(_serviceFromMap(raw, i, legacyPrice));
      } else if (raw is String) {
        services.add(ArtistService(
          id: 'svc$i',
          name: raw,
          price: legacyPrice,
          durationMinutes: 120,
        ));
      }
    }

    final modes = (map[ArtistFields.serviceModes] as List<dynamic>? ?? [])
        .map((e) => ServiceMode.fromName(e?.toString()))
        .whereType<ServiceMode>()
        .toList();

    final hours = map[ArtistFields.workingHours];

    return Artist(
      id: id,
      name: (map[ArtistFields.name] ?? '').toString(),
      bio: (map[ArtistFields.bio] ?? '').toString(),
      city: (map[ArtistFields.city] ?? '').toString(),
      imageUrl:
          (map[ArtistFields.imageUrl] ?? map[ArtistFields.legacyImage] ?? '')
              .toString(),
      rating: (map[ArtistFields.rating] as num?)?.toDouble() ?? 0,
      reviewCount: (map[ArtistFields.reviewCount] as num?)?.toInt() ?? 0,
      serviceModes: modes.isEmpty ? ServiceMode.values : modes,
      services: services,
      isActive: map[ArtistFields.isActive] as bool? ?? true,
      providerId: (map[ArtistFields.providerId] ?? '').toString(),
      workingHours: hours is Map
          ? WorkingHours(
              startMinute:
                  (hours[WorkingHoursFields.startMinute] as num?)?.toInt() ??
                      WorkingHours.standard.startMinute,
              endMinute:
                  (hours[WorkingHoursFields.endMinute] as num?)?.toInt() ??
                      WorkingHours.standard.endMinute,
            )
          : WorkingHours.standard,
      weeklyOffDays: (map[ArtistFields.weeklyOffDays] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toSet(),
      bufferMinutes: (map[ArtistFields.bufferMinutes] as num?)?.toInt() ??
          Artist.defaultBufferMinutes,
      travelBufferMinutes:
          (map[ArtistFields.travelBufferMinutes] as num?)?.toInt() ??
              Artist.defaultTravelBufferMinutes,
    );
  }

  static ArtistService _serviceFromMap(Map raw, int index, double legacyPrice) {
    return ArtistService(
      id: (raw[ServiceFields.id] ?? 'svc$index').toString(),
      name: (raw[ServiceFields.name] ?? '').toString(),
      price: (raw[ServiceFields.price] as num?)?.toDouble() ?? legacyPrice,
      durationMinutes:
          (raw[ServiceFields.durationMinutes] as num?)?.toInt() ?? 120,
      kind: ServiceKind.fromName(raw[ServiceFields.kind]?.toString()),
      maxQuantity: (raw[ServiceFields.maxQuantity] as num?)?.toInt() ?? 1,
      allowOnSpot: raw[ServiceFields.allowOnSpot] as bool? ?? true,
    );
  }

  /// The fields an admin edits. `rating` and `reviewCount` are deliberately
  /// excluded: they are maintained by the review system, and writing them
  /// here would overwrite it.
  static Map<String, dynamic> toEditableMap(Artist artist) {
    return {
      ArtistFields.name: artist.name,
      ArtistFields.bio: artist.bio,
      ArtistFields.city: artist.city,
      ArtistFields.imageUrl: artist.imageUrl,
      ArtistFields.serviceModes:
          artist.serviceModes.map((m) => m.name).toList(),
      ArtistFields.services: artist.services.map(serviceToMap).toList(),
      ArtistFields.isActive: artist.isActive,
      ArtistFields.providerId: artist.providerId,
      ArtistFields.workingHours: {
        WorkingHoursFields.startMinute: artist.workingHours.startMinute,
        WorkingHoursFields.endMinute: artist.workingHours.endMinute,
      },
      ArtistFields.weeklyOffDays: artist.weeklyOffDays.toList()..sort(),
      ArtistFields.bufferMinutes: artist.bufferMinutes,
      ArtistFields.travelBufferMinutes: artist.travelBufferMinutes,
    };
  }

  static Map<String, dynamic> serviceToMap(ArtistService service) {
    return {
      ServiceFields.id: service.id,
      ServiceFields.name: service.name,
      ServiceFields.price: service.price,
      ServiceFields.durationMinutes: service.durationMinutes,
      ServiceFields.kind: service.kind.name,
      ServiceFields.maxQuantity: service.maxQuantity,
      ServiceFields.allowOnSpot: service.allowOnSpot,
    };
  }
}
