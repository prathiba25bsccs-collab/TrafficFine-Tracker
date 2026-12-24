import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trafficfine_tracker/app/app.dart';
import 'package:trafficfine_tracker/services/app_state.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('welcome screen renders when not onboarded', (tester) async {
    final state = AppState();
    await state.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const TrafficFineTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('TrafficFine Tracker'), findsWidgets);
    expect(find.text('Stay Updated. Stay Fine-Free.'), findsOneWidget);
    expect(find.text('Check Your Challans'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });
}
