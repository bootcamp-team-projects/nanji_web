import 'package:flutter/foundation.dart';

import '../Service/admin_dashboard_api.dart';

class AdminAuthViewModel extends ChangeNotifier {
  AdminAuthViewModel({AdminDashboardApi? api}) : _server = api ?? AdminDashboardApi();

  final AdminDashboardApi _server;
  bool _isAuthenticated = false;
  bool _isDemo = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _adminName;

  bool get isAuthenticated => _isAuthenticated;
  bool get isDemo => _isDemo;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get adminName => _adminName;

  /// 화면들이 쓰는 데이터 출처. 예시 모드에서는 서버에 요청하지 않습니다.
  late AdminDashboardApi api = _server;

  Future<bool> signIn({required String adminId, required String password}) async {
    final id = adminId.trim();
    if (id.isEmpty || password.isEmpty) {
      _errorMessage = '관리자 ID와 비밀번호를 모두 입력해 주세요.';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();
    try {
      final result = await _server.signInAdmin(adminId: id, password: password);
      _adminName = result.adminName;
      _isAuthenticated = true;
      _isDemo = false;
      api = _server;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
    return _isAuthenticated;
  }

  void enterDemo() {
    api = AdminDashboardApi(demo: true);
    _adminName = '예시 화면';
    _errorMessage = null;
    _isDemo = true;
    _isAuthenticated = true;
    notifyListeners();
  }

  void signOut() {
    api = _server;
    _adminName = null;
    _errorMessage = null;
    _isDemo = false;
    _isAuthenticated = false;
    notifyListeners();
  }
}
