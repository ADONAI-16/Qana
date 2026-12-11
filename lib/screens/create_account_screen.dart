import 'package:flutter/material.dart';
import '../theme/app_themes.dart';
import '../theme/user_session.dart';
import '../widgets/password_strength_indicator.dart';
import 'onboarding_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _validate() {
    final ne = _nameController.text.trim().isEmpty
        ? 'Full name is required'
        : null;
    final ee =
        !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(_emailController.text.trim())
        ? 'Enter a valid email address'
        : null;

    // ── Password: minimum 6 characters ──────────────────────
    final String pw = _passwordController.text;
    String? pe;
    if (pw.isEmpty) {
      pe = 'Password is required';
    } else if (pw.length < 6) {
      pe = 'Password must be at least 6 characters';
    }

    final ce = _passwordController.text != _confirmController.text
        ? 'Passwords do not match'
        : null;

    setState(() {
      _nameError = ne;
      _emailError = ee;
      _passwordError = pe;
      _confirmError = ce;
    });
    return ne == null && ee == null && pe == null && ce == null;
  }

  void _submit() {
    if (_validate() && _agreedToTerms) {
      // Persist the registered name so ProfileScreen can read it.
      UserSession.of(context).setName(_nameController.text.trim());
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please agree to the Terms & Privacy Policy.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.gold : AppColors.goldDeep;

    return Scaffold(
      backgroundColor: const Color(0xFF151612),
      appBar: AppBar(
        backgroundColor: const Color(0xFF151612),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),

              Text(
                'CREATE ACCOUNT',
                style: const TextStyle(
                  fontFamily: 'NotoSansEthiopic',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),

              Text(
                'Start your next story.',
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create an account to discover the world of Amharic fiction.',
                style: TextStyle(
                  fontFamily: 'NotoSansEthiopic',
                  fontSize: 14,
                  color: cs.onSurface.withValues(alpha: 0.65),
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 32),

              // Form card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: gold.withValues(alpha: 0.18), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel(context, 'Full name'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context: context,
                      controller: _nameController,
                      hint: 'Your full name',
                      prefixIcon: Icons.person_outline_rounded,
                      error: _nameError,
                      onChanged: (_) => setState(() => _nameError = null),
                    ),

                    const SizedBox(height: 20),

                    _buildLabel(context, 'Email address'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context: context,
                      controller: _emailController,
                      hint: 'you@example.com',
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      error: _emailError,
                      onChanged: (_) => setState(() => _emailError = null),
                    ),

                    const SizedBox(height: 20),

                    _buildLabel(context, 'Password'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context: context,
                      controller: _passwordController,
                      hint: 'At least 6 characters',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscure: _obscurePassword,
                      error: _passwordError,
                      onChanged: (_) => setState(() => _passwordError = null),
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: cs.onSurface.withValues(alpha: 0.4),
                          size: 20,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),

                    if (_passwordController.text.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      PasswordStrengthIndicator(
                        password: _passwordController.text,
                        minLength: 6,
                      ),
                    ],

                    const SizedBox(height: 20),

                    _buildLabel(context, 'Confirm password'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context: context,
                      controller: _confirmController,
                      hint: 'Re-enter your password',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscure: _obscureConfirm,
                      error: _confirmError,
                      onChanged: (_) => setState(() => _confirmError = null),
                      suffix: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: cs.onSurface.withValues(alpha: 0.4),
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Terms checkbox
              GestureDetector(
                onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: _agreedToTerms ? gold : Colors.transparent,
                        border: Border.all(
                          color: _agreedToTerms ? gold : cs.outline,
                          width: 1.5,
                        ),
                      ),
                      child: _agreedToTerms
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 14,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            color: cs.onSurface.withValues(alpha: 0.5),
                            fontSize: 13,
                            height: 1.5,
                          ),
                          children: [
                            const TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                color: gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Create Account button
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.goldLight,
                      AppColors.gold,
                      AppColors.goldDark,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: gold.withValues(alpha: 0.35),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Create Account',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.4),
                      fontSize: 13,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      'Sign in',
                      style: TextStyle(
                        color: gold,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
    String? error,
    void Function(String)? onChanged,
  }) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.gold : AppColors.goldDeep;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          onChanged: onChanged,
          style: TextStyle(color: cs.onSurface, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: cs.onSurface, fontSize: 14),
            prefixIcon: Icon(
              prefixIcon,
              color: cs.onSurface.withValues(alpha: 0.5),
              size: 18,
            ),
            suffixIcon: suffix,
            filled: true,
            fillColor: cs.onSurface.withValues(alpha: 0.035),
            errorMaxLines: 2,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: error != null
                    ? AppColors.error.withValues(alpha: 0.6)
                    : cs.outline.withValues(alpha: 0.8),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: error != null ? AppColors.error : gold,
                width: 1.4,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 13,
              ),
              const SizedBox(width: 5),
              Text(
                error,
                style: const TextStyle(color: AppColors.error, fontSize: 11),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
