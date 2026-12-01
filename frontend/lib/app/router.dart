import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/welcome_gate.dart';

import 'package:fitin_app/features/auth/application/auth_providers.dart';

import 'package:fitin_app/features/auth/presentation/auth_screen.dart';
import 'package:fitin_app/features/auth/presentation/onboarding_screen.dart';
import 'package:fitin_app/features/auth/presentation/social_callback_screen.dart';
import 'package:fitin_app/features/closet/presentation/add_item_screen.dart';
import 'package:fitin_app/features/closet/presentation/closet_screen.dart';
import 'package:fitin_app/features/closet/presentation/item_detail_screen.dart';
import 'package:fitin_app/features/closet/presentation/item_edit_screen.dart';
import 'package:fitin_app/features/closet/presentation/log_wear_screen.dart';
import 'package:fitin_app/features/closet/presentation/mark_washed_screen.dart';
import 'package:fitin_app/features/home/presentation/home_screen.dart';
import 'package:fitin_app/features/insights/presentation/insights_screen.dart';
import 'package:fitin_app/features/profile/presentation/profile_screen.dart';
import 'package:fitin_app/features/settings/presentation/notification_settings_screen.dart';
import 'package:fitin_app/features/shell/presentation/app_shell.dart';
import 'package:fitin_app/features/stylist/domain/stylist_brief.dart';
import 'package:fitin_app/features/stylist/presentation/stylist_screen.dart';
import 'package:fitin_app/features/stylist/presentation/stylist_session_screen.dart';
import 'package:fitin_app/features/wishlist/application/purchase_receipt.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';
import 'package:fitin_app/features/wishlist/presentation/bought_details_screen.dart';
import 'package:fitin_app/features/wishlist/presentation/bought_screen.dart';
import 'package:fitin_app/features/wishlist/presentation/save_item_screen.dart';
import 'package:fitin_app/features/wishlist/presentation/wishlist_detail_screen.dart';
import 'package:fitin_app/features/wishlist/presentation/wishlist_screen.dart';

/// Membuat router baru. Dibuat per-instance (bukan singleton global) supaya
/// widget test tidak mewarisi state navigasi dari test sebelumnya.
///
/// Layar fitur (detail, sheet, alur tambah item) ditambahkan ke branch
/// masing-masing pada part berikutnya.
GoRouter createAppRouter({
  String initialLocation = '/home',
  Object? initialExtra,
  WidgetRef? ref,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    initialExtra: initialExtra,
    redirect: ref == null
        ? null
        : (context, state) {
            final session = ref.read(authProvider).value;
            if (session == null || session.signedIn) return null;
            final path = state.matchedLocation;
            if (path == '/auth' ||
                path == '/onboarding' ||
                path == '/welcome' ||
                path == '/auth/social/callback') {
              return null;
            }
            return '/auth';
          },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/closet',
                builder: (context, state) => const ClosetScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stylist',
                builder: (context, state) => const StylistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wishlist',
                builder: (context, state) {
                  final raw = state.uri.queryParameters['filter'];
                  final filter = WishlistFilter.values.firstWhere(
                    (value) => value.name == raw,
                    orElse: () => WishlistFilter.all,
                  );
                  return WishlistScreen(initialFilter: filter);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Layar detail & alur tambah berada di luar shell supaya bottom nav
      // tidak tampil (Figma 03/04/05/11 memakai seluruh tinggi layar).
      GoRoute(
        path: '/closet/add',
        builder: (context, state) => const AddItemScreen(),
      ),
      GoRoute(
        path: '/closet/item/:id',
        builder: (context, state) =>
            ItemDetailScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/closet/item/:id/edit',
        builder: (context, state) =>
            ItemEditScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/closet/item/:id/wear',
        builder: (context, state) =>
            LogWearScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/closet/item/:id/wash',
        builder: (context, state) =>
            MarkWashedScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings/notifications',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeGate(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/social/callback',
        builder: (context, state) => SocialCallbackScreen(
          token: state.uri.queryParameters['token'] ?? '',
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/stylist/session',
        builder: (context, state) => StylistSessionScreen(
          brief:
              state.extra as StylistBrief? ??
              const StylistBrief(place: 'Campus', time: '8am–3pm'),
        ),
      ),
      GoRoute(
        path: '/wishlist/new',
        builder: (context, state) => const SaveItemScreen(),
      ),
      GoRoute(
        path: '/wishlist/bought',
        builder: (context, state) =>
            BoughtScreen(receipt: state.extra as PurchaseReceipt?),
      ),
      GoRoute(
        path: '/wishlist/bought/details',
        builder: (context, state) =>
            BoughtDetailsScreen(receipt: state.extra as PurchaseReceipt?),
      ),
      GoRoute(
        path: '/wishlist/:id',
        builder: (context, state) =>
            WishlistDetailScreen(saveId: state.pathParameters['id']!),
      ),
    ],
  );
}
