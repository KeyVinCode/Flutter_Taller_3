import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/evento.dart';

/// Chip que muestra el estado persistido del evento.
class EventStatusChip extends StatelessWidget {
  const EventStatusChip({super.key, required this.estado});

  final EstadoEvento estado;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final oscuro = scheme.brightness == Brightness.dark;
    final color = switch (estado) {
      EstadoEvento.pendiente =>
        oscuro ? AppColors.warningDark : AppColors.warning,
      EstadoEvento.completado =>
        oscuro ? AppColors.successDark : AppColors.success,
    };
    return _ChipEvento(
      etiqueta: estado.etiqueta,
      icono: estado == EstadoEvento.completado
          ? Icons.task_alt
          : Icons.schedule_outlined,
      color: color,
      semantica: 'Estado: ${estado.etiqueta}',
    );
  }
}

/// Chip que muestra la prioridad persistida del evento.
class EventPriorityChip extends StatelessWidget {
  const EventPriorityChip({super.key, required this.prioridad});

  final PrioridadEvento prioridad;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final oscuro = scheme.brightness == Brightness.dark;
    final color = switch (prioridad) {
      PrioridadEvento.alta => oscuro ? AppColors.dangerDark : AppColors.danger,
      PrioridadEvento.media =>
        oscuro ? AppColors.warningDark : AppColors.warning,
      PrioridadEvento.baja =>
        oscuro ? AppColors.successDark : AppColors.success,
    };
    return _ChipEvento(
      etiqueta: 'Prioridad ${prioridad.etiqueta}',
      icono: Icons.flag_outlined,
      color: color,
      semantica: 'Prioridad: ${prioridad.etiqueta}',
    );
  }
}

class _ChipEvento extends StatelessWidget {
  const _ChipEvento({
    required this.etiqueta,
    required this.icono,
    required this.color,
    required this.semantica,
  });

  final String etiqueta;
  final IconData icono;
  final Color color;
  final String semantica;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semantica,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              etiqueta,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
