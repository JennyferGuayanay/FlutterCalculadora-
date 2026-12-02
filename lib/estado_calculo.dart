import 'motor_calculo.dart';

class EntradaHistorial {
  const EntradaHistorial(this.expresion, this.valor, this.unidad);

  final String expresion;
  final double valor;
  final UnidadAngular unidad;

  String get resultado => MotorCalculo.formatear(valor);
}

class _Parte {
  const _Parte(this.valor, [this.etiqueta]);

  factory _Parte.resultado(double valor) {
    final texto = MotorCalculo.formatear(valor);
    // Conserva la precisión aunque la pantalla muestre un valor redondeado.
    return double.parse(texto) == valor
        ? _Parte(texto)
        : _Parte(valor.toString(), texto);
  }

  final String valor;
  final String? etiqueta;

  String get visible => etiqueta ?? valor;
}

class EstadoCalculo {
  static const _operadores = {'+', '−', '×', '÷', '^'};
  static final _numero = RegExp(r'^-?\d[\d.]*$');

  final _motor = MotorCalculo();
  final _partes = <_Parte>[];
  final _historial = <EntradaHistorial>[];

  UnidadAngular unidad = UnidadAngular.grados;
  double? _resultado;
  String? vistaPrevia;
  String? error;

  String? get resultado =>
      _resultado == null ? null : MotorCalculo.formatear(_resultado!);
  List<EntradaHistorial> get historial => List.unmodifiable(_historial);
  String get expresion => _partes.map((parte) => parte.valor).join();

  String get expresionVisible {
    final texto = StringBuffer();
    var inicioDeOperando = true;
    for (final parte in _partes) {
      final operadorBinario =
          _operadores.contains(parte.valor) && !inicioDeOperando;
      final visible = parte.visible.replaceAll('-', '−');
      texto.write(operadorBinario ? ' $visible ' : visible);
      inicioDeOperando = _abreOperando(parte.valor);
    }
    return texto.toString().trimRight();
  }

  bool _abreOperando(String parte) =>
      _operadores.contains(parte) || parte.endsWith('(') || parte == '(−';

  String get _ultima => _partes.last.valor;
  bool get _requiereOperando => _partes.isEmpty || _abreOperando(_ultima);

  void pulsar(String tecla) {
    if (tecla == '=') {
      _resolver();
      return;
    }

    final anterior = _resultado;
    _resultado = null;
    error = null;

    if (tecla == 'AC') {
      _partes.clear();
    } else if (tecla == 'borrar') {
      _borrar();
    } else {
      if (anterior != null) {
        _partes.clear();
        if (_operadores.contains(tecla) || const {'%', '±'}.contains(tecla)) {
          _partes.add(_Parte.resultado(anterior));
        }
      }
      if (expresion.length <= 620 && _partes.length < 150) _insertar(tecla);
    }
    _actualizarVistaPrevia();
  }

  void cambiarUnidad() {
    unidad = unidad == UnidadAngular.grados
        ? UnidadAngular.radianes
        : UnidadAngular.grados;
    error = null;
    _resultado = null;
    _actualizarVistaPrevia();
  }

  void reutilizar(EntradaHistorial entrada) {
    _partes
      ..clear()
      ..add(_Parte.resultado(entrada.valor));
    _resultado = null;
    error = null;
    _actualizarVistaPrevia();
  }

  void _resolver() {
    if (_partes.isEmpty || _resultado != null) return;
    try {
      final valor = _motor.evaluar(expresion, unidad: unidad);
      _resultado = valor;
      error = null;
      _historial.insert(0, EntradaHistorial(expresionVisible, valor, unidad));
      if (_historial.length > 60) _historial.removeLast();
    } on ErrorCalculo catch (fallo) {
      error = fallo.mensaje;
    }
  }

  void _actualizarVistaPrevia() {
    vistaPrevia = null;
    if (_partes.isEmpty) return;
    try {
      vistaPrevia = MotorCalculo.formatear(
        _motor.evaluar(expresion, unidad: unidad),
      );
    } on ErrorCalculo {
      // Durante la edición se permiten expresiones incompletas.
    }
  }

  void _insertar(String tecla) {
    if (tecla == '±') {
      _cambiarSigno();
    } else if (_operadores.contains(tecla)) {
      _insertarOperador(tecla);
    } else if (tecla == '%') {
      if (!_requiereOperando && _ultima != '%') _partes.add(const _Parte('%'));
    } else if (tecla == ')') {
      if (!_requiereOperando && _hayParentesisAbierto) {
        _partes.add(const _Parte(')'));
      }
    } else if (tecla.endsWith('(') || tecla == 'π' || tecla == 'e') {
      if (!_requiereOperando) _partes.add(const _Parte('×'));
      _partes.add(_Parte(tecla));
    } else {
      _insertarDigito(tecla);
    }
  }

  bool get _hayParentesisAbierto {
    var nivel = 0;
    for (final parte in _partes) {
      final valor = parte.valor;
      if (valor.endsWith('(') || valor == '(−') nivel++;
      if (valor == ')') nivel--;
    }
    return nivel > 0;
  }

  void _insertarOperador(String tecla) {
    if (!_requiereOperando || tecla == '−' && !_terminaEnMenosUnario) {
      if (tecla == '^' && !_requiereOperando && _ultima.startsWith('-')) {
        final base = _partes.removeLast();
        _partes.addAll([const _Parte('('), base, const _Parte(')')]);
      }
      _partes.add(_Parte(tecla));
    } else if (_partes.isNotEmpty && _operadores.contains(_ultima)) {
      if (_terminaEnMenosUnario) return;
      _partes.last = _Parte(tecla);
    }
  }

  bool get _terminaEnMenosUnario {
    if (_partes.isEmpty || _ultima != '−') return false;
    if (_partes.length == 1) return true;
    final anterior = _partes[_partes.length - 2].valor;
    return _abreOperando(anterior);
  }

  void _insertarDigito(String tecla) {
    if (_partes.isNotEmpty && _numero.hasMatch(_partes.last.visible)) {
      final numero = _partes.last.visible;
      if (tecla == '.' && numero.contains('.')) return;
      if (numero.length >= 16) return;
      _partes.last = _Parte(
        numero == '0' && tecla != '.' ? tecla : numero + tecla,
      );
      return;
    }
    if (!_requiereOperando) _partes.add(const _Parte('×'));
    _partes.add(_Parte(tecla == '.' ? '0.' : tecla));
  }

  void _borrar() {
    if (_partes.isEmpty) return;
    final ultima = _partes.removeLast().visible;
    if (_numero.hasMatch(ultima) && ultima.length > 1) {
      final texto = ultima.substring(0, ultima.length - 1);
      if (texto != '-') _partes.add(_Parte(texto));
    }
  }

  void _cambiarSigno() {
    if (_terminaEnMenosUnario) {
      _partes.removeLast();
      return;
    }
    if (_requiereOperando) {
      _partes.add(const _Parte('−'));
      return;
    }

    final fin = _partes.length;
    var inicio = fin - 1;
    final porcentaje = _ultima == '%';
    if (porcentaje) inicio--;
    if (_partes[inicio].valor == ')') {
      var nivel = 1;
      while (inicio > 0 && nivel > 0) {
        final parte = _partes[--inicio].valor;
        if (parte == ')') nivel++;
        if (parte.endsWith('(') || parte == '(−') nivel--;
      }
      if (_partes[inicio].valor == '(−') {
        _partes.removeAt(fin - (porcentaje ? 2 : 1));
        _partes.removeAt(inicio);
        return;
      }
    }

    final operando = _partes[inicio];
    if (operando.valor.startsWith('-')) {
      _partes[inicio] = _Parte(
        operando.valor.substring(1),
        operando.etiqueta?.substring(1),
      );
    } else if (inicio > 0 &&
        _partes[inicio - 1].valor == '−' &&
        (inicio == 1 || _abreOperando(_partes[inicio - 2].valor))) {
      _partes.removeAt(inicio - 1);
    } else {
      _partes.insert(inicio, const _Parte('(−'));
      _partes.add(const _Parte(')'));
    }
  }
}
