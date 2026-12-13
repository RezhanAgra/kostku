import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';

/// TODO: ganti data demo dengan PropertyRepository (GET /properties).
class PropertyListScreen extends StatelessWidget {
  const PropertyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Properti')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.apartment),
              title: const Text('Kost Melati (demo)'),
              subtitle: const Text('Kost - 8 kamar'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.rooms('demo-property')),
            ),
          ),
        ],
      ),
    );
  }
}
