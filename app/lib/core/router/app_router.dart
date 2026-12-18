import 'package:arabic_news/features/bookmarks/presentation/bookmarks_screen.dart';
import 'package:arabic_news/features/local_news/presentation/local_news_screen.dart';
import 'package:arabic_news/features/news_feed/presentation/article_detail_screen.dart';
import 'package:arabic_news/features/news_feed/presentation/news_feed_screen.dart';
import 'package:arabic_news/features/notifications/presentation/notifications_screen.dart';
import 'package:arabic_news/features/search/presentation/search_screen.dart';
import 'package:arabic_news/features/settings/presentation/diagnostics_screen.dart';
import 'package:arabic_news/features/settings/presentation/settings_screen.dart';
import 'package:arabic_news/features/settings/presentation/sources_screen.dart';
import 'package:arabic_news/features/social/presentation/social_screen.dart';
import 'package:arabic_news/shared/presentation/app_shell.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// المسارات كلها عربية الاتجاه، والتفاصيل والإعدادات خارج الـ shell.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/news',
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/news',
                name: 'news',
                builder: (context, state) => const NewsFeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/local',
                name: 'local',
                builder: (context, state) => const LocalNewsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/social',
                name: 'social',
                builder: (context, state) => const SocialScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/search',
                name: 'search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/bookmarks',
                name: 'bookmarks',
                builder: (context, state) => const BookmarksScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/article/:id',
        name: 'article',
        builder: (context, state) => ArticleDetailScreen(
          articleId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'sources',
            name: 'sources',
            builder: (context, state) => const SourcesScreen(),
          ),
          GoRoute(
            path: 'diagnostics',
            name: 'diagnostics',
            builder: (context, state) => const DiagnosticsScreen(),
          ),
        ],
      ),
    ],
  );
});
