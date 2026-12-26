import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nanji_web/Service/admin_dashboard_api.dart';
import 'package:nanji_web/View/widgets/parking_lookup_panel.dart';

AdminParkingAnalysisLotRowData row(int id, String name, bool live) =>
    AdminParkingAnalysisLotRowData.fromJson({
      'id': id,
      'display_name': name,
      'total_spaces': 100,
      'has_realtime_data': live,
      'occupancy_rate': live ? 100 : 0,
    });

void main() {
  testWidgets('검색과 필터가 동작하고, 정보가 없으면 0면으로 표시하지 않는다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          body: SingleChildScrollView(
              child:
                  ParkingLookupPanel(rows: [row(1, '난지 1주차장', false), row(2, '난지 2주차장', true)]))),
    ));
    expect(find.text('빈자리 확인 불가'), findsOneWidget);
    expect(find.textContaining('빈자리 0면'), findsOneWidget);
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
