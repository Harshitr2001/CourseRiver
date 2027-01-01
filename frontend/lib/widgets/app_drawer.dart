import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/admin/admin_screen.dart';
import 'package:courseriver/screens/auth/login_screen.dart';
import 'package:courseriver/screens/auth/signup_screen.dart';
import 'package:courseriver/screens/request_course_screen.dart';
import 'package:courseriver/theme.dart';
import 'package:courseriver/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.user;

    Widget link(IconData icon, String label, Widget screen) => _DrawerItem(
      icon: icon,
      label: label,
      onTap: () => Navigator.of(context)
        ..pop()
        ..push(MaterialPageRoute<void>(builder: (_) => screen)),
    );

    return Drawer(
      backgroundColor: AppColors.ink,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 32),
          children: [
            const Text(
              'Course River',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 30),
            ),
            const SizedBox(height: 24),
            if (user == null) ...[
              link(Icons.login, 'Log in', const LoginScreen()),
              link(Icons.person_add_alt, 'Sign up', const SignupScreen()),
            ] else ...[
              Center(
                child: UserAvatar(name: user.name, image: user.image, radius: 44),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 24),
              link(Icons.playlist_add, 'Request a course', const RequestCourseScreen()),
              if (session.isAdmin)
                link(Icons.admin_panel_settings_outlined, 'Admin panel', const AdminScreen()),
              _DrawerItem(
                icon: Icons.logout,
                label: 'Log out',
                onTap: () {
                  Navigator.of(context).pop();
                  session.logout();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 32),
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }
}
