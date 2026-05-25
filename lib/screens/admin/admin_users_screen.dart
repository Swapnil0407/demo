/// Admin Users Management - View all users and manage roles
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleRole(UserModel user) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Prevent self-demotion
    if (user.uid == auth.uid) {
      _showSnackBar('You cannot change your own role', isError: true);
      return;
    }

    final newRole = user.isAdmin ? 'user' : 'admin';
    final action = user.isAdmin ? 'Remove Admin' : 'Make Admin';
    final actionMarathi = user.isAdmin ? 'प्रशासक काढा' : 'प्रशासक बनवा';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              user.isAdmin ? Icons.remove_moderator : Icons.admin_panel_settings,
              color: user.isAdmin ? Colors.orange : Colors.green,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(action)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to ${user.isAdmin ? "remove admin access from" : "grant admin access to"}:'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: user.isAdmin
                        ? Colors.deepPurple.shade100
                        : Colors.green.shade100,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: user.isAdmin
                            ? Colors.deepPurple
                            : Colors.green.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        Text(user.email,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(actionMarathi,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: Icon(user.isAdmin ? Icons.remove_moderator : Icons.shield,
                size: 18),
            label: Text(action),
            style: FilledButton.styleFrom(
              backgroundColor: user.isAdmin ? Colors.orange : Colors.green,
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestoreService.setUserRole(user.uid, newRole);
        if (mounted) {
          _showSnackBar(
            '${user.name} is now ${newRole == "admin" ? "an Admin" : "a User"}',
          );
        }
      } catch (e) {
        if (mounted) _showSnackBar('Failed to update role: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Manage Users',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppTheme.darkGradient),
                child: const Center(
                  child: Icon(Icons.people_alt_rounded,
                      size: 50, color: Colors.white24),
                ),
              ),
            ),
          ),

          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search users by name or email...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Theme.of(context).cardTheme.color,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // Info card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: Colors.blue.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tap the shield icon to toggle admin role. You cannot change your own role.',
                        style:
                            TextStyle(fontSize: 12, color: Colors.blue.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Users list (stream)
          StreamBuilder<List<UserModel>>(
            stream: _firestoreService.getAllUsersStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: Colors.red.shade300),
                        const SizedBox(height: 12),
                        Text('Error loading users',
                            style: TextStyle(color: Colors.red.shade700)),
                        const SizedBox(height: 4),
                        Text('${snapshot.error}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                );
              }

              final allUsers = snapshot.data ?? [];
              final users = _searchQuery.isEmpty
                  ? allUsers
                  : allUsers.where((u) {
                      final q = _searchQuery.toLowerCase();
                      return u.name.toLowerCase().contains(q) ||
                          u.email.toLowerCase().contains(q);
                    }).toList();

              final adminCount =
                  allUsers.where((u) => u.isAdmin).length;
              final userCount = allUsers.length - adminCount;

              if (users.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_search_rounded,
                            size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(_searchQuery.isNotEmpty
                            ? 'No users match "$_searchQuery"'
                            : 'No users found'),
                      ],
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    // Stats header
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: Row(
                          children: [
                            _statChip(Icons.people, '$userCount Users',
                                Colors.blue),
                            const SizedBox(width: 10),
                            _statChip(Icons.shield, '$adminCount Admins',
                                Colors.deepPurple),
                            const Spacer(),
                            Text('${users.length} total',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600)),
                          ],
                        ),
                      );
                    }

                    final user = users[index - 1];
                    final isCurrentUser = user.uid == auth.uid;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: Material(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        elevation: 1,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          leading: Stack(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: user.isAdmin
                                    ? Colors.deepPurple.shade100
                                    : Colors.green.shade100,
                                backgroundImage: user.photoUrl != null &&
                                        user.photoUrl!.isNotEmpty
                                    ? NetworkImage(user.photoUrl!)
                                    : null,
                                child: user.photoUrl == null ||
                                        user.photoUrl!.isEmpty
                                    ? Text(
                                        user.name.isNotEmpty
                                            ? user.name[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: user.isAdmin
                                              ? Colors.deepPurple
                                              : Colors.green.shade700,
                                        ),
                                      )
                                    : null,
                              ),
                              if (user.isAdmin)
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              Colors.black.withValues(alpha: 0.1),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.verified_rounded,
                                      size: 14,
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(user.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                              ),
                              if (isCurrentUser)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text('You',
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.green.shade700)),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.email,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600)),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: user.isAdmin
                                      ? Colors.deepPurple.shade50
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  user.isAdmin
                                      ? '🛡️ Admin • प्रशासक'
                                      : '👤 User • वापरकर्ता',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: user.isAdmin
                                        ? Colors.deepPurple
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: isCurrentUser
                              ? Tooltip(
                                  message: 'Cannot change own role',
                                  child: Icon(Icons.lock_outline,
                                      color: Colors.grey.shade400, size: 22),
                                )
                              : IconButton(
                                  onPressed: () => _toggleRole(user),
                                  tooltip: user.isAdmin
                                      ? 'Remove Admin'
                                      : 'Make Admin',
                                  icon: Icon(
                                    user.isAdmin
                                        ? Icons.remove_moderator_rounded
                                        : Icons.add_moderator_rounded,
                                    color: user.isAdmin
                                        ? Colors.orange
                                        : Colors.green,
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                  childCount: users.length + 1, // +1 for stats header
                ),
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
