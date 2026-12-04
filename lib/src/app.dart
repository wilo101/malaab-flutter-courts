import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:provider/provider.dart';

import 'l10n.dart';
import 'payment.dart';
import 'screens/bookings.dart';
import 'screens/home.dart';
import 'screens/settings.dart';
import 'state.dart';
import 'theme.dart';

typedef Clock = DateTime Function();

class MalaabApp extends StatelessWidget {
  const MalaabApp({
    super.key,
    required this.state,
    required this.gateway,
    this.clock = DateTime.now,
  });

  final AppState state;
  final PaymentGateway gateway;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        Provider<PaymentGateway>.value(value: gateway),
        Provider<Clock>.value(value: clock),
      ],
      child: Consumer<AppState>(
        builder: (context, s, _) => MaterialApp(
          title: 'Malaab',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: s.locale,
          supportedLocales: supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const Shell(),
        ),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: const [HomeScreen(), BookingsScreen(), SettingsScreen()],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.sports_tennis_outlined),
            selectedIcon: const Icon(Icons.sports_tennis),
            label: s.t('explore'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note),
            label: s.t('myBookings'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: s.t('settings'),
          ),
        ],
      ),
    );
  }
}
