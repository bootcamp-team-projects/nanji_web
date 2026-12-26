import 'package:flutter/foundation.dart';

import 'admin_shell_viewmodel.dart';

/// 다섯 분석 화면이 함께 쓰는 불러오기 상태.
///
/// 자동 새로고침 중에는 보고 있던 자료를 지우지 않습니다. 새 자료를 받지 못하면
/// 이전 자료를 유지하고 [isStale]로 알립니다.
class OverviewViewModel<T> extends ChangeNotifier {
  OverviewViewModel(this._fetch, {AdminShellViewModel? shell}) : _shell = shell {
    _shell?.refreshSignal.addListener(load);
    load();
  }

  final Future<T> Function() _fetch;
  final AdminShellViewModel? _shell;
  bool _busy = false;
  bool _disposed = false;

  T? data;
  String? errorMessage;

  bool get isLoading => data == null && errorMessage == null;
  bool get isStale => data != null && errorMessage != null;

  Future<void> load() async {
    if (_busy) return;
    _busy = true;
    if (data == null && errorMessage != null) {
      errorMessage = null;
      notifyListeners();
    }
    try {
      data = await _fetch();
      errorMessage = null;
      if (!_disposed) _shell?.markLoaded();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _shell?.refreshSignal.removeListener(load);
    super.dispose();
  }
}
