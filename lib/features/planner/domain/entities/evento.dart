/// Estado de cumplimiento de un evento.
enum EstadoEvento {
  pendiente('pendiente', 'Pendiente'),
  completado('completado', 'Completado');

  const EstadoEvento(this.dbValue, this.etiqueta);

  /// Valor almacenado en la columna `estado` de PostgreSQL.
  final String dbValue;

  /// Texto que se muestra en la interfaz.
  final String etiqueta;

  static EstadoEvento desdeDb(Object? value) {
    final texto = value?.toString().toLowerCase();
    return EstadoEvento.values.firstWhere(
      (estado) => estado.dbValue == texto,
      orElse: () => EstadoEvento.pendiente,
    );
  }
}

/// Prioridad con la que se organiza un evento.
enum PrioridadEvento {
  baja('baja', 'Baja'),
  media('media', 'Media'),
  alta('alta', 'Alta');

  const PrioridadEvento(this.dbValue, this.etiqueta);

  /// Valor almacenado en la columna `prioridad` de PostgreSQL.
  final String dbValue;

  /// Texto que se muestra en la interfaz.
  final String etiqueta;

  static PrioridadEvento desdeDb(Object? value) {
    final texto = value?.toString().toLowerCase();
    return PrioridadEvento.values.firstWhere(
      (prioridad) => prioridad.dbValue == texto,
      orElse: () => PrioridadEvento.media,
    );
  }
}

/// Evento de la agenda: objeto de negocio puro.
///
/// Refleja la tabla `eventos` del esquema SQL y no depende de Flutter,
/// de la red ni de la base de datos.
class Evento {
  const Evento({
    this.id,
    required this.usuarioId,
    this.categoriaId,
    required this.titulo,
    this.descripcion,
    this.ubicacion,
    required this.fechaInicio,
    required this.fechaFin,
    this.estado = EstadoEvento.pendiente,
    this.prioridad = PrioridadEvento.media,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final int usuarioId;
  final int? categoriaId;
  final String titulo;
  final String? descripcion;
  final String? ubicacion;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final EstadoEvento estado;
  final PrioridadEvento prioridad;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get tieneTituloValido => titulo.trim().isNotEmpty;

  bool get tieneFechasValidas => !fechaFin.isBefore(fechaInicio);
}
