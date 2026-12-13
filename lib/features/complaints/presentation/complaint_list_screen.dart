import 'package:material_ui/material_ui.dart';

/// TODO: ComplaintRepository (GET /complaints) + form keluhan untuk tenant.
class ComplaintListScreen extends StatelessWidget {
  const ComplaintListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keluhan')),
      body: const Center(child: Text('Belum ada keluhan')),
    );
  }
}
