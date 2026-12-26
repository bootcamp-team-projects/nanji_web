import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nanji_web/Service/admin_dashboard_api.dart';
import 'package:nanji_web/VM/admin_auth_viewmodel.dart';
import 'package:nanji_web/VM/admin_shell_viewmodel.dart';
import 'package:nanji_web/VM/overview_viewmodel.dart';
import 'package:nanji_web/View/admin_login_page.dart';
import 'package:nanji_web/View/admin_shell.dart';
import 'package:nanji_web/View/pages/activity_log_page.dart';
import 'package:nanji_web/View/theme.dart';
import 'package:nanji_web/View/widgets/charts.dart';
import 'package:provider/provider.dart';

http.Response file(http.Request request) {
  final parts = request.url.pathSegments;
  if (request.method == 'POST') {
    return http.Response.bytes(utf8.encode(jsonEncode({'admin_name': '관리자'})), 200);
  }
  return http.Response.bytes(
      File('assets/demo/${parts[parts.length - 2]}.json').readAsBytesSync(), 200);
}

Widget app(AdminAuthViewModel auth) => ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(
          theme: adminTheme,
          home: Consumer<AdminAuthViewModel>(
              builder: (_, a, __) =>
                  a.isAuthenticated ? const AdminShell() : const AdminLoginPage())),
    );

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// 실제 글꼴로 줄 길이를 재야 화면 넘침을 정확히 확인할 수 있습니다.
Future<void> loadFonts() async {
  final loader = FontLoader('Pretendard');
  for (final weight in ['Regular', 'SemiBold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Pretendard-$weight.otf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(loadFonts);
  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets('다섯 화면이 서버 형식의 자료로 넘침 없이 열린다 ${size.width.toInt()}px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final auth =
          AdminAuthViewModel(api: AdminDashboardApi(client: MockClient((r) async => file(r))));
      await tester.pumpWidget(app(auth));
      await tester.enterText(find.byType(TextField).first, 'admin');
      await tester.enterText(find.byType(TextField).last, 'pw');
      await tester.tap(find.text('로그인'));
      await settle(tester);
      for (final (tab, expected) in [
        ('대시보드', '시간대별 이용'),
        ('사용자 행동', '재방문'),
        ('주차장 분석', '주차장 현황'),
        ('예측 분석', '모델 신뢰도'),
        ('활동 기록', '최근 활동')
      ]) {
        await tester.tap(find.text(tab).last);
        await settle(tester);
        expect(find.text(expected, skipOffstage: false), findsWidgets, reason: tab);
        expect(tester.takeException(), isNull, reason: tab);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('자동 새로고침이 실제로 다시 불러오고, 끄면 멈춘다', (tester) async {
    var calls = 0;
    final shell = AdminShellViewModel(interval: const Duration(seconds: 10));
    final vm = OverviewViewModel<int>(() async => ++calls, shell: shell);
    await tester.pump();
    expect(calls, 1);
    await tester.pump(const Duration(seconds: 10));
    expect(calls, 2);
    shell.toggleAutoRefresh();
    await tester.pump(const Duration(seconds: 40));
    expect(calls, 2);
    vm.dispose();
    shell.dispose();
  });

  test('새로고침에 실패해도 보고 있던 자료를 지우지 않는다', () async {
    var fail = false;
    final vm = OverviewViewModel<int>(() async => fail ? throw const ApiException('연결 실패') : 7);
    await vm.load();
    await Future<void>.delayed(Duration.zero);
    fail = true;
    await vm.load();
    expect(vm.data, 7);
    expect(vm.isStale, isTrue);
    vm.dispose();
  });

  test('서버 오류를 사용자가 이해할 수 있는 말로 바꾼다', () async {
    final offline = AdminDashboardApi(
        client: MockClient((_) async => throw http.ClientException('XMLHttpRequest error')));
    await expectLater(offline.fetchDashboardOverview(),
        throwsA(predicate((e) => '$e'.contains('서버에 연결할 수 없어요'))));
    final denied = AdminDashboardApi(
        client: MockClient(
            (_) async => http.Response.bytes(utf8.encode('{"detail":"비밀번호가 달라요"}'), 401)));
    await expectLater(denied.signInAdmin(adminId: 'a', password: 'b'),
        throwsA(predicate((e) => '$e' == '비밀번호가 달라요')));
  });

  test('혼잡 기준과 축 눈금', () {
    expect(congestionOf(39.9).$1, '여유');
    expect(congestionOf(70).$1, '혼잡');
    expect(congestionOf(90).$1, '매우 혼잡');
    for (final v in [1, 3, 9, 37, 99, 713, 1000]) {
      expect(niceMax(v), greaterThanOrEqualTo(v));
      expect(niceMax(v).isEven, isTrue);
    }
  });

  test('표 복사는 탭과 수식을 안전하게 바꾼다', () {
    final text = activityToTsv([
      AdminActivityLogData(
          time: '10:00', action: '로그인', user: '=1+1', detail: 'a\tb', type: 'login')
    ]);
    expect(text.split('\n').last, "10:00\t'=1+1\t로그인\ta b");
  });
}
