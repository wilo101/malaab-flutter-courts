import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n.dart';
import '../payment.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = context.watch<AppState>();
    final gateway = context.read<PaymentGateway>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(
          s.t('settings'),
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: kDeep,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          s.t('language'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 'ar', label: Text(s.t('arabic'))),
            ButtonSegment(value: 'en', label: Text(s.t('english'))),
          ],
          selected: {app.locale.languageCode},
          onSelectionChanged: (v) => app.setLocale(Locale(v.first)),
        ),
        const SizedBox(height: 28),
        Text(
          s.t('about'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(s.t('aboutBody'), style: const TextStyle(height: 1.5)),
        const SizedBox(height: 16),
        gateway.isSandbox
            ? InfoBanner(title: s.t('sandboxTitle'), body: s.t('sandboxBody'))
            : InfoBanner(title: s.t('localTitle'), body: s.t('localBody')),
        const SizedBox(height: 16),
        Text(
          s.t('version', {'v': s.digits('1.0.0')}),
          style: TextStyle(color: kInk.withValues(alpha: 0.6)),
        ),
      ],
    );
  }
}
