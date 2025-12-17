import 'package:flutter/material.dart';

import '../../../core/services/auth_service.dart';

import '../../home/home_screen.dart';
import '../widgets/login_header.dart';
import '../widgets/login_form_fields.dart';
import '../widgets/login_controls_row.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final AuthService api = AuthService();

  bool _loading = false;
  String? _error;

  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _togglePasswordVisiibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _updateRememberMe(bool? value) {
    setState(() {
      _rememberMe = value ?? false;
    });
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final ok = await api.login(
        _userCtrl.text.trim(),
        _passCtrl.text,
        rememberMe: _rememberMe,
      );

      if (!mounted) return;

      if(ok) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      } else {
        setState(() {
          _error = 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cs.primary.withAlpha(255), cs.primaryContainer],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const LoginHeader(),

                        LoginFormFields(
                          userCtrl: _userCtrl,
                          passCtrl: _passCtrl,
                          obscurePassword: _obscurePassword,
                          onTogglePasswordVisibility: _togglePasswordVisiibility,
                        ),

                        LoginControlsRow(
                          rememberMe: _rememberMe,
                          onRememberMeChanged: _updateRememberMe,
                          errorMessage: _error,
                          onLoginPressed: _onLogin,
                          isLoading: _loading,
                        ),
                      ],
                    )
                  ),
                )
              )
            )
          )
        )
      )
    );
  }
}
