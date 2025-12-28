import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/activo.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class ResumenRevisionScreen extends StatefulWidget {
  final int revisionId;
  final String areaSector;

  const ResumenRevisionScreen({
    super.key,
    required this.revisionId,
    required this.areaSector,
  });

  @override
  State<ResumenRevisionScreen> createState() => _ResumenRevisionScreenState();
}

class _ResumenRevisionScreenState extends State<ResumenRevisionScreen> {
  int esperados = 0;
  int escaneados = 0;
  int ok = 0;
  int noCorresponde = 0;
  List<Activo> faltantes = [];

  @override
  void initState() {
    super.initState();
    _cargarResumen();
  }

  Future<void> _exportarCSV() async {
    final db = DatabaseHelper.instance;
    final data = await db.obtenerDatosExportacion(widget.revisionId);
    
    if (!mounted) return;
    
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay datos para exportar')),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln(
        'Revision,AreaSector,Codigo,Descripcion,Ubicacion,Resultado,Fecha');

    for (final row in data) {
      final fecha = DateTime.fromMillisecondsSinceEpoch(row['fecha'])
          .toLocal()
          .toString()
          .substring(0, 19);

      buffer.writeln(
          '${row['revision']},${row['area_sector']},${row['codigo']},'
          '"${row['descripcion']}",${row['ubicacion']},'
          '${row['resultado']},$fecha');
    }

    final directory = await getApplicationDocumentsDirectory();
    final filePath =
        '${directory.path}/revision_${widget.revisionId}.csv';

    final file = File(filePath);
    await file.writeAsString(buffer.toString());

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('CSV exportado en:\n$filePath')),
    );
  }

  Future<void> _cargarResumen() async {
    final db = DatabaseHelper.instance;

    esperados = await db.contarActivosEsperados(widget.areaSector);

    final resumen = await db.obtenerResumenRevision(widget.revisionId);
    escaneados = resumen['total']!;
    ok = resumen['ok']!;
    noCorresponde = resumen['no_corresponde']!;

    final faltantesData =
        await db.obtenerFaltantes(widget.revisionId, widget.areaSector);

    faltantes = faltantesData.map((e) => Activo.fromMap(e)).toList();

    if (!mounted) return;
    setState(() {});
  }

  Future<void> _finalizarRevision() async {
    await DatabaseHelper.instance
        .finalizarRevisionCompleta(widget.revisionId);

    if (!mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen de revisión'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _tile('Área / Sector', widget.areaSector),
            _tile('Activos esperados', '$esperados'),
            _tile('Escaneados', '$escaneados'),
            _tile('Correctos', '$ok', color: Colors.green),
            _tile('No corresponden', '$noCorresponde', color: Colors.red),
            _tile('Faltantes', '${faltantes.length}',
                color: Colors.orange),

            const SizedBox(height: 20),
            const Text(
              'Activos faltantes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            ...faltantes.map(
              (a) => ListTile(
                leading: const Icon(Icons.warning, color: Colors.orange),
                title: Text(a.descripcion),
                subtitle: Text(a.codigo),
              ),
            ),

            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Finalizar revisión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _finalizarRevision,
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Exportar CSV'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _exportarCSV,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(String label, String value, {Color? color}) {
    return ListTile(
      title: Text(label),
      trailing: Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
