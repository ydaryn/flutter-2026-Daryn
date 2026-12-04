import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = {
      ...context.watch<UsersModel>().cities,
      if (settings.city case final c?) c,
    }.toList()
      ..sort();
    return ListView(padding: const EdgeInsets.all(16), children: [
      SwitchListTile(
        title: const Text('Dark mode'),
        value: settings.dark,
        onChanged: settings.setDark,
      ),
      DropdownButtonFormField<String>(
        key: ValueKey(settings.city),
        initialValue: settings.city ?? '',
        decoration: const InputDecoration(labelText: 'City filter'),
        items: [
          const DropdownMenuItem(value: '', child: Text('All cities')),
          for (final city in cities)
            DropdownMenuItem(value: city, child: Text(city)),
        ],
        onChanged: (v) => unawaited(settings.setCity(v == '' ? null : v)),
      ),
      ListTile(
        leading: const Icon(Icons.logout),
        title: const Text('Sign out'),
        onTap: () => context.read<AuthModel>().logout(),
      ),
    ]);
  }
}
