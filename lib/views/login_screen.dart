import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/company_service.dart';
import 'home_screen.dart';

// Accesso con nome utente e password sul tuo server, oppure con biometria
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _isLoading = false;
  String? _error;
  String _serverUrl = '';

  @override
  void initState() {
    super.initState();
    Api.baseUrl().then((u) {
      if (mounted) setState(() => _serverUrl = u);
    });
  }

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _enter(Future<bool> Function() authenticate) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final ok = await authenticate();
      if (!ok) {
        if (mounted) setState(() => _error = 'Accesso non riuscito.');
        return;
      }
      if (!mounted) return;
      await context.read<CompanyService>().load();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _login() {
    final auth = context.read<AuthService>();
    _enter(() async {
      await auth.login(_user.text.trim(), _pass.text);
      return true;
    });
  }

  void _useBiometrics() {
    final auth = context.read<AuthService>();
    _enter(() => auth.authenticateWithBiometrics());
  }

  Future<void> _editServer() async {
    final controller = TextEditingController(text: _serverUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Indirizzo del server'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: const InputDecoration(hintText: 'https://nome.onrender.com'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annulla')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Salva')),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    await Api.setBaseUrl(result);
    final url = await Api.baseUrl();
    if (mounted) setState(() => _serverUrl = url);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final theme = Theme.of(context);
    const brand = Color(0xFF0F4C81);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.blueGrey.shade50, shape: BoxShape.circle),
                child: const Icon(Icons.business_center_rounded, size: 64, color: brand),
              ),
              const SizedBox(height: 20),
              Text(
                'DeskAzienda',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: brand),
              ),
              const SizedBox(height: 8),
              Text(
                'Il fascicolo e i documenti della tua impresa a portata di mano',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 32),
              if (_isLoading) ...[
                const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 12),
                Text(
                  'Connessione al server… la prima volta può richiedere un minuto.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ] else ...[
                TextField(
                  controller: _user,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Nome utente', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pass,
                  obscureText: true,
                  onSubmitted: (_) => _login(),
                  decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _login,
                  style: FilledButton.styleFrom(
                    backgroundColor: brand,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Accedi'),
                ),
                if (auth.isBiometricsAvailable && auth.hasSavedSession) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _useBiometrics,
                    icon: const Icon(Icons.fingerprint, size: 28),
                    label: const Text('Accesso rapido con biometria'),
                    style: TextButton.styleFrom(foregroundColor: brand),
                  ),
                ],
              ],
              const SizedBox(height: 24),
              TextButton(
                onPressed: _editServer,
                child: Text('Server: $_serverUrl', textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
