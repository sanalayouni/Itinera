import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _primary = Color(0xFF0D5C7A);
const _background = Color(0xFFF4FAFC);
const _border = Color(0xFFE3ECEF);
const _muted = Color(0xFF5F6F76);

class SignUpPage extends StatefulWidget {
const SignUpPage({super.key, this.initialSignIn = true});
final bool initialSignIn;
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  late bool _isSignIn = widget.initialSignIn;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switchTab(bool signIn) {
    if (_loading || signIn == _isSignIn) return;
    _formKey.currentState?.reset();
    _password.clear();
    setState(() => _isSignIn = signIn);
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Runs any Firebase call with loading state and error messages.
  Future<void> _run(Future<void> Function() action) async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await action();
      // Close this page if it was opened on top of another one.
      if (mounted && FirebaseAuth.instance.currentUser != null) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on FirebaseAuthException catch (e) {
      _show(switch (e.code) {
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' =>
          'Wrong email or password.',
        'email-already-in-use' => 'An account already exists for this email.',
        'weak-password' => 'Choose a stronger password.',
        'invalid-email' => 'Enter a valid email address.',
        'network-request-failed' => 'Check your internet connection.',
        _ => e.message ?? 'Authentication failed.',
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = FirebaseAuth.instance;
    final email = _email.text.trim();

    await _run(() async {
      if (_isSignIn) {
        await auth.signInWithEmailAndPassword(
            email: email, password: _password.text);
      } else {
        final name = _name.text.trim();
        final result = await auth.createUserWithEmailAndPassword(
            email: email, password: _password.text);
        await result.user?.updateDisplayName(name);
      }
    });
  }

  Future<void> _google() => _run(() async {
        final provider = GoogleAuthProvider();
        if (kIsWeb) {
          await FirebaseAuth.instance.signInWithPopup(provider);
        } else {
          await FirebaseAuth.instance.signInWithProvider(provider);
        }
      });

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _show('Enter your email first.');
      return;
    }
    await _run(() async {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _show('If an account exists, a reset link has been sent.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: _primary),
      ),
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _topBar(),
                    const SizedBox(height: 90),
                    _tabs(),
                    const SizedBox(height: 20),
                    _card(),
                    const SizedBox(height: 100),
                    const Text(
                      'Secured with Firebase Authentication',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: _muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() => Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: _border),
              ),
            ),
          ),
          _logo(),
        ],
      );

  Widget _logo() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 15,
            backgroundColor: _primary,
            child: Icon(Icons.travel_explore, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 6),
          Text('TripMate',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 22, fontWeight: FontWeight.w700)),
        ],
      );

  Widget _tabs() {
    Widget tab(String label, bool signIn) {
      final selected = signIn == _isSignIn;
      return Expanded(
        child: TextButton(
          onPressed: () => _switchTab(signIn),
          style: TextButton.styleFrom(
            backgroundColor: selected ? Colors.white : Colors.transparent,
            foregroundColor: selected ? Colors.black : _muted,
            shape: const StadiumBorder(),
          ),
          child: Text(label),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF4F6),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(children: [tab('Sign In', true), tab('Create Account', false)]),
    );
  }

  Widget _card() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isSignIn ? 'Welcome back!' : 'Create account',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 28, fontWeight: FontWeight.w700),
            ),
            Text(
              _isSignIn
                  ? 'Sign in to continue planning your trips.'
                  : 'Sign up to start planning your trips.',
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 20),
            if (!_isSignIn) ...[
              _label('Full name'),
              _field(
                controller: _name,
                icon: Icons.person_outline,
                hint: 'Your name',
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter your name' : null,
              ),
              const SizedBox(height: 14),
            ],
            _label('Email address'),
            _field(
              controller: _email,
              icon: Icons.mail_outline,
              hint: 'you@example.com',
              keyboard: TextInputType.emailAddress,
              validator: (v) =>
                  (v ?? '').contains('@') ? null : 'Enter a valid email',
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _label('Password'),
                if (_isSignIn)
                  TextButton(
                    onPressed: _loading ? null : _resetPassword,
                    child: const Text('Forgot password?',
                        style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
            _field(
              controller: _password,
              icon: Icons.lock_outline,
              hint: 'Password',
              obscure: _obscure,
              suffix: IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              validator: (v) {
                final length = (v ?? '').length;
                if (length == 0) return 'Enter your password';
                if (!_isSignIn && length < 6) return 'At least 6 characters';
                return null;
              },
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                minimumSize: const Size.fromHeight(46),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isSignIn ? 'Sign In' : 'Create Account'),
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Expanded(child: Divider(color: _border)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or', style: TextStyle(color: _muted)),
                ),
                Expanded(child: Divider(color: _border)),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _loading ? null : _google,
              icon: const Icon(Icons.account_circle_outlined),
              label: const Text('Continue with Google'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black87,
                side: const BorderSide(color: _border),
                minimumSize: const Size.fromHeight(46),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _isSignIn ? 'New to TripMate?' : 'Already have an account?',
                  style: const TextStyle(fontSize: 13, color: _muted),
                ),
                TextButton(
                  onPressed: () => _switchTab(!_isSignIn),
                  child: Text(_isSignIn ? 'Create an account' : 'Sign in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text, style: const TextStyle(fontSize: 12)),
      );

  Widget _field({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required FormFieldValidator<String> validator,
    TextInputType? keyboard,
    bool obscure = false,
    Widget? suffix,
  }) {
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color),
        );

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboard,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffix,
        enabledBorder: outline(_border),
        focusedBorder: outline(_primary),
        errorBorder: outline(Colors.red),
        focusedErrorBorder: outline(Colors.red),
      ),
    );
  }
}