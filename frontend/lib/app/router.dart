import 'package:go_router/go_router.dart';

import 'package:fitin_app/features/closet/presentation/add_item_screen.dart';
import 'package:fitin_app/features/closet/presentation/closet_screen.dart';
import 'package:fitin_app/features/closet/presentation/item_detail_screen.dart';
import 'package:fitin_app/features/closet/presentation/item_edit_screen.dart';
import 'package:fitin_app/features/closet/presentation/log_wear_screen.dart';
import 'package:fitin_app/features/home/presentation/home_screen.dart';
import 'package:fitin_app/features/insights/presentation/insights_screen.dart';
import 'package:fitin_app/features/shell/presentation/app_shell.dart';
import 'package:fitin_app/features/stylist/presentation/stylist_screen.dart';
import 'package:fitin_app/features/wishlist/presentation/wishlist_screen.dart';

/// Membuat router baru. Dibuat per-instance (bukan singleton global) supaya
/// widget test tidak mewarisi state navigasi dari test sebelumnya.
///
/// Layar fitur (detail, sheet, alur tambah item) ditambahkan ke branch
/// masing-masing pada part berikutnya.
GoRouter createAppRouter({String initialLocation = '/home'}) {
  return GoRouter(
    initialLocation: initialLocation,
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
                builder: (context, state) => const WishlistScreen(),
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
    ],
  );
}
