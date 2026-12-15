import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import '../widgets/server_settings_dialog.dart';

class LoginScreen extends StatefulWidget {
  final String? serverUrl;

  const LoginScreen({super.key, this.serverUrl});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _passwordController = TextEditingController();

  late String _serverUrl;

  @override
  void initState() {
    super.initState();

    _serverUrl =
        widget.serverUrl ?? dotenv.env['SERVER_URL'] ?? 'ws://10.0.2.2:8080';
  }

  bool _obscurePassword = true;
  String? _errorMessage;

  void _login() {
    final expectedPassword = dotenv.env['APP_PASSWORD'];

    if (expectedPassword == null || expectedPassword.isEmpty) {
      setState(() {
        _errorMessage = 'Application password is not configured.';
      });
      return;
    }

    if (_passwordController.text != expectedPassword) {
      setState(() {
        _errorMessage = 'Incorrect password';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
    });

    FocusScope.of(context).unfocus();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => DashboardScreen(serverUrl: _serverUrl)),
    );
  }

  Future<void> _openServerSettings() async {
    final url = await showDialog<String>(
      context: context,
      builder: (_) => ServerSettingsDialog(
        currentUrl: _serverUrl,
        defaultUrl: dotenv.env['SERVER_URL'] ?? 'ws://10.0.2.2:8080',
      ),
    );

    if (!mounted || url == null) return;

    setState(() {
      _serverUrl = url;
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.monitor_heart_outlined,
                    size: 80,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'StrideSense',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Real-time marathon monitoring',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                  const SizedBox(height: 48),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _login(),
                    onChanged: (_) {
                      if (_errorMessage != null) {
                        setState(() {
                          _errorMessage = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Access password',
                      errorText: _errorMessage,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _login,
                      child: const Text(
                        'Access dashboard',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextButton.icon(
                    onPressed: _openServerSettings,
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text('Server settings'),
                  ),

                  Text(
                    _serverUrl,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Authorized personnel only',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
