import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';
import 'package:fitin_app/features/auth/presentation/widgets/auth_field.dart';
import 'package:fitin_app/features/profile/application/profile_providers.dart';

enum _AuthStep { signIn, signUp, forgot, sent }

/// Alur auth lokal: masuk, daftar, lupa sandi, dan tombol sosial.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  _AuthStep _step = _AuthStep.signIn;

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  String? _emailError;
  String? _passwordError;
  String? _nameError;
  String? _confirmError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validEmail(AppLocalizations l) {
    final value = _email.text.trim();
    if (!value.contains('@') || !value.contains('.') || value.startsWith('@')) {
      _emailError = l.authInvalidEmail;
      return false;
    }
    _emailError = null;
    return true;
  }

  void _setStep(_AuthStep step) {
    setState(() {
      _step = step;
      _emailError = null;
      _passwordError = null;
      _nameError = null;
      _confirmError = null;
    });
  }

  Future<void> _finish({
    required String email,
    required String name,
    AuthProviderKind provider = AuthProviderKind.email,
    String? password,
    bool register = false,
  }) async {
    try {
      if (ApiConfig.isRemote && register) {
        await ref
            .read(apiActionsProvider)
            .register(name: name, email: email, password: password ?? '');
      }
      await ref
          .read(authProvider.notifier)
          .signIn(
            email: email,
            name: name,
            provider: provider,
            password: password,
          );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    }

    // Tunggu build() selesai supaya update tidak ditimpa loading yang masih
    // berjalan saat auth dibuka pertama kali.
    final current = await ref.read(profileProvider.future);
    ref
        .read(profileProvider.notifier)
        .setProfile(current.copyWith(name: name, email: email));
    if (!mounted) return;
    context.go('/home');
  }

  void _signIn() {
    final l = AppLocalizations.of(context);
    final emailOk = _validEmail(l);
    final passwordOk = _password.text.isNotEmpty;
    setState(() {
      _emailError = emailOk ? null : l.authInvalidEmail;
      _passwordError = passwordOk ? null : l.authPasswordRequired;
    });
    if (!emailOk || !passwordOk) return;

    _finish(
      email: _email.text.trim(),
      name: _name.text.trim().isEmpty
          ? _email.text.trim().split('@').first
          : _name.text.trim(),
      password: _password.text,
    );
  }

  void _signUp() {
    final l = AppLocalizations.of(context);
    final emailOk = _validEmail(l);
    final nameOk = _name.text.trim().isNotEmpty;
    final passwordOk = _password.text.length >= 8;
    final confirmOk = _password.text == _confirm.text;
    setState(() {
      _nameError = nameOk ? null : l.authNameRequired;
      _emailError = emailOk ? null : l.authInvalidEmail;
      _passwordError = passwordOk ? null : l.authPasswordShort;
      _confirmError = confirmOk ? null : l.authPasswordMismatch;
    });
    if (!emailOk || !nameOk || !passwordOk || !confirmOk) return;

    _finish(
      email: _email.text.trim(),
      name: _name.text.trim(),
      password: _password.text,
      register: true,
    );
  }

  void _sendReset() {
    final l = AppLocalizations.of(context);
    if (!_validEmail(l)) {
      setState(() {});
      return;
    }
    _setStep(_AuthStep.sent);
  }

  Future<void> _social(AuthProviderKind provider) async {
    if (ApiConfig.isRemote) {
      try {
        final url = await ref
            .read(apiActionsProvider)
            .socialRedirect(provider.name);
        if (url.isEmpty || !mounted) return;
        final uri = Uri.parse(url);
        final opened = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!opened && mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(url)));
        }
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
      return;
    }

    var email = 'ayu.prameswari@gmail.com';
    if (provider == AuthProviderKind.apple) {
      final hide = await showModalBottomSheet<bool>(
        context: context,
        useRootNavigator: true,
        backgroundColor: Colors.transparent,
        barrierColor: AppColors.scrim38,
        builder: (sheetContext) {
          final l = AppLocalizations.of(sheetContext);
          return Container(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
              22 + MediaQuery.paddingOf(sheetContext).bottom,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.authAppleRelayTitle,
                  style: AppType.sectionTitle.copyWith(
                    fontSize: 16,
                    color: AppColors.ink2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.authAppleRelayBody,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 11.5,
                    color: AppColors.support1,
                  ),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  key: const ValueKey('auth-apple-relay'),
                  label: l.authHideEmail,
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  key: const ValueKey('auth-apple-visible'),
                  label: l.authContinue,
                  background: AppColors.surface3,
                  foreground: AppColors.ink4,
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                ),
              ],
            ),
          );
        },
      );
      if (hide == true) {
        email = 'ayu.prameswari@privaterelay.appleid.com';
      }
    }
    if (!mounted) return;
    _finish(email: email, name: 'Ayu Prameswari', provider: provider);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.screenMargin,
            24,
            AppSpace.screenMargin,
            24 + bottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'fitin',
                style: TextStyle(
                  fontFamily: AppType.family,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                  color: AppColors.ink1,
                ),
              ),
              const SizedBox(height: 56),
              switch (_step) {
                _AuthStep.signIn => _signInBody(),
                _AuthStep.signUp => _signUpBody(),
                _AuthStep.forgot => _forgotBody(),
                _AuthStep.sent => _sentBody(),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _eyebrow(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: AppType.sectionLabel.copyWith(
        fontSize: 10,
        color: AppColors.accent1,
      ),
    ),
  );

  Widget _title(String text) =>
      Text(text, style: AppType.title.copyWith(color: AppColors.ink2));

  Widget _support(String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      text,
      style: AppType.support.copyWith(color: AppColors.support1),
    ),
  );

  Widget _link(String label, VoidCallback onTap) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label,
          style: AppType.cardDetail.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.accent1,
          ),
        ),
      ),
    ),
  );

  Widget _signInBody() {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _eyebrow(l.authEyebrow),
        _title(l.authWelcomeBack),
        _support(l.authWelcomeSupport),
        const SizedBox(height: 28),
        AuthField(
          key: const ValueKey('auth-email'),
          label: l.authEmail,
          controller: _email,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          error: _emailError,
        ),
        const SizedBox(height: 16),
        AuthField(
          key: const ValueKey('auth-password'),
          label: l.authPassword,
          controller: _password,
          hint: '••••••••',
          obscure: _obscure,
          onToggleObscure: () => setState(() => _obscure = !_obscure),
          error: _passwordError,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: _link(l.authForgot, () => _setStep(_AuthStep.forgot)),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          key: const ValueKey('auth-sign-in'),
          label: l.authSignIn,
          onPressed: _signIn,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.border4)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                l.authOr,
                style: AppType.badge.copyWith(color: AppColors.label4),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.border4)),
          ],
        ),
        const SizedBox(height: 18),
        _SocialButton(
          key: const ValueKey('auth-google'),
          icon: const Text(
            'G',
            style: TextStyle(
              fontFamily: AppType.family,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4285F4),
            ),
          ),
          label: l.authGoogle,
          onTap: () => _social(AuthProviderKind.google),
        ),
        const SizedBox(height: 10),
        _SocialButton(
          key: const ValueKey('auth-apple'),
          icon: const Icon(Icons.apple, size: 18, color: AppColors.ink1),
          label: l.authApple,
          onTap: () => _social(AuthProviderKind.apple),
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l.authNoAccount,
              style: AppType.cardDetail.copyWith(color: AppColors.support1),
            ),
            const SizedBox(width: 4),
            _link(l.authCreateLink, () => _setStep(_AuthStep.signUp)),
          ],
        ),
        const SizedBox(height: 12),
        Center(child: _link(l.authHowItWorks, () => context.go('/onboarding'))),
      ],
    );
  }

  Widget _signUpBody() {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _link('← ${l.authBackToSignIn}', () => _setStep(_AuthStep.signIn)),
        const SizedBox(height: 20),
        _title(l.authCreateTitle),
        _support(l.authCreateSupport),
        const SizedBox(height: 26),
        AuthField(
          key: const ValueKey('auth-signup-name'),
          label: l.authName,
          controller: _name,
          hint: 'Ayu Prameswari',
          error: _nameError,
        ),
        const SizedBox(height: 14),
        AuthField(
          key: const ValueKey('auth-signup-email'),
          label: l.authEmail,
          controller: _email,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          error: _emailError,
        ),
        const SizedBox(height: 14),
        AuthField(
          key: const ValueKey('auth-signup-password'),
          label: l.authPassword,
          controller: _password,
          hint: '••••••••',
          obscure: _obscure,
          onToggleObscure: () => setState(() => _obscure = !_obscure),
          error: _passwordError,
        ),
        const SizedBox(height: 14),
        AuthField(
          key: const ValueKey('auth-signup-confirm'),
          label: l.authConfirmPassword,
          controller: _confirm,
          hint: '••••••••',
          obscure: true,
          error: _confirmError,
        ),
        const SizedBox(height: 14),
        Text(
          l.authTerms,
          style: AppType.cardDetail.copyWith(
            fontSize: 10,
            height: 14 / 10,
            color: AppColors.label3,
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          key: const ValueKey('auth-create'),
          label: l.authCreate,
          onPressed: _signUp,
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l.authHaveAccount,
              style: AppType.cardDetail.copyWith(color: AppColors.support1),
            ),
            const SizedBox(width: 4),
            _link(l.authSignInLink, () => _setStep(_AuthStep.signIn)),
          ],
        ),
      ],
    );
  }

  Widget _forgotBody() {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _link('← ${l.authBackToSignIn}', () => _setStep(_AuthStep.signIn)),
        const SizedBox(height: 20),
        _title(l.authResetTitle),
        _support(l.authResetSupport),
        const SizedBox(height: 28),
        AuthField(
          key: const ValueKey('auth-reset-email'),
          label: l.authEmail,
          controller: _email,
          hint: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          error: _emailError,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          key: const ValueKey('auth-send-reset'),
          label: l.authSendLink,
          onPressed: _sendReset,
        ),
      ],
    );
  }

  Widget _sentBody() {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.accent4,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mail_outline,
            size: 28,
            color: AppColors.accent1,
          ),
        ),
        const SizedBox(height: 24),
        _title(l.authResetSentTitle),
        _support(l.authResetSentBody),
        const SizedBox(height: 28),
        PrimaryButton(
          key: const ValueKey('auth-reset-done'),
          label: l.authBackToSignIn,
          onPressed: () => _setStep(_AuthStep.signIn),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border2),
          ),
          child: Row(
            children: [
              SizedBox(width: 24, child: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink2,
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
