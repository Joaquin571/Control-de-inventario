class Activo {
  final String codigo;
  final String tipo;
  final String categoria;
  final String descripcion;
  final String ubicacion;
  final String estado;

  Activo({
    required this.codigo,
    required this.tipo,
    required this.categoria,
    required this.descripcion,
    required this.ubicacion,
    required this.estado,
  });

  factory Activo.fromMap(Map<String, dynamic> map) {
    return Activo(
      codigo: map['codigo'],
      tipo: map['tipo'],
      categoria: map['categoria'],
      descripcion: map['descripcion'],
      ubicacion: map['ubicacion'],
      estado: map['estado'],
    );
  }
}
