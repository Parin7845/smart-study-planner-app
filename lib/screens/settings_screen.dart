import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';
import '../services/sync_service.dart';
import '../services/notification_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final SyncService _syncService = SyncService();
  bool _isSyncing = false;
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    _loadPendingCount();
  }

  Future<void> _loadPendingCount() async {
    final count = await _syncService.getPendingSyncCount();
    setState(() => _pendingCount = count);
  }

  Future<void> _triggerSync() async {
    setState(() => _isSyncing = true);
    try {
      await _syncService.synchronizeWithCloud();
      await _loadPendingCount();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sync completed successfully!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sync failed: $e')));
      }
    } finally {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _testNotification() async {
    await NotificationService.instance.showNotification(
      id: 0,
      title: 'Smart Study Planner',
      body: 'Notifications are working perfectly!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Settings
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.palette_outlined),
                  title: Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Choose your preferred theme'),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('System Default'),
                  value: ThemeMode.system,
                  groupValue: themeMode,
                  onChanged: (mode) => ref.read(themeProvider.notifier).setThemeMode(mode!),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Light Mode'),
                  value: ThemeMode.light,
                  groupValue: themeMode,
                  onChanged: (mode) => ref.read(themeProvider.notifier).setThemeMode(mode!),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark Mode'),
                  value: ThemeMode.dark,
                  groupValue: themeMode,
                  onChanged: (mode) => ref.read(themeProvider.notifier).setThemeMode(mode!),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Sync Settings
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_sync_outlined),
                  title: const Text('Cloud Synchronization', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('$_pendingCount changes pending sync'),
                  trailing: _isSyncing
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                      : FilledButton.icon(
                          icon: const Icon(Icons.sync, size: 16),
                          label: const Text('Sync Now'),
                          onPressed: _triggerSync,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Notification Settings
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Test Notification', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Send a local test notification'),
              onTap: _testNotification,
            ),
          ),
        ],
      ),
    );
  }
}
