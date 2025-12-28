import 'package:flutter/material.dart';
import 'ubicacion_screen.dart';
import 'package:flutter_application_1/models/tipo_inventario.dart';

class TipoInventarioScreen extends StatelessWidget {
  const TipoInventarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de inventario'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _opcion(
              context,
              icon: Icons.chair_alt,
              title: 'Mobiliario',
              subtitle: 'Sillas, escritorios, mesas, armarios',
              tipo: TipoInventario.mobiliario,
            ),
            const SizedBox(height: 20),
            _opcion(
              context,
              icon: Icons.computer,
              title: 'IT',
              subtitle: 'PCs, monitores, impresoras, red',
              tipo: TipoInventario.it,
            ),
          ],
        ),
      ),
    );
  }

  Widget _opcion(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required TipoInventario tipo,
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
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UbicacionScreen(
                tipoInventario: tipo,
              ),
            ),
          );
        },
      ),
    );
  }
}
