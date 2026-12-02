import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'estilo_aurea.dart';
import 'pantalla_calculadora.dart';

void main() => runApp(const AplicacionCalculadora());

class AplicacionCalculadora extends StatefulWidget {
  const AplicacionCalculadora({super.key});

  @override
  State<AplicacionCalculadora> createState() => _EstadoAplicacion();
}

class _EstadoAplicacion extends State<AplicacionCalculadora> {
  ThemeMode _tema = ThemeMode.system;

  ThemeData _crearTema(Brightness brillo) {
    final paleta = PaletaAurea(brillo == Brightness.dark);
    final colores = ColorScheme.fromSeed(
      seedColor: vinoRosado,
      brightness: brillo,
      surface: paleta.fondo,
      onSurface: paleta.texto,
    );
    return ThemeData(
      colorScheme: colores,
      scaffoldBackgroundColor: colores.surface,
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: paleta.fondo,
        dragHandleColor: paleta.borde,
        surfaceTintColor: Colors.transparent,
      ),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext contexto) {
    return MaterialApp(
      title: 'Áurea',
      debugShowCheckedModeBanner: false,
      theme: _crearTema(Brightness.light),
      darkTheme: _crearTema(Brightness.dark),
      themeMode: _tema,
      builder: (contexto, contenido) {
        final oscuro = Theme.of(contexto).brightness == Brightness.dark;
        final brilloIconos = oscuro ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: brilloIconos,
            statusBarBrightness: oscuro ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: brilloIconos,
          ),
          child: contenido!,
        );
      },
      home: PantallaCalculadora(
        alCambiarTema: (oscuro) {
          setState(() => _tema = oscuro ? ThemeMode.dark : ThemeMode.light);
        },
      ),
    );
  }
}
