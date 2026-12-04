import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'venue.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Sport? _sport;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final q = _query.trim().toLowerCase();
    final list = venues.where((v) {
      if (_sport != null && v.sport != _sport) return false;
      if (q.isEmpty) return true;
      return '${v.name} ${v.nameAr} ${v.area} ${v.areaAr}'
          .toLowerCase()
          .contains(q);
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('appName'),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: kDeep,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.t('tagline'),
                  style: TextStyle(
                    fontSize: 16,
                    color: kInk.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: s.t('search'),
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(s.t('all')),
                      selected: _sport == null,
                      onSelected: (_) => setState(() => _sport = null),
                    ),
                    for (final sp in Sport.values)
                      ChoiceChip(
                        avatar: Icon(sportIcon(sp), size: 18),
                        label: Text(s.sportName(sp)),
                        selected: _sport == sp,
                        onSelected: (_) => setState(() => _sport = sp),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (list.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(s.t('noResults'))),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            sliver: SliverList.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, i) => VenueCard(venue: list[i]),
            ),
          ),
      ],
    );
  }
}

class VenueCard extends StatelessWidget {
  const VenueCard({super.key, required this.venue});
  final Venue venue;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Semantics(
      button: true,
      label: '${s.venueName(venue)}, ${s.venueArea(venue)}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => VenueScreen(venue: venue)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VenueArt(
                  sport: venue.sport,
                  photo: venue.photo,
                  label: s.sportName(venue.sport),
                  height: 140,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.venueName(venue),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.place_outlined, size: 16),
                                const SizedBox(width: 4),
                                Flexible(child: Text(s.venueArea(venue))),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            s.t('perHour', {
                              'price': s.money(venue.pricePerHour * 100),
                            }),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: kDeep,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: Color(0xFFE0A100),
                              ),
                              Text(s.digits(venue.rating)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
