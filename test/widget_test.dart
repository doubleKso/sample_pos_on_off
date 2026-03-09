import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pos_flutter_bloc/src/app.dart';
import 'package:pos_flutter_bloc/src/di/injection_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders Bloom POS home title', (tester) async {
    await configureDependencies();

    await tester.pumpWidget(const PosApp());
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Bloom POS'), findsOneWidget);
    expect(find.text('Stocks'), findsOneWidget);
    expect(find.text('Daily Sales'), findsOneWidget);
  });
}
