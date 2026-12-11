import '../exemplos.dart';
import 'agenda_ponto.dart';
import 'cadastros_ponto.dart';
import 'enums_ponto.dart';
import 'escalas_ponto.dart';
import '../../core/acesso/acesso.dart';

/// Cadastros fictícios do Ponto. Nomes de departamento e de local vêm de [Exemplos] e da empresa.
abstract final class PontoExemplos {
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
