import 'package:flutter/material.dart';
import 'scanner_screen.dart';
import 'tipo_inventario_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Control de Activos')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 📋 INVENTARIO
            _menuCard(
              context,
              icon: Icons.assignment_turned_in,
              title: 'Control de inventario',
              subtitle: 'Revisión por área y oficina',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TipoInventarioScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // 🔍 CONSULTA RÁPIDA
            _menuCard(
              context,
              icon: Icons.search,
              title: 'Consultar activo',
              subtitle: 'Búsqueda rápida por código',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ScannerScreen(
                      modoRevision: false,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: CircleAvatar(
          radius: 26,
          child: Icon(icon),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
