import 'dart:async';

import 'package:flutter/material.dart';

class AdminNavItem {
  const AdminNavItem(this.label, this.icon, this.subtitle);

  final String label;
  final IconData icon;
  final String subtitle;
}

const adminNavItems = [
  AdminNavItem('대시보드', Icons.dashboard_outlined, '오늘 운영 현황'),
  AdminNavItem('사용자 행동', Icons.people_alt_outlined, '기능별 이용과 재방문'),
  AdminNavItem('주차장 분석', Icons.local_parking_rounded, '주차장별 현황과 관심도'),
  AdminNavItem('예측 분석', Icons.trending_up_rounded, '예측 결과와 활용도'),
  AdminNavItem('활동 기록', Icons.list_alt_rounded, '최근 이용 기록'),
];

class AdminShellViewModel extends ChangeNotifier {
  AdminShellViewModel({this.interval = const Duration(minutes: 1), DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _startTimer();
  }

  final Duration interval;
  final DateTime Function() _clock;

  /// 값이 바뀌면 열려 있는 화면이 자료를 다시 불러옵니다.
  final refreshSignal = ValueNotifier<int>(0);
  Timer? _timer;
  int _selectedIndex = 0;
  DateTime? _lastLoadedAt;

  int get selectedIndex => _selectedIndex;
  bool get autoRefresh => _timer != null;
  DateTime? get lastLoadedAt => _lastLoadedAt;

  void selectTab(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void toggleAutoRefresh() {
    if (_timer == null) {
      _startTimer();
      refreshNow();
    } else {
      _timer!.cancel();
      _timer = null;
    }
    notifyListeners();
  }

  void refreshNow() => refreshSignal.value++;

  void markLoaded() {
    _lastLoadedAt = _clock();
    notifyListeners();
  }

  void _startTimer() => _timer = Timer.periodic(interval, (_) => refreshNow());

  @override
  void dispose() {
    _timer?.cancel();
    refreshSignal.dispose();
    super.dispose();
  }
}
