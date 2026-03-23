// Basic smoke test — app root uses Provider; we only verify MaterialApp builds.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_feed/app_session.dart';
import 'package:social_feed/main.dart';
import 'package:social_feed/services/offline_feed_notifier.dart';

void main() {
  testWidgets('SocialFeedApp builds', (WidgetTester tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final session = AppSession();
    await session.init();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppSession>.value(value: session),
          ChangeNotifierProvider<OfflineFeedNotifier>(
            create: (_) => OfflineFeedNotifier(),
          ),
        ],
        child: const SocialFeedApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(SocialFeedApp), findsOneWidget);
  });
}
