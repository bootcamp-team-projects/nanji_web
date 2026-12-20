import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/Model/admin_models.dart';
import '../lib/View/widgets/parking_lookup_panel.dart';

ParkingAnalysisLotRow row(int id, String name, bool live) => ParkingAnalysisLotRow(
  id: id, displayName: name, totalSpaces: 100,
  supportsRealtime: live, supportsPrediction: false,
  availableSpaces: 0, occupiedSpaces: 0, occupancyRate: 0,
  statusLabel: '여유', hasRealtimeData: live,
);

void main() {
  testWidgets('search, realtime filter and unknown availability', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: SingleChildScrollView(child: ParkingLookupPanel(
        rows: [row(1, '난지 1주차장', false), row(2, '난지 2주차장', true)],
      )),
    )));
    expect(find.text('빈자리 확인 불가'), findsOneWidget);
    expect(find.text('빈자리 0면'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1주차장');
    await tester.pump();
    expect(find.text('난지 1주차장'), findsOneWidget);
    expect(find.text('난지 2주차장'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text('실시간 정보 있는 곳만'));
    await tester.pump();
    expect(find.text('난지 1주차장'), findsNothing);
    expect(find.text('난지 2주차장'), findsOneWidget);
  });
}
