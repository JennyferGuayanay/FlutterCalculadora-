import 'dart:math' as matematicas;

import 'package:flutter/material.dart';

const rosaPastel = Color(0xFFF8DAD8);
const rosaEmpolvado = Color(0xFFE8A4AA);
const rosaIntenso = Color(0xFFC76578);
const vinoRosado = Color(0xFF803344);
const doradoMetalico = Color(0xFFD4A54E);
const doradoLuminoso = Color(0xFFFFD88A);
const marfil = Color(0xFFFFF3E8);
const tintaAurea = Color(0xFF4A2028);

const radioTarjeta = BorderRadius.all(Radius.circular(28));
const tipografiaAurea = 'serif';

const degradadoDorado = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFFFFEDBA),
    doradoLuminoso,
    doradoMetalico,
    Color(0xFFFFE4AB),
  ],
  stops: [0.0, 0.30, 0.69, 1.0],
);

class PaletaAurea {
  const PaletaAurea(this.oscuro);

  final bool oscuro;

  Color get fondo => oscuro ? const Color(0xFF2B131D) : rosaPastel;
  Color get fondoSecundario =>
      oscuro ? const Color(0xFF401C2A) : const Color(0xFFF2BFBC);
  Color get luzFondo =>
      oscuro ? const Color(0xFF51233A) : const Color(0xFFFFEEE5);
  Color get fondoModo =>
      oscuro ? const Color(0xFF311823) : const Color(0xFFF7D4D0);
  Color get boton => oscuro ? const Color(0xFF52303D) : marfil;
  Color get borde => oscuro ? const Color(0xFF93685A) : const Color(0xFFC9986A);
  Color get texto => oscuro ? marfil : tintaAurea;
  Color get secundario =>
      oscuro ? const Color(0xFFE5B6B5) : const Color(0xFF763C4A);

  LinearGradient get ambiente => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [luzFondo, fondo, fondoSecundario, fondo],
    stops: const [0, 0.33, 0.78, 1],
  );
}

class FondoAurea extends StatefulWidget {
  const FondoAurea({super.key, required this.paleta, required this.contenido});

  final PaletaAurea paleta;
  final Widget contenido;

  @override
  State<FondoAurea> createState() => _EstadoFondoAurea();
}

class _EstadoFondoAurea extends State<FondoAurea>
    with SingleTickerProviderStateMixin {
  late final _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
    value: 1,
  );
  bool? _movimientoReducido;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducido = MediaQuery.disableAnimationsOf(context);
    if (_movimientoReducido != reducido) {
      _movimientoReducido = reducido;
      _animarLineas();
    }
  }

  @override
  void didUpdateWidget(covariant FondoAurea anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.paleta.oscuro != widget.paleta.oscuro) _animarLineas();
  }

  void _animarLineas() {
    if (_movimientoReducido == true) {
      _animacion.value = 1;
    } else {
      _animacion.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: widget.paleta.ambiente),
          child: CustomPaint(
            painter: _CurvasDoradas(
              progreso: _animacion,
              oscuro: widget.paleta.oscuro,
            ),
          ),
        ),
      ),
      widget.contenido,
    ],
  );
}

class _CurvasDoradas extends CustomPainter {
  _CurvasDoradas({required this.progreso, required this.oscuro})
    : super(repaint: progreso);

  final Animation<double> progreso;
  final bool oscuro;

  @override
  void paint(Canvas lienzo, Size tamano) {
    final ancho = tamano.width;
    final alto = tamano.height;
    final avance = Curves.easeOutCubic.transform(progreso.value);
    final deriva = (1 - avance) * 22;
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          doradoMetalico.withValues(alpha: oscuro ? 0.15 : 0.31),
          (oscuro ? doradoLuminoso : doradoMetalico).withValues(alpha: 0.58),
          doradoMetalico.withValues(alpha: 0.12),
        ],
      ).createShader(Offset.zero & tamano);

    for (var indice = 0; indice < 4; indice++) {
      final separacion = indice * 9.0 + deriva;
      final inferior = Path()
        ..moveTo(-20, alto * 0.61 + separacion)
        ..cubicTo(
          ancho * 0.24,
          alto * 0.59 + separacion,
          ancho * 0.10,
          alto * 0.90 + separacion,
          ancho + 15,
          alto * 0.93 + separacion,
        );
      final superior = Path()
        ..moveTo(ancho * 0.25 + separacion, -12)
        ..cubicTo(
          ancho * 0.52 + separacion,
          alto * 0.16,
          ancho * 0.77 + separacion,
          alto * 0.06,
          ancho + 18,
          alto * 0.22 + separacion,
        );
      lienzo.drawPath(inferior, linea);
      lienzo.drawPath(superior, linea);
    }

    final flor = (oscuro ? doradoLuminoso : rosaIntenso).withValues(
      alpha: 0.16,
    );
    dibujarLoto(
      lienzo,
      Offset(ancho - 33, alto * 0.29),
      74,
      flor,
      relleno: false,
    );
    dibujarLoto(lienzo, Offset(15, alto * 0.83), 66, flor, relleno: false);
  }

  @override
  bool shouldRepaint(covariant _CurvasDoradas anterior) =>
      anterior.oscuro != oscuro || anterior.progreso != progreso;
}

class EmblemaLoto extends StatelessWidget {
  const EmblemaLoto({super.key, this.lado = 44});

  final double lado;

  @override
  Widget build(BuildContext contexto) => SizedBox.square(
    dimension: lado,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [vinoRosado, tintaAurea],
        ),
        border: Border.fromBorderSide(BorderSide(color: doradoMetalico)),
        boxShadow: [
          BoxShadow(
            color: Color(0x337B4352),
            offset: Offset(0, 3),
            blurRadius: 7,
          ),
        ],
      ),
      child: const CustomPaint(painter: _LotoDorado()),
    ),
  );
}

class _LotoDorado extends CustomPainter {
  const _LotoDorado();

  @override
  void paint(Canvas lienzo, Size tamano) {
    dibujarLoto(
      lienzo,
      tamano.center(Offset(0, tamano.height * 0.01)),
      tamano.shortestSide * 0.76,
      doradoLuminoso,
      relleno: true,
    );
  }

  @override
  bool shouldRepaint(covariant _LotoDorado anterior) => false;
}

void dibujarLoto(
  Canvas lienzo,
  Offset centro,
  double lado,
  Color color, {
  required bool relleno,
}) {
  lienzo.save();
  lienzo.translate(centro.dx, centro.dy);
  lienzo.scale(lado / 100);
  final linea = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.8
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final luz = Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color, doradoMetalico.withValues(alpha: 0.10)],
    ).createShader(const Rect.fromLTRB(-48, -38, 48, 33));

  for (final direccion in [-1.0, 1.0]) {
    lienzo.save();
    lienzo.scale(direccion, 1);
    final exterior = Path()
      ..moveTo(0, 25)
      ..cubicTo(19, -3, 38, 2, 46, -2)
      ..cubicTo(43, 17, 23, 32, 0, 25);
    final interior = Path()
      ..moveTo(0, 25)
      ..cubicTo(1, 2, 24, -25, 32, -26)
      ..cubicTo(34, -7, 25, 18, 0, 25);
    lienzo.drawPath(exterior, linea);
    lienzo.drawPath(interior, linea);
    lienzo.restore();
  }
  final centroFlor = Path()
    ..moveTo(0, -39)
    ..cubicTo(-25, -18, -21, 10, 0, 25)
    ..cubicTo(21, 10, 25, -18, 0, -39)
    ..close();
  if (relleno) lienzo.drawPath(centroFlor, luz);
  lienzo.drawPath(centroFlor, linea);
  lienzo.drawCircle(const Offset(0, 34), 2.7, Paint()..color = color);
  lienzo.restore();
}

class OrnamentoVisor extends CustomPainter {
  const OrnamentoVisor();

  @override
  void paint(Canvas lienzo, Size tamano) {
    final ancho = tamano.width;
    final alto = tamano.height;
    final marco = Paint()
      ..color = doradoLuminoso.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    lienzo.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & tamano).deflate(5),
        const Radius.circular(23),
      ),
      marco,
    );
    final flor = doradoLuminoso.withValues(alpha: 0.17);
    dibujarLoto(lienzo, Offset(46, alto - 29), 103, flor, relleno: false);
    dibujarLoto(lienzo, Offset(ancho - 77, 26), 47, flor, relleno: false);

    final linea = Paint()
      ..color = doradoLuminoso.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (var indice = 0; indice < 3; indice++) {
      final desplazamiento = indice * 6.0;
      lienzo.drawPath(
        Path()
          ..moveTo(7, alto - 48 - desplazamiento)
          ..quadraticBezierTo(36, alto - 9 - desplazamiento, 101, alto - 6),
        linea,
      );
    }
  }

  @override
  bool shouldRepaint(covariant OrnamentoVisor anterior) => false;
}

class DestelloResultado extends StatelessWidget {
  const DestelloResultado({super.key});

  @override
  Widget build(BuildContext contexto) {
    if (MediaQuery.disableAnimationsOf(contexto)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 640),
          builder: (contexto, progreso, hijo) =>
              CustomPaint(painter: _BarridoDorado(progreso)),
        ),
      ),
    );
  }
}

class _BarridoDorado extends CustomPainter {
  const _BarridoDorado(this.progreso);

  final double progreso;

  @override
  void paint(Canvas lienzo, Size tamano) {
    if (progreso == 0 || progreso == 1) return;
    final centro = tamano.width * (progreso * 1.8 - 0.4);
    final rectangulo = Rect.fromLTWH(centro - 54, 0, 108, tamano.height);
    final brillo = doradoLuminoso.withValues(
      alpha: 0.23 * matematicas.sin(matematicas.pi * progreso),
    );
    final pintura = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.transparent, brillo, Colors.transparent],
      ).createShader(rectangulo);
    lienzo.drawRect(Offset.zero & tamano, pintura);
  }

  @override
  bool shouldRepaint(covariant _BarridoDorado anterior) =>
      anterior.progreso != progreso;
}
