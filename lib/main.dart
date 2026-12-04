import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'src/app.dart';
import 'src/payment.dart';
import 'src/state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final state = await AppState.load();
  runApp(MalaabApp(state: state, gateway: PaymentGateway.fromEnvironment()));
}
