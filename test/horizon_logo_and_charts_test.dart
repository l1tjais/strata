import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:strata/ui/core/theme/strata_themes.dart';
import 'package:strata/ui/core/widgets/strata_charts.dart';
import 'package:strata/ui/core/widgets/strata_horizon_logo.dart';
import 'package:strata/ui/core/widgets/strata_motion.dart';

void main() {
  test('isNightTime separates Sunrise (06:00-18:59) from Sunset (19:00-05:59)', () {
    expect(isNightTime(DateTime(2026, 12, 28, 5, 59)), isTrue);
    expect(isNightTime(DateTime(2026, 12, 28, 6, 0)), isFalse);
    expect(isNightTime(DateTime(2026, 12, 28, 12, 30)), isFalse);
    expect(isNightTime(DateTime(2026, 12, 28, 18, 59)), isFalse);
    expect(isNightTime(DateTime(2026, 12, 28, 19, 0)), isTrue);
    expect(isNightTime(DateTime(2026, 12, 28, 23, 45)), isTrue);
  });

  testWidgets('StrataHorizonLogo and interactive charts render and respond to taps', (tester) async {
    int? selectedLineIdx;
    int? selectedBarIdx;

    await tester.pumpWidget(
      ShadApp.custom(
        theme: strataThemes.first.toShadTheme(),
        appBuilder: (context) => MaterialApp(
          theme: strataThemes.first.toThemeData(),
          home: Scaffold(
            body: Column(
              children: [
                const Row(
                  children: [
                    StrataHorizonLogo(size: 40, isNightOverride: false),
                    StrataHorizonLogo(size: 40, isNightOverride: true),
                  ],
                ),
                StrataInteractiveLineChart(
                  values: const [79.1, 78.8, 78.5, 78.3],
                  secondaryValues: const [79.4, 78.6, 78.9, 78.4],
                  labels: const ['D1', 'D2', 'D3', 'D4'],
                  lineColor: const Color(0xFF00B36B),
                  goalValue: 78.0,
                  goalLabel: 'Goal 78',
                  onSelectedIndexChanged: (i) => selectedLineIdx = i,
                ),
                StrataInteractiveBarChart(
                  values: const [20, 45, 30, 60],
                  labels: const ['M', 'T', 'W', 'T'],
                  barColor: const Color(0xFF2E5BFF),
                  inactiveColor: const Color(0x222E5BFF),
                  goalValue: 45,
                  onSelectedIndexChanged: (i) => selectedBarIdx = i,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap left side of the interactive line chart
    final lineBox = tester.getRect(find.byType(StrataInteractiveLineChart));
    await tester.tapAt(Offset(lineBox.left + 44, lineBox.center.dy));
    await tester.pumpAndSettle();
    expect(selectedLineIdx, isNotNull);

    // Tap first bar label
    await tester.tap(find.text('M'));
    await tester.pumpAndSettle();
    expect(selectedBarIdx, 0);
  });

  testWidgets('Flexdots kinetic kit widgets and pure Lucide checkmark work cleanly', (tester) async {
    var activeTab = 'a';
    var holdConfirmed = false;

    await tester.pumpWidget(
      ShadApp.custom(
        theme: strataThemes.first.toShadTheme(),
        appBuilder: (context) => MaterialApp(
          theme: strataThemes.first.toThemeData(),
          home: Scaffold(
            body: StrataDotGridBackground(
              child: StatefulBuilder(
                builder: (context, setState) => Column(
                  children: [
                    const StrataSpringCheck(
                      isDone: true,
                      activeColor: Color(0xFF16A34A),
                      borderColor: Color(0xFFE4E4E7),
                    ),
                    StrataGlideTabs<String>(
                      items: const [('a', 'Focus'), ('b', 'Habits')],
                      selected: activeTab,
                      onChanged: (v) => setState(() => activeTab = v),
                    ),
                    StrataHoldToConfirmButton(
                      label: 'Hold to proceed',
                      icon: LucideIcons.timer,
                      onConfirmed: () => holdConfirmed = true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pure Lucide check icon inside StrataSpringCheck
    expect(find.byIcon(LucideIcons.check), findsOneWidget);

    // StrataGlideTabs switches selection on tap
    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(activeTab, 'b');

    // StrataHoldToConfirmButton renders and triggers after holding past duration
    expect(find.text('Hold to proceed'), findsOneWidget);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Hold to proceed')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 950));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(holdConfirmed, isTrue);
  });
}
