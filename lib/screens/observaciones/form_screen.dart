import 'package:flutter/material.dart';

import '../../data/cambios.dart';
import '../../data/observacion_repository.dart';
import '../../models/catalogos.dart';
import '../../models/observacion.dart';
import '../../services/location_service.dart';
import '../../services/media_service.dart';
import '../../utils/formato.dart';
import '../../widgets/chip_selector.dart';
import '../../widgets/foto_picker.dart';
import '../../widgets/nota_de_voz.dart';

/// Crear o editar una observación. Devuelve `true` al guardar.
class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.observacion});

  /// Si es `null` se crea una nueva; si no, se edita.
  final Observacion? observacion;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _duracionCtrl = TextEditingController();
  final _lugarCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  late DateTime _fechaHora;
  String? _categoria;
  String _condiciones = Catalogos.condiciones.first.etiqueta;
  bool _duracionEnMinutos = false;

  double? _lat;
  double? _lng;
  double? _precision;
  bool _buscandoGps = false;
  String? _errorGps;

  String? _fotoPath;
  String? _audioPath;

  /// Archivos creados en esta sesión: se borran si se descarta el formulario.
  final Set<String> _archivosNuevos = {};

  bool _modificado = false;
  bool _guardando = false;
  bool _errorCategoria = false;

  bool get _esEdicion => widget.observacion != null;

  @override
  void initState() {
    super.initState();
    final o = widget.observacion;
    if (o == null) {
      final ahora = DateTime.now();
      _fechaHora = DateTime(ahora.year, ahora.month, ahora.day, ahora.hour, ahora.minute);
      return;
    }
    _tituloCtrl.text = o.titulo;
    _fechaHora = o.fechaHora;
    _categoria = o.categoria;
    _condiciones = o.condicionesCielo;
    _lugarCtrl.text = o.ubicacionTexto ?? '';
    _descripcionCtrl.text = o.descripcion;
    _lat = o.lat;
    _lng = o.lng;
    _fotoPath = o.fotoPath;
    _audioPath = o.audioPath;
    final seg = o.duracionSeg;
    if (seg != null) {
      if (seg >= 60 && seg % 60 == 0) {
        _duracionEnMinutos = true;
        _duracionCtrl.text = '${seg ~/ 60}';
      } else {
        _duracionCtrl.text = '$seg';
      }
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _duracionCtrl.dispose();
    _lugarCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  void _cambio(VoidCallback fn) => setState(() {
    fn();
    _modificado = true;
  });

  // ---------------------------------------------------------------- fecha

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _fechaHora,
      firstDate: DateTime(2000),
      lastDate: DateTime(hoy.year, hoy.month, hoy.day),
      helpText: 'Fecha de la observación',
    );
    if (d != null) {
      _cambio(() {
        _fechaHora = DateTime(d.year, d.month, d.day, _fechaHora.hour, _fechaHora.minute);
      });
    }
  }

  Future<void> _elegirHora() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fechaHora),
      helpText: 'Hora de la observación',
    );
    if (t != null) {
      _cambio(() {
        _fechaHora = DateTime(
          _fechaHora.year,
          _fechaHora.month,
          _fechaHora.day,
          t.hour,
          t.minute,
        );
      });
    }
  }

  // ------------------------------------------------------------------ GPS

  Future<void> _usarGps() async {
    setState(() {
      _buscandoGps = true;
      _errorGps = null;
    });
    final r = await LocationService.instance.obtener();
    if (!mounted) return;
    setState(() {
      _buscandoGps = false;
      if (r.exito) {
        _lat = r.lat;
        _lng = r.lng;
        _precision = r.precisionM;
        _modificado = true;
      } else {
        _errorGps = r.error;
      }
    });
  }

  // ---------------------------------------------------------- descripción

  void _insertarDireccion(String direccion) {
    final texto = 'Hacia el ${direccion.toLowerCase()}. ';
    final sel = _descripcionCtrl.selection;
    final actual = _descripcionCtrl.text;
    final pos = sel.isValid ? sel.start : actual.length;
    final nuevo = actual.replaceRange(pos, pos, texto);
    _descripcionCtrl.value = TextEditingValue(
      text: nuevo,
      selection: TextSelection.collapsed(offset: pos + texto.length),
    );
    setState(() => _modificado = true);
  }

  // -------------------------------------------------------------- archivos

  void _fotoElegida(String ruta) {
    _archivosNuevos.add(ruta);
    final anterior = _fotoPath;
    _cambio(() => _fotoPath = ruta);
    _soltarNuevo(anterior);
  }

  void _quitarFoto() {
    final anterior = _fotoPath;
    _cambio(() => _fotoPath = null);
    _soltarNuevo(anterior);
  }

  void _audioGrabado(String ruta) {
    _archivosNuevos.add(ruta);
    _cambio(() => _audioPath = ruta);
  }

  void _quitarAudio() {
    final anterior = _audioPath;
    _cambio(() => _audioPath = null);
    _soltarNuevo(anterior);
  }

  /// Si [ruta] se creó en esta sesión y ya no se usa, se borra de inmediato.
  /// Los archivos originales de una edición solo se borran al guardar.
  void _soltarNuevo(String? ruta) {
    if (ruta != null && _archivosNuevos.remove(ruta)) {
      MediaService.instance.borrarArchivo(ruta);
    }
  }

  Future<void> _borrarNuevos() async {
    for (final r in _archivosNuevos) {
      await MediaService.instance.borrarArchivo(r);
    }
    _archivosNuevos.clear();
  }

  // --------------------------------------------------------------- guardar

  Future<void> _guardar() async {
    final valido = _formKey.currentState!.validate();
    setState(() => _errorCategoria = _categoria == null);
    if (_fechaHora.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La fecha y hora no pueden ser futuras.')),
      );
      return;
    }
    if (!valido || _categoria == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revisa los campos marcados.')),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      final original = widget.observacion;
      final numero = int.tryParse(_duracionCtrl.text.trim());
      final duracion = numero == null ? null : (_duracionEnMinutos ? numero * 60 : numero);
      final lugar = _lugarCtrl.text.trim();

      final o = Observacion(
        id: original?.id,
        titulo: _tituloCtrl.text.trim(),
        fechaHora: _fechaHora,
        lat: _lat,
        lng: _lng,
        ubicacionTexto: lugar.isEmpty ? null : lugar,
        duracionSeg: duracion,
        categoria: _categoria!,
        condicionesCielo: _condiciones,
        descripcion: _descripcionCtrl.text.trim(),
        fotoPath: _fotoPath,
        audioPath: _audioPath,
        creadoEn: original?.creadoEn ?? DateTime.now(),
      );

      final repo = ObservacionRepository.instance;
      if (original == null) {
        await repo.insertar(o);
      } else {
        await repo.actualizar(o);
        // Archivos originales que ya no se usan.
        if (original.fotoPath != null && original.fotoPath != _fotoPath) {
          await MediaService.instance.borrarArchivo(original.fotoPath);
        }
        if (original.audioPath != null && original.audioPath != _audioPath) {
          await MediaService.instance.borrarArchivo(original.audioPath);
        }
      }

      _archivosNuevos.clear(); // Ya quedaron referenciados en la BD.
      notificarCambioDatos();
      if (!mounted) return;
      _modificado = false;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Inténtalo de nuevo.')),
      );
    }
  }

  Future<void> _confirmarSalida() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Descartar cambios?'),
        content: const Text('Tienes cambios sin guardar. Se perderán.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir editando'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (salir == true) {
      await _borrarNuevos();
      if (!mounted) return;
      setState(() => _modificado = false);
      Navigator.of(context).pop();
    }
  }

  // ----------------------------------------------------------------- build

  Widget _seccion(String titulo, IconData icono, Widget hijo) {
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 20, color: c.primary),
              const SizedBox(width: 8),
              Text(
                titulo,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: c.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          hijo,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_modificado || _guardando,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmarSalida();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_esEdicion ? 'Editar observación' : 'Nueva observación'),
        ),
        body: Form(
          key: _formKey,
          onChanged: () {
            // setState: PopScope necesita reconstruirse para saber que hay cambios.
            if (!_modificado) setState(() => _modificado = true);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _seccion(
                'Qué viste',
                Icons.auto_awesome,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _tituloCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'Título *',
                        hintText: 'Ej.: Halo solar',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Escribe un título'
                          : null,
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final s in Catalogos.titulosSugeridos)
                          ActionChip(
                            label: Text(s),
                            onPressed: () => _cambio(() => _tituloCtrl.text = s),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              _seccion(
                'Cuándo',
                Icons.schedule,
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _elegirFecha,
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text(Formato.fecha(_fechaHora)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _elegirHora,
                        icon: const Icon(Icons.access_time, size: 18),
                        label: Text(Formato.hora(_fechaHora)),
                      ),
                    ),
                  ],
                ),
              ),
              _seccion(
                'Tipo *',
                Icons.category_outlined,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ChipSelector(
                      opciones: Catalogos.categorias,
                      valor: _categoria,
                      onChanged: (v) => _cambio(() {
                        _categoria = v;
                        _errorCategoria = false;
                      }),
                    ),
                    if (_errorCategoria)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Elige un tipo',
                          style: t.bodySmall?.copyWith(color: c.error),
                        ),
                      ),
                  ],
                ),
              ),
              _seccion(
                'Condiciones del cielo',
                Icons.wb_cloudy_outlined,
                ChipSelector(
                  opciones: Catalogos.condiciones,
                  valor: _condiciones,
                  onChanged: (v) => _cambio(() => _condiciones = v),
                ),
              ),
              _seccion(
                'Duración (opcional)',
                Icons.timer_outlined,
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _duracionCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 5,
                        decoration: const InputDecoration(
                          labelText: 'Cuánto duró',
                          counterText: '',
                        ),
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return null;
                          final n = int.tryParse(s);
                          return (n == null || n <= 0) ? 'Número mayor a 0' : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: false, label: Text('seg')),
                        ButtonSegment(value: true, label: Text('min')),
                      ],
                      selected: {_duracionEnMinutos},
                      onSelectionChanged: (s) =>
                          _cambio(() => _duracionEnMinutos = s.first),
                    ),
                  ],
                ),
              ),
              _seccion(
                'Ubicación',
                Icons.place_outlined,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_lat != null && _lng != null)
                      Card(
                        child: ListTile(
                          leading: Icon(Icons.gps_fixed, color: c.primary),
                          title: Text(Formato.coordenadas(_lat!, _lng!)),
                          subtitle: _precision == null
                              ? null
                              : Text('Precisión ≈ ${_precision!.round()} m'),
                          trailing: IconButton(
                            tooltip: 'Quitar GPS',
                            icon: const Icon(Icons.close),
                            onPressed: () => _cambio(() {
                              _lat = null;
                              _lng = null;
                              _precision = null;
                            }),
                          ),
                        ),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: _buscandoGps ? null : _usarGps,
                        icon: _buscandoGps
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.my_location),
                        label: Text(_buscandoGps ? 'Buscando señal…' : 'Usar mi ubicación GPS'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    if (_errorGps != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _errorGps!,
                          style: t.bodySmall?.copyWith(color: c.error),
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _lugarCtrl,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 120,
                      decoration: const InputDecoration(
                        labelText: 'Lugar (sector, municipio, provincia)',
                        hintText: 'Ej.: Los Alcarrizos, Santo Domingo Oeste',
                        prefixIcon: Icon(Icons.edit_location_alt_outlined),
                      ),
                    ),
                  ],
                ),
              ),
              _seccion(
                'Descripción',
                Icons.notes,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _descripcionCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        hintText: 'Qué se vio, hacia dónde y a qué altura aproximada…',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final d in Catalogos.direcciones)
                          ActionChip(
                            avatar: const Icon(Icons.explore_outlined, size: 18),
                            label: Text(d),
                            onPressed: () => _insertarDireccion(d),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              _seccion(
                'Foto (opcional)',
                Icons.photo_camera_outlined,
                FotoPicker(
                  ruta: _fotoPath,
                  onElegida: _fotoElegida,
                  onQuitar: _quitarFoto,
                ),
              ),
              _seccion(
                'Nota de voz (opcional)',
                Icons.mic_none,
                NotaDeVoz(
                  ruta: _audioPath,
                  onGrabada: _audioGrabado,
                  onQuitar: _quitarAudio,
                ),
              ),
              const SizedBox(height: 4),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_esEdicion ? 'Guardar cambios' : 'Guardar observación'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
