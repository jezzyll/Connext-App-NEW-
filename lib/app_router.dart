import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:connext_app/core/widgets/main_shell.dart';
import 'package:connext_app/features/auth/screens/splash_screen.dart';
import 'package:connext_app/features/auth/screens/login_screen.dart';
import 'package:connext_app/features/auth/screens/signup_screen.dart';
import 'package:connext_app/features/verification/screens/select_condition_screen.dart';
import 'package:connext_app/features/home/screens/home_screen.dart';
import 'package:connext_app/features/safety/screens/report_issue_screen.dart';
import 'package:connext_app/features/communities/screens/communities_screen.dart';
import 'package:connext_app/features/chat/screens/chat_screen.dart';
import 'package:connext_app/features/private_chat/screens/private_chat_list_screen.dart';
import 'package:connext_app/features/private_chat/screens/private_chat_screen.dart';
import 'package:connext_app/features/profile/screens/profile_screen.dart';
import 'package:connext_app/features/admin/screens/admin_dashboard_screen.dart';
import 'package:connext_app/features/admin/screens/admin_reports_screen.dart';
import 'package:connext_app/features/admin/screens/admin_strikes_screen.dart';
import 'package:connext_app/features/auth/screens/verification_screen.dart';
import 'package:connext_app/core/providers/auth_provider.dart';
import 'package:connext_app/core/providers/user_provider.dart';

class AppRouter {
  final AuthProvider authProvider;
  final UserProvider userProvider;

  AppRouter({required this.authProvider, required this.userProvider});

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: Listenable.merge([authProvider, userProvider]),
    redirect: (context, state) {
      final isAuth = authProvider.isAuthenticated;
      final isProfileComplete = userProvider.isProfileComplete;
      final location = state.uri.toString();

      final isSplash = location == '/splash';
      final isLogin = location == '/login';
      final isSignup = location == '/signup';
      final isSelect = location == '/select-conditions';

      if (!isAuth) {
        return (isLogin || isSignup || isSplash) ? null : '/login';
      }

      if (isAuth && !isProfileComplete) {
        if (isSelect) return null;
        if (userProvider.isLoading) return null;
        return '/select-conditions';
      }

      if (isAuth && isProfileComplete) {
        if (isLogin || isSignup || isSplash || isSelect) {
          return '/home';
        }
      }

      // Admin guard: /admin* routes require role == 'admin'
      // Wait for profile to finish loading before evaluating isAdmin,
      // otherwise _userModel is null → isAdmin == false → wrong redirect.
      if (location.startsWith('/admin')) {
        if (userProvider.isLoading) return null;
        if (!userProvider.isAdmin) return '/home';
        return null;
      }

      return null;
    },
    routes: [
      // AUTH
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/select-conditions',
        builder: (context, state) => const SelectConditionScreen(),
      ),

      // MAIN SHELL
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),

          // ✅ FIXED CHAT ROUTE
          GoRoute(
            path: '/chat',
            builder: (context, state) {
              final name = state.uri.queryParameters['name'] ?? 'Community';
              final id = state.uri.queryParameters['communityId'] ?? '';

              return ChatScreen(communityName: name, communityId: id);
            },
          ),

          GoRoute(
            path: '/communities',
            builder: (context, state) => const CommunitiesScreen(),
          ),
          GoRoute(
            path: '/report',
            builder: (context, state) => const ReportIssueScreen(),
          ),
          GoRoute(
            path: '/private-chats',
            builder: (context, state) => const PrivateChatListScreen(),
          ),
          GoRoute(
            path: '/private-chat/:id',
            builder: (context, state) {
              final chatId = state.pathParameters['id'] ?? '';
              final otherEmail = state.uri.queryParameters['otherEmail'] ?? '';
              return PrivateChatScreen(chatId: chatId, otherEmail: otherEmail);
            },
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/verify',
            builder: (context, state) => const VerificationScreen(),
          ),
        ],
      ),

      // ── ADMIN SHELL (own shell so no patient bottom nav) ──────────
      ShellRoute(
        builder: (context, state, child) => Scaffold(body: child),
        routes: [
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/reports',
            builder: (context, state) => const AdminReportsScreen(),
          ),
          GoRoute(
            path: '/admin/strikes',
            builder: (context, state) => const AdminStrikesScreen(),
          ),
        ],
      ),
    ],
  );
}
