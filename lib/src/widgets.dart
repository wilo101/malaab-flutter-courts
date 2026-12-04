import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'theme.dart';

IconData sportIcon(Sport s) =>
    s == Sport.padel ? Icons.sports_tennis : Icons.sports_soccer;

IconData amenityIcon(Amenity a) => switch (a) {
  Amenity.parking => Icons.local_parking,
  Amenity.lights => Icons.lightbulb_outline,
  Amenity.showers => Icons.shower_outlined,
  Amenity.cafe => Icons.local_cafe_outlined,
  Amenity.rental => Icons.backpack_outlined,
  Amenity.indoor => Icons.roofing,
};

/// Venue artwork without photos: a gradient with the sport icon. Real venue
/// photos would need licensing, so none are used.
class VenueArt extends StatelessWidget {
  const VenueArt({
    super.key,
    required this.sport,
    this.height = 120,
    this.radius = 20,
  });
  final Sport sport;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final padel = sport == Sport.padel;
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: padel
              ? const [Color(0xFF0B3D2E), Color(0xFF1F7A5A)]
              : const [Color(0xFF14532D), Color(0xFF4D9F3B)],
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -10,
            bottom: -18,
            child: Icon(
              sportIcon(sport),
              size: height * 1.15,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          PositionedDirectional(
            start: 16,
            top: 16,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: kLime,
                shape: BoxShape.circle,
              ),
              child: Icon(sportIcon(sport), color: kInk, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.science_outlined,
  });
  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6D6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8D48A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF7A5F00)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(color: kInk, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
