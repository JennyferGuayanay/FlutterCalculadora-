import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'estado_calculo.dart';
import 'estilo_aurea.dart';
import 'motor_calculo.dart';

const _textoVisor = marfil;
const _textoVisorSuave = Color(0xFFF9D8D5);
const _duracion = Duration(milliseconds: 180);

enum _TipoTecla { numero, lateral, operacion, igual, cientifica }

typedef _DatosTecla = ({
  String texto,
  String? entrada,
  String? etiqueta,
  _TipoTecla tipo,
  int ancho,
});

_DatosTecla _dato(
  String texto, {
  String? entrada,
  String? etiqueta,
  _TipoTecla tipo = _TipoTecla.numero,
  int ancho = 1,
}) => (
  texto: texto,
  entrada: entrada,
  etiqueta: etiqueta,
  tipo: tipo,
  ancho: ancho,
);

final _tecladoBasico = [
  [
    _dato('AC', etiqueta: 'Limpiar todo', tipo: _TipoTecla.lateral),
    _dato('(', etiqueta: 'Abrir paréntesis', tipo: _TipoTecla.lateral),
    _dato(')', etiqueta: 'Cerrar paréntesis', tipo: _TipoTecla.lateral),
    _dato('⌫', entrada: 'borrar', etiqueta: 'Borrar', tipo: _TipoTecla.lateral),
    _dato('÷', etiqueta: 'Dividir', tipo: _TipoTecla.operacion),
  ],
  [
    _dato(
      '√',
      entrada: '√(',
      etiqueta: 'Raíz cuadrada',
      tipo: _TipoTecla.lateral,
    ),
    _dato('7'),
    _dato('8'),
    _dato('9'),
    _dato('×', etiqueta: 'Multiplicar', tipo: _TipoTecla.operacion),
  ],
  [
    _dato('xʸ', entrada: '^', etiqueta: 'Potencia', tipo: _TipoTecla.lateral),
    _dato('4'),
    _dato('5'),
    _dato('6'),
    _dato('−', etiqueta: 'Restar', tipo: _TipoTecla.operacion),
  ],
  [
    _dato(
      '%',
      etiqueta: 'Porcentaje · divide por 100',
      tipo: _TipoTecla.lateral,
    ),
    _dato('1'),
    _dato('2'),
    _dato('3'),
    _dato('+', etiqueta: 'Sumar', tipo: _TipoTecla.operacion),
  ],
  [
    _dato('±', etiqueta: 'Cambiar signo', tipo: _TipoTecla.lateral),
    _dato('0', ancho: 2),
    _dato('.', etiqueta: 'Punto decimal'),
    _dato('=', etiqueta: 'Igual', tipo: _TipoTecla.igual),
  ],
];

final _tecladoCientifico = [
  [
    _datoCientifico('sen', entrada: 'sen(', etiqueta: 'Seno'),
    _datoCientifico('cos', entrada: 'cos(', etiqueta: 'Coseno'),
    _datoCientifico('tan', entrada: 'tan(', etiqueta: 'Tangente'),
    _datoCientifico('log', entrada: 'log(', etiqueta: 'Logaritmo en base 10'),
    _datoCientifico('ln', entrada: 'ln(', etiqueta: 'Logaritmo natural'),
  ],
  [
    _datoCientifico('π', etiqueta: 'Pi'),
    _datoCientifico('e', etiqueta: 'Número de Euler'),
    _datoCientifico('|x|', entrada: 'abs(', etiqueta: 'Valor absoluto'),
    _datoCientifico('eˣ', entrada: 'exp(', etiqueta: 'Exponencial natural'),
    _datoCientifico('10ˣ', entrada: '10^(', etiqueta: 'Potencia de diez'),
  ],
];

_DatosTecla _datoCientifico(
  String texto, {
  String? entrada,
  required String etiqueta,
}) => _dato(
  texto,
  entrada: entrada,
  etiqueta: etiqueta,
  tipo: _TipoTecla.cientifica,
);

class PantallaCalculadora extends StatefulWidget {
  const PantallaCalculadora({super.key, required this.alCambiarTema});

  final ValueChanged<bool> alCambiarTema;

  @override
  State<PantallaCalculadora> createState() => _EstadoPantalla();
}

class _EstadoPantalla extends State<PantallaCalculadora> {
  final _calculo = EstadoCalculo();
  bool _cientifica = false;
  int _destellos = 0;

  void _pulsar(String tecla) {
    if (tecla == '=') {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    setState(() {
      final teniaResultado = _calculo.resultado != null;
      _calculo.pulsar(tecla);
      if (tecla == '=' && !teniaResultado && _calculo.resultado != null) {
        _destellos++;
      }
    });
  }

  Future<void> _copiar() async {
    final texto = _calculo.resultado ?? _calculo.vistaPrevia;
    if (texto == null || _calculo.error != null) return;

    HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: texto));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Resultado copiado'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  Future<void> _abrirHistorial() async {
    HapticFeedback.selectionClick();
    final entrada = await showModalBottomSheet<EntradaHistorial>(
      context: context,
      showDragHandle: true,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (contexto) => _VistaHistorial(entradas: _calculo.historial),
    );
    if (entrada == null || !mounted) return;
    HapticFeedback.selectionClick();
    setState(() => _calculo.reutilizar(entrada));
  }

  @override
  Widget build(BuildContext contexto) {
    final paleta = PaletaAurea(Theme.of(contexto).brightness == Brightness.dark);

    return Scaffold(
      body: FondoAurea(
        paleta: paleta,
        contenido: SafeArea(
          child: LayoutBuilder(
            builder: (contexto, espacio) {
              final horizontal =
                  espacio.maxWidth >= 560 && espacio.maxHeight < 650;
              final altoTecla = horizontal
                  ? ((espacio.maxHeight - (_cientifica ? 165 : 52)) / 5).clamp(
                      48.0,
                      66.0,
                    )
                  : ((espacio.maxHeight - (_cientifica ? 484 : 385)) / 5).clamp(
                      48.0,
                      78.0,
                    );
              final encabezado = _encabezado(paleta);
              final visor = _Visor(
                calculo: _calculo,
                destellos: _destellos,
                alCopiar: _copiar,
                compacto: horizontal || espacio.maxHeight < 680,
              );
              final controles = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!horizontal) ...[
                    _barraModo(paleta),
                    const SizedBox(height: 10),
                  ],
                  AnimatedSize(
                    alignment: Alignment.topCenter,
                    duration: MediaQuery.disableAnimationsOf(contexto)
                        ? Duration.zero
                        : _duracion,
                    curve: Curves.easeInOutCubic,
                    child: !_cientifica
                        ? const SizedBox(width: double.infinity)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _teclado(_tecladoCientifico, 48, paleta),
                              const SizedBox(height: 10),
                            ],
                          ),
                  ),
                  _teclado(_tecladoBasico, altoTecla, paleta),
                ],
              );
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: espacio.maxWidth < 360 ? 12 : 22,
                    vertical: horizontal ? 12 : 14,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: horizontal ? 1040 : 505,
                    ),
                    child: horizontal
                        ? Row(
                            spacing: 22,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    encabezado,
                                    const SizedBox(height: 12),
                                    visor,
                                    const SizedBox(height: 12),
                                    _barraModo(paleta),
                                  ],
                                ),
                              ),
                              Expanded(flex: 2, child: controles),
                            ],
                          )
                        : Column(
                            spacing: espacio.maxHeight < 680 ? 10 : 17,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [encabezado, visor, controles],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _encabezado(PaletaAurea paleta) {
    return Row(
      spacing: 8,
      children: [
        const ExcludeSemantics(child: EmblemaLoto()),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Áurea',
              style: TextStyle(
                color: paleta.texto,
                fontFamily: tipografiaAurea,
                fontSize: 39,
                fontStyle: FontStyle.italic,
                letterSpacing: -1.7,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        _accionCabecera(
          paleta,
          icono: Icons.history_rounded,
          etiqueta: 'Historial',
          accion: _abrirHistorial,
        ),
        _accionCabecera(
          paleta,
          icono: paleta.oscuro
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
          etiqueta: paleta.oscuro ? 'Modo claro' : 'Modo oscuro',
          accion: () {
            HapticFeedback.selectionClick();
            widget.alCambiarTema(!paleta.oscuro);
          },
        ),
      ],
    );
  }

  Widget _accionCabecera(
    PaletaAurea paleta, {
    required IconData icono,
    required String etiqueta,
    required VoidCallback accion,
  }) => IconButton(
    tooltip: etiqueta,
    onPressed: accion,
    style: IconButton.styleFrom(
      backgroundColor: paleta.boton,
      foregroundColor: paleta.oscuro ? doradoLuminoso : vinoRosado,
      side: BorderSide(color: paleta.borde),
      shape: const CircleBorder(),
    ),
    icon: Icon(icono, size: 21),
  );

  Widget _barraModo(PaletaAurea paleta) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: paleta.fondoModo,
              border: Border.all(color: paleta.borde),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedAlign(
                    alignment: _cientifica ? Alignment.centerRight : Alignment.centerLeft,
                    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : _duracion,
                    curve: Curves.easeInOutCubic,
                    child: FractionallySizedBox(
                      widthFactor: 0.5,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: degradadoDorado,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: doradoLuminoso),
                          boxShadow: const [
                            BoxShadow(color: Color(0x26623133), blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(child: _opcionModo('Básica', Icons.calculate_outlined, false, paleta)),
                    Expanded(child: _opcionModo('Científica', Icons.science_outlined, true, paleta)),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_cientifica)
          TextButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(_calculo.cambiarUnidad);
            },
            style: TextButton.styleFrom(
              backgroundColor: doradoLuminoso,
              foregroundColor: tintaAurea,
              minimumSize: const Size(53, 46),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: Text(
              _calculo.unidad == UnidadAngular.grados ? 'DEG' : 'RAD',
              semanticsLabel: _calculo.unidad == UnidadAngular.grados
                  ? 'Grados, cambiar a radianes'
                  : 'Radianes, cambiar a grados',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ),
      ],
    );
  }

  Widget _opcionModo(String texto, IconData icono, bool cientifica, PaletaAurea paleta) {
    final activa = _cientifica == cientifica;
    return Semantics(
      selected: activa,
      child: TextButton(
        onPressed: () {
          if (activa) return;
          HapticFeedback.selectionClick();
          setState(() => _cientifica = cientifica);
        },
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          foregroundColor: activa ? tintaAurea : paleta.secundario,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 5,
            children: [Icon(icono, size: 17), Text(texto)],
          ),
        ),
      ),
    );
  }

  Widget _teclado(List<List<_DatosTecla>> filas, double alto, PaletaAurea paleta) {
    return Column(
      spacing: 7,
      children: [
        for (final fila in filas)
          SizedBox(
            height: alto,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var indice = 0; indice < fila.length; indice++)
                  Expanded(
                    flex: fila[indice].ancho,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: indice == 0 ? 0 : 3.5,
                        right: indice == fila.length - 1 ? 0 : 3.5,
                      ),
                      child: _Tecla(
                        datos: fila[indice],
                        paleta: paleta,
                        alPulsar: _pulsar,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Visor extends StatelessWidget {
  const _Visor({
    required this.calculo,
    required this.destellos,
    required this.alCopiar,
    required this.compacto,
  });

  final EstadoCalculo calculo;
  final int destellos;
  final VoidCallback alCopiar;
  final bool compacto;

  @override
  Widget build(BuildContext contexto) {
    final error = calculo.error;
    final resultado = calculo.resultado;
    final previo = calculo.vistaPrevia;
    final expresion = calculo.expresionVisible;
    final valor =
        error ?? resultado ?? previo ?? (expresion.isEmpty ? '0' : '—');
    final duracion = MediaQuery.disableAnimationsOf(contexto)
        ? Duration.zero
        : _duracion;

    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: const BoxDecoration(
        borderRadius: radioTarjeta,
        gradient: degradadoDorado,
        boxShadow: [
          BoxShadow(color: Color(0x4075394A), blurRadius: 21, offset: Offset(0, 8)),
          BoxShadow(color: Color(0x66FFD88A), blurRadius: 9),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(26.5)),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [Color(0xFF481E2C), vinoRosado, Color(0xFFA85367)],
              stops: [0, 0.69, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: RepaintBoundary(child: CustomPaint(painter: OrnamentoVisor())),
              ),
              if (destellos > 0)
                Positioned.fill(
                  child: DestelloResultado(key: ValueKey(destellos)),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(19, 8, 14, compacto ? 12 : 19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'EXPRESIÓN',
                            style: TextStyle(
                              color: _textoVisorSuave,
                              fontSize: 11,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copiar resultado',
                          onPressed:
                              error == null &&
                                  (resultado != null || previo != null)
                              ? alCopiar
                              : null,
                          style: IconButton.styleFrom(
                            foregroundColor: doradoLuminoso,
                            disabledForegroundColor: const Color(0xFFDEABB1),
                            backgroundColor: const Color(0x24FFD88A),
                            side: const BorderSide(color: Color(0x50FFD88A)),
                          ),
                          icon: const Icon(
                            Icons.content_copy_rounded,
                            size: 17,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 30,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            expresion.isEmpty ? '—' : expresion,
                            key: const ValueKey('expresion'),
                            maxLines: 1,
                            style: const TextStyle(
                              color: _textoVisorSuave,
                              fontSize: 20,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: Color(0x6AFFD88A)),
                    const SizedBox(height: 9),
                    Text(
                      error != null
                          ? 'REVISAR OPERACIÓN'
                          : resultado != null
                          ? 'RESULTADO'
                          : 'VISTA PREVIA',
                      style: TextStyle(
                        color: error != null ? const Color(0xFFFFDBD1) : doradoLuminoso,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(
                      height: compacto ? 58 : 72,
                      child: Semantics(
                        label: valor,
                        liveRegion: resultado != null || error != null,
                        excludeSemantics: true,
                        child: AnimatedSwitcher(
                          duration: duracion,
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeIn,
                          layoutBuilder: (actual, anteriores) => Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.centerRight,
                            children: [...anteriores, ?actual],
                          ),
                          transitionBuilder: (hijo, animacion) =>
                              FadeTransition(
                                opacity: animacion,
                                child: SlideTransition(
                                  position: Tween(
                                    begin: const Offset(0, 0.12),
                                    end: Offset.zero,
                                  ).animate(animacion),
                                  child: hijo,
                                ),
                              ),
                          child: Align(
                            key: ValueKey((
                              valor,
                              resultado != null,
                              error != null,
                            )),
                            alignment: Alignment.centerRight,
                            child: error != null
                                ? Text(
                                    valor,
                                    key: const ValueKey('resultado'),
                                    textAlign: TextAlign.right,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFFFFD7C6),
                                      fontSize: 19,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : FittedBox(
                                    alignment: Alignment.centerRight,
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      valor,
                                      key: const ValueKey('resultado'),
                                      style: TextStyle(
                                        color: _textoVisor,
                                        shadows: const [
                                          Shadow(color: Color(0x66341B26), blurRadius: 6, offset: Offset(0, 2)),
                                        ],
                                        fontSize: compacto ? 49 : 61,
                                        letterSpacing: -2.2,
                                        height: 1,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tecla extends StatefulWidget {
  const _Tecla({
    required this.datos,
    required this.paleta,
    required this.alPulsar,
  });

  final _DatosTecla datos;
  final PaletaAurea paleta;
  final ValueChanged<String> alPulsar;

  @override
  State<_Tecla> createState() => _EstadoTecla();
}

class _EstadoTecla extends State<_Tecla> {
  final _estados = WidgetStatesController();

  @override
  void dispose() {
    _estados.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    final datos = widget.datos;
    final paleta = widget.paleta;
    final (colores, tinta, borde, base, tamano) = switch (datos.tipo) {
      _TipoTecla.numero => (
        paleta.oscuro
            ? const [Color(0xFF654150), Color(0xFF492935)]
            : const [Color(0xFFFFFCF6), marfil, Color(0xFFF4DFC9)],
        paleta.texto, paleta.oscuro ? const Color(0xFFA67478) : const Color(0xFFD4AA89),
        paleta.oscuro ? const Color(0xFF26121C) : const Color(0xFFC38F76), 26.0,
      ),
      _TipoTecla.lateral => (
        paleta.oscuro
            ? const [Color(0xFF713C51), Color(0xFF512437)]
            : const [Color(0xFFFFF0EA), rosaPastel, Color(0xFFF0B8BA)],
        paleta.texto, paleta.oscuro ? const Color(0xFFA97178) : const Color(0xFFD09992),
        paleta.oscuro ? const Color(0xFF311420) : const Color(0xFFC08785), 20.0,
      ),
      _TipoTecla.operacion => (
        const [Color(0xFFFFEAB8), Color(0xFFF8D38C), Color(0xFFE4B363)],
        tintaAurea, const Color(0xFFBF8736), const Color(0xFFAA7135), 28.0,
      ),
      _TipoTecla.igual => (
        const [Color(0xFFFFF3D0), doradoLuminoso, doradoMetalico, Color(0xFFFFDD91), Color(0xFFD7A654)],
        tintaAurea, const Color(0xFFB37A2F), const Color(0xFF925721), 33.0,
      ),
      _TipoTecla.cientifica => (
        paleta.oscuro
            ? const [Color(0xFF8C4760), Color(0xFF602C43)]
            : const [Color(0xFFF9D3D1), rosaEmpolvado, Color(0xFFDB8C99)],
        paleta.texto, paleta.oscuro ? const Color(0xFFBB8390) : const Color(0xFFBD7787),
        paleta.oscuro ? const Color(0xFF30131F) : const Color(0xFFAF6F7D), 16.0,
      ),
    };
    const radio = BorderRadius.all(Radius.circular(17));
    final igual = datos.tipo == _TipoTecla.igual;
    final boton = ElevatedButton(
      statesController: _estados,
      onPressed: () => widget.alPulsar(datos.entrada ?? datos.texto),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: tinta,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        enableFeedback: false,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        shape: const RoundedRectangleBorder(borderRadius: radio),
        textStyle: TextStyle(fontSize: tamano, fontWeight: FontWeight.w700),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: datos.entrada == 'borrar'
            ? Icon(Icons.backspace_outlined, size: 21, semanticLabel: datos.etiqueta)
            : Text(datos.texto, semanticsLabel: datos.etiqueta),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ValueListenableBuilder(
        valueListenable: _estados,
        child: boton,
        builder: (contexto, estados, hijo) {
          final presionada = estados.contains(WidgetState.pressed);
          final enfocada = estados.contains(WidgetState.focused);
          final duracion = MediaQuery.disableAnimationsOf(contexto)
              ? Duration.zero
              : Duration(milliseconds: presionada ? 85 : 155);
          return AnimatedSlide(
            offset: presionada ? const Offset(0, 0.04) : Offset.zero,
            duration: duracion,
            curve: Curves.easeOutCubic,
            child: AnimatedScale(
              scale: presionada ? 0.975 : 1,
              duration: duracion,
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: duracion,
                decoration: BoxDecoration(
                  borderRadius: radio,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colores,
                    stops: igual ? const [0, 0.26, 0.57, 0.78, 1] : null,
                  ),
                  border: Border.all(color: enfocada ? vinoRosado : borde, width: enfocada ? 2 : 1),
                  boxShadow: [
                    BoxShadow(color: base, offset: Offset(0, presionada ? 0 : igual ? 4 : 2.5)),
                    BoxShadow(
                      color: igual ? const Color(0x477B3F22) : const Color(0x28793F51),
                      blurRadius: presionada ? 2 : 7,
                      offset: Offset(0, presionada ? 1 : 4),
                    ),
                  ],
                ),
                child: hijo,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VistaHistorial extends StatelessWidget {
  const _VistaHistorial({required this.entradas});

  final List<EntradaHistorial> entradas;

  @override
  Widget build(BuildContext contexto) {
    final tema = Theme.of(contexto);
    final paleta = PaletaAurea(tema.brightness == Brightness.dark);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: paleta.ambiente),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(contexto).height * 0.54,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
            separatorBuilder: (contexto, indice) => const SizedBox(height: 10),
            itemCount: entradas.length + 1,
            itemBuilder: (contexto, indice) {
              if (indice == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        const ExcludeSemantics(child: EmblemaLoto(lado: 37)),
                        Expanded(
                          child: Text(
                            'Historial',
                            style: tema.textTheme.headlineMedium?.copyWith(
                              color: paleta.texto,
                              fontFamily: tipografiaAurea,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entradas.isEmpty
                          ? 'Las operaciones resueltas aparecerán aquí.'
                          : 'Toca un resultado para reutilizarlo.',
                      style: TextStyle(color: paleta.secundario),
                    ),
                    const SizedBox(height: 4),
                    Divider(color: paleta.borde),
                  ],
                );
              }

              final entrada = entradas[indice - 1];
              final usaAngulos = RegExp(r'(sen|cos|tan)\(').hasMatch(entrada.expresion);
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: paleta.boton,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: paleta.borde),
                  boxShadow: const [
                    BoxShadow(color: Color(0x29763848), blurRadius: 7, offset: Offset(0, 3)),
                  ],
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                  title: Text(
                    entrada.expresion,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: paleta.secundario),
                  ),
                  subtitle: Text(
                    entrada.resultado,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: paleta.texto,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 9,
                    children: [
                      if (usaAngulos)
                        Text(
                          entrada.unidad == UnidadAngular.grados ? 'DEG' : 'RAD',
                          style: TextStyle(color: paleta.secundario, fontSize: 11),
                        ),
                      Container(
                        width: 31,
                        height: 31,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: degradadoDorado,
                        ),
                        child: const Icon(Icons.north_west_rounded, color: tintaAurea, size: 17),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.pop(contexto, entrada),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
