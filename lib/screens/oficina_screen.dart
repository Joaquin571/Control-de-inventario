import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/tipo_inventario.dart';
import 'scanner_screen.dart';

class OficinaScreen extends StatelessWidget {
  final TipoInventario tipoInventario;
  final String unidad;
  final String sector;

  const OficinaScreen({
    super.key,
    required this.tipoInventario,
    required this.unidad,
    required this.sector,
  });

  @override
  Widget build(BuildContext context) {
    final areaSector = '$unidad-$sector';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar oficina'),
      ),
      body: FutureBuilder<List<String>>(
        future: DatabaseHelper.instance.obtenerOficinas(
          unidad,
          sector,
          tipoInventario,
        ),
        builder: (context, snapshot) {
          // 🔄 Cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final oficinas = snapshot.data ?? [];

          // ⚠️ Sin oficinas
          if (oficinas.isEmpty) {
            return const Center(
              child: Text('No hay oficinas registradas'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: oficinas.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final oficina = oficinas[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.meeting_room),
                  title: Text(
                    'Oficina $oficina',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('$areaSector-$oficina'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    // 🟢 ACÁ recién se crea la revisión
                    final revisionId =
                        await DatabaseHelper.instance.crearRevision(areaSector);

                    if (!context.mounted) return;

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ScannerScreen(
                          modoRevision: true,
                          ubicacionSeleccionada: '$areaSector-$oficina',
                          revisionId: revisionId,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
