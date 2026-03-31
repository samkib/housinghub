import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_provider.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _role = 'landlord';
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final creds = await AuthProvider.getSavedCredentials();
    if (creds['email'] != null && creds['password'] != null && mounted) {
      setState(() {
        _emailCtrl.text = creds['email']!;
        _passwordCtrl.text = creds['password']!;
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final auth = context.read<AuthProvider>();
    final err = await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);

    if (err != null && mounted) {
      setState(() => _error = err);
    } else if (auth.isLoggedIn && mounted) {
      // Save credentials for future auto-fill
      await auth.saveCredentials(_emailCtrl.text.trim(), _passwordCtrl.text);
      // Navigate to home on successful login
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 40),
            Text('HousingHub',
                style: GoogleFonts.dmSerifDisplay(
                    fontSize: 38, color: Colors.white, letterSpacing: -1)),
            const SizedBox(height: 6),
            Text('Connecting tenants & landlords',
                style: GoogleFonts.dmSans(fontSize: 14, color: Colors.white60)),
            const SizedBox(height: 48),

            // Card
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withAlpha(51),
                        blurRadius: 30,
                        offset: const Offset(0, 12))
                  ]),
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome back',
                          style: GoogleFonts.dmSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                      const SizedBox(height: 4),
                      Text('Sign in to continue',
                          style: GoogleFonts.dmSans(
                              fontSize: 14, color: AppColors.textSecondary)),
                      const SizedBox(height: 24),

                      // Role selector
                      Text('I am a',
                          style: GoogleFonts.dmSans(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Row(children: [
                        for (final r in ['landlord', 'tenant']) ...{
                          Expanded(
                              child: Padding(
                            padding:
                                EdgeInsets.only(right: r == 'landlord' ? 8 : 0),
                            child: GestureDetector(
                              onTap: () => setState(() => _role = r),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _role == r
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: _role == r
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: 1.5),
                                ),
                                child: Text(
                                  r == 'landlord' ? '🏠 Landlord' : '👤 Tenant',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: _role == r
                                          ? Colors.white
                                          : AppColors.textSecondary),
                                ),
                              ),
                            ),
                          )),
                        },
                      ]),
                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) =>
                            v!.contains('@') ? null : 'Enter a valid email',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                        obscureText: true,
                        validator: (v) =>
                            v!.length >= 6 ? null : 'Min 6 characters',
                        onFieldSubmitted: (_) => _login(),
                      ),

                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: GoogleFonts.dmSans(
                                fontSize: 13, color: AppColors.danger)),
                      ],
                      const SizedBox(height: 24),

                      PrimaryButton(
                          label: 'Sign In',
                          onPressed: _login,
                          loading: auth.loading,
                          icon: Icons.arrow_forward),
                      const SizedBox(height: 16),

                      Center(
                          child: GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen())),
                        child: Text("Don't have an account? Register",
                            style: GoogleFonts.dmSans(
                                fontSize: 13,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500)),
                      )),
                    ]),
              ),
            ),
            const SizedBox(height: 24),
            Text(
                'Demo: john@landlord.com / jane/bob/alice@tenant.com · password: test123',
                style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white38),
                textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}

// ── Register Screen ───────────────────────────────────────────────────────────
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  String _role = 'tenant';
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _emailCtrl,
      _passwordCtrl,
      _phoneCtrl,
      _unitCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final data = {
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'password': _passwordCtrl.text,
      'role': _role,
      'phone': _phoneCtrl.text.trim(),
      if (_role == 'tenant') 'unit': _unitCtrl.text.trim(),
    };

    final auth = context.read<AuthProvider>();
    final err = await auth.register(data);

    if (err != null && mounted) {
      setState(() => _error = err);
    } else if (auth.isLoggedIn && mounted) {
      // After registration, navigate to login first
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 24),
            Text('HousingHub',
                style: GoogleFonts.dmSerifDisplay(
                    fontSize: 32, color: Colors.white)),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(51), blurRadius: 30)
                  ]),
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Create account',
                          style: GoogleFonts.dmSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                      const SizedBox(height: 4),
                      Text('Join HousingHub today',
                          style: GoogleFonts.dmSans(
                              fontSize: 14, color: AppColors.textSecondary)),
                      const SizedBox(height: 24),
                      Row(children: [
                        for (final r in ['tenant', 'landlord']) ...{
                          Expanded(
                              child: Padding(
                            padding:
                                EdgeInsets.only(right: r == 'tenant' ? 8 : 0),
                            child: GestureDetector(
                              onTap: () => setState(() => _role = r),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _role == r
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: _role == r
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: 1.5),
                                ),
                                child: Text(
                                    r == 'landlord'
                                        ? '🏠 Landlord'
                                        : '👤 Tenant',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: _role == r
                                            ? Colors.white
                                            : AppColors.textSecondary)),
                              ),
                            ),
                          )),
                        },
                      ]),
                      const SizedBox(height: 16),
                      for (final field in [
                        (_nameCtrl, 'Full Name', TextInputType.name, false),
                        (
                          _emailCtrl,
                          'Email',
                          TextInputType.emailAddress,
                          false
                        ),
                        (_phoneCtrl, 'Phone', TextInputType.phone, false),
                        (
                          _passwordCtrl,
                          'Password',
                          TextInputType.visiblePassword,
                          true
                        ),
                      ]) ...[
                        TextFormField(
                          controller: field.$1,
                          decoration: InputDecoration(labelText: field.$2),
                          keyboardType: field.$3,
                          obscureText: field.$4,
                          validator: (v) =>
                              v!.isEmpty ? '${field.$2} is required' : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_role == 'tenant') ...[
                        TextFormField(
                          controller: _unitCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Unit (e.g. Unit 3A)'),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 4),
                        Text(_error!,
                            style: GoogleFonts.dmSans(
                                fontSize: 13, color: AppColors.danger)),
                        const SizedBox(height: 8),
                      ],
                      PrimaryButton(
                          label: 'Register',
                          onPressed: _register,
                          loading: auth.loading,
                          icon: Icons.person_add),
                      const SizedBox(height: 16),
                      Center(
                          child: GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen())),
                        child: Text('Already have an account? Sign in',
                            style: GoogleFonts.dmSans(
                                fontSize: 13,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500)),
                      )),
                    ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
