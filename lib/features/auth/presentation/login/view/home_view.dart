import 'package:cookie_jar/cookie_jar.dart';
import 'package:estehlaky/core/constant/app_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:estehlaky/config/di/di.dart';
import 'package:estehlaky/config/session/session_service.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool isLoading = false;

  Future<void> _logout() async {
    setState(() => isLoading = true);

    try {
      // Delete saved session data and authentication tokens.
      await getIt<CookieJar>().deleteAll();
      await getIt<SessionService>().clearSession();

      if (!mounted) return;

      // Navigate to login screen.
      context.go(AppRoutes.login);
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: isLoading ? null : _logout,
      icon: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.logout),
      label: Text(isLoading ? 'Logging out...' : 'Logout'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
      ),
    );
  }
}
