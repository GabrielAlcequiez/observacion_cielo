import 'dart:async';

import 'package:flutter/material.dart';

import '../data/observacion_repository.dart';
import '../models/catalogos.dart';
import '../utils/formato.dart';

/// Barra de filtros del listado: categoría, rango de fechas y lugar.
class FiltrosBar extends StatefulWidget {
  const FiltrosBar({super.key, required this.filtro, required this.onChanged});

  final FiltroObservaciones filtro;
  final ValueChanged<FiltroObservaciones> onChanged;

  @override
  State<FiltrosBar> createState() => _FiltrosBarState();
}

class _FiltrosBarState extends State<FiltrosBar> {
  final _lugarCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _lugarCtrl.dispose();
    super.dispose();
  }

  void _cambiarLugar(String texto) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      widget.onChanged(widget.filtro.copyWith(lugar: texto));
    });
  }

  Future<void> _elegirFechas() async {
    final ahora = DateTime.now();
    final f = widget.filtro;
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(ahora.year, ahora.month, ahora.day),
      initialDateRange: (f.desde != null && f.hasta != null)
          ? DateTimeRange(start: f.desde!, end: f.hasta!)
          : null,
      helpText: 'Filtrar por fecha',
      saveText: 'Aplicar',
    );
    if (rango != null) {
      widget.onChanged(widget.filtro.copyWith(desde: rango.start, hasta: rango.end));
    }
  }

  void _limpiar() {
    _lugarCtrl.clear();
    widget.onChanged(const FiltroObservaciones());
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.filtro;
    final hayFechas = f.desde != null && f.hasta != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Todas'),
                  selected: f.categoria == null,
                  onSelected: (_) =>
                      widget.onChanged(f.copyWith(quitarCategoria: true)),
                ),
              ),
              for (final cat in Catalogos.categorias)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(cat.icono, size: 18),
                    label: Text(cat.etiqueta),
                    selected: f.categoria == cat.etiqueta,
                    onSelected: (sel) => widget.onChanged(
                      sel
                          ? f.copyWith(categoria: cat.etiqueta)
                          : f.copyWith(quitarCategoria: true),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: _elegirFechas,
                icon: const Icon(Icons.date_range, size: 20),
                label: Text(
                  hayFechas ? Formato.rango(f.desde!, f.hasta!) : 'Fechas',
                ),
              ),
              if (hayFechas)
                IconButton(
                  tooltip: 'Quitar fechas',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () =>
                      widget.onChanged(f.copyWith(quitarFechas: true)),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _lugarCtrl,
                  onChanged: _cambiarLugar,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Lugar',
                    isDense: true,
                    prefixIcon: Icon(Icons.place_outlined, size: 20),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (f.activo)
                IconButton(
                  tooltip: 'Limpiar filtros',
                  icon: const Icon(Icons.filter_alt_off),
                  onPressed: _limpiar,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
