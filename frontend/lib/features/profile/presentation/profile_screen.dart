import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/dates.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/insights/application/insights_providers.dart';
import 'package:fitin_app/features/profile/application/profile_providers.dart';
import 'package:fitin_app/features/profile/domain/user_profile.dart';
import 'package:fitin_app/features/wishlist/application/wishlist_providers.dart';

/// 12 — Profile & Account.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim38,
      builder: (sheetContext) => _EditProfileSheet(profile: profile),
    );
    if (result == null || !context.mounted) return;

    ref
        .read(profileProvider.notifier)
        .setProfile(
          profile.copyWith(name: result['name']!, email: result['email']!),
        );

    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.profileSaved)));
  }

  Future<void> _changePassword(BuildContext context) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim38,
      builder: (sheetContext) => const _PasswordSheet(),
    );
    if (changed != true || !context.mounted) return;

    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.profilePasswordSaved)));
  }

  Future<void> _chooseSize(
    BuildContext context,
    WidgetRef ref,
    ProfileSize size,
  ) async {
    final chosen = await showModalBottomSheet<ProfileSize>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim38,
      builder: (sheetContext) => _SizeSheet(current: size),
    );
    if (chosen == null) return;
    ref.read(profileProvider.notifier).updateSize(chosen);
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim38,
      builder: (sheetContext) => _ConfirmSheet(
        title: l.profileSignOutTitle,
        body: l.profileSignOutBody,
        action: l.profileSignOut,
      ),
    );
    if (confirm != true || !context.mounted) return;

    ref.read(authProvider.notifier).signOut();
    context.go('/auth');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.profileSignedOut)));
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.scrim38,
      builder: (sheetContext) => const _DeleteSheet(),
    );
    if (confirm != true || !context.mounted) return;

    await ref.read(profileCleanupProvider).clearAll();
    if (!context.mounted) return;

    ref.read(authProvider.notifier).signOut();
    context.go('/auth');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.profileDeleted)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final asyncProfile = ref.watch(profileProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.screenMargin,
            8,
            AppSpace.screenMargin,
            24 + bottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Semantics(
                    button: true,
                    label: l.profileBack,
                    child: GestureDetector(
                      key: const ValueKey('profile-back'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _back(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surface3,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border5),
                        ),
                        child: const Icon(
                          Icons.chevron_left,
                          size: 20,
                          color: AppColors.ink3,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _TopButton(
                    key: const ValueKey('profile-edit'),
                    label: l.profileEdit.toUpperCase(),
                    onTap: () {
                      final profile = asyncProfile.value;
                      if (profile != null) _editProfile(context, ref, profile);
                    },
                  ),
                ],
              ),
              if (asyncProfile.isLoading || !asyncProfile.hasValue)
                Padding(
                  padding: const EdgeInsets.only(top: 160),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent1),
                  ),
                )
              else
                _ProfileBody(
                  profile: asyncProfile.value!,
                  onEdit: () => _editProfile(context, ref, asyncProfile.value!),
                  onPassword: () => _changePassword(context),
                  onSize: () =>
                      _chooseSize(context, ref, asyncProfile.value!.size),
                  onSignOut: () => _signOut(context, ref),
                  onDelete: () => _deleteAccount(context, ref),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({
    required this.profile,
    required this.onEdit,
    required this.onPassword,
    required this.onSize,
    required this.onSignOut,
    required this.onDelete,
  });

  final UserProfile profile;
  final VoidCallback onEdit;
  final VoidCallback onPassword;
  final VoidCallback onSize;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final itemCount = ref.watch(closetItemsProvider).length;
    final wears = ref.watch(insightsProvider)?.wearsLogged ?? 0;
    final saves = ref.watch(wishlistStatsProvider).count;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 44),
        Center(
          child: Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accent4,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent5),
            ),
            child: Text(
              profile.initial,
              style: AppType.title.copyWith(
                fontSize: 26,
                color: AppColors.accent1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: AppType.title.copyWith(color: AppColors.ink2),
        ),
        const SizedBox(height: 6),
        Text(
          profile.email,
          textAlign: TextAlign.center,
          style: AppType.support.copyWith(
            fontSize: 11.5,
            color: AppColors.support1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l.profileMemberSince(formatMonthYear(profile.joinedAt)),
          textAlign: TextAlign.center,
          style: AppType.cardDetail.copyWith(
            fontSize: 9.5,
            color: AppColors.label4,
          ),
        ),
        const SizedBox(height: 30),

        // Statistik
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Row(
            children: [
              Expanded(
                child: _Stat(value: '$itemCount', label: l.profileStatItems),
              ),
              _statDivider(),
              Expanded(
                child: _Stat(value: '$wears', label: l.profileStatWears),
              ),
              _statDivider(),
              Expanded(
                child: _Stat(value: '$saves', label: l.profileStatSaves),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _SectionLabel(l.profileAccount.toUpperCase()),
        const SizedBox(height: 8),
        _ListCard(
          children: [
            _ListRow(
              key: const ValueKey('profile-name-email'),
              label: l.profileNameEmail,
              onTap: onEdit,
            ),
            const _RowDivider(),
            _ListRow(
              key: const ValueKey('profile-password'),
              label: l.profilePassword,
              onTap: onPassword,
            ),
          ],
        ),
        const SizedBox(height: 20),

        _SectionLabel(l.profilePreferences.toUpperCase()),
        const SizedBox(height: 8),
        _ListCard(
          children: [
            _ToggleRow(
              key: const ValueKey('profile-notifications'),
              label: l.profileNotifications,
              value: profile.notifications,
              onOpen: () => context.push('/settings/notifications'),
              onChanged: (value) =>
                  ref.read(profileProvider.notifier).updateNotifications(value),
            ),
            const _RowDivider(),
            _ValueRow(label: l.profileCurrency, value: 'IDR'),
            const _RowDivider(),
            _ListRow(
              key: const ValueKey('profile-size'),
              label: l.profileSize,
              value: profile.size.name.toUpperCase(),
              onTap: onSize,
            ),
          ],
        ),
        const SizedBox(height: 20),

        _SectionLabel(l.profileSession.toUpperCase()),
        const SizedBox(height: 8),
        _ListCard(
          children: [
            _DestructiveRow(
              key: const ValueKey('profile-sign-out'),
              label: l.profileSignOut,
              onTap: onSignOut,
            ),
            const _RowDivider(),
            _DestructiveRow(
              key: const ValueKey('profile-delete'),
              label: l.profileDeleteAccount,
              onTap: onDelete,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statDivider() =>
      Container(width: 1, height: 32, color: AppColors.border4);
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppType.statValue.copyWith(
            fontSize: 19,
            height: 24 / 19,
            letterSpacing: 0,
            color: AppColors.ink1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppType.cardDetail.copyWith(
            fontSize: 9.5,
            color: AppColors.support1,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppType.sectionLabel.copyWith(color: AppColors.support1),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border1),
      ),
      child: Column(children: children),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: AppColors.border5);
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    super.key,
    required this.label,
    this.value,
    required this.onTap,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 50,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 11.5,
                    color: AppColors.ink2,
                  ),
                ),
              ),
              if (value != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    value!,
                    style: AppType.cardDetail.copyWith(
                      fontSize: 10.5,
                      color: AppColors.label3,
                    ),
                  ),
                ),
              const Icon(
                Icons.chevron_right,
                size: 14,
                color: AppColors.accent6,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppType.cardDetail.copyWith(
                fontSize: 11.5,
                color: AppColors.ink2,
              ),
            ),
          ),
          Text(
            value,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              color: AppColors.label3,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onOpen,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              key: const ValueKey('profile-notifications-open'),
              onTap: onOpen,
              behavior: HitTestBehavior.opaque,
              child: Text(
                label,
                style: AppType.cardDetail.copyWith(
                  fontSize: 11.5,
                  color: AppColors.ink2,
                ),
              ),
            ),
          ),
          Text(
            value ? l.profileOn : l.profileOff,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              color: AppColors.label3,
            ),
          ),
          const SizedBox(width: 10),
          Switch(
            key: const ValueKey('profile-notifications-switch'),
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.accent1,
          ),
        ],
      ),
    );
  }
}

class _DestructiveRow extends StatelessWidget {
  const _DestructiveRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: AppType.cardDetail.copyWith(
              fontSize: 11.5,
              color: AppColors.destructive,
            ),
          ),
        ),
      ),
    );
  }
}

class _TopButton extends StatelessWidget {
  const _TopButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            label,
            style: AppType.badge.copyWith(color: AppColors.ink3),
          ),
        ),
      ),
    );
  }
}

Widget _sheetFrame(BuildContext context, Widget child) {
  final bottomInset = MediaQuery.paddingOf(context).bottom;
  return Container(
    padding: EdgeInsets.fromLTRB(24, 12, 24, 22 + bottomInset),
    decoration: const BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border3,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        child,
      ],
    ),
  );
}

Widget _sheetTitle(String text) => Text(
  text,
  style: AppType.sectionTitle.copyWith(
    fontSize: 16,
    height: 22 / 16,
    color: AppColors.ink2,
  ),
);

Widget _field(
  String label,
  TextEditingController controller,
  String hint, {
  bool obscure = false,
  TextInputType? keyboardType,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      label.toUpperCase(),
      style: AppType.sectionLabel.copyWith(
        fontSize: 10,
        color: AppColors.label2,
      ),
    ),
    const SizedBox(height: 6),
    Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border3),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: AppType.body.copyWith(fontSize: 12, color: AppColors.ink4),
        cursorColor: AppColors.accent1,
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppType.body.copyWith(
            fontSize: 12,
            color: AppColors.label4,
          ),
        ),
      ),
    ),
  ],
);

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final UserProfile profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profile.name);
    _email = TextEditingController(text: widget.profile.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    final l = AppLocalizations.of(context);
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l.profileNameRequired);
      return;
    }
    final uri = Uri.tryParse('mailto:$email');
    if (!email.contains('@') || !email.contains('.') || uri == null) {
      setState(() => _error = l.profileInvalidEmail);
      return;
    }
    Navigator.of(context).pop({'name': name, 'email': email});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _sheetFrame(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(l.profileEditNameEmailTitle),
          const SizedBox(height: 16),
          _field(l.profileNameLabel, _name, widget.profile.name),
          const SizedBox(height: 14),
          _field(
            l.profileEmailLabel,
            _email,
            widget.profile.email,
            keyboardType: TextInputType.emailAddress,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: AppType.cardDetail.copyWith(
                fontSize: 10.5,
                color: AppColors.destructive,
              ),
            ),
          ],
          const SizedBox(height: 24),
          PrimaryButton(
            key: const ValueKey('profile-edit-save'),
            label: l.profileSave,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet();

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    final l = AppLocalizations.of(context);
    if (_next.text.length < 8) {
      setState(() => _error = l.profilePasswordTooShort);
      return;
    }
    if (_next.text != _confirm.text) {
      setState(() => _error = l.profilePasswordMismatch);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _sheetFrame(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(l.profilePasswordTitle),
          const SizedBox(height: 16),
          _field(l.profilePasswordCurrent, _current, '••••••••', obscure: true),
          const SizedBox(height: 14),
          _field(l.profilePasswordNew, _next, '••••••••', obscure: true),
          const SizedBox(height: 14),
          _field(l.profilePasswordConfirm, _confirm, '••••••••', obscure: true),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: AppType.cardDetail.copyWith(
                fontSize: 10.5,
                color: AppColors.destructive,
              ),
            ),
          ],
          const SizedBox(height: 24),
          PrimaryButton(
            key: const ValueKey('profile-password-save'),
            label: l.profileSave,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _SizeSheet extends StatelessWidget {
  const _SizeSheet({required this.current});

  final ProfileSize current;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _sheetFrame(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(l.profileSizeTitle),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final size in ProfileSize.values)
                AppChip(
                  key: ValueKey('profile-size-${size.name}'),
                  label: size.name.toUpperCase(),
                  selected: size == current,
                  onTap: () => Navigator.of(context).pop(size),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.title,
    required this.body,
    required this.action,
  });

  final String title;
  final String body;
  final String action;

  @override
  Widget build(BuildContext context) {
    return _sheetFrame(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(title),
          const SizedBox(height: 6),
          Text(
            body,
            style: AppType.cardDetail.copyWith(
              fontSize: 11.5,
              height: 17 / 11.5,
              color: AppColors.support1,
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            key: const ValueKey('profile-confirm'),
            label: action,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }
}

class _DeleteSheet extends StatefulWidget {
  const _DeleteSheet();

  @override
  State<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends State<_DeleteSheet> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final valid = _text.text.trim() == 'DELETE';

    return _sheetFrame(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(l.profileDeleteTitle),
          const SizedBox(height: 6),
          Text(
            l.profileDeleteBody,
            style: AppType.cardDetail.copyWith(
              fontSize: 11.5,
              height: 17 / 11.5,
              color: AppColors.support1,
            ),
          ),
          const SizedBox(height: 16),
          _field(l.profileDeleteHint, _text, l.profileDeleteHint),
          const SizedBox(height: 24),
          PrimaryButton(
            key: const ValueKey('profile-delete-confirm'),
            label: l.profileDeleteConfirm,
            background: AppColors.destructive,
            onPressed: valid ? () => Navigator.of(context).pop(true) : null,
          ),
        ],
      ),
    );
  }
}
