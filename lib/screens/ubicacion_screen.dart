import 'package:flutter/material.dart';
import '../models/tipo_inventario.dart';
import 'oficina_screen.dart';

class UbicacionScreen extends StatefulWidget {
  final TipoInventario tipoInventario;

  const UbicacionScreen({
    super.key,
    required this.tipoInventario,
  });

  @override
  State<UbicacionScreen> createState() => _UbicacionScreenState();
}

class _UbicacionScreenState extends State<UbicacionScreen> {
  String _unidad = 'U29';
  String _sector = 'S03';

  final Map<String, String> sectores = {
    'S01': 'Alojamiento',
    'S02': 'Educación y visitas',
    'S03': 'Dirección',
  };

  void _continuar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OficinaScreen(
          tipoInventario: widget.tipoInventario,
          unidad: _unidad,
          sector: _sector,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar área'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Unidad',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _unidad,
              items: const [
                DropdownMenuItem(value: 'U27', child: Text('Unidad 27')),
                DropdownMenuItem(value: 'U28', child: Text('Unidad 28')),
                DropdownMenuItem(value: 'U29', child: Text('Unidad 29')),
                DropdownMenuItem(value: 'COM', child: Text('Áreas comunes')),
              ],
              onChanged: (v) => setState(() => _unidad = v!),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Sector',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _sector,
              items: sectores.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text('${e.key} - ${e.value}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _sector = v!),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),

            const Spacer(),

            ElevatedButton.icon(
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Continuar'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _continuar,
            ),
          ],
        ),
      ),
    );
  }
}
