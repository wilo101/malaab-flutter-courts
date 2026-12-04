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

/// Venue photo with a green wash and the sport badge. The photos are free-licence
/// illustrations, not pictures of these (made-up) venues: see CREDITS.md.
class VenueArt extends StatelessWidget {
  const VenueArt({
    super.key,
    required this.sport,
    required this.photo,
    required this.label,
    this.height = 120,
    this.radius = 20,
  });
  final Sport sport;
  final String photo;
  final String label;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              photo,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const ColoredBox(color: kDeep),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x33000000), Color(0x99061F17)],
                ),
              ),
            ),
            PositionedDirectional(
              start: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: kLime,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(sportIcon(sport), color: kInk, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        color: kInk,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
