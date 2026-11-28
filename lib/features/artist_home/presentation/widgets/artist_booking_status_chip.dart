import 'package:material_ui/material_ui.dart';
import 'package:makeup_booking_app/features/booking/domain/booking.dart';
import 'package:makeup_booking_app/utils/color_resource.dart';

/// The status of a booking, worded from the artist's side.
class ArtistBookingStatusChip extends StatelessWidget {
  final BookingStatus status;

  const ArtistBookingStatusChip({super.key, required this.status});

  Color get _color => switch (status) {
        BookingStatus.confirmed || BookingStatus.completed => Colors.green,
        BookingStatus.requested => ColorResource.colorPrimaryAccent,
        BookingStatus.declined || BookingStatus.cancelled => Colors.redAccent,
      };

  String get _label => switch (status) {
        BookingStatus.requested => 'New request',
        BookingStatus.confirmed => 'Confirmed',
        BookingStatus.declined => 'Declined',
        BookingStatus.cancelled => 'Cancelled',
        BookingStatus.completed => 'Completed',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(_label, style: TextStyle(color: _color, fontSize: 12)),
    );
  }
}
