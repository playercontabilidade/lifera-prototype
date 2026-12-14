import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/agenda_ponto.dart';
import 'package:lifera/dados/ponto/enums_ponto.dart';
import 'package:lifera/dados/ponto/escalas_ponto.dart';
import 'package:lifera/dados/ponto/espelho_ponto.dart';

/// Escala de teste: 08:00–11:30 e 12:42–18:00 de segunda a sexta = 528 min, tolerância 10.
Escala get _escalaTeste => Escala(
      id: 'esc-teste',
      nome: 'Teste 08–18',
      tipo: TipoEscala.padrao,
      toleranciaMin: 10,
      semana: {
        for (var d = 1; d <= 5; d++)
          d: const [Jornada(480, 690), Jornada(762, 1080)],
      },
    );

Pessoa get _pessoa => Pessoa(
      id: 'p-teste',
      nome: 'Teste Espelho',
      cargo: 'Analista',
      departamento: 'RH',
      unidade: 'Sede',
      turno: 'Comercial',
      email: 't@t.com',
      ramal: '1',
      matricula: '1',
      ingresso: DateTime(2020, 1, 1),
      nascimento: DateTime(1990, 1, 1),
      situacao: SituacaoPonto.presente,
      perfil: Perfil.colaborador,
      escalaId: 'esc-teste',
      localId: 'loc-1',
      controlePonto: true,
    );

DateTime _d(int y, int m, int d) => DateTime(y, m, d);

Marcacao _m(DateTime quando, {bool ajustada = false, String justificativa = '', int nsr = 1}) => Marcacao(
      id: 'm-$nsr',
      pessoaId: 'p-teste',
      quando: quando,
      nsr: nsr,
      hash: 'a' * 64,
      ajustada: ajustada,
      justificativa: justificativa,
    );

ResumoEspelho _calc({
  required DateTime dia,
  required List<Marcacao> marcas,
  DateTime? hoje,
  List<Feriado> feriados = const [],
  List<VigenciaEscala>? vigencias,
  List<Escala>? escalas,
  int saldoAnterior = 0,
  DateTime? inicio,
  DateTime? fim,
}) {
  final esc = escalas ?? [_escalaTeste];
  final vig = vigencias ??
      [
        VigenciaEscala(pessoaId: 'p-teste', escalaId: 'esc-teste', inicio: DateTime(2020, 1, 1)),
      ];
  return calcularEspelho(
    pessoa: _pessoa,
    inicio: inicio ?? dia,
    fim: fim ?? dia,
    hoje: hoje ?? Exemplos.hoje,
    escalas: esc,
    vigencias: vig,
    feriados: feriados,
    marcacoes: marcas,
    saldoAnterior: saldoAnterior,
  );
}

void main() {
  // Segunda-feira fixa para os casos 1–3, 5–7 (não depende do "hoje" do app).
  final util = _d(2026, 3, 2); // segunda
  final sabado = _d(2026, 3, 7);
  final quarta = _d(2026, 3, 4);

  test('1. dentro da tolerância: trabalhado 536, saldo 0, desconsiderado 8', () {
    final r = _calc(
      dia: util,
      hoje: util.add(const Duration(days: 10)),
      marcas: [
        _m(DateTime(2026, 3, 2, 7, 56), nsr: 1),
        _m(DateTime(2026, 3, 2, 11, 30), nsr: 2),
        _m(DateTime(2026, 3, 2, 12, 40), nsr: 3),
        _m(DateTime(2026, 3, 2, 18, 2), nsr: 4),
      ],
    );
    final d = r.dias.single;
    expect(d.trabalhado, 536);
    expect(d.previsto, 528);
    expect(d.saldo, 0);
    expect(d.desconsiderado, 8);
  });

  test('2. atraso de 41 min: trabalhado 487, saldo −41, débito −41, he1 0', () {
    final r = _calc(
      dia: util,
      hoje: util.add(const Duration(days: 10)),
      marcas: [
        _m(DateTime(2026, 3, 2, 8, 41), nsr: 1),
        _m(DateTime(2026, 3, 2, 11, 30), nsr: 2),
        _m(DateTime(2026, 3, 2, 12, 42), nsr: 3),
        _m(DateTime(2026, 3, 2, 18, 0), nsr: 4),
      ],
    );
    final d = r.dias.single;
    expect(d.trabalhado, 487);
    expect(d.saldo, -41);
    expect(r.debito, -41);
    expect(d.he1, 0);
  });

  test('3. saída 22:30: saldo +273, he1 60, he2 213, noturno 30', () {
    final r = _calc(
      dia: util,
      hoje: util.add(const Duration(days: 10)),
      marcas: [
        _m(DateTime(2026, 3, 2, 7, 58), nsr: 1),
        _m(DateTime(2026, 3, 2, 11, 30), nsr: 2),
        _m(DateTime(2026, 3, 2, 12, 41), nsr: 3),
        _m(DateTime(2026, 3, 2, 22, 30), nsr: 4),
      ],
    );
    final d = r.dias.single;
    expect(d.saldo, 273);
    expect(d.he1, 60);
    expect(d.he2, 213);
    expect(d.noturno, 30);
  });

  test('4. folga com marcações e feriado sem marcação', () {
    final folga = _calc(
      dia: sabado,
      hoje: sabado.add(const Duration(days: 10)),
      marcas: [
        _m(DateTime(2026, 3, 7, 8, 0), nsr: 1),
        _m(DateTime(2026, 3, 7, 12, 0), nsr: 2),
        _m(DateTime(2026, 3, 7, 13, 0), nsr: 3),
        _m(DateTime(2026, 3, 7, 15, 10), nsr: 4),
      ],
    );
    final f = folga.dias.single;
    expect(f.tipo, TipoDiaEspelho.folga);
    expect(f.saldo, 370);
    expect(f.he2, 370);
    expect(f.he1, 0);

    final feriado = _calc(
      dia: quarta,
      hoje: quarta.add(const Duration(days: 10)),
      marcas: const [],
      feriados: [
        Feriado(
          id: 'fer-teste',
          descricao: 'Feriado de teste',
          data: quarta,
          tipo: TipoFeriado.nacional,
          ativo: true,
        ),
      ],
    );
    final d = feriado.dias.single;
    expect(d.tipo, TipoDiaEspelho.feriado);
    expect(d.falta, isFalse);
    expect(d.observacao, '(FERIADO)');
  });

  test('5. dia útil sem marcação (não hoje): falta, saldo −528, fora do débito', () {
    final r = _calc(
      dia: util,
      hoje: util.add(const Duration(days: 10)),
      marcas: const [],
    );
    final d = r.dias.single;
    expect(d.falta, isTrue);
    expect(d.saldo, -528);
    expect(d.observacao, '(AUSÊNCIA)');
    expect(r.debito, 0);
    expect(r.saldoTotal, 0);
    expect(r.faltas, 1);
  });

  test('6. hoje com 1 marcação: saldo 0, sem falta, faltando 3', () {
    final r = _calc(
      dia: util,
      hoje: util,
      marcas: [_m(DateTime(2026, 3, 2, 8, 0), nsr: 1)],
    );
    final d = r.dias.single;
    expect(d.ehHoje, isTrue);
    expect(d.saldo, 0);
    expect(d.falta, isFalse);
    expect(d.faltando, 3);
  });

  test('7. 3 marcações: a 3ª não conta; faltando 1', () {
    final r = _calc(
      dia: util,
      hoje: util.add(const Duration(days: 10)),
      marcas: [
        _m(DateTime(2026, 3, 2, 8, 0), nsr: 1),
        _m(DateTime(2026, 3, 2, 11, 30), nsr: 2),
        _m(DateTime(2026, 3, 2, 12, 42), nsr: 3),
      ],
    );
    final d = r.dias.single;
    expect(d.trabalhado, 210); // só o 1º par 08:00–11:30
    expect(d.faltando, 1);
  });

  test('8. duas vigências: cada dia usa a escala certa', () {
    // Escala A: seg–sex com jornada (padrão). Escala B: folga na terça (só seg, qua–sex).
    final antiga = Escala(
      id: 'esc-antiga',
      nome: 'Antiga',
      tipo: TipoEscala.padrao,
      semana: {
        for (var d = 1; d <= 5; d++) d: const [Jornada(480, 720), Jornada(780, 1080)],
      },
    );
    final nova = Escala(
      id: 'esc-nova',
      nome: 'Nova (folga terça)',
      tipo: TipoEscala.padrao,
      semana: {
        1: const [Jornada(480, 720), Jornada(780, 1080)],
        // 2 = terça sem jornada → folga
        3: const [Jornada(480, 720), Jornada(780, 1080)],
        4: const [Jornada(480, 720), Jornada(780, 1080)],
        5: const [Jornada(480, 720), Jornada(780, 1080)],
      },
    );
    // Semana: seg 2/3 antiga, ter 3/3, … até mudança em seg 9/3 para a nova.
    final vigencias = [
      VigenciaEscala(pessoaId: 'p-teste', escalaId: 'esc-antiga', inicio: _d(2026, 1, 1), fim: _d(2026, 3, 8)),
      VigenciaEscala(pessoaId: 'p-teste', escalaId: 'esc-nova', inicio: _d(2026, 3, 9)),
    ];
    final r = _calc(
      inicio: _d(2026, 3, 7), // sábado
      fim: _d(2026, 3, 10), // terça
      dia: _d(2026, 3, 7),
      hoje: _d(2026, 3, 20),
      marcas: const [],
      escalas: [antiga, nova],
      vigencias: vigencias,
    );
    expect(r.dias.length, 4);
    expect(r.dias[0].data, _d(2026, 3, 7)); // sábado → folga na antiga
    expect(r.dias[0].tipo, TipoDiaEspelho.folga);
    expect(r.dias[3].data, _d(2026, 3, 10)); // terça → folga na nova
    expect(r.dias[3].tipo, TipoDiaEspelho.folga);
    expect(r.escalasPeriodo.length, 2);
  });

  test('9. resumo: saldoTotal, aPagar e banco', () {
    final dias = [
      // dia 1: crédito 8 desconsiderado → saldo 0 (tolerância) — use saldo positivo fora da tolerância
      (
        util,
        [
          _m(DateTime(2026, 3, 2, 7, 0), nsr: 1),
          _m(DateTime(2026, 3, 2, 11, 30), nsr: 2),
          _m(DateTime(2026, 3, 2, 12, 42), nsr: 3),
          _m(DateTime(2026, 3, 2, 18, 0), nsr: 4),
        ]
      ), // trabalhado 540, bruto +12 → saldo 12, he1 12
      (
        _d(2026, 3, 3),
        [
          _m(DateTime(2026, 3, 3, 8, 41), nsr: 5),
          _m(DateTime(2026, 3, 3, 11, 30), nsr: 6),
          _m(DateTime(2026, 3, 3, 12, 42), nsr: 7),
          _m(DateTime(2026, 3, 3, 18, 0), nsr: 8),
        ]
      ), // saldo −41
      (_d(2026, 3, 4), <Marcacao>[]), // falta −528, fora do débito
      (
        _d(2026, 3, 5),
        [
          _m(DateTime(2026, 3, 5, 7, 58), nsr: 9),
          _m(DateTime(2026, 3, 5, 11, 30), nsr: 10),
          _m(DateTime(2026, 3, 5, 12, 41), nsr: 11),
          _m(DateTime(2026, 3, 5, 22, 30), nsr: 12),
        ]
      ), // +273
      (_d(2026, 3, 6), <Marcacao>[]), // sexta útil sem marca → falta
      (
        sabado,
        [
          _m(DateTime(2026, 3, 7, 8, 0), nsr: 13),
          _m(DateTime(2026, 3, 7, 12, 0), nsr: 14),
          _m(DateTime(2026, 3, 7, 13, 0), nsr: 15),
          _m(DateTime(2026, 3, 7, 15, 10), nsr: 16),
        ]
      ), // folga +370
      (_d(2026, 3, 8), <Marcacao>[]), // domingo folga sem marca
    ];

    final marcas = [for (final (_, ms) in dias) ...ms];
    final r = _calc(
      inicio: util,
      fim: _d(2026, 3, 8),
      dia: util,
      hoje: _d(2026, 3, 20),
      marcas: marcas,
      saldoAnterior: 100,
    );
    expect(r.dias.length, 7);
    expect(r.saldoTotal, r.credito + r.debito);
    expect(r.aPagar, (r.he1 + r.he2 + r.debito) > 0 ? r.he1 + r.he2 + r.debito : 0);
    expect(r.banco, 100 + r.saldoTotal);
  });

  test('horaSeg e saldoHoras', () {
    expect(horaSeg(DateTime(2026, 1, 1, 8, 5, 9)), '08:05:09');
    expect(saldoHoras(0), '00:00');
    expect(saldoHoras(-41), '-00:41');
    expect(saldoHoras(273, sinal: true), '+04:33');
    expect(saldoHoras(177 * 60 + 34), '177:34');
  });
}
