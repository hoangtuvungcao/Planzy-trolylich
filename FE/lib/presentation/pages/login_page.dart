import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_service.dart';
import '../../core/di/injection_container.dart';
import '../widgets/auth/auth_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_clearSubmitError);
    _passwordController.addListener(_clearSubmitError);
  }

  @override
  void dispose() {
    _emailController.removeListener(_clearSubmitError);
    _passwordController.removeListener(_clearSubmitError);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearSubmitError() {
    if (_submitError == null || _isSubmitting) return;
    setState(() => _submitError = null);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      await sl<AuthService>().login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      context.go('/');
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitError = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      eyebrow: 'Chào mừng trở lại!',
      title: 'Đăng nhập',
      subtitle:
          'Dùng một tài khoản duy nhất để đồng bộ lịch trên mọi thiết bị.',
      icon: Icons.login_rounded,
      statusMessage: _submitError,
      statusIsError: true,
      footer: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: _isSubmitting ? null : () => context.go('/register'),
          child: const Text('Chưa có tài khoản? Đăng ký'),
        ),
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Email',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'ban@example.com',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Nhập email';
                  }
                  final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                  if (!emailPattern.hasMatch(text)) {
                    return 'Email chưa đúng định dạng';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Mật khẩu',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  hintText: 'Nhập mật khẩu của bạn',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    onPressed: () => setState(() {
                      _obscurePassword = !_obscurePassword;
                    }),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nhập mật khẩu';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: Icon(
                    _isSubmitting
                        ? Icons.hourglass_top_rounded
                        : Icons.login_rounded,
                  ),
                  label: Text(
                    _isSubmitting ? 'Đang đăng nhập...' : 'Đăng nhập',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
