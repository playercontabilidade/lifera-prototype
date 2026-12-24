import '../exemplos.dart';
import '../modelos.dart';
import 'agenda_ponto.dart';
import 'cadastros_ponto.dart';
import 'enums_ponto.dart';
import 'espelho_abas.dart';
import 'espelho_ponto.dart';
import 'escalas_ponto.dart';
import '../../core/acesso/acesso.dart';

/// Cadastros fictícios do Ponto. Nomes de departamento e de local vêm de [Exemplos] e da empresa.
abstract final class PontoExemplos {
  /// Saldo de banco de horas (minutos) antes do período de exemplo do espelho.
  static const saldoBancoAnterior = 320;

  static String idDepartamento(Empresa e, int i) => '${e.id}' '-dep-$i';

  static String idLocal(Empresa e, int i) => '${e.id}' '-loc-$i';

  static String idEscalaDoTurno(Empresa e, int turnoIndice) {
    const sufixo = ['comercial', 'manha', 'tarde'];
    return '${e.id}' '-esc-${sufixo[turnoIndice]}';
  }

  static String idEscalaPlantao(Empresa e) => '${e.id}' '-esc-plantao';

  static DateTime _dia(int delta) {
    final h = Exemplos.hoje;
    return DateTime(h.year, h.month, h.day).add(Duration(days: delta));
  }

  static String _descricaoDepartamento(String nome) => switch (nome) {
    'Administrativo' => 'Rotina da sede e documentos',
    'Obras' => 'Canteiro, equipes e medições',
    'Lojas' => 'Atendimento das lojas',
    'Financeiro' => 'Contas e fechamento',
    'RH' => 'Admissão, benefícios e ponto',
    'Comercial' => 'Vendas e clientes',
    'Logística' => 'Estoque e entregas',
    _ => nome,
  };

  static List<Departamento> departamentos(Empresa e) {
    const coords = [0, 4, 2, 1, 3];
    final nomes = Exemplos.departamentos(e);
    return [
      for (var i = 0; i < nomes.length; i++)
        Departamento(
          id: idDepartamento(e, i),
          nome: nomes[i],
          descricao: _descricaoDepartamento(nomes[i]),
          coordenadorId: '${e.id}-${coords[i]}',
        ),
      Departamento(
        id: idDepartamento(e, nomes.length),
        nome: 'Marketing',
        descricao: 'Comunicação e campanhas',
        ativo: false,
      ),
    ];
  }

  static List<Cargo> cargos(Empresa e) {
    final vistos = <String>{};
    final lista = <Cargo>[];
    for (final p in Exemplos.pessoas(e)) {
      final id = p.cargoId;
      final dep = p.departamentoId;
      if (id == null || dep == null || !vistos.add('$dep|$id')) continue;
      lista.add(Cargo(id: id, nome: p.cargo, departamentoId: dep));
    }
    return lista;
  }

  static List<LocalTrabalho> locais(Empresa e) {
    final goiania = e.id == 'horizonte';
    return [
      for (var i = 0; i < e.unidades.length; i++)
        LocalTrabalho(
          id: idLocal(e, i),
          apelido: e.unidades[i],
          cep: '00000-0${10 + i}',
          uf: goiania ? 'GO' : 'TO',
          cidade: goiania ? 'Goiânia' : 'Palmas',
          bairro: i == 0 ? 'Setor Central' : 'Setor Industrial',
          logradouro: 'Rua Exemplo, ${100 + i * 50}',
          latitude: (goiania ? -16.6869 : -10.2491) + i * 0.02,
          longitude: (goiania ? -49.2648 : -48.3243) + i * 0.02,
          raioMetros: i == 0 ? 50 : 150,
        ),
    ];
  }

  static List<Escala> escalas(Empresa e) {
    Map<int, List<Jornada>> util(Jornada a, Jornada b) => {
      for (var d = 1; d <= 5; d++) d: [a, b],
    };
    Map<int, List<Jornada>> cheia(Jornada j) => {
      for (var d = 1; d <= 5; d++) d: [j],
    };
    return [
      Escala(
        id: idEscalaDoTurno(e, 0),
        nome: 'Comercial 08:00 às 17:48',
        tipo: TipoEscala.padrao,
        semana: util(const Jornada(480, 720), const Jornada(780, 1068)),
      ),
      Escala(
        id: idEscalaDoTurno(e, 1),
        nome: 'Manhã 06:00 às 15:48',
        tipo: TipoEscala.padrao,
        semana: util(const Jornada(360, 600), const Jornada(660, 948)),
      ),
      Escala(
        id: idEscalaDoTurno(e, 2),
        nome: 'Tarde 13:00 às 22:48',
        tipo: TipoEscala.padrao,
        semana: util(const Jornada(780, 1020), const Jornada(1080, 1368)),
        toleranciaMin: 15,
      ),
      Escala(
        id: idEscalaPlantao(e),
        nome: 'Plantão noturno 12x36',
        tipo: TipoEscala.doze36,
        semana: {
          0: [const Jornada(1140, 420, noturna: true)],
        },
      ),
      Escala(
        id: '${e.id}' '-esc-antiga',
        nome: 'Escala antiga (inativa)',
        tipo: TipoEscala.padrao,
        semana: cheia(const Jornada(420, 960)),
        ativa: false,
      ),
    ];
  }

  static List<CampoPersonalizado> camposPersonalizados(Empresa e) => [
    CampoPersonalizado(
      id: '${e.id}-camp-uniforme',
      nome: 'Tamanho do uniforme',
      tipo: TipoCampo.selecao,
      opcoes: const ['P', 'M', 'G', 'GG'],
      obrigatorio: true,
    ),
    CampoPersonalizado(
      id: '${e.id}-camp-cnh',
      nome: 'Possui CNH',
      tipo: TipoCampo.simNao,
    ),
    CampoPersonalizado(
      id: '${e.id}-camp-exame',
      nome: 'Data do último exame',
      tipo: TipoCampo.data,
      ativo: false,
    ),
  ];

  static List<MotivoDesligamento> motivos() => const [
    MotivoDesligamento(
      id: 'mot-1',
      descricao: 'Nova oportunidade de trabalho',
      tipo: TipoDesligamento.voluntario,
    ),
    MotivoDesligamento(
      id: 'mot-2',
      descricao: 'Salário ou benefícios insatisfatórios',
      tipo: TipoDesligamento.voluntario,
    ),
    MotivoDesligamento(
      id: 'mot-3',
      descricao: 'Falta de crescimento profissional',
      tipo: TipoDesligamento.voluntario,
    ),
    MotivoDesligamento(
      id: 'mot-4',
      descricao: 'Problemas com liderança ou ambiente de trabalho',
      tipo: TipoDesligamento.voluntario,
    ),
    MotivoDesligamento(
      id: 'mot-5',
      descricao: 'Mudança pessoal ou familiar',
      tipo: TipoDesligamento.voluntario,
    ),
    MotivoDesligamento(
      id: 'mot-6',
      descricao: 'Qualidade de vida / carga de trabalho',
      tipo: TipoDesligamento.voluntario,
    ),
    MotivoDesligamento(
      id: 'mot-7',
      descricao: 'Baixo desempenho',
      tipo: TipoDesligamento.involuntario,
    ),
    MotivoDesligamento(
      id: 'mot-8',
      descricao: 'Reestruturação ou redução de custos',
      tipo: TipoDesligamento.involuntario,
    ),
    MotivoDesligamento(
      id: 'mot-9',
      descricao: 'Justa causa - indisciplina',
      tipo: TipoDesligamento.involuntario,
    ),
    MotivoDesligamento(
      id: 'mot-10',
      descricao: 'Justa causa - desonestidade',
      tipo: TipoDesligamento.involuntario,
    ),
    MotivoDesligamento(
      id: 'mot-11',
      descricao: 'Justa causa - abandono de emprego',
      tipo: TipoDesligamento.involuntario,
    ),
    MotivoDesligamento(
      id: 'mot-12',
      descricao: 'Justa causa - violação de normas da empresa',
      tipo: TipoDesligamento.involuntario,
    ),
    MotivoDesligamento(
      id: 'mot-13',
      descricao: 'Fim de contrato',
      tipo: TipoDesligamento.involuntario,
    ),
  ];

  static List<Feriado> feriados(Empresa e) {
    final ano = Exemplos.hoje.year;
    final municipal = e.id == 'horizonte'
        ? (mes: 10, dia: 24)
        : (mes: 5, dia: 20);
    final itens = <(String, int, int, TipoFeriado, bool, bool, List<String>)>[
      (
        'Confraternização Universal',
        1,
        1,
        TipoFeriado.nacional,
        true,
        true,
        const [],
      ),
      ('Tiradentes', 4, 21, TipoFeriado.nacional, true, true, const []),
      ('Dia do Trabalho', 5, 1, TipoFeriado.nacional, true, true, const []),
      (
        'Independência do Brasil',
        9,
        7,
        TipoFeriado.nacional,
        true,
        true,
        const [],
      ),
      ('Natal', 12, 25, TipoFeriado.nacional, true, true, const []),
      (
        'Aniversário da cidade',
        municipal.mes,
        municipal.dia,
        TipoFeriado.municipal,
        true,
        true,
        [idLocal(e, 0)],
      ),
      (
        'Dia da Consciência Negra',
        11,
        20,
        TipoFeriado.nacional,
        true,
        true,
        const [],
      ),
      (
        'Recesso da empresa',
        12,
        24,
        TipoFeriado.empresa,
        false,
        false,
        const [],
      ),
    ];
    return [
      for (var i = 0; i < itens.length; i++)
        Feriado(
          id: '${e.id}-fer-${i + 1}',
          descricao: itens[i].$1,
          data: DateTime(ano, itens[i].$2, itens[i].$3),
          tipo: itens[i].$4,
          recorrente: itens[i].$5,
          automatico: itens[i].$6,
          localIds: itens[i].$7,
        ),
    ];
  }

  static List<Lembrete> lembretes(Empresa e) => [
    Lembrete(
      id: '${e.id}-lem-1',
      titulo: 'Entregar atestados do mês',
      descricao: 'Entregar os atestados recebidos no mês para o RH.',
      data: _dia(5),
      hora: '09:00',
      destinatarioIds: ['${e.id}-0', '${e.id}-1'],
    ),
    Lembrete(
      id: '${e.id}-lem-2',
      titulo: 'Revisar escala de dezembro',
      descricao: 'Conferir a escala de dezembro antes de publicar.',
      data: _dia(10),
      hora: '14:00',
      destinatarioIds: ['${e.id}-4'],
    ),
  ];

  static List<FeriasColetivas> feriasColetivas(Empresa e) {
    final inicio = DateTime(Exemplos.hoje.year, 12, 23);
    return [
      FeriasColetivas(
        id: '${e.id}-fc-1',
        inicio: inicio,
        fim: DateTime(Exemplos.hoje.year + 1, 1, 2),
        departamentoIds: [idDepartamento(e, 0)],
        comunicadaEm: inicio.subtract(const Duration(days: 30)),
        comunicacaoArquivo: 'comunicado-ferias-coletivas.pdf',
      ),
    ];
  }

  /// 9 períodos de férias (spec F5 §5), datas relativas a [Exemplos.hoje].
  static List<PeriodoFerias> ferias(Empresa e) {
    final pessoas = Exemplos.pessoas(e);
    const tabela = <(SituacaoFerias, int, int?, int, int?)>[
      (SituacaoFerias.pedido, 1, 20, 15, null),
      (SituacaoFerias.pedido, 3, 45, 30, null),
      (SituacaoFerias.aVencer, 5, null, 30, 40),
      (SituacaoFerias.aVencer, 6, null, 30, 62),
      (SituacaoFerias.aVencer, 8, null, 20, 85),
      (SituacaoFerias.programada, 2, 30, 15, null),
      (SituacaoFerias.programada, 4, 60, 30, null),
      (SituacaoFerias.emGozo, 7, -5, 30, null),
      (SituacaoFerias.emGozo, 9, -12, 20, null),
    ];
    return [
      for (final (i, (sit, idx, ini, dias, vence)) in tabela.indexed)
        PeriodoFerias(
          id: '${e.id}-fer-${i + 1}',
          pessoaId: pessoas[idx % pessoas.length].id,
          situacao: sit,
          dias: dias,
          inicio: ini == null ? null : _dia(ini),
          venceEm: vence == null ? null : _dia(vence),
        ),
    ];
  }

  static List<Substituicao> substituicoes(Empresa e) {
    final pares = e.id == 'horizonte'
        ? const [(5, 0), (6, 7), (9, 11)]
        : const [(5, 0), (6, 7), (9, 17)];
    const tipos = [
      TipoSubstituicao.programada,
      TipoSubstituicao.trocaDeTurno,
      TipoSubstituicao.coberturaPorAusencia,
    ];
    const deltas = [-10, 3, 10];
    final pessoas = Exemplos.pessoas(e);
    final escalasDaEmpresa = escalas(e);
    return [
      for (var i = 0; i < pares.length; i++)
        Substituicao(
          id: '${e.id}-sub-${i + 1}',
          tipo: tipos[i],
          data: _dia(deltas[i]),
          originalId: '${e.id}-${pares[i].$1}',
          substitutoId: '${e.id}-${pares[i].$2}',
          jornada: escalasDaEmpresa
              .firstWhere((s) => s.id == pessoas[pares[i].$1].escalaId)
              .jornadasDoDia(1)
              .first,
        ),
    ];
  }

  static List<BloqueioAcesso> bloqueios(Empresa e) {
    const dias = [4, 9, 15, 19];
    // D6 (F6): horários de exemplo para a tela parecer natural.
    const minutos = [8 * 60 + 14, 12 * 60 + 47, 18 * 60 + 3, 7 * 60 + 52];
    const ips = [
      '203.0.113.10',
      '203.0.113.21',
      '198.51.100.15',
      '198.51.100.30',
    ];
    final pessoas = Exemplos.pessoas(e);
    return [
      for (var n = 0; n < 4; n++)
        BloqueioAcesso(
          id: '${e.id}-blq-${n + 1}',
          pessoaId: '${e.id}-${5 + n}',
          quando: _dia(-dias[n]).add(Duration(minutes: minutos[n])),
          ip: ips[n],
          dispositivo: 'Linux; Android 14',
          origemUtilizada: CanalPonto.navegadorMobile,
          origemIdentificada: 'Chrome/126.0 Mobile',
          origensPermitidas: pessoas[5 + n].canais.toList(),
          userAgent: 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/126.0 Mobile Safari/537.36',
        ),
    ];
  }

  static List<VigenciaEscala> vigencias(Empresa e) {
    final esc = escalas(e);
    final ativas = [for (final s in esc) if (s.ativa) s];
    final lista = <VigenciaEscala>[];
    for (final p in Exemplos.pessoas(e)) {
      if (!p.controlePonto || p.escalaId == null) continue;
      final atual = p.escalaId!;
      final inicioAtual = _dia(-11);
      lista.add(VigenciaEscala(pessoaId: p.id, escalaId: atual, inicio: inicioAtual));
      if (ativas.length < 2) continue;
      final outra = ativas.firstWhere((s) => s.id != atual, orElse: () => ativas.first);
      if (outra.id == atual) continue;
      final ingresso = DateTime(p.ingresso.year, p.ingresso.month, p.ingresso.day);
      lista.add(VigenciaEscala(
        pessoaId: p.id,
        escalaId: outra.id,
        inicio: ingresso,
        fim: _dia(-12),
      ));
    }
    return lista;
  }

  /// Hash estável de 64 hex a partir de [quando] e [nsr].
  static String _hashMarcacao(DateTime quando, int nsr) {
    final semente = '${quando.millisecondsSinceEpoch}|$nsr';
    var h1 = 0x811c9dc5;
    var h2 = 0x01000193;
    for (final c in semente.codeUnits) {
      h1 = (h1 ^ c) * 0x01000193 & 0xffffffff;
      h2 = (h2 ^ (c * 31)) * 0x1000193 & 0xffffffff;
    }
    final buf = StringBuffer();
    var a = h1;
    var b = h2;
    while (buf.length < 64) {
      a = (a * 1664525 + 1013904223) & 0xffffffff;
      b = (b * 22695477 + 1) & 0xffffffff;
      buf.write((a ^ b).toRadixString(16).padLeft(8, '0'));
    }
    return buf.toString().substring(0, 64);
  }

  static bool _diaUtilExemplo(Empresa e, Pessoa p, DateTime dia, List<Escala> esc, List<VigenciaEscala> vig) {
    final r = calcularEspelho(
      pessoa: p,
      inicio: dia,
      fim: dia,
      hoje: Exemplos.hoje,
      escalas: esc,
      vigencias: vig,
      feriados: feriados(e),
      marcacoes: const [],
    );
    return r.dias.first.tipo == TipoDiaEspelho.util;
  }

  static bool _diaFolgaExemplo(Empresa e, Pessoa p, DateTime dia, List<Escala> esc, List<VigenciaEscala> vig) {
    final r = calcularEspelho(
      pessoa: p,
      inicio: dia,
      fim: dia,
      hoje: Exemplos.hoje,
      escalas: esc,
      vigencias: vig,
      feriados: feriados(e),
      marcacoes: const [],
    );
    return r.dias.first.tipo == TipoDiaEspelho.folga;
  }

  static DateTime? _utilMaisProximo(Empresa e, Pessoa p, int alvo, List<Escala> esc, List<VigenciaEscala> vig) {
    for (var dist = 0; dist <= 14; dist++) {
      for (final sinal in dist == 0 ? const [0] : const [-1, 1]) {
        final delta = alvo + sinal * dist;
        if (delta > 0) continue;
        final d = _dia(delta);
        if (_diaUtilExemplo(e, p, d, esc, vig)) return d;
      }
    }
    return null;
  }

  static DateTime? _primeiraFolgaDepois(Empresa e, Pessoa p, int aPartir, List<Escala> esc, List<VigenciaEscala> vig) {
    for (var delta = aPartir; delta <= 0; delta++) {
      final d = _dia(delta);
      if (_diaFolgaExemplo(e, p, d, esc, vig)) return d;
    }
    return null;
  }

  static List<Marcacao> marcacoes(Empresa e) {
    final esc = escalas(e);
    final vig = vigencias(e);
    final fer = feriados(e);
    final lista = <Marcacao>[];
    var nsr = 18421;
    final pessoas = [
      for (final (i, p) in Exemplos.pessoas(e).indexed)
        if (p.controlePonto) (i, p),
    ];

    for (final (i, p) in pessoas) {
      final aus7 = _utilMaisProximo(e, p, -7, esc, vig);
      final aus25 = _utilMaisProximo(e, p, -25, esc, vig);
      final ajustado = _utilMaisProximo(e, p, -2, esc, vig);
      final atraso = _utilMaisProximo(e, p, -16, esc, vig);
      final invent = _utilMaisProximo(e, p, -8, esc, vig);
      final folgaExtra = _primeiraFolgaDepois(e, p, -24, esc, vig);

      for (var delta = -60; delta <= 0; delta++) {
        final dia = _dia(delta);
        final r = calcularEspelho(
          pessoa: p,
          inicio: dia,
          fim: dia,
          hoje: Exemplos.hoje,
          escalas: esc,
          vigencias: vig,
          feriados: fer,
          marcacoes: const [],
        );
        final tipo = r.dias.first.tipo;
        final jornadas = r.dias.first.jornadas;
        if (tipo == TipoDiaEspelho.feriado) continue;

        if (delta == 0 && tipo == TipoDiaEspelho.util && jornadas.isNotEmpty) {
          final ent = jornadas.first.entrada;
          lista.add(_mk(e, p, dia, ent, nsr++, humor: Humor.values[i % Humor.values.length]));
          continue;
        }

        if (folgaExtra != null && dia == folgaExtra) {
          for (final m in const [480, 720, 780, 910]) {
            lista.add(_mk(e, p, dia, m, nsr++));
          }
          continue;
        }

        if (tipo != TipoDiaEspelho.util || jornadas.isEmpty) continue;
        if (dia == aus7 || dia == aus25) continue;

        if (dia == invent) {
          final j0 = jornadas[0];
          final j1 = jornadas.length > 1 ? jornadas[1] : jornadas[0];
          lista.add(_mk(e, p, dia, j0.entrada - (i % 5), nsr++, humor: Humor.bom));
          lista.add(_mk(e, p, dia, j0.saida, nsr++));
          lista.add(_mk(e, p, dia, j1.entrada, nsr++));
          lista.add(_mk(e, p, dia, 22 * 60 + 30, nsr++, justificativa: 'FECHAMENTO DE INVENTÁRIO'));
          continue;
        }

        if (dia == atraso) {
          final j0 = jornadas[0];
          final j1 = jornadas.length > 1 ? jornadas[1] : jornadas[0];
          lista.add(_mk(e, p, dia, j0.entrada + 41, nsr++, humor: Humor.neutro));
          lista.add(_mk(e, p, dia, j0.saida, nsr++));
          lista.add(_mk(e, p, dia, j1.entrada, nsr++));
          lista.add(_mk(e, p, dia, j1.saida, nsr++));
          continue;
        }

        if (dia == ajustado) {
          final j0 = jornadas[0];
          final j1 = jornadas.length > 1 ? jornadas[1] : jornadas[0];
          lista.add(_mk(e, p, dia, j0.entrada, nsr++, humor: Humor.otimo));
          lista.add(_mk(e, p, dia, j0.saida, nsr++));
          lista.add(_mk(
            e,
            p,
            dia,
            j1.entrada,
            nsr++,
            ajustada: true,
            justificativa: 'ESQUECEU DE REGISTRAR O PONTO',
          ));
          continue;
        }

        // Dia útil comum: 4 marcações com variação determinística.
        final j0 = jornadas[0];
        final j1 = jornadas.length > 1 ? jornadas[1] : jornadas[0];
        final varPessoa = i * 3 + delta.abs();
        final ent = j0.entrada - (varPessoa % 9); // −8..0
        final volta = j1.entrada + (varPessoa % 4); // 0..3
        final sai = j1.saida - 2 + (varPessoa % 52); // −2..+49
        lista.add(_mk(e, p, dia, ent, nsr++, humor: Humor.values[(i + delta.abs()) % Humor.values.length]));
        lista.add(_mk(e, p, dia, j0.saida, nsr++));
        lista.add(_mk(e, p, dia, volta, nsr++));
        lista.add(_mk(e, p, dia, sai, nsr++));
      }
    }

    lista.sort((a, b) => a.quando.compareTo(b.quando));
    // Renumerar NSR em ordem de data/hora a partir de 18421.
    return [
      for (var i = 0; i < lista.length; i++)
        Marcacao(
          id: lista[i].id,
          pessoaId: lista[i].pessoaId,
          quando: lista[i].quando,
          nsr: 18421 + i,
          hash: _hashMarcacao(lista[i].quando, 18421 + i),
          humor: lista[i].humor,
          ajustada: lista[i].ajustada,
          justificativa: lista[i].justificativa,
          canal: lista[i].canal,
        ),
    ];
  }

  static Marcacao _mk(
    Empresa e,
    Pessoa p,
    DateTime dia,
    int minutos,
    int nsr, {
    Humor? humor,
    bool ajustada = false,
    String justificativa = '',
  }) {
    final quando = DateTime(dia.year, dia.month, dia.day, minutos ~/ 60, minutos % 60, nsr % 60);
    return Marcacao(
      id: '${e.id}-m-$nsr',
      pessoaId: p.id,
      quando: quando,
      nsr: nsr,
      hash: _hashMarcacao(quando, nsr),
      humor: humor,
      ajustada: ajustada,
      justificativa: justificativa,
    );
  }

  /// Ciências de exemplo. Pessoas com ponto, na ordem de [Exemplos.pessoas].
  static List<CienciaPonto> ciencias(Empresa e) {
    final ps = [for (final p in Exemplos.pessoas(e)) if (p.controlePonto) p];
    if (ps.isEmpty) return const [];
    Pessoa p(int i) => ps[i % ps.length];
    final hoje = Exemplos.hoje;
    DateTime quando(int dias, int h, int m) =>
        DateTime(hoje.year, hoje.month, hoje.day, h, m).subtract(Duration(days: dias));

    const resumoInc = 'Há marcações ausentes no dia de referência. Confira o Espelho e, se precisar, peça o ajuste.';
    return [
      CienciaPonto(
        id: 'c1',
        publicacao: publicacaoInconsistencias,
        pessoaId: p(0).id,
        nsc: 52,
        quando: quando(1, 9, 14),
        dispositivo: 'Chrome Desktop',
        resumo: resumoInc,
        horarioDispositivo: '09:14:00',
        fuso: 'America/Sao_Paulo',
        ip: '200.1.2.3',
        hash: 'a1b2c3d4e5f60718293a4b5c6d7e8f9012345678',
        versaoApp: 'web',
      ),
      CienciaPonto(
        id: 'c2',
        publicacao: 'Comunicado: escala de fim de ano',
        pessoaId: p(1).id,
        nsc: 51,
        quando: quando(3, 16, 42),
        dispositivo: 'Safari Mobile',
        resumo: 'A escala dos dias 24 e 31 sai nesta semana. Leia o comunicado e confirme a ciência.',
        horarioDispositivo: '16:41:00',
        fuso: 'America/Sao_Paulo',
        ip: '200.1.2.8',
        hash: 'b2c3d4e5f60718293a4b5c6d7e8f9012345678a1',
        versaoApp: '3.4.1',
      ),
      CienciaPonto(
        id: 'c3',
        publicacao: publicacaoInconsistencias,
        pessoaId: p(2).id,
        nsc: 50,
        quando: quando(5, 8, 5),
        dispositivo: 'Chrome Desktop',
        resumo: resumoInc,
        horarioDispositivo: '08:05:00',
        fuso: 'America/Sao_Paulo',
        ip: '200.1.2.11',
        hash: 'c3d4e5f60718293a4b5c6d7e8f9012345678a1b2',
        versaoApp: 'web',
      ),
      CienciaPonto(
        id: 'c4',
        publicacao: 'Política de banco de horas',
        pessoaId: p(3).id,
        nsc: 49,
        quando: quando(12, 11, 20),
        dispositivo: 'Edge Desktop',
        resumo: 'O saldo do banco fecha no último dia útil do mês. Dúvidas com o RH.',
        horarioDispositivo: '11:19:00',
        fuso: 'America/Sao_Paulo',
        ip: '200.1.2.4',
        hash: 'd4e5f60718293a4b5c6d7e8f9012345678a1b2c3',
        versaoApp: 'web',
      ),
    ];
  }

  static List<AlteracaoCadastro> alteracoes(Empresa e) {
    const indices = [0, 0, 5, 5, 6, 6];
    const tipos = [
      'Cadastro',
      'Cargo',
      'Escala',
      'Local de trabalho',
      'Cadastro',
      'Escala',
    ];
    const textos = [
      'Cadastro incluído na admissão',
      'Cargo ajustado no registro',
      'Escala atribuída',
      'Local de trabalho definido',
      'Dados do cadastro revisados',
      'Escala conferida',
    ];
    const dias = [60, 45, 30, 20, 12, 4];
    return [
      for (var n = 0; n < 6; n++)
        AlteracaoCadastro(
          id: '${e.id}-alt-${n + 1}',
          pessoaId: '${e.id}-${indices[n]}',
          quando: _dia(-dias[n]),
          tipo: tipos[n],
          quemId: '${e.id}-1',
          descricao: textos[n],
        ),
    ];
  }
}
