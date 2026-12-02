import 'dart:math' as matematicas;

enum UnidadAngular { grados, radianes }

class ErrorCalculo implements Exception {
  const ErrorCalculo(this.mensaje);

  final String mensaje;
}

class MotorCalculo {
  static const funciones = {
    'sen',
    'cos',
    'tan',
    'log',
    'ln',
    'sqrt',
    'abs',
    'exp',
  };

  double evaluar(
    String expresion, {
    UnidadAngular unidad = UnidadAngular.grados,
  }) {
    if (expresion.length > 640) {
      throw const ErrorCalculo('La expresión es demasiado larga');
    }
    final analizador = _Analizador(expresion, unidad);
    final resultado = analizador.suma();
    if (analizador.actual.isNotEmpty) {
      throw const ErrorCalculo('Revisa los operadores y los paréntesis');
    }
    return resultado;
  }

  static String formatear(double valor) {
    if (valor == 0) return '0';
    final partes = valor.toStringAsPrecision(15).split('e');
    final mantisa = partes.first.contains('.')
        ? partes.first
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '')
        : partes.first;
    final texto = partes.length == 1 ? mantisa : '${mantisa}e${partes.last}';
    return double.parse(texto).isFinite ? texto : valor.toString();
  }
}

class _Analizador {
  _Analizador(String expresion, this.unidad)
    : _fuente = expresion
          .replaceAll(' ', '')
          .replaceAll('−', '-')
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('√', 'sqrt') {
    avanzar();
  }

  static final _patron = RegExp(
    r'(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?|[a-z]+|[π()+*/^%\-]',
  );

  final String _fuente;
  final UnidadAngular unidad;
  int _posicion = 0;
  String actual = '';

  void avanzar() {
    if (_posicion == _fuente.length) {
      actual = '';
      return;
    }
    final coincidencia = _patron.matchAsPrefix(_fuente, _posicion);
    if (coincidencia == null) {
      throw const ErrorCalculo('Hay un símbolo o un número inválido');
    }
    actual = coincidencia[0]!;
    _posicion = coincidencia.end;
  }

  bool aceptar(String simbolo) {
    if (actual != simbolo) return false;
    avanzar();
    return true;
  }

  void cerrarParentesis() {
    if (!aceptar(')')) throw const ErrorCalculo('Falta cerrar un paréntesis');
  }

  double suma() {
    var valor = producto();
    while (actual == '+' || actual == '-') {
      final sumar = aceptar('+');
      if (!sumar) avanzar();
      final derecho = producto();
      valor = _finito(sumar ? valor + derecho : valor - derecho);
    }
    return valor;
  }

  double producto() {
    var valor = unario();
    while (true) {
      if (aceptar('/')) {
        final divisor = unario();
        if (divisor == 0) {
          throw const ErrorCalculo('No se puede dividir para cero');
        }
        valor = _finito(valor / divisor);
      } else if (aceptar('*') ||
          actual == '(' ||
          actual == 'π' ||
          actual == 'e' ||
          MotorCalculo.funciones.contains(actual)) {
        valor = _finito(valor * unario());
      } else {
        return valor;
      }
    }
  }

  double unario() {
    if (aceptar('-')) return -unario();
    if (aceptar('+')) return unario();
    return potencia();
  }

  double potencia() {
    var base = primario();
    if (aceptar('%')) base /= 100;
    if (!aceptar('^')) return base;
    final exponente = unario();
    if (base == 0 && exponente < 0) {
      throw const ErrorCalculo(
        'No se puede elevar cero a un exponente negativo',
      );
    }
    return _finito(matematicas.pow(base, exponente).toDouble());
  }

  double primario() {
    if (aceptar('(')) {
      final valor = suma();
      cerrarParentesis();
      return valor;
    }
    if (aceptar('π')) return matematicas.pi;
    if (aceptar('e')) return matematicas.e;

    final nombre = actual;
    if (MotorCalculo.funciones.contains(nombre)) {
      avanzar();
      if (!aceptar('(')) {
        throw const ErrorCalculo('La función necesita paréntesis');
      }
      final argumento = suma();
      cerrarParentesis();
      return _finito(_funcion(nombre, argumento));
    }

    final numero = double.tryParse(actual);
    if (numero == null) {
      throw const ErrorCalculo('Falta un número o una expresión');
    }
    avanzar();
    return _finito(numero);
  }

  double _funcion(String nombre, double argumento) {
    switch (nombre) {
      case 'sqrt':
        if (argumento < 0) {
          throw const ErrorCalculo(
            'La raíz real requiere un número no negativo',
          );
        }
        return matematicas.sqrt(argumento);
      case 'ln':
      case 'log':
        if (argumento <= 0) {
          throw const ErrorCalculo('El logaritmo requiere un número positivo');
        }
        final natural = matematicas.log(argumento);
        return nombre == 'ln' ? natural : natural / matematicas.ln10;
      case 'abs':
        return argumento.abs();
      case 'exp':
        return matematicas.exp(argumento);
      default:
        return _trigonometrica(nombre, argumento);
    }
  }

  double _trigonometrica(String nombre, double argumento) {
    final cuarto = unidad == UnidadAngular.grados ? 90.0 : matematicas.pi / 2;
    final angulo = argumento.remainder(4 * cuarto);
    if (angulo.remainder(cuarto) == 0) {
      final cuadrante = (angulo / cuarto).round() % 4;
      return switch (nombre) {
        'sen' => const [0.0, 1.0, 0.0, -1.0][cuadrante],
        'cos' => const [1.0, 0.0, -1.0, 0.0][cuadrante],
        _ when cuadrante.isOdd => throw const ErrorCalculo(
          'La tangente no está definida para este ángulo',
        ),
        _ => 0,
      };
    }
    final radianes = unidad == UnidadAngular.grados
        ? angulo * matematicas.pi / 180
        : angulo;
    return switch (nombre) {
      'sen' => matematicas.sin(radianes),
      'cos' => matematicas.cos(radianes),
      _ => matematicas.tan(radianes),
    };
  }

  double _finito(double valor) {
    if (valor.isNaN) {
      throw const ErrorCalculo('La operación no tiene un resultado real');
    }
    if (!valor.isFinite) throw const ErrorCalculo('Resultado fuera de rango');
    return valor;
  }
}
