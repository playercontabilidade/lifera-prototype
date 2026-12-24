import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/core/util/formatos.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/espelho_abas.dart';
import 'package:lifera/dados/ponto/espelho_ponto.dart';
import 'package:lifera/dados/ponto/ponto_exemplos.dart';

final _empresa = Exemplos.construtora;

DateTime _soDia(DateTime d) => DateTime(d.year, d.month, d.day);

List<Pessoa> _comPonto() => [for (final p in Exemplos.pessoas(_empresa)) if (p.controlePonto) p];

ResumoEspelho _resumo(Pessoa p, DateTime inicio, DateTime fim) => calcularEspelho(
      pessoa: p,
      inicio: inicio,
      fim: fim,
      hoje: Exemplos.hoje,
      escalas: PontoExemplos.escalas(_empresa),
      vigencias: PontoExemplos.vigencias(_empresa),
      feriados: PontoExemplos.feriados(_empresa),
      marcacoes: PontoExemplos.marcacoes(_empresa),
    );

List<InconsistenciaDia> _lista(List<Pessoa> pessoas, DateTime inicio, DateTime fim) => inconsistenciasDoPeriodo(
      pessoas: pessoas,
      inicio: inicio,
      fim: fim,
      hoje: Exemplos.hoje,
      escalas: PontoExemplos.escalas(_empresa),
      vigencias: PontoExemplos.vigencias(_empresa),
      feriados: PontoExemplos.feriados(_empresa),
      marcacoes: PontoExemplos.marcacoes(_empresa),
      ciencias: PontoExemplos.ciencias(_empresa),
    );

void main() {
  test('1. Ciências: 4 itens c1 a c4, com publicação, NSC, hash, IP e horário do dispositivo', () {
    final lista = PontoExemplos.ciencias(_empresa);
    final pessoas = _comPonto();
    expect(lista, hasLength(4));
    expect([for (final c in lista) c.id], ['c1', 'c2', 'c3', 'c4']);

    expect(lista[0].publicacao, 'Inconsistências de ponto');
    expect(lista[0].pessoaId, pessoas[0].id);
    expect(lista[0].nsc, 52);
    expect(lista[0].hash, 'a1b2c3d4e5f60718293a4b5c6d7e8f9012345678');
    expect(lista[0].ip, '200.1.2.3');
    expect(lista[0].horarioDispositivo, '09:14:00');
    expect(lista[0].dispositivo, 'Chrome Desktop');
    expect(lista[0].versaoApp, 'web');

    expect(lista[1].publicacao, 'Comunicado: escala de fim de ano');
    expect(lista[1].pessoaId, pessoas[1].id);
    expect(lista[1].nsc, 51);
    expect(lista[1].hash, 'b2c3d4e5f60718293a4b5c6d7e8f9012345678a1');
    expect(lista[1].ip, '200.1.2.8');
    expect(lista[1].horarioDispositivo, '16:41:00');
    expect(lista[1].dispositivo, 'Safari Mobile');
    expect(lista[1].versaoApp, '3.4.1');

    expect(lista[2].publicacao, 'Inconsistências de ponto');
    expect(lista[2].pessoaId, pessoas[2].id);
    expect(lista[2].nsc, 50);
    expect(lista[2].hash, 'c3d4e5f60718293a4b5c6d7e8f9012345678a1b2');
    expect(lista[2].ip, '200.1.2.11');
    expect(lista[2].horarioDispositivo, '08:05:00');

    expect(lista[3].publicacao, 'Política de banco de horas');
    expect(lista[3].pessoaId, pessoas[3].id);
    expect(lista[3].nsc, 49);
    expect(lista[3].hash, 'd4e5f60718293a4b5c6d7e8f9012345678a1b2c3');
    expect(lista[3].ip, '200.1.2.4');
    expect(lista[3].horarioDispositivo, '11:19:00');
    expect(lista[3].dispositivo, 'Edge Desktop');

    for (final c in lista) {
      expect(c.fuso, 'America/Sao_Paulo');
      expect(c.hash, hasLength(40));
    }
    expect(lista[0].hash, isNot(lista[1].hash));

    final hoje = _soDia(Exemplos.hoje);
    expect(_soDia(lista[0].quando), hoje.subtract(const Duration(days: 1)));
    expect(lista[0].quando.hour, 9);
    expect(lista[0].quando.minute, 14);
    expect(_soDia(lista[1].quando), hoje.subtract(const Duration(days: 3)));
    expect(_soDia(lista[2].quando), hoje.subtract(const Duration(days: 5)));
    expect(_soDia(lista[3].quando), hoje.subtract(const Duration(days: 12)));
  });

  test('2. Inconsistências da primeira pessoa no mês: dia útil, não hoje, faltando > 0', () {
    final pessoa = _comPonto().first;
    final hoje = _soDia(Exemplos.hoje);
    final inicio = DateTime(hoje.year, hoje.month, 1);
    final fim = DateTime(hoje.year, hoje.month + 1, 0);
    final esperados = [
      for (final d in _resumo(pessoa, inicio, fim).dias)
        if (d.tipo == TipoDiaEspelho.util && !d.ehHoje && d.faltando > 0) _soDia(d.data),
    ];
    final obtidos = [for (final i in _lista([pessoa], inicio, fim)) _soDia(i.data)];

    expect(obtidos.toSet(), esperados.toSet());
    expect(obtidos, isNot(contains(hoje)));
    for (final d in _resumo(pessoa, inicio, fim).dias) {
      if (d.marcacoes.length >= d.esperadas && d.esperadas > 0) {
        expect(obtidos, isNot(contains(_soDia(d.data))));
      }
    }
    for (var i = 1; i < obtidos.length; i++) {
      expect(obtidos[i].isAfter(obtidos[i - 1]), isFalse);
    }
  });

  test('3. Dia ajustado: 3 OK e a Saída AUSENTE, com o esperado da segunda jornada', () {
    final hoje = _soDia(Exemplos.hoje);
    final inicio = hoje.subtract(const Duration(days: 20));
    InconsistenciaDia? achado;
    DiaEspelho? diaEspelho;
    for (final pessoa in _comPonto()) {
      for (final d in _resumo(pessoa, inicio, hoje).dias) {
        if (d.tipo != TipoDiaEspelho.util || d.ehHoje || d.jornadas.length != 2) continue;
        if (d.marcacoes.length != 3 || d.faltando != 1) continue;
        final lista = _lista([pessoa], d.data, d.data);
        if (lista.length != 1) continue;
        achado = lista.single;
        diaEspelho = d;
        break;
      }
      if (achado != null) break;
    }
    expect(achado, isNotNull);
    expect(diaEspelho, isNotNull);
    expect(achado!.batidas, hasLength(4));
    expect([for (final b in achado.batidas) b.nome], ['Entrada', 'Intervalo saída', 'Intervalo entrada', 'Saída']);
    expect(achado.batidas[0].ausente, isFalse);
    expect(achado.batidas[1].ausente, isFalse);
    expect(achado.batidas[2].ausente, isFalse);
    expect(achado.batidas[3].ausente, isTrue);
    expect(achado.ausentes, 1);
    expect(Fmt.horaDoDia(achado.batidas[3].esperadoMin), Fmt.horaDoDia(diaEspelho!.jornadas[1].saida));
  });

  test('4. Dia de ausência: 4 batidas AUSENTE', () {
    final hoje = _soDia(Exemplos.hoje);
    final inicio = hoje.subtract(const Duration(days: 40));
    InconsistenciaDia? achado;
    for (final pessoa in _comPonto()) {
      for (final d in _resumo(pessoa, inicio, hoje).dias) {
        if (d.tipo != TipoDiaEspelho.util || d.ehHoje || d.jornadas.length != 2) continue;
        if (d.marcacoes.isNotEmpty || d.faltando != 4) continue;
        final lista = _lista([pessoa], d.data, d.data);
        if (lista.length != 1) continue;
        achado = lista.single;
        break;
      }
      if (achado != null) break;
    }
    expect(achado, isNotNull);
    expect(achado!.batidas, hasLength(4));
    expect(achado.batidas.every((b) => b.ausente), isTrue);
    expect(achado.ausentes, 4);
  });

  test('5. Ciente quando a ciência de inconsistências cobre o dia; senão Sem publicação', () {
    final hoje = _soDia(Exemplos.hoje);
    final inicio = hoje.subtract(const Duration(days: 40));
    final ciencias = PontoExemplos.ciencias(_empresa);
    final pessoas = _comPonto();
    final lista = _lista(pessoas, inicio, hoje);

    InconsistenciaDia? coberto;
    InconsistenciaDia? descoberto;
    for (final item in lista) {
      final cobre = ciencias.any((c) =>
          c.pessoaId == item.pessoa.id &&
          c.publicacao == 'Inconsistências de ponto' &&
          !_soDia(c.quando).isBefore(_soDia(item.data)));
      if (cobre) {
        coberto ??= item;
      } else {
        descoberto ??= item;
      }
    }
    expect(coberto, isNotNull);
    expect(descoberto, isNotNull);
    expect(coberto!.ciente, isTrue);
    expect(descoberto!.ciente, isFalse);
  });
}
