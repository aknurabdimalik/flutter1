import 'package:flutter/material.dart';

import '../core/dev_settings.dart';
import '../domain/user.dart';
import '../domain/user_repository.dart';
import 'settings_screen.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({
    super.key,
    required this.repository,
    required this.devSettings,
  });

  final UserRepository repository;
  final DevSettings devSettings;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late Future<UsersResult> _future = widget.repository.getUsers();

  void _reload() {
    setState(() {
      _future = widget.repository.getUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(devSettings: widget.devSettings),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<UsersResult>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return OfflineView(onRetry: _reload);
          }
          final result = snapshot.data!;
          return Column(
            children: [
              if (result.fromCache)
                MaterialBanner(
                  content: const Text(
                    'Offline: showing the last saved list.',
                  ),
                  leading: const Icon(Icons.cloud_off),
                  actions: [
                    TextButton(onPressed: _reload, child: const Text('Retry')),
                  ],
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _reload(),
                  child: _UserList(users: result.users),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UserList extends StatelessWidget {
  const _UserList({required this.users});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: users.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = users[index];
        return ListTile(
          leading: CircleAvatar(child: Text(user.name[0])),
          title: Text(user.name),
          subtitle: Text('@${user.username} · ${user.email}'),
        );
      },
    );
  }
}

class OfflineView extends StatelessWidget {
  const OfflineView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 64),
            const SizedBox(height: 16),
            Text('You are offline',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Could not reach the server. Check the connection '
              'or the API host in Settings → About.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
