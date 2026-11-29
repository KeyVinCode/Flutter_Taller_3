import '../../domain/entities/categoria.dart';

class CategoriaModel extends Categoria {
  const CategoriaModel({
    super.id,
    required super.usuarioId,
    required super.nombre,
    super.colorHex,
    super.createdAt,
  });

  factory CategoriaModel.fromJson(Map<String, dynamic> json) {
    final createdAtValue = json['created_at'];
    return CategoriaModel(
      id: _asInt(json['id']),
      usuarioId: _asInt(json['usuario_id']),
      nombre: json['nombre'] as String,
      colorHex: (json['color_hex'] as String).trim(),
      createdAt: createdAtValue == null
          ? null
          : DateTime.parse(createdAtValue as String),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.parse(value);
    throw const FormatException('Se esperaba un identificador entero.');
  }
}
