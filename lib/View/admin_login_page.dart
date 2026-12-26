import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../VM/admin_auth_viewmodel.dart';
import 'theme.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _id = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _id.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() =>
      context.read<AdminAuthViewModel>().signIn(adminId: _id.text, password: _password.text);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminAuthViewModel>();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: line)),
            child: AutofillGroup(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(Icons.local_parking_rounded, color: brand, size: 34)),
                const SizedBox(height: 14),
                Text('자리난지 관리자', style: text.headlineSmall),
                const SizedBox(height: 4),
                Text('주차장 운영 현황과 이용 기록을 확인하세요.', style: text.bodySmall),
                const SizedBox(height: 24),
                TextField(
                  controller: _id,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  decoration:
                      const InputDecoration(labelText: '관리자 ID', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _password,
                  obscureText: _hidden,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: '비밀번호',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                        tooltip: _hidden ? '비밀번호 보기' : '비밀번호 숨기기',
                        onPressed: () => setState(() => _hidden = !_hidden),
                        icon: Icon(
                            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
                  ),
                ),
                if (vm.errorMessage != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(vm.errorMessage!,
                          style: const TextStyle(color: levelFull, fontWeight: FontWeight.w600))),
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
                  onPressed: vm.isSubmitting ? null : _submit,
                  child: Text(vm.isSubmitting ? '확인 중' : '로그인'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
                    onPressed: vm.isSubmitting ? null : vm.enterDemo,
                    child: const Text('예시 데이터로 둘러보기')),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
