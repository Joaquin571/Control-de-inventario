import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../database/database_helper.dart';
import '../models/activo.dart';
import 'resumen_revision_screen.dart';

class ScannerScreen extends StatefulWidget {
  final bool modoRevision;
  final String? ubicacionSeleccionada; // ej: U29-S03
  final int? revisionId;

  const ScannerScreen({
    super.key,
    required this.modoRevision,
    this.ubicacionSeleccionada,
    this.revisionId,
  });

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _procesando = false;

  int _total = 0;
  int _ok = 0;
  int _noCorresponde = 0;

  @override
  void initState() {
    super.initState();
    if (widget.modoRevision && widget.revisionId != null) {
      _cargarResumen();
    }
  }

  // ─────────────────────────
  // RESUMEN
  // ─────────────────────────
  Future<void> _cargarResumen() async {
    final resumen = await DatabaseHelper.instance.obtenerResumenRevision(
      widget.revisionId!,
    );

    if (!mounted) return;

    setState(() {
      _total = resumen['total']!;
      _ok = resumen['ok']!;
      _noCorresponde = resumen['no_corresponde']!;
    });
  }

 Future<void> _procesarCodigo(String codigo) async {
  if (_procesando) return;
  setState(() => _procesando = true);

  final data = await DatabaseHelper.instance.buscarActivo(codigo);

  if (!mounted) return;

  // ───────── CONSULTA RÁPIDA ─────────
  if (!widget.modoRevision) {
    if (data == null) {
      await _dialogoSimple(
        'Activo no registrado',
        'Código: $codigo',
        Colors.orange,
      );
    } else {
      final activo = Activo.fromMap(data);
      await showDialog(
        context: context,
        builder: (_) => _buildDialogConsulta(activo),
      );
    }

    _finProceso();
    return;
  }

  // ───────── INVENTARIO / REVISIÓN ─────────
  if (data == null) {
    // En inventario, si no existe, solo avisás
    await _dialogoSimple(
      'Activo no registrado',
      'Código: $codigo',
      Colors.orange,
    );
    _finProceso();
    return;
  }

  final activo = Activo.fromMap(data);

  final bool corresponde =
      activo.ubicacion.startsWith(widget.ubicacionSeleccionada!);

  await DatabaseHelper.instance.registrarDetalleRevision(
    revisionId: widget.revisionId!,
    activoCodigo: activo.codigo,
    resultado: corresponde ? 'OK' : 'NO_CORRESPONDE',
  );

  await _cargarResumen();

  // ❌ NO popup en inventario
  _finProceso();
}

  void _finProceso() {
    if (mounted) {
      setState(() => _procesando = false);
    }
  }

  // ─────────────────────────
  // INGRESO MANUAL
  // ─────────────────────────
  void _mostrarIngresoManual() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ingresar código'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Ej: MOB-SILLA-023',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final codigo = controller.text.trim();
              Navigator.pop(context);

              if (codigo.isNotEmpty) {
                _procesarCodigo(codigo);
              }
            },
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────
  // UI
  // ─────────────────────────
  Future<void> _dialogoSimple(String titulo, String texto, Color color) {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(titulo, style: TextStyle(color: color)),
        content: Text(texto),
      ),
    );
  }

  Widget _contadorRevision() {
    if (!widget.modoRevision) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.blueGrey.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _contadorItem('Escaneados', _total, Colors.blue),
          _contadorItem('OK', _ok, Colors.green),
          _contadorItem('No corresponde', _noCorresponde, Colors.red),
        ],
      ),
    );
  }

  Widget _contadorItem(String label, int valor, Color color) {
    return Column(
      children: [
        Text(
          '$valor',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label),
      ],
    );
  }

  Widget _buildDialogConsulta(Activo activo) {
    return AlertDialog(
      title: Text(activo.descripcion),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _info('Código', activo.codigo),
          _info('Tipo', activo.tipo),
          _info('Categoría', activo.categoria),
          _info('Ubicación', activo.ubicacion),
          _info('Estado', activo.estado),
        ],
      ),
    );
  }

  Widget _info(String label, String value, {Color? valueColor}) {
    return ListTile(
      dense: true,
      title: Text(label),
      subtitle: Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: valueColor,
        ),
      ),
    );
  }

  // ─────────────────────────
  // BUILD
  // ─────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.modoRevision ? 'Revisión por área' : 'Consultar activo',
        ),
        actions: widget.modoRevision
            ? [
                IconButton(
                  icon: const Icon(Icons.assignment_turned_in),
                  tooltip: 'Ver resumen',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResumenRevisionScreen(
                          revisionId: widget.revisionId!,
                          areaSector: widget.ubicacionSeleccionada!,
                        ),
                      ),
                    );
                  },
                ),
              ]
            : null,
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.keyboard),
        label: const Text('Ingresar código'),
        onPressed: _mostrarIngresoManual,
      ),

      body: Column(
        children: [
          _contadorRevision(),
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                if (_procesando) return;
                final code = capture.barcodes.first.rawValue;
                if (code != null) {
                  _procesarCodigo(code);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
