import 'package:flutter/material.dart';

import '../models/catalogos.dart';

/// Selección única con chips grandes (más rápida que un desplegable).
class ChipSelector extends StatelessWidget {
  const ChipSelector({
    super.key,
    required this.opciones,
    required this.valor,
    required this.onChanged,
  });

  final List<Opcion> opciones;
  final String? valor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in opciones)
          ChoiceChip(
            avatar: Icon(o.icono, size: 18),
            label: Text(o.etiqueta),
            selected: valor == o.etiqueta,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onSelected: (_) => onChanged(o.etiqueta),
          ),
      ],
    );
  }
}
