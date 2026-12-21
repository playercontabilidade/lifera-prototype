import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/acesso/acesso.dart';
import '../core/acesso/modulo.dart';
import '../core/design_system/componentes/lf_marcadores.dart';
import '../core/design_system/lf_tokens.dart';
import 'modelos.dart';
import 'ponto/enums_ponto.dart';
import 'ponto/ponto_exemplos.dart';

/// Dados de exemplo (fictícios). Tudo em memória.
abstract final class Exemplos {
  static final hoje = DateTime.now();

  static final construtora = Empresa(
    id: 'horizonte',
    nome: 'Construtora Horizonte',
    unidades: const ['Sede Goiânia', 'Canteiro Jardim América'],
    contratados: const {
      Modulo.comunicacao,
      Modulo.publicacoes,
      Modulo.adminIntranet,
      Modulo.sobre,
      Modulo.diretorio,
      Modulo.aniversariantes,
      Modulo.agenda,
      Modulo.galeria,
      Modulo.biblioteca,
      Modulo.tarefas,
      Modulo.espelho,
      Modulo.bancoHoras,
      Modulo.ajustes,
      Modulo.atestados,
      Modulo.ferias,
      Modulo.humorometro,
      Modulo.pessoas,
      Modulo.escalas,
      Modulo.feriados,
      Modulo.substituicoes,
    },
  );

  static final redeVida = Empresa(
    id: 'redevida',
    nome: 'Rede Vida Farmácias',
    unidades: const ['Loja Centro', 'Centro de Distribuição'],
    contratados: {
      for (final m in Modulo.values)
        if (m.produto != Produto.nucleo && m.produto != Produto.intranet) m,
    },
    humorIdentificado: false,
  );

  static final empresas = [construtora, redeVida];

  /// Avisos do Ponto no Início sem Intranet (mockup F12).
  static const proximosPonto = <(IconData, String, String)>[
    (Icons.beach_access_outlined, 'Férias', 'Programação de 2027 aberta até 15/12'),
    (Icons.lock_clock_outlined, 'Fechamento do ponto', 'Novembro fecha em 05/12'),
    (Icons.event_busy_outlined, 'Feriado', '25/12 · Natal'),
  ];

  static const turnos = ['Comercial', 'Manhã', 'Tarde'];

  static List<String> departamentos(Empresa e) => e.id == 'horizonte'
      ? const ['Administrativo', 'Obras', 'Financeiro', 'RH', 'Comercial']
      : const ['Administrativo', 'Lojas', 'Financeiro', 'RH', 'Logística'];

  /// Quem está "logado" em cada perfil, por empresa (índice na lista de pessoas).
  static String idLogado(Empresa e, Perfil p) => '${e.id}-${switch (p) {
        Perfil.admin => 0,
        Perfil.rh => 1,
        Perfil.gestor => 4,
        Perfil.colaborador => 7,
      }}';

  // (nome, cargo, departamento índice, perfil, gestor índice, unidade índice, turno índice, situação)
  static const _horizonte = <(String, String, int, Perfil, int?, int, int, SituacaoPonto)>[
    ('Marina Couto', 'Gerente administrativa', 0, Perfil.admin, null, 0, 0, SituacaoPonto.presente),
    ('Paula Ribeiro', 'Analista de RH', 3, Perfil.rh, 0, 0, 0, SituacaoPonto.presente),
    ('Fernando Teles', 'Coordenador financeiro', 2, Perfil.gestor, 0, 0, 0, SituacaoPonto.presente),
    ('Luciana Prado', 'Gerente comercial', 4, Perfil.gestor, 0, 0, 0, SituacaoPonto.ferias),
    ('Ricardo Alves', 'Engenheiro de obras', 1, Perfil.gestor, 0, 1, 1, SituacaoPonto.presente),
    ('Camila Duarte', 'Assistente administrativa', 0, Perfil.colaborador, 0, 0, 0, SituacaoPonto.presente),
    ('Bruno Siqueira', 'Mestre de obras', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.presente),
    ('João Pedro Lima', 'Técnico de edificações', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.presente),
    ('Aline Moura', 'Analista financeira', 2, Perfil.colaborador, 2, 0, 0, SituacaoPonto.presente),
    ('Diego Nunes', 'Pedreiro', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.naoIniciou),
    ('Tatiane Rocha', 'Vendedora', 4, Perfil.colaborador, 3, 0, 0, SituacaoPonto.presente),
    ('Rafael Cardoso', 'Eletricista', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.presente),
    ('Sônia Batista', 'Recepcionista', 0, Perfil.colaborador, 0, 0, 2, SituacaoPonto.folga),
    ('Gustavo Pires', 'Almoxarife', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.presente),
    ('Helena Viana', 'Assistente de RH', 3, Perfil.colaborador, 1, 0, 0, SituacaoPonto.presente),
    ('Marcos Freitas', 'Servente', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.ausente),
    ('Patrícia Gomes', 'Analista de contas a pagar', 2, Perfil.colaborador, 2, 0, 0, SituacaoPonto.presente),
    ('Vinícius Barros', 'Encarregado de obras', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.presente),
    ('Renata Lopes', 'Consultora de vendas', 4, Perfil.colaborador, 3, 0, 0, SituacaoPonto.naoIniciou),
    ('Eduardo Melo', 'Carpinteiro', 1, Perfil.colaborador, 4, 1, 2, SituacaoPonto.presente),
    ('Juliana Araújo', 'Auxiliar financeira', 2, Perfil.colaborador, 2, 0, 0, SituacaoPonto.licenca),
    ('Thiago Castro', 'Operador de máquinas', 1, Perfil.colaborador, 4, 1, 1, SituacaoPonto.presente),
    ('Larissa Fonseca', 'Assistente comercial', 4, Perfil.colaborador, 3, 0, 0, SituacaoPonto.presente),
    ('André Monteiro', 'Motorista', 0, Perfil.colaborador, 0, 1, 1, SituacaoPonto.folga),
  ];

  static const _redeVida = <(String, String, int, Perfil, int?, int, int, SituacaoPonto)>[
    ('Cláudia Menezes', 'Diretora administrativa', 0, Perfil.admin, null, 0, 0, SituacaoPonto.presente),
    ('Beatriz Lacerda', 'Coordenadora de RH', 3, Perfil.rh, 0, 0, 0, SituacaoPonto.presente),
    ('Rodrigo Pacheco', 'Gerente financeiro', 2, Perfil.gestor, 0, 0, 0, SituacaoPonto.presente),
    ('Simone Farias', 'Supervisora de logística', 4, Perfil.gestor, 0, 1, 1, SituacaoPonto.presente),
    ('Leandro Queiroz', 'Gerente de loja', 1, Perfil.gestor, 0, 0, 1, SituacaoPonto.presente),
    ('Natália Ramos', 'Assistente administrativa', 0, Perfil.colaborador, 0, 0, 0, SituacaoPonto.presente),
    ('Felipe Andrade', 'Farmacêutico', 1, Perfil.colaborador, 4, 0, 1, SituacaoPonto.presente),
    ('Isabela Martins', 'Atendente de farmácia', 1, Perfil.colaborador, 4, 0, 2, SituacaoPonto.presente),
    ('Caio Moreira', 'Conferente', 4, Perfil.colaborador, 3, 1, 1, SituacaoPonto.naoIniciou),
    ('Vanessa Coelho', 'Analista financeira', 2, Perfil.colaborador, 2, 0, 0, SituacaoPonto.presente),
    ('Otávio Brandão', 'Estoquista', 4, Perfil.colaborador, 3, 1, 1, SituacaoPonto.presente),
    ('Priscila Neves', 'Caixa', 1, Perfil.colaborador, 4, 0, 2, SituacaoPonto.presente),
    ('Henrique Dias', 'Farmacêutico', 1, Perfil.colaborador, 4, 0, 2, SituacaoPonto.folga),
    ('Mariana Azevedo', 'Analista de RH', 3, Perfil.colaborador, 1, 0, 0, SituacaoPonto.presente),
    ('Gabriel Teixeira', 'Motorista', 4, Perfil.colaborador, 3, 1, 1, SituacaoPonto.presente),
    ('Letícia Campos', 'Atendente de farmácia', 1, Perfil.colaborador, 4, 0, 1, SituacaoPonto.ferias),
    ('Samuel Rezende', 'Auxiliar de logística', 4, Perfil.colaborador, 3, 1, 2, SituacaoPonto.presente),
    ('Carolina Vieira', 'Assistente financeira', 2, Perfil.colaborador, 2, 0, 0, SituacaoPonto.presente),
    ('Matheus Correia', 'Balconista', 1, Perfil.colaborador, 4, 0, 1, SituacaoPonto.ausente),
    ('Amanda Lima', 'Atendente de farmácia', 1, Perfil.colaborador, 4, 0, 2, SituacaoPonto.presente),
    ('Paulo Henrique Sá', 'Separador', 4, Perfil.colaborador, 3, 1, 1, SituacaoPonto.presente),
    ('Bianca Torres', 'Caixa', 1, Perfil.colaborador, 4, 0, 1, SituacaoPonto.presente),
    ('Lucas Ferraz', 'Analista de compras', 0, Perfil.colaborador, 0, 0, 0, SituacaoPonto.naoIniciou),
    ('Elaine Souza', 'Recepcionista', 0, Perfil.colaborador, 0, 0, 0, SituacaoPonto.presente),
  ];

  static int _diaNoMes(int delta) {
    final ultimo = DateTime(hoje.year, hoje.month + 1, 0).day;
    return (hoje.day + delta).clamp(1, ultimo);
  }

  static List<Pessoa> pessoas(Empresa e) {
    final base = e.id == 'horizonte' ? _horizonte : _redeVida;
    final deps = departamentos(e);
    final dominio = e.id == 'horizonte' ? 'horizonte.com.br' : 'redevida.com.br';
    // Aniversários no mês atual: índices 5 (hoje), 9 (+3 dias), 2 (+9), 16 (-5).
    const aniversarioDelta = {5: 0, 9: 3, 2: 9, 16: -5};
    // Tempo de casa no mês atual: índices 1, 11, 20.
    const tempoDeCasa = {1: 4, 11: 2, 20: 1};
    return [
      for (var i = 0; i < base.length; i++)
        () {
          final r = base[i];
          final partes = r.$1.toLowerCase().split(' ');
          final mesOutro = ((hoje.month + i) % 12) + 1 == hoje.month ? (hoje.month % 12) + 1 : ((hoje.month + i) % 12) + 1;
          final nasc = aniversarioDelta.containsKey(i)
              ? DateTime(1980 + (i * 3) % 22, hoje.month, _diaNoMes(aniversarioDelta[i]!))
              : DateTime(1980 + (i * 3) % 22, mesOutro, 1 + (i * 7) % 27);
          final ingresso = tempoDeCasa.containsKey(i)
              ? DateTime(hoje.year - tempoDeCasa[i]!, hoje.month, _diaNoMes(i - 10))
              : DateTime(2015 + i % 10, mesOutro, 1 + (i * 5) % 27);
          final id = '${e.id}-$i';
          final email = '${semAcento(partes.first)}.${semAcento(partes.last)}@$dominio';
          final externo = r.$6 == 1;
          final inativo = id == 'horizonte-15' || id == 'redevida-18';
          final plantao = id == 'horizonte-23' || id == 'redevida-14';
          final campos = <String, String>{'${e.id}-camp-uniforme': const ['P', 'M', 'G', 'GG'][i % 4]};
          if (r.$3 == 1) campos['${e.id}-camp-cnh'] = i % 3 == 0 ? 'sim' : 'nao';
          return Pessoa(
            id: id,
            nome: r.$1,
            cargo: r.$2,
            departamento: deps[r.$3],
            unidade: e.unidades[r.$6],
            turno: turnos[r.$7],
            email: email,
            ramal: '${2100 + i * 3}',
            matricula: '${e.id == 'horizonte' ? 'HZ' : 'RV'}${(1040 + i * 17).toString().padLeft(5, '0')}',
            ingresso: ingresso,
            nascimento: nasc,
            situacao: r.$8,
            perfil: r.$4,
            gestorId: r.$5 == null ? null : '${e.id}-${r.$5}',
            cpf: '000.000.${(100 + i).toString().padLeft(3, '0')}-00',
            telefone: '(62) 90000-${1000 + i}',
            login: email.split('@').first,
            salario: 3200.0 + (i * 370) % 9000,
            alertaForaDoRaio: !externo,
            departamentoId: PontoExemplos.idDepartamento(e, r.$3),
            cargoId: idCargo(e, r.$3, r.$2),
            localId: PontoExemplos.idLocal(e, r.$6),
            escalaId: plantao ? PontoExemplos.idEscalaPlantao(e) : PontoExemplos.idEscalaDoTurno(e, r.$7),
            dataInicio: ingresso,
            dataDesligamento: inativo ? hoje.subtract(const Duration(days: 40)) : null,
            motivoDesligamentoId: id == 'horizonte-15' ? 'mot-1' : id == 'redevida-18' ? 'mot-8' : null,
            modalidade: i == 2 || i == 4 || i == 8 ? Modalidade.hibrido : Modalidade.presencial,
            regime: Regime.clt,
            canais: externo
                ? const {CanalPonto.aplicativoMobile, CanalPonto.quiosque}
                : const {CanalPonto.aplicativoMobile, CanalPonto.navegadorDesktop},
            campos: campos,
            cadastro: inativo ? SituacaoCadastro.inativo : SituacaoCadastro.ativo,
          );
        }(),
    ];
  }

  static String idCargo(Empresa e, int departamentoIndice, String cargo) =>
      '${e.id}' '-car-$departamentoIndice-${semAcento(cargo).toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}';

  static String semAcento(String s) {
    const de = 'áàâãéêíóôõúçü';
    const para = 'aaaaeeiooouCu';
    final b = StringBuffer();
    for (final c in s.split('')) {
      final i = de.indexOf(c);
      b.write(i >= 0 ? para[i].toLowerCase() : c);
    }
    return b.toString();
  }

  static List<Comunicado> comunicados(Empresa e) {
    final pessoasIds = pessoas(e).map((p) => p.id).toList();
    final rh = '${e.id}-1';
    final admin = '${e.id}-0';
    final obras = e.id == 'horizonte' ? 'Obras' : 'Lojas';
    DateTime dias(int n, [int h = 9]) => DateTime(hoje.year, hoje.month, hoje.day - n, h, 30);
    return [
      Comunicado(
        id: 'c1',
        titulo: 'Feriado de 20 de novembro: escala especial',
        resumo: 'Confira quem trabalha no feriado e como fica a compensação no banco de horas.',
        conteudo:
            'No feriado, as equipes de $obras seguem a escala especial publicada pelo gestor de cada área. Quem trabalhar terá as horas lançadas automaticamente no banco de horas, com adicional de 100%.\n\nAs demais áreas não terão expediente. Em caso de dúvida, procure o RH.',
        categoria: CategoriaComunicado.ponto,
        autorId: rh,
        publicadoEm: dias(0, 8),
        fixado: true,
        exigeConfirmacao: true,
        confirmaramIds: pessoasIds.take(14).toSet(),
      ),
      Comunicado(
        id: 'c2',
        titulo: 'Novo prazo para ajustes de ponto',
        resumo: 'A partir de dezembro, ajustes de marcação devem ser pedidos em até 3 dias úteis.',
        conteudo:
            'Para fecharmos o ponto a tempo da folha, os pedidos de ajuste de marcação passam a ter prazo de 3 dias úteis a partir da data da marcação. Pedidos fora do prazo precisarão de aprovação do RH.',
        categoria: CategoriaComunicado.rh,
        autorId: rh,
        publicadoEm: dias(1, 10),
        exigeConfirmacao: true,
        confirmaramIds: pessoasIds.skip(3).take(9).toSet(),
      ),
      Comunicado(
        id: 'c3',
        titulo: 'Confraternização de fim de ano',
        resumo: 'Dia 12/12, às 19h. Confirme sua presença até sexta-feira.',
        conteudo: 'A confraternização será no dia 12 de dezembro, às 19h, no salão de eventos. Leve sua família! Confirme presença com o RH até sexta-feira.',
        categoria: CategoriaComunicado.evento,
        autorId: admin,
        publicadoEm: dias(2, 15),
      ),
      Comunicado(
        id: 'c4',
        titulo: 'Campanha de vacinação contra a gripe',
        resumo: 'Vacinação gratuita na unidade, na próxima terça e quarta.',
        conteudo: 'Em parceria com o plano de saúde, teremos vacinação gratuita contra a gripe na próxima terça e quarta, das 9h às 16h. Leve um documento com foto.',
        categoria: CategoriaComunicado.noticia,
        autorId: rh,
        publicadoEm: dias(4, 11),
      ),
      Comunicado(
        id: 'c5',
        titulo: 'Troca do uniforme da equipe de $obras',
        resumo: 'Retirada dos novos uniformes com o almoxarifado.',
        conteudo: 'Os novos uniformes já estão disponíveis. Retire o seu com o almoxarifado apresentando o crachá.',
        categoria: CategoriaComunicado.aviso,
        autorId: '${e.id}-4',
        publicadoEm: dias(6, 14),
        publico: Publico(TipoPublico.departamento, obras),
      ),
      Comunicado(
        id: 'c6',
        titulo: 'Bem-vindos aos novos colegas',
        resumo: 'Três pessoas entraram no time este mês. Dê as boas-vindas!',
        conteudo: 'Este mês recebemos três novos colegas. Passe para dar as boas-vindas e ajude na integração!',
        categoria: CategoriaComunicado.rh,
        autorId: rh,
        publicadoEm: dias(9, 9),
      ),
    ];
  }

  static List<Notificacao> notificacoes(Empresa e, Perfil p) => [
        if (p.gereEquipe)
          const Notificacao(titulo: '3 ajustes de ponto aguardam sua aprovação', quando: 'há 20 min', produto: Produto.pontoAgil, caminho: '/m/ajustes'),
        const Notificacao(titulo: 'Novo comunicado: feriado de 20 de novembro', quando: 'há 1 h', produto: Produto.intranet, caminho: '/comunicacao/c1'),
        if (p == Perfil.colaborador)
          const Notificacao(titulo: 'Seu ajuste de 18/11 foi recusado', quando: 'ontem', produto: Produto.pontoAgil, caminho: '/m/ajustes'),
        if (e.contratados.contains(Modulo.oportunidadesInternas))
          const Notificacao(titulo: 'Nova oportunidade interna: Supervisor', quando: 'ontem', produto: Produto.recrutamento, caminho: '/m/oportunidades-internas', lida: true),
        const Notificacao(titulo: 'Hoje é aniversário de um colega', quando: 'hoje', produto: Produto.intranet, caminho: '/aniversariantes', lida: true),
      ];

  static JornadaHoje jornada(Pessoa p) => JornadaHoje(
        escala: p.turno == 'Manhã' ? '06:00 – 14:20 · 6x1' : p.turno == 'Tarde' ? '14:00 – 22:20 · 6x1' : '08:00 – 18:00 · 5x2',
        marcacoes: p.turno == 'Manhã' ? const ['05:57', '10:02', '11:01'] : const ['07:58', '12:03'],
        proxima: p.turno == 'Manhã' ? 'Saída às 14:20' : 'Volta do almoço às 13:03',
        horasFeitas: p.turno == 'Manhã' ? '5h04' : '4h05',
        horasPrevistas: '8h48',
      );

  static String saldoBanco(Pessoa p) => p.id.hashCode.isEven ? '+12h30' : '-02h15';

  static List<Pendencia> pendencias(Perfil p) => switch (p) {
        Perfil.colaborador => const [
            Pendencia(titulo: 'Ajuste de 18/11 recusado', detalhe: 'Motivo: falta comprovante. Envie de novo.', modulo: Modulo.ajustes, tom: LfTom.erro),
          ],
        Perfil.gestor => const [
            Pendencia(titulo: '3 ajustes para aprovar', detalhe: 'Mais antigo há 2 dias', modulo: Modulo.ajustes, tom: LfTom.aviso),
            Pendencia(titulo: '1 atestado para validar', detalhe: 'Enviado hoje às 08:12', modulo: Modulo.atestados, tom: LfTom.aviso),
            Pendencia(titulo: '2 pedidos de férias', detalhe: 'Janeiro e fevereiro', modulo: Modulo.ferias, tom: LfTom.info),
          ],
        _ => const [
            Pendencia(titulo: '7 ajustes para aprovar', detalhe: 'Em 3 equipes', modulo: Modulo.ajustes, tom: LfTom.aviso),
            Pendencia(titulo: '12 espelhos sem assinatura', detalhe: 'Competência de outubro', modulo: Modulo.fechamento, tom: LfTom.erro),
            Pendencia(titulo: '2 atestados para validar', detalhe: 'Enviados hoje', modulo: Modulo.atestados, tom: LfTom.aviso),
          ],
      };

  static const oportunidades = [
    Oportunidade(cargo: 'Supervisor de equipe', departamento: 'Operações', unidade: 'Unidade principal', encerraEm: 'encerra em 5 dias'),
    Oportunidade(cargo: 'Analista de RH pleno', departamento: 'RH', unidade: 'Sede', encerraEm: 'encerra em 12 dias'),
  ];

  /// Humor da semana: contagem por humor + não informou.
  static Map<Humor?, int> humorSemana(Empresa e) => e.id == 'horizonte'
      ? {Humor.otimo: 38, Humor.bom: 31, Humor.neutro: 14, Humor.ruim: 6, null: 11}
      : {Humor.otimo: 44, Humor.bom: 29, Humor.neutro: 12, Humor.ruim: 4, null: 11};

  static Map<String, double> humorPorDepartamento(Empresa e) {
    final deps = departamentos(e);
    const valores = [0.82, 0.64, 0.75, 0.88, 0.71];
    return {for (var i = 0; i < deps.length; i++) deps[i]: valores[i]};
  }

  /// Abaixo disso, o departamento some no modo anônimo.
  static const minimoGrupoAnonimo = 5;

  static double ruidoHumor(int a, int b) {
    final x = math.sin(a * 12.9898 + b * 78.233) * 43758.5453;
    return x - x.floorToDouble();
  }

  /// Média diária (1 a 5). [semente] muda por departamento ou pessoa.
  static List<double> serieHumor(int dias, int semente, {double base = 3.4}) => [
        for (var i = 0; i < dias; i++)
          (base + 0.5 * math.sin((i + semente) / 3.1) + (ruidoHumor(i, semente) - 0.5) * 0.9 - (i % 13 == 7 ? 0.9 : 0))
              .clamp(1.0, 5.0),
      ];

  /// Contagens por humor a partir de uma série. `null` é "não informou".
  static Map<Humor?, int> distribuicaoHumor(List<double> serie, int porDia) {
    final m = {for (final h in Humor.values) h: 0, null: 0};
    for (var i = 0; i < serie.length; i++) {
      for (var k = 0; k < porDia; k++) {
        final r = ruidoHumor(i, k + 7);
        if (r < 0.1) {
          m[null] = m[null]! + 1;
          continue;
        }
        final v = (serie[i] + (r - 0.5) * 2.2).round().clamp(1, 5);
        final h = Humor.values[v - 1];
        m[h] = m[h]! + 1;
      }
    }
    return m;
  }

  /// Percentual Bom + Ótimo sobre as respostas com humor.
  static int positivoHumor(Map<Humor?, int> d) {
    final t = d.entries.where((e) => e.key != null).fold<int>(0, (a, e) => a + e.value);
    return t == 0 ? 0 : ((d[Humor.bom]! + d[Humor.otimo]!) * 100 / t).round();
  }

  /// Três ou mais dias seguidos com nota Ruim ou Muito ruim.
  static bool sequenciaRuim(List<double> serie) {
    var n = 0;
    for (final v in serie) {
      if (v.round().clamp(1, 5) <= 2) {
        if (++n >= 3) return true;
      } else {
        n = 0;
      }
    }
    return false;
  }

  /// Últimas 8 semanas do Humorômetro (F8).
  static List<(String, Map<Humor?, int>)> humorSemanas(Empresa e) {
    final base = e.id == 'horizonte'
        ? const <(String, Map<Humor?, int>)>[
            ('06/10', {Humor.otimo: 30, Humor.bom: 30, Humor.neutro: 20, Humor.ruim: 10, null: 10}),
            ('13/10', {Humor.otimo: 32, Humor.bom: 29, Humor.neutro: 19, Humor.ruim: 9, null: 11}),
            ('20/10', {Humor.otimo: 28, Humor.bom: 27, Humor.neutro: 22, Humor.ruim: 13, null: 10}),
            ('27/10', {Humor.otimo: 33, Humor.bom: 30, Humor.neutro: 18, Humor.ruim: 8, null: 11}),
            ('03/11', {Humor.otimo: 35, Humor.bom: 29, Humor.neutro: 17, Humor.ruim: 8, null: 11}),
            ('10/11', {Humor.otimo: 34, Humor.bom: 31, Humor.neutro: 16, Humor.ruim: 8, null: 11}),
            ('17/11', {Humor.otimo: 33, Humor.bom: 32, Humor.neutro: 16, Humor.ruim: 7, null: 12}),
            ('24/11', {Humor.otimo: 38, Humor.bom: 31, Humor.neutro: 14, Humor.ruim: 6, null: 11}),
          ]
        : const <(String, Map<Humor?, int>)>[
            ('06/10', {Humor.otimo: 36, Humor.bom: 28, Humor.neutro: 18, Humor.ruim: 8, null: 10}),
            ('13/10', {Humor.otimo: 38, Humor.bom: 28, Humor.neutro: 17, Humor.ruim: 7, null: 10}),
            ('20/10', {Humor.otimo: 35, Humor.bom: 27, Humor.neutro: 20, Humor.ruim: 9, null: 9}),
            ('27/10', {Humor.otimo: 40, Humor.bom: 28, Humor.neutro: 16, Humor.ruim: 6, null: 10}),
            ('03/11', {Humor.otimo: 41, Humor.bom: 29, Humor.neutro: 15, Humor.ruim: 5, null: 10}),
            ('10/11', {Humor.otimo: 42, Humor.bom: 29, Humor.neutro: 14, Humor.ruim: 5, null: 10}),
            ('17/11', {Humor.otimo: 43, Humor.bom: 29, Humor.neutro: 13, Humor.ruim: 5, null: 10}),
            ('24/11', {Humor.otimo: 44, Humor.bom: 29, Humor.neutro: 12, Humor.ruim: 4, null: 11}),
          ];
    return base;
  }

  /// Motivos citados na semana (motivo, total, ajudou).
  static List<(String, int, bool)> humorMotivos(Empresa e) => const [
        ('Equipe', 34, true),
        ('Reconhecimento', 21, true),
        ('Carga de trabalho', 18, false),
        ('Liderança', 12, true),
        ('Horário / escala', 9, false),
        ('Saúde', 6, false),
      ];

  /// Passos "Como funciona" do Conheça (F9). Genérico se o módulo não tiver texto próprio.
  static List<(String, String)> comoFunciona(Modulo m) => switch (m) {
        Modulo.escalas => const [
              ('O RH monta as escalas', 'Escolha o modelo (5x2, 6x1, 12x36) e aplique por turno ou unidade.'),
              ('Cada pessoa vê a sua', 'A escala aparece no Início e no Espelho de ponto, com aviso de mudança.'),
              ('Trocas com aprovação', 'O colaborador pede, o gestor aprova e o ponto se ajusta sozinho.'),
            ],
        Modulo.avaliacao => const [
              ('Defina o ciclo', 'Escolha períodos, critérios e quem avalia quem.'),
              ('Coleta as respostas', 'Gestores e pares respondem no prazo, com lembretes automáticos.'),
              ('Veja o resultado', 'Relatórios por pessoa e equipe, prontos para a conversa de feedback.'),
            ],
        Modulo.vagas => const [
              ('Publique a vaga', 'Descreva o cargo, os requisitos e o prazo de inscrição.'),
              ('Receba candidaturas', 'Currículos e triagem inicial ficam num só lugar.'),
              ('Avance no funil', 'Marque etapas e combine entrevistas com o time.'),
            ],
        _ => const [
              ('Ativação com a sua empresa', 'A equipe Lifera configura o módulo com os dados e regras da sua operação.'),
              ('Treinamento da equipe', 'Gestores e RH aprendem o fluxo em uma sessão curta, com material de apoio.'),
              ('Uso no dia a dia', 'O módulo aparece no menu e passa a fazer parte da rotina de quem precisa.'),
            ],
      };

  /// % positivo por departamento nas últimas 4 semanas (F8 mapa de calor).
  static Map<String, List<double>> humorDepartamentoSemanas(Empresa e) {
    final atual = humorPorDepartamento(e);
    const deltas = [-0.09, -0.05, -0.02, 0.0];
    final out = <String, List<double>>{};
    var i = 0;
    for (final entrada in atual.entries) {
      out[entrada.key] = [
        for (final d in deltas) (entrada.value + d * (i.isEven ? 1 : -0.6)).clamp(0.0, 1.0),
      ];
      i++;
    }
    return out;
  }

  static DateTime _h(int dias, int hora, [int min = 0]) {
    final h = hoje;
    return DateTime(h.year, h.month, h.day - dias, hora, min);
  }

  /// Feed do mural (sem post de aniversário — aniversário fica na lateral).
  /// As 9 publicações do mockup V2, com datas relativas a hoje. Autor 1 = RH; 4 = gestor de Obras.
  static List<PublicacaoProgramada> publicacoesProgramadas(Empresa e) {
    final h = hoje;
    DateTime d(int dias, int hora, [int min = 0]) => DateTime(h.year, h.month, h.day + dias, hora, min);
    final rh = '${e.id}-1';
    final gestor = '${e.id}-4';
    final obras = Publico(TipoPublico.departamento, departamentos(e)[1]);
    PublicacaoProgramada pub(int n, TipoPublicacao t, String titulo, DateTime? q, StatusPublicacao st,
            {bool mural = false, String? autor, Publico publico = const Publico.todos(), int vistos = 0}) =>
        PublicacaoProgramada(
          id: '${e.id}-pub-$n',
          tipo: t,
          titulo: titulo,
          texto: titulo,
          autorId: autor ?? rh,
          status: st,
          quando: q,
          publico: publico,
          noMural: mural,
          muralAte: mural && q != null ? q.add(const Duration(days: 7)) : null,
          vistos: vistos,
        );
    return [
      pub(1, TipoPublicacao.aviso, 'Horário especial no próximo feriado', d(1, 8), StatusPublicacao.programada, mural: true),
      pub(2, TipoPublicacao.evento, 'Confraternização: confirme sua presença', d(2, 9), StatusPublicacao.programada, mural: true),
      pub(3, TipoPublicacao.noticia, 'Novo benefício: vale-academia', d(4, 10), StatusPublicacao.programada),
      pub(4, TipoPublicacao.aviso, 'Troca de EPI na próxima segunda', d(5, 7), StatusPublicacao.programada, autor: gestor, publico: obras),
      pub(5, TipoPublicacao.reconhecimento, 'Destaque do mês: equipe Comercial', d(8, 9), StatusPublicacao.programada, mural: true),
      pub(6, TipoPublicacao.fotos, 'Fotos da confraternização', d(-1, 21, 40), StatusPublicacao.publicada, mural: true, vistos: 18),
      pub(7, TipoPublicacao.noticia, 'Campanha de vacinação contra a gripe', d(-7, 11, 30), StatusPublicacao.publicada, vistos: 21),
      pub(8, TipoPublicacao.aviso, 'Troca do uniforme da equipe de Obras', d(-9, 14, 30), StatusPublicacao.publicada, publico: obras, vistos: 9),
      pub(9, TipoPublicacao.noticia, 'Resultado da pesquisa de clima', null, StatusPublicacao.rascunho),
    ];
  }

  static List<Publicacao> publicacoes(Empresa e, List<Comunicado> comunicados) {
    final id = e.id;
    Comunicado? c(String cid) {
      for (final x in comunicados) {
        if (x.id == cid) return x;
      }
      return null;
    }

    return [
      if (c('c1') != null)
        Publicacao(id: 'p1', tipo: TipoPost.comunicado, autorId: '$id-1', quando: c('c1')!.publicadoEm, comunicado: c('c1'), curtidas: 18, aplausos: 4, comentarios: 6),
      Publicacao(
        id: 'p3',
        tipo: TipoPost.fotos,
        autorId: '$id-1',
        quando: _h(1, 21, 40),
        texto: 'Que noite! Obrigada a todos que vieram na confraternização. Mais fotos na Galeria.',
        fotos: fotosConfra,
        curtidas: 24,
        aplausos: 11,
        comentarios: 6,
      ),
      Publicacao(
        id: 'p-enquete',
        tipo: TipoPost.enquete,
        autorId: '$id-1',
        quando: _h(0, 9, 10),
        pergunta: 'Qual programação vocês preferem para o encontro de fim de ano?',
        opcoes: const [
          ('Churrasco no clube', 14),
          ('Jantar em restaurante', 9),
          ('Passeio de um dia', 6),
          ('Tanto faz', 3),
        ],
        encerraEm: '2 dias',
        curtidas: 5,
        aplausos: 2,
        comentarios: 4,
      ),
      Publicacao(
        id: 'p2',
        tipo: TipoPost.reconhecimento,
        autorId: '$id-4',
        quando: _h(0, 7, 40),
        alvoIds: ['$id-6', '$id-13'],
        valor: 'Trabalho em equipe',
        texto: 'Fecharam a concretagem do bloco B um dia antes do prazo, sem nenhum acidente. Obrigado, time!',
        curtidas: 27,
        aplausos: 15,
        comentarios: 9,
      ),
      Publicacao(
        id: 'p7',
        tipo: TipoPost.fotos,
        autorId: '$id-3',
        quando: _h(3, 16, 20),
        texto: 'Bloco B com a laje concretada dentro do prazo. Parabéns, equipe!',
        fotos: fotosObra,
        curtidas: 31,
        aplausos: 14,
        comentarios: 5,
      ),
      if (c('c2') != null)
        Publicacao(id: 'p4', tipo: TipoPost.comunicado, autorId: '$id-1', quando: c('c2')!.publicadoEm, comunicado: c('c2'), curtidas: 9, aplausos: 0, comentarios: 3),
      Publicacao(
        id: 'p5',
        tipo: TipoPost.boasVindas,
        autorId: '$id-1',
        quando: _h(1, 9, 15),
        alvoIds: ['$id-22', '$id-23', '$id-19'],
        texto: 'Três pessoas chegaram ao time esta semana. Passe para dar as boas-vindas!',
        curtidas: 22,
        aplausos: 8,
        comentarios: 11,
      ),
      if (c('c3') != null)
        Publicacao(id: 'p6', tipo: TipoPost.comunicado, autorId: '$id-0', quando: c('c3')!.publicadoEm, comunicado: c('c3'), curtidas: 40, aplausos: 21, comentarios: 17),
    ];
  }

  static List<Evento> eventos() {
    final h = hoje;
    DateTime d(int n) => DateTime(h.year, h.month, h.day + n);
    return [
      Evento(id: 'e-hist1', titulo: 'Vistoria do Bloco B', data: d(-12), hora: '08:30', local: 'Obra Bloco B', vao: 6, cor: LfCores.neutro, inicio: 8.5, fim: 10, organizadorId: 'horizonte-4'),
      Evento(id: 'e-hist2', titulo: 'Aniversariantes do mês', data: d(-5), hora: '16:00', local: 'Copa', vao: 22, cor: LfCores.secundariaTexto, inicio: 16, fim: 17, organizadorId: 'horizonte-1'),
      Evento(id: 'e-hoje', titulo: 'Reunião de obra semanal', data: d(0), hora: '10:00', local: 'Sala de reunião 1', vao: 9, cor: LfCores.primaria, inicio: 10, fim: 11, organizadorId: 'horizonte-4', salaIdx: 0, pedeConfirmacao: true),
      Evento(id: 'e-ama', titulo: 'Café com a diretoria', data: d(1), hora: '15:00', local: 'Auditório', vao: 30, cor: LfCores.moldura2, inicio: 15, fim: 17, organizadorId: 'horizonte-0', salaIdx: 3),
      Evento(id: 'e1', titulo: 'Integração de novos colaboradores', data: d(2), hora: '09:00', local: 'Sala de treinamento', vao: 8, cor: LfCores.secundariaTexto, inicio: 9, fim: 12, organizadorId: 'horizonte-1', salaIdx: 2, pedeConfirmacao: true),
      Evento(id: 'e2', titulo: 'Treinamento de segurança (NR-35)', data: d(6), hora: '14:00', local: 'Canteiro Jardim América', vao: 21, cor: LfCores.avisoTexto, inicio: 14, fim: 17, organizadorId: 'horizonte-4'),
      Evento(id: 'e3', titulo: 'Confraternização de fim de ano', data: DateTime(h.year, 12, 12), hora: '19:00', local: 'Salão de eventos', vao: 64, cor: LfCores.erroTexto, inicio: 19, fim: 23, organizadorId: 'horizonte-0', pedeConfirmacao: true),
    ];
  }

  static List<FotoExemplo> _fotosAlbum(String base, List<(IconData, Color, Color)> cores, int n) => [
        for (var i = 0; i < n; i++)
          FotoExemplo('$base · foto ${i + 1}', cores[i % cores.length].$1, cores[i % cores.length].$2, cores[i % cores.length].$3),
      ];

  static List<Album> albuns(Empresa e) {
    final id = e.id;
    return [
      Album(
        id: 'gal-1',
        titulo: 'Confraternização de fim de ano 2025',
        categoria: 'Eventos',
        quando: 'dez. de 2025',
        eventoId: 'e3',
        autorId: '$id-1',
        fotos: _fotosAlbum('Confraternização', const [
          (Icons.celebration_outlined, LfCores.primaria, LfCores.primaria2),
          (Icons.groups_outlined, LfCores.secundariaTexto, LfCores.secundaria),
          (Icons.emoji_events_outlined, LfCores.avisoTexto, LfCores.aviso),
          (Icons.photo_camera_outlined, LfCores.moldura2, LfCores.primaria2),
        ], 12),
      ),
      Album(
        id: 'gal-2',
        titulo: 'Entrega do Bloco B',
        categoria: 'Obras',
        quando: 'nov. de 2026',
        autorId: '$id-4',
        fotos: _fotosAlbum('Bloco B', const [
          (Icons.construction_outlined, LfCores.neutro, LfCores.bordaForte),
          (Icons.engineering_outlined, LfCores.avisoTexto, LfCores.aviso),
          (Icons.apartment_outlined, LfCores.moldura2, LfCores.primaria2),
        ], 8),
      ),
      Album(
        id: 'gal-3',
        titulo: 'Integração de novos colaboradores',
        categoria: 'Equipe',
        quando: 'nov. de 2026',
        eventoId: 'e1',
        autorId: '$id-1',
        fotos: _fotosAlbum('Integração', const [
          (Icons.waving_hand_outlined, LfCores.primaria, LfCores.primaria2),
          (Icons.school_outlined, LfCores.secundariaTexto, LfCores.secundaria),
        ], 6),
      ),
      Album(
        id: 'gal-4',
        titulo: 'Treinamento NR-35',
        categoria: 'Equipe',
        quando: 'out. de 2026',
        eventoId: 'e2',
        autorId: '$id-4',
        fotos: _fotosAlbum('NR-35', const [
          (Icons.health_and_safety_outlined, LfCores.avisoTexto, LfCores.aviso),
          (Icons.engineering_outlined, LfCores.neutro, LfCores.bordaForte),
        ], 9),
      ),
      Album(
        id: 'gal-5',
        titulo: 'Outubro Rosa',
        categoria: 'Eventos',
        quando: 'out. de 2026',
        autorId: '$id-1',
        fotos: _fotosAlbum('Outubro Rosa', const [
          (Icons.favorite_border, LfCores.erroTexto, LfCores.erro),
          (Icons.groups_outlined, LfCores.primaria, LfCores.primaria2),
        ], 5),
      ),
      Album(
        id: 'gal-6',
        titulo: 'Obra Jardim América · fundação',
        categoria: 'Obras',
        quando: 'set. de 2026',
        autorId: '$id-4',
        fotos: _fotosAlbum('Jardim América', const [
          (Icons.foundation_outlined, LfCores.neutro, LfCores.bordaForte),
          (Icons.construction_outlined, LfCores.avisoTexto, LfCores.aviso),
        ], 7),
      ),
    ];
  }

  static const salas = [
    Sala(nome: 'Sala de reunião 1', capacidade: 8, recursos: 'TV, videoconferência', quemPodeReservar: 'Todos', limiteHoras: 2),
    Sala(nome: 'Sala de reunião 2', capacidade: 6, recursos: 'TV', quemPodeReservar: 'Todos', limiteHoras: 2),
    Sala(nome: 'Sala de treinamento', capacidade: 20, recursos: 'Projetor, 20 cadeiras', quemPodeReservar: 'RH e gestores', limiteHoras: 4),
    Sala(nome: 'Auditório', capacidade: 60, recursos: 'Som, projetor, palco', quemPodeReservar: 'Só RH', limiteHoras: 8),
  ];

  static List<Reserva> reservas() {
    final dia = DateTime(hoje.year, hoje.month, hoje.day);
    return [
      Reserva(id: 'r1', salaIdx: 0, dia: dia, inicio: 10, fim: 11, assunto: 'Reunião de obra semanal', autorId: 'horizonte-4'),
      Reserva(id: 'r2', salaIdx: 0, dia: dia, inicio: 14, fim: 15.5, assunto: 'Fornecedores de aço', autorId: 'horizonte-2'),
      Reserva(id: 'r3', salaIdx: 1, dia: dia, inicio: 9, fim: 10, assunto: 'Entrevista', autorId: 'horizonte-1'),
      Reserva(id: 'r4', salaIdx: 1, dia: dia, inicio: 16, fim: 17, assunto: 'Alinhamento comercial', autorId: 'horizonte-3'),
      Reserva(id: 'r5', salaIdx: 2, dia: dia, inicio: 8, fim: 12, assunto: 'Integração', autorId: 'horizonte-1'),
      Reserva(id: 'r6', salaIdx: 3, dia: dia, inicio: 15, fim: 17, assunto: 'Café com a diretoria', autorId: 'horizonte-0'),
      Reserva(id: 'r7', salaIdx: 1, dia: dia, inicio: 11, fim: 12, assunto: 'Revisão do orçamento', autorId: 'horizonte-7'),
    ];
  }

  static List<(String pessoaId, int feitas)> emIntegracao(Empresa e) => [
        ('${e.id}-5', 11),
        ('${e.id}-9', 6),
        ('${e.id}-16', 3),
        ('${e.id}-22', 1),
      ];

  static List<Tarefa> checklist(String pessoaNovaId, Empresa e) {
    final ids = emIntegracao(e).map((x) => x.$1).toList();
    final idx = ids.indexOf(pessoaNovaId);
    final feitas = idx >= 0 ? emIntegracao(e)[idx].$2 : 6;
    final base = <(String id, String fase, String titulo, String? resp, String prazo, bool atrasada)>[
      ('t1', 'Antes do 1º dia', 'Enviar contrato e documentos para assinatura', '${e.id}-1', '20/11', false),
      ('t2', 'Antes do 1º dia', 'Criar e-mail e acesso ao Lifera', '${e.id}-0', '21/11', false),
      ('t3', 'Antes do 1º dia', 'Separar EPI e uniforme', '${e.id}-3', '21/11', false),
      ('t4', '1º dia', 'Boas-vindas com a equipe', '${e.id}-3', '24/11', false),
      ('t5', '1º dia', 'Cadastrar a digital no relógio de ponto', '${e.id}-1', '24/11', false),
      ('t6', '1º dia', 'Assistir "Boas-vindas da diretoria" na Biblioteca', null, '24/11', false),
      ('t7', '1ª semana', 'Treinamento de segurança (NR-35)', '${e.id}-3', '27/11, atrasada', true),
      ('t8', '1ª semana', 'Completar a trilha de integração', null, '28/11', false),
      ('t9', '1ª semana', 'Conhecer as unidades e os canteiros', '${e.id}-3', '28/11', false),
      ('t10', '1º mês', 'Conversa de 30 dias com a gestora', '${e.id}-3', '24/12', false),
      ('t11', '1º mês', 'Responder a pesquisa de integração', null, '24/12', false),
    ];
    StatusTarefa statusPadrao(int i) {
      if (i < feitas) return StatusTarefa.feito;
      return switch (i) {
        6 => StatusTarefa.fazendo,
        7 => StatusTarefa.fazendo,
        _ => StatusTarefa.aFazer,
      };
    }

    // Os prazos do exemplo ("27/11") estavam contados com "hoje" em 28/11; são deslocados para o hoje real,
    // para que atrasada seja sempre "prazo passou e status diferente de feito".
    final hojeDia = DateTime(hoje.year, hoje.month, hoje.day);
    DateTime prazoDe(String texto) {
      final p = texto.substring(0, 5).split('/');
      final delta = DateTime.utc(2001, int.parse(p[1]), int.parse(p[0])).difference(DateTime.utc(2001, 11, 28)).inDays;
      return DateTime(hojeDia.year, hojeDia.month, hojeDia.day + delta);
    }

    String doisDig(int n) => n.toString().padLeft(2, '0');
    return [
      for (var i = 0; i < base.length; i++)
        () {
          final dia = prazoDe(base[i].$5);
          final status = statusPadrao(i);
          return Tarefa(
            id: '$pessoaNovaId|${base[i].$1}',
            fase: base[i].$2,
            titulo: base[i].$3,
            responsavelId: base[i].$4,
            pessoaId: pessoaNovaId,
            prazo: '${doisDig(dia.day)}/${doisDig(dia.month)}',
            prazoDia: dia,
            atrasada: status != StatusTarefa.feito && dia.isBefore(hojeDia),
            status: status,
            obrigatoria: base[i].$1 != 't9',
            concluidaEm: status == StatusTarefa.feito ? dia : null,
            concluidaPor: status == StatusTarefa.feito ? (base[i].$4 ?? pessoaNovaId) : null,
          );
        }(),
    ];
  }

  static List<Pessoa> novosColegas(Empresa e) {
    final ids = [22, 23, 19];
    return [for (final i in ids) for (final p in pessoas(e)) if (p.id == '${e.id}-$i') p];
  }

  static const fotosConfra = [
    FotoExemplo('Abertura da confraternização', Icons.celebration_outlined, LfCores.primaria, LfCores.primaria2),
    FotoExemplo('Time de Obras no palco', Icons.groups_outlined, LfCores.secundariaTexto, LfCores.secundaria),
    FotoExemplo('Entrega dos destaques do ano', Icons.emoji_events_outlined, LfCores.avisoTexto, LfCores.aviso),
    FotoExemplo('Foto oficial com todos', Icons.photo_camera_outlined, LfCores.moldura2, LfCores.primaria2),
  ];

  static const fotosObra = [
    FotoExemplo('Concretagem da laje do bloco B', Icons.construction_outlined, LfCores.neutro, LfCores.bordaForte),
    FotoExemplo('Equipe na vistoria final', Icons.engineering_outlined, LfCores.avisoTexto, LfCores.aviso),
  ];

  static const frasesProntas = [
    FraseProntaGrupo('Parabéns', Icons.cake_outlined, [
      'Feliz aniversário! Que seu novo ano seja cheio de conquistas. 🎉',
      'Parabéns pelo seu dia! Obrigado por fazer parte do nosso time.',
    ]),
    FraseProntaGrupo('Boas-vindas', Icons.waving_hand_outlined, [
      'Seja muito bem-vindo(a) ao time! Conte com a gente no que precisar.',
      'Que bom ter você com a gente! Desejamos uma ótima jornada.',
    ]),
    FraseProntaGrupo('Reconhecimento', Icons.workspace_premium_outlined, [
      'Quero reconhecer o empenho de [nome] na entrega de [projeto]. Fez diferença!',
      'Obrigado, [nome], por ir além e ajudar o time em [situação].',
    ]),
    FraseProntaGrupo('Tempo de casa', Icons.workspace_premium_outlined, [
      'Parabéns pelos [N] anos de casa! Sua dedicação inspira o time.',
    ]),
  ];

  static const atalhos = [
    AtalhoSistema(nome: 'E-mail', descricao: 'Outlook', icone: Icons.mail_outline, cor: LfCores.primaria),
    AtalhoSistema(nome: 'Folha de pagamento', descricao: 'Contracheque e informe', icone: Icons.receipt_long_outlined, cor: LfCores.secundariaTexto),
    AtalhoSistema(nome: 'ERP', descricao: 'Compras e estoque', icone: Icons.inventory_2_outlined, cor: LfCores.moldura2),
    AtalhoSistema(nome: 'Treinamentos', descricao: 'Cursos obrigatórios', icone: Icons.school_outlined, cor: LfCores.avisoTexto),
    AtalhoSistema(nome: 'Suporte de TI', descricao: 'Abrir chamado', icone: Icons.support_agent_outlined, cor: LfCores.primariaForte),
    AtalhoSistema(nome: 'Benefícios', descricao: 'Plano de saúde e VR', icone: Icons.health_and_safety_outlined, cor: LfCores.erroTexto),
  ];

  static DadosSobre sobre(Empresa e) {
    final obras = e.id == 'horizonte';
    return DadosSobre(
      desde: obras ? '1998' : '2004',
      tagline: obras ? 'Construindo em Goiás desde 1998.' : 'Cuidando da saúde de Goiânia desde 2004.',
      missao: obras
          ? 'Construir com segurança e qualidade os espaços onde as pessoas vivem e trabalham, cumprindo o que prometemos.'
          : 'Cuidar da saúde das pessoas perto de casa, com atendimento atencioso e preço justo.',
      visao: obras ? 'Ser a construtora mais confiável do Centro-Oeste até 2030.' : 'Ser a farmácia de bairro preferida da região até 2030.',
      valores: const [
        ValorEmpresa(icone: Icons.health_and_safety_outlined, titulo: 'Segurança em primeiro lugar', texto: 'Ninguém se machuca por causa de prazo.'),
        ValorEmpresa(icone: Icons.handshake_outlined, titulo: 'Palavra cumprida', texto: 'O que combinamos com o cliente e com o colega, a gente entrega.'),
        ValorEmpresa(icone: Icons.diversity_3_outlined, titulo: 'Respeito às pessoas', texto: 'Todo mundo é ouvido, do canteiro à diretoria.'),
        ValorEmpresa(icone: Icons.eco_outlined, titulo: 'Cuidado com o lugar', texto: 'Obra limpa, resíduo separado, vizinho respeitado.'),
        ValorEmpresa(icone: Icons.lightbulb_outline, titulo: 'Aprender sempre', texto: 'Erro vira lição compartilhada, não culpa.'),
        ValorEmpresa(icone: Icons.groups_2_outlined, titulo: 'Time antes do eu', texto: 'Resultado bom é o resultado de todos.'),
      ],
      historia: obras
          ? const [
              MarcoHistoria(ano: '1998', titulo: 'Fundação em Goiânia', texto: 'Três engenheiros abrem a empresa com uma obra residencial.'),
              MarcoHistoria(ano: '2006', titulo: 'Primeiro prédio comercial', texto: 'Entrega do Edifício Horizonte, nossa sede até hoje.'),
              MarcoHistoria(ano: '2015', titulo: 'Segunda unidade', texto: 'Abertura da unidade de Anápolis.'),
              MarcoHistoria(ano: '2024', titulo: 'Certificação de segurança', texto: 'Dois anos sem acidente com afastamento.'),
              MarcoHistoria(ano: '2026', titulo: 'Lifera', texto: 'A intranet e o ponto ficam no mesmo lugar.'),
            ]
          : const [
              MarcoHistoria(ano: '2004', titulo: 'Primeira loja', texto: 'Farmácia de bairro no Setor Bueno.'),
              MarcoHistoria(ano: '2012', titulo: 'Rede com 5 lojas', texto: 'Entrega em casa em toda a cidade.'),
              MarcoHistoria(ano: '2020', titulo: 'Farmácia clínica', texto: 'Aferição e vacinação nas lojas.'),
              MarcoHistoria(ano: '2026', titulo: 'Lifera', texto: 'A intranet e o ponto ficam no mesmo lugar.'),
            ],
      documentos: const [
        DocumentoEmpresa(nome: 'Código de conduta', info: 'PDF · 12 páginas · atualizado em 03/2026'),
        DocumentoEmpresa(nome: 'Manual do colaborador', info: 'PDF · 28 páginas'),
        DocumentoEmpresa(nome: 'Política de segurança no trabalho', info: 'PDF · 9 páginas'),
        DocumentoEmpresa(nome: 'Política de privacidade (LGPD)', info: 'PDF · 6 páginas'),
      ],
      contatos: const [
        ContatoUtil(icone: Icons.badge_outlined, rotulo: 'RH', valor: 'ramal 2103', copiar: '2103'),
        ContatoUtil(icone: Icons.computer_outlined, rotulo: 'Suporte de TI', valor: 'ramal 2190', copiar: '2190'),
        ContatoUtil(icone: Icons.campaign_outlined, rotulo: 'Canal de ética', valor: 'etica@empresa.com.br', copiar: 'etica@empresa.com.br'),
      ],
    );
  }

  static List<ConteudoBiblioteca> conteudos(Empresa e) => [
        const ConteudoBiblioteca(
          id: 'b1',
          titulo: 'Boas-vindas da diretoria',
          categoria: 'Integração',
          tipo: TipoConteudoBiblioteca.video,
          info: '4 min',
          cor: LfCores.primaria,
          icone: Icons.waving_hand_outlined,
          progresso: 1,
          etapaTrilha: 1,
        ),
        const ConteudoBiblioteca(
          id: 'b2',
          titulo: 'Como funciona o ponto',
          categoria: 'Sistemas',
          tipo: TipoConteudoBiblioteca.video,
          info: '6 min',
          cor: LfCores.moldura2,
          icone: Icons.schedule_outlined,
          progresso: 1,
          etapaTrilha: 2,
        ),
        const ConteudoBiblioteca(
          id: 'b3',
          titulo: 'Manual do colaborador',
          categoria: 'Políticas',
          tipo: TipoConteudoBiblioteca.documento,
          info: 'PDF · 28 páginas',
          cor: LfCores.erroTexto,
          icone: Icons.menu_book_outlined,
          progresso: 1,
          etapaTrilha: 3,
        ),
        const ConteudoBiblioteca(
          id: 'b4',
          titulo: 'Segurança no trabalho',
          categoria: 'Segurança',
          tipo: TipoConteudoBiblioteca.video,
          info: '12 min',
          cor: LfCores.avisoTexto,
          icone: Icons.health_and_safety_outlined,
          progresso: 0.4,
          etapaTrilha: 4,
        ),
        const ConteudoBiblioteca(
          id: 'b5',
          titulo: 'Quiz: segurança no trabalho',
          categoria: 'Segurança',
          tipo: TipoConteudoBiblioteca.quiz,
          info: '5 perguntas',
          cor: LfCores.secundariaTexto,
          icone: Icons.quiz_outlined,
          etapaTrilha: 5,
        ),
        const ConteudoBiblioteca(
          id: 'b6',
          titulo: 'Seus benefícios',
          categoria: 'Benefícios',
          tipo: TipoConteudoBiblioteca.documento,
          info: 'PDF · 6 páginas',
          cor: LfCores.secundariaTexto,
          icone: Icons.health_and_safety_outlined,
          etapaTrilha: 6,
        ),
        ConteudoBiblioteca(
          id: 'b7',
          titulo: 'Como pedir férias no Lifera',
          categoria: 'Sistemas',
          tipo: TipoConteudoBiblioteca.video,
          info: '3 min',
          cor: LfCores.primariaForte,
          icone: Icons.beach_access_outlined,
        ),
        ConteudoBiblioteca(
          id: 'b8',
          titulo: 'Código de conduta',
          categoria: 'Políticas',
          tipo: TipoConteudoBiblioteca.documento,
          info: 'PDF · 12 páginas',
          cor: LfCores.erroTexto,
          icone: Icons.gavel_outlined,
        ),
        ConteudoBiblioteca(
          id: 'b9',
          titulo: e.id == 'horizonte' ? 'Uso de EPI no canteiro' : 'Atendimento no balcão',
          categoria: 'Segurança',
          tipo: TipoConteudoBiblioteca.video,
          info: '8 min',
          cor: LfCores.avisoTexto,
          icone: e.id == 'horizonte' ? Icons.engineering_outlined : Icons.local_pharmacy_outlined,
        ),
      ];

  static List<ConteudoBiblioteca> trilha(Empresa e) =>
      conteudos(e).where((c) => c.etapaTrilha != null).toList()..sort((a, b) => a.etapaTrilha!.compareTo(b.etapaTrilha!));

  /// Etapas iniciais da trilha: as 5 primeiras obrigatórias, a última opcional.
  static List<EtapaTrilha> etapasTrilha(Empresa e) {
    const prazos = [1, 3, 7, 7, 15, 30];
    final t = trilha(e);
    return [
      for (final (i, c) in t.indexed) EtapaTrilha(conteudoId: c.id, obrigatoria: i < 5, prazoDias: prazos[i < prazos.length ? i : prazos.length - 1]),
    ];
  }

  /// Quiz de segurança da trilha (conteúdo b5).
  static ConfigQuiz quizSeguranca() => ConfigQuiz(
        notaMinima: 70,
        tentativas: 3,
        perguntas: [
          PerguntaQuiz(
            texto: 'Qual a altura mínima que exige cinto de segurança?',
            alternativas: ['1,0 m', '1,5 m', '2,0 m', '3,0 m'],
            certa: 2,
            explicacao: 'A NR-35 vale a partir de 2 metros.',
          ),
          PerguntaQuiz(texto: 'Quem pode liberar uma área isolada?', alternativas: ['Qualquer colega', 'Só o responsável pela área', 'O vigia'], certa: 1),
          PerguntaQuiz(
            texto: 'O que fazer ao ver um equipamento danificado?',
            alternativas: ['Usar com cuidado', 'Avisar o gestor e não usar', 'Consertar sozinho'],
            certa: 1,
            explicacao: 'Equipamento danificado sai de uso.',
          ),
        ],
      );

  static const andamentoNovosColaboradores = [
    AndamentoTrilha(nome: 'Camila Duarte', etapasFeitas: 6),
    AndamentoTrilha(nome: 'Diego Nunes', etapasFeitas: 4),
    AndamentoTrilha(nome: 'Eduardo Melo', etapasFeitas: 2),
    AndamentoTrilha(nome: 'Gustavo Pires', etapasFeitas: 0),
  ];

  // --- Início por perfil (I4). Dados de exemplo, determinísticos, sem aleatório. ---

  static double sementeInicio(String chave, double min, double max) {
    final soma = chave.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) % 1000);
    return min + (soma / 1000) * (max - min);
  }

  /// 14 dias úteis até 16/12/2026, como no mockup do Início.
  static List<String> ultimosDiasUteisInicio(int n) {
    final dias = <String>[];
    var d = DateTime(2026, 12, 16);
    while (dias.length < n) {
      if (d.weekday <= 5) {
        dias.insert(0, '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}');
      }
      d = d.subtract(const Duration(days: 1));
    }
    return dias;
  }

  /// Presentes, atrasos e faltas (% dos escalados) da empresa, 14 dias.
  static const presencaEmpresaInicio = [
    [93.0, 94.0, 92.0, 95.0, 91.0, 94.0, 96.0, 93.0, 92.0, 94.0, 95.0, 90.0, 93.0, 92.0],
    [4.0, 3.0, 5.0, 3.0, 6.0, 3.0, 2.0, 4.0, 5.0, 3.0, 3.0, 6.0, 4.0, 5.0],
    [3.0, 3.0, 3.0, 2.0, 3.0, 3.0, 2.0, 3.0, 3.0, 3.0, 2.0, 4.0, 3.0, 3.0],
  ];

  /// Mesma série do time do gestor, ainda em %.
  static const presencaTimeInicio = [
    [100.0, 100.0, 89.0, 100.0, 100.0, 89.0, 100.0, 100.0, 100.0, 89.0, 100.0, 100.0, 100.0, 89.0],
    [0.0, 0.0, 11.0, 0.0, 0.0, 11.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 11.0],
    [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 11.0, 0.0, 0.0, 0.0, 0.0],
  ];

  static const admissoesInicio = [3.0, 2.0, 4.0, 1.0, 3.0, 2.0];
  static const desligamentosInicio = [1.0, 2.0, 1.0, 3.0, 1.0, 2.0];
  static const mesesMovInicio = ['Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
  static const mesesFeriasInicio = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun'];
  static const datasHumorInicio = ['03/11', '10/11', '17/11', '24/11', '01/12', '08/12'];

  // --- Início do colaborador (I5). Exemplo: o app ainda não traz intervalo, banco do dia nem as 3 pendências. ---

  static const intervaloJornadaInicio = '11:01 – 12:03 · 1h02';
  static const bancoHojeInicio = '+0h42';
  static const progressoJornadaInicio = 0.58;
  static const semanaColaboradorInicio = [8.9, 8.7, 5.1, 0.0, 0.0, 0.0, 0.0];
  static const bancoMesesInicio = [-4.5, -1.0, 3.5, 6.0, 10.4, 12.5];
  static const mesesBancoInicio = ['Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];

  /// Três pendências de exemplo do colaborador. Hoje o app só tem a primeira em [pendencias].
  static const pendenciasColaboradorInicio = [
    Pendencia(titulo: 'Ajuste de 18/11 recusado', detalhe: 'Motivo: falta comprovante. Envie de novo.', modulo: Modulo.ajustes, tom: LfTom.erro),
    Pendencia(titulo: 'Assinar o espelho de novembro', detalhe: 'Prazo: 05/12', modulo: Modulo.espelho, tom: LfTom.aviso),
    Pendencia(titulo: 'Atestado de 10/12 em validação', detalhe: 'Enviado há 5 dias', modulo: Modulo.atestados, tom: LfTom.info),
  ];
}
