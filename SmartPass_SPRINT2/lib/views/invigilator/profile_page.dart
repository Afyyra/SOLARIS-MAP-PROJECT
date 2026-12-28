import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'dashboard_colors.dart';
import 'dashboard_navigation.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  final String roleLabel;

  const ProfilePage({super.key, required this.roleLabel});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    final auth = context.read<AuthViewModel>();
    // Wait until the screen has started building before loading.
    _profileFuture = Future.microtask(() => auth.getUserProfile());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMaroon,
        foregroundColor: Colors.white,
        title: const Text('Profile'),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return const Center(
              child: Text('Unable to load profile.'),
            );
          }

          final profile = snapshot.data!;

          final name = profile['name'] ?? 'User';
          final email = profile['email'] ?? '-';
          final staffId = profile['universityId'] ?? '-';
          final phone = profile['phone'] ?? '-';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: kMaroon,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 56,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Center(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Center(child: Text(widget.roleLabel)),

              const SizedBox(height: 24),

              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Staff ID'),
                subtitle: Text(staffId),
              ),

              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: Text(email),
              ),

              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Phone Number'),
                subtitle: Text(phone),
              ),

              const SizedBox(height: 16),

              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kMaroon,
                ),
                onPressed: () async {
                  final updated = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfilePage(
                        profile: profile,
                      ),
                    ),
                  );

                  if (updated == true) {
                    setState(() {
                      _loadProfile();
                    });
                  }
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profile'),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: () => openPlaceholder(context, 'Change Password'),
                icon: const Icon(Icons.lock_outline),
                label: const Text('Change Password'),
              ),
            ],
          );
        },
      ),
    );
  }
}
