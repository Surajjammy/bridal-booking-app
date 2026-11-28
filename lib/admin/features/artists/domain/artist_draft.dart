import 'package:makeup_booking_app/core/utils/phone_number.dart';
import 'package:makeup_booking_app/features/artist/domain/entity/artist.dart';
import 'package:makeup_booking_app/features/provider/domain/entity/provider_account.dart';

/// Admin-only details about an artist. Stored apart from the public artist
/// document, so customers can never read them.
class ArtistPrivateDetails {
  final String contactPhone;
  final String instagram;
  final String notes;

  const ArtistPrivateDetails({
    this.contactPhone = '',
    this.instagram = '',
    this.notes = '',
  });
}

/// Everything the admin enters in the artist form.
class ArtistDraft {
  final String name;
  final String bio;
  final String city;
  final Set<ServiceMode> serviceModes;
  final List<ArtistService> services;
  final bool isActive;

  final WorkingHours workingHours;

  /// Weekdays the artist does not work, using [DateTime.weekday] (Monday = 1).
  final Set<int> weeklyOffDays;

  /// Free time kept after a studio booking, and after a home visit (travel).
  final int bufferMinutes;
  final int travelBufferMinutes;

  /// Share of each booking kept by the platform, as a fraction (0.15 = 15%).
  final double commissionRate;

  /// Same, for a customer who has booked this provider before.
  final double repeatCommissionRate;

  /// The 10-digit mobile number the artist signs in to the app with, or empty
  /// if they have no app login. Signing in with it links them to this artist.
  final String loginPhone;
  final ArtistPrivateDetails privateDetails;

  const ArtistDraft({
    required this.name,
    required this.bio,
    required this.city,
    required this.serviceModes,
    required this.services,
    required this.isActive,
    required this.workingHours,
    required this.weeklyOffDays,
    required this.bufferMinutes,
    required this.travelBufferMinutes,
    required this.commissionRate,
    required this.repeatCommissionRate,
    this.loginPhone = '',
    required this.privateDetails,
  });

  /// Builds the public [Artist]. System-managed fields (rating, review count)
  /// are not part of a draft.
  Artist toArtist({
    required String id,
    required String imageUrl,
    required String providerId,
  }) {
    return Artist(
      id: id,
      name: name.trim(),
      bio: bio.trim(),
      city: city.trim(),
      imageUrl: imageUrl,
      rating: 0,
      reviewCount: 0,
      serviceModes: serviceModes.toList(),
      services: services,
      isActive: isActive,
      providerId: providerId,
      workingHours: workingHours,
      weeklyOffDays: weeklyOffDays,
      bufferMinutes: bufferMinutes,
      travelBufferMinutes: travelBufferMinutes,
    );
  }

  /// The commercial terms and app login that go on the provider record.
  /// Phase 1 has one individual provider per artist.
  ProviderAccount toProvider({required String id}) {
    return ProviderAccount(
      id: id,
      name: name.trim(),
      city: city.trim(),
      commissionRate: commissionRate,
      repeatCommissionRate: repeatCommissionRate,
      ownerPhone: PhoneNumber.toE164(loginPhone) ?? '',
    );
  }
}

/// An existing artist loaded for editing.
class ArtistEditorData {
  final Artist artist;
  final ArtistPrivateDetails privateDetails;
  final ProviderAccount provider;

  const ArtistEditorData({
    required this.artist,
    required this.privateDetails,
    required this.provider,
  });

  double get commissionRate => provider.commissionRate;
  double get repeatCommissionRate => provider.repeatCommissionRate;
}
