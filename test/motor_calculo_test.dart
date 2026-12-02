import 'package:flutter_test/flutter_test.dart';
import 'package:holamundo/estado_calculo.dart';
import 'package:holamundo/motor_calculo.dart';

void main() {
  final motor = MotorCalculo();

  test('Respeta prioridades, asociatividad y signos unarios', () {
    expect(motor.evaluar('2+3×4'), 14);
    expect(motor.evaluar('(2+3)×4'), 20);
    expect(motor.evaluar('2(3+4)'), 14);
    expect(motor.evaluar('2^3^2'), 512);
    expect(motor.evaluar('−2^2'), -4);
    expect(motor.evaluar('(−2)^2'), 4);
    expect(motor.evaluar('2^−2'), 0.25);
    expect(motor.evaluar('8÷4÷2'), 1);
  });

  test('Evalúa porcentajes, raíces, logaritmos y trigonometría', () {
    expect(motor.evaluar('15%×200'), 30);
    expect(motor.evaluar('√(81)+log(1000)+ln(e)'), closeTo(13, 1e-12));
    expect(motor.evaluar('exp(0)+abs(−2)'), 3);
    expect(motor.evaluar('sen(30)'), closeTo(0.5, 1e-12));
    expect(motor.evaluar('cos(90)'), 0);
    expect(motor.evaluar('sen(π÷2)', unidad: UnidadAngular.radianes), 1);
    expect(motor.evaluar('1e−7×2'), closeTo(2e-7, 1e-20));
  });

  test('Rechaza las expresiones incompletas y los resultados no reales', () {
    for (final expresion in [
      '2+',
      '(1+2',
      '1..2',
      '1÷(3−3)',
      'sqrt(−1)',
      'log(0)',
      'tan(90)',
      '0^−1',
      '(−2)^0.5',
      '1e300^2',
      '0×(1e300^2)',
    ]) {
      expect(
        () => motor.evaluar(expresion),
        throwsA(isA<ErrorCalculo>()),
        reason: expresion,
      );
    }
  });

  test(
    'Formatea los resultados decimales y conserva la notación científica',
    () {
      expect(MotorCalculo.formatear(0.1 + 0.2), '0.3');
      expect(MotorCalculo.formatear(1e-17), '1e-17');
      expect(
        double.parse(MotorCalculo.formatear(double.maxFinite)).isFinite,
        isTrue,
      );
    },
  );

  test('Edita el último operando y conserva un historial reutilizable', () {
    final estado = EstadoCalculo();
    for (final tecla in ['2', '+', '3', '±', '±', '×', '4', '=']) {
      estado.pulsar(tecla);
    }
    expect(estado.resultado, '14');
    expect(estado.historial.single.expresion, '2 + 3 × 4');
    estado.pulsar('AC');
    estado.reutilizar(estado.historial.single);
    for (final tecla in ['÷', '7', '=']) {
      estado.pulsar(tecla);
    }
    expect(estado.resultado, '2');
    expect(estado.historial.length, 2);
  });

  test('Conserva la precisión completa al reutilizar un resultado', () {
    final estado = EstadoCalculo();
    for (final tecla in ['1', '÷', '3', '=', '×', '3', '=']) {
      estado.pulsar(tecla);
    }
    expect(estado.resultado, '1');
    estado.reutilizar(estado.historial.last);
    for (final tecla in ['×', '3', '=']) {
      estado.pulsar(tecla);
    }
    expect(estado.resultado, '1');
  });

  test('Eleva el resultado negativo completo cuando se encadenan cálculos', () {
    final estado = EstadoCalculo();
    for (final tecla in ['2', '−', '5', '=', '^', '2', '=']) {
      estado.pulsar(tecla);
    }
    expect(estado.resultado, '9');
  });

  test('Cambia la unidad angular y recalcula la vista previa', () {
    final estado = EstadoCalculo();
    for (final tecla in ['cos(', '9', '0', ')', '=']) {
      estado.pulsar(tecla);
    }
    expect(estado.resultado, '0');
    estado.cambiarUnidad();
    expect(estado.resultado, isNull);
    expect(double.parse(estado.vistaPrevia!), closeTo(-0.448073616129, 1e-12));
  });
}
