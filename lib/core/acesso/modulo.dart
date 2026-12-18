import 'package:flutter/material.dart';

enum Produto {
  nucleo('Lifera'),
  intranet('Intranet'),
  pontoAgil('Ponto Ágil'),
  recrutamento('Recrutamento');

  const Produto(this.rotulo);
  final String rotulo;
}

enum Perfil {
  admin('Administrador'),
  rh('RH'),
  gestor('Gestor'),
  colaborador('Colaborador');

  const Perfil(this.rotulo);
  final String rotulo;

  bool get gereEquipe => this != Perfil.colaborador;
}

/// Grupos do menu, nesta ordem.
enum GrupoMenu {
  inicio(''),
  intranet('Intranet'),
  rh('RH'),
  ponto('Ponto'),
  recrutamento('Recrutamento'),
  admin('Administração');

  const GrupoMenu(this.rotulo);
  final String rotulo;
}

const _todos = {Perfil.admin, Perfil.rh, Perfil.gestor, Perfil.colaborador};
const _gestao = {Perfil.admin, Perfil.rh, Perfil.gestor};
const _rhAdmin = {Perfil.admin, Perfil.rh};
const _admin = {Perfil.admin};

/// Todos os módulos do Lifera. O menu é montado só a partir deste enum (spec §8.1).
enum Modulo {
  inicio('Início', 'inicio', GrupoMenu.inicio, Produto.nucleo, _todos, Icons.home_outlined,
      rota: '/inicio'),

  comunicacao('Comunicação interna', 'comunicacao', GrupoMenu.intranet, Produto.intranet, _todos, Icons.campaign_outlined,
      rota: '/comunicacao',
      descricao: 'Mural de comunicados da empresa, com confirmação de leitura e público por unidade, departamento ou turno.',
      beneficios: ['Mural com fotos e reações', 'Confirmação de leitura', 'Público por unidade e turno']),
  publicacoes('Publicações', 'publicacoes', GrupoMenu.intranet, Produto.intranet, _gestao, Icons.schedule_send_outlined,
      rota: '/publicacoes',
      descricao: 'Programe o que vai para o mural e para o mural de notícias do Início.',
      beneficios: ['Publicação programada com data e hora', 'Parabéns automáticos com a foto', 'Destaque no mural de notícias']),
  sobre('Sobre a empresa', 'sobre', GrupoMenu.intranet, Produto.intranet, _todos, Icons.apartment_outlined,
      rota: '/sobre',
      descricao: 'Missão, valores, história, unidades e políticas da empresa.',
      beneficios: ['Missão, visão e valores', 'História e organograma', 'Políticas e documentos']),
  diretorio('Diretório', 'diretorio', GrupoMenu.intranet, Produto.intranet, _todos, Icons.people_alt_outlined,
      rota: '/diretorio',
      descricao: 'Contatos, cargos, equipes e gestores de toda a empresa.',
      beneficios: ['Contatos e ramais', 'Equipes e gestores', 'Ficha de cada colaborador']),
  aniversariantes('Aniversariantes', 'aniversariantes', GrupoMenu.intranet, Produto.intranet, _todos, Icons.cake_outlined,
      rota: '/aniversariantes',
      descricao: 'Aniversários e tempo de casa do mês.',
      beneficios: ['Aniversários do mês', 'Tempo de casa', 'Parabéns em um toque']),
  agenda('Agenda e salas', 'agenda', GrupoMenu.intranet, Produto.intranet, _todos, Icons.event_outlined,
      rota: '/agenda',
      descricao: 'Eventos da empresa e reserva das salas de reunião.',
      beneficios: ['Calendário de eventos', 'Reserva de salas', 'Confirmação de presença']),
  galeria('Galeria', 'galeria', GrupoMenu.intranet, Produto.intranet, _todos, Icons.photo_library_outlined,
      rota: '/galeria',
      descricao: 'Álbuns de fotos dos eventos e das obras.',
      beneficios: ['Álbuns por evento', 'Fotos das obras', 'Envio com aprovação do RH']),
  biblioteca('Biblioteca', 'biblioteca', GrupoMenu.intranet, Produto.intranet, _todos, Icons.local_library_outlined,
      rota: '/biblioteca',
      descricao: 'Vídeos, materiais e a trilha de integração de quem está chegando.',
      beneficios: ['Vídeos e materiais', 'Trilha de integração', 'Progresso de quem chega']),
  pessoas('Pessoas', 'pessoas', GrupoMenu.rh, Produto.pontoAgil, _rhAdmin, Icons.badge_outlined,
      rota: '/pessoas',
      descricao: 'Departamentos, cargos, motivos de desligamento e campos extras do cadastro de colaboradores.',
      beneficios: ['Departamentos com coordenador', 'Motivos de desligamento padrão', 'Campos personalizados no perfil']),
  // R1: Tarefas sai da Intranet e entra no RH, logo depois de Pessoas (o menu segue a ordem do enum).
  tarefas('Tarefas', 'tarefas', GrupoMenu.rh, Produto.pontoAgil, _todos, Icons.checklist_rtl_outlined,
      rota: '/tarefas',
      descricao: 'Checklist de integração de quem está chegando.',
      beneficios: ['Checklist por fase', 'Quadro por situação', 'Acompanhamento do RH']),
  // R2: Férias sai do Ponto e entra no RH.
  ferias('Férias', 'ferias', GrupoMenu.rh, Produto.pontoAgil, _todos, Icons.beach_access_outlined,
      rota: '/ferias',
      descricao: 'Programação, pedido e aprovação de férias.',
      beneficios: ['Período aquisitivo visível', 'Programação anual da equipe', 'Pedido e aprovação']),
  humorometro('Humorômetro', 'humorometro', GrupoMenu.rh, Produto.pontoAgil, _todos, Icons.sentiment_satisfied_outlined,
      rota: '/humorometro',
      descricao: 'Pergunta rápida de humor no dia a dia, com o resultado da equipe sem expor ninguém.',
      beneficios: ['Uma pergunta por dia, em um toque', 'Resultado por semana e por departamento', 'Respostas nunca aparecem com nome']),
  avaliacao('Avaliação', 'avaliacao', GrupoMenu.rh, Produto.pontoAgil, _todos, Icons.fact_check_outlined,
      descricao: 'Ciclos de avaliação de desempenho, com autoavaliação e avaliação do gestor.',
      beneficios: ['Ciclos com prazo e lembretes', 'Autoavaliação e avaliação do gestor', 'Histórico por colaborador']),
  feedback('Feedback', 'feedback', GrupoMenu.rh, Produto.pontoAgil, _todos, Icons.forum_outlined,
      descricao: 'Feedbacks contínuos entre gestor e equipe, registrados e acompanhados.',
      beneficios: ['Feedback a qualquer momento', 'Registro do que foi combinado', 'Acompanhamento pelo RH']),
  pesquisaClima('Pesquisa de clima', 'pesquisa-clima', GrupoMenu.rh, Produto.pontoAgil, _todos, Icons.poll_outlined,
      descricao: 'Pesquisas de clima organizacional anônimas, com resultado por área.',
      beneficios: ['Modelos prontos de perguntas', 'Respostas anônimas', 'Resultado por departamento e unidade']),
  entrevistaDesligamento('Entrevista de desligamento', 'entrevista-desligamento', GrupoMenu.rh, Produto.pontoAgil, _rhAdmin,
      Icons.logout_outlined,
      menu: 'Desligamento',
      descricao: 'Roteiro de entrevista de saída e motivos de desligamento consolidados.',
      beneficios: ['Roteiro padrão de perguntas', 'Motivos consolidados', 'Base para reduzir a rotatividade']),
  indicadoresRh('Indicadores de RH', 'indicadores-rh', GrupoMenu.rh, Produto.pontoAgil, _gestao, Icons.insights_outlined,
      descricao: 'Rotatividade, absenteísmo, headcount e engajamento em um painel.',
      beneficios: ['Headcount e rotatividade', 'Absenteísmo vindo do Ponto', 'Engajamento da intranet']),

  espelho('Espelho de ponto', 'espelho', GrupoMenu.ponto, Produto.pontoAgil, _todos, Icons.schedule_outlined,
      rota: '/espelho',
      descricao: 'Marcações do dia e do mês, com horas trabalhadas, faltas e atrasos.',
      beneficios: ['Marcações em tempo real', 'Horas trabalhadas e atrasos', 'Assinatura do espelho']),
  escalas('Escalas e jornada', 'escalas', GrupoMenu.ponto, Produto.pontoAgil, _todos, Icons.view_week_outlined,
      rota: '/escalas',
      descricao: 'Escalas de trabalho e regras de jornada por turno e unidade.',
      beneficios: ['Escalas 5x2, 6x1, 12x36', 'Jornada por turno', 'Troca de escala com aprovação']),
  feriados('Feriados e lembretes', 'feriados', GrupoMenu.ponto, Produto.pontoAgil, _rhAdmin, Icons.event_available_outlined,
      rota: '/feriados',
      menu: 'Feriados',
      descricao: 'Feriados por local de trabalho e lembretes do RH com data e hora.',
      beneficios: ['Feriado por local de trabalho', 'Lembretes para quem precisa agir', 'A Agenda da Intranet lê os feriados']),
  bancoHoras('Banco de horas e horas extras', 'banco-horas', GrupoMenu.ponto, Produto.pontoAgil, _todos,
      Icons.hourglass_bottom_outlined,
      menu: 'Banco de horas',
      descricao: 'Saldo do banco de horas e controle de horas extras.',
      beneficios: ['Saldo sempre atualizado', 'Regras de compensação', 'Hora extra por faixa']),
  ajustes('Ajustes e justificativas', 'ajustes', GrupoMenu.ponto, Produto.pontoAgil, _todos, Icons.edit_calendar_outlined,
      descricao: 'Pedidos de ajuste de marcação e justificativas de faltas e atrasos.',
      beneficios: ['Pedido pelo celular', 'Aprovação pelo gestor', 'Histórico de cada ajuste']),
  atestados('Atestados e ocorrências', 'atestados', GrupoMenu.ponto, Produto.pontoAgil, _todos, Icons.medical_services_outlined,
      menu: 'Atestados',
      descricao: 'Envio de atestados e registro de ocorrências.',
      beneficios: ['Foto do atestado pelo celular', 'Validação pelo RH', 'Abono automático no espelho']),
  substituicoes('Substituições', 'substituicoes', GrupoMenu.ponto, Produto.pontoAgil, _rhAdmin, Icons.swap_horiz,
      rota: '/substituicoes',
      menu: 'Substituições',
      descricao: 'Troca de turno, cobertura por ausência e substituição programada.',
      beneficios: ['Quem cobre quem, e quando', 'Troca de turno com a jornada do substituto', 'Cobertura por ausência']),
  ausencias('Ausências', 'ausencias', GrupoMenu.ponto, Produto.pontoAgil, _gestao, Icons.event_busy_outlined,
      descricao: 'Acompanhamento de faltas, licenças e afastamentos.',
      beneficios: ['Quem está ausente hoje', 'Licenças e afastamentos', 'Alertas de recorrência']),
  relatoriosFrequencia('Relatórios de frequência', 'relatorios-frequencia', GrupoMenu.ponto, Produto.pontoAgil, _gestao,
      Icons.bar_chart_outlined,
      menu: 'Relatórios',
      descricao: 'Relatórios de frequência e absenteísmo por equipe e período.',
      beneficios: ['Absenteísmo por equipe', 'Exportação para a folha', 'Comparação por período']),
  fechamento('Fechamento de ponto', 'fechamento', GrupoMenu.ponto, Produto.pontoAgil, _rhAdmin, Icons.lock_clock_outlined,
      menu: 'Fechamento',
      descricao: 'Fechamento mensal do ponto, com conferência e envio para a folha.',
      beneficios: ['Conferência das pendências', 'Fechamento por competência', 'Envio para a folha']),

  vagas('Vagas', 'vagas', GrupoMenu.recrutamento, Produto.recrutamento, _rhAdmin, Icons.work_outline,
      descricao: 'Abertura e divulgação de vagas, com aprovação do gestor.',
      beneficios: ['Requisição de vaga com aprovação', 'Página de vagas da empresa', 'Funil por etapa']),
  selecao('Seleção e entrevistas', 'selecao', GrupoMenu.recrutamento, Produto.recrutamento, _gestao, Icons.groups_outlined,
      descricao: 'Triagem, testes e agenda de entrevistas com o gestor.',
      beneficios: ['Triagem de currículos', 'Agenda de entrevistas', 'Parecer do gestor']),
  contratacao('Contratação', 'contratacao', GrupoMenu.recrutamento, Produto.recrutamento, _rhAdmin, Icons.how_to_reg_outlined,
      descricao: 'Proposta, documentos e pré-admissão do candidato aprovado.',
      beneficios: ['Proposta digital', 'Documentos de admissão', 'Contratado já entra no Lifera']),
  oportunidadesInternas('Oportunidades internas', 'oportunidades-internas', GrupoMenu.recrutamento, Produto.recrutamento, _todos,
      Icons.trending_up_outlined,
      menu: 'Oportunidades',
      descricao: 'Vagas abertas para quem já trabalha na empresa.',
      beneficios: ['Vagas internas no Início', 'Candidatura em um toque', 'Indicação de amigos']),

  adminModulos('Módulos contratados', 'admin-modulos', GrupoMenu.admin, Produto.nucleo, _admin, Icons.widgets_outlined,
      rota: '/admin/modulos'),
  adminUsuarios('Usuários e perfis', 'admin-usuarios', GrupoMenu.admin, Produto.nucleo, _admin, Icons.manage_accounts_outlined,
      rota: '/admin/usuarios'),
  // V10: configurações da Intranet (atalhos, frases, mural, aniversários, privacidade).
  adminIntranet('Intranet', 'admin-intranet', GrupoMenu.admin, Produto.intranet, _rhAdmin, Icons.tune,
      rota: '/admin/intranet');

  const Modulo(
    this.rotulo,
    this.slug,
    this.grupo,
    this.produto,
    this.perfis,
    this.icone, {
    this.rota,
    this.menu,
    this.descricao = '',
    this.beneficios = const [],
  });

  final String rotulo;
  final String slug;
  final GrupoMenu grupo;
  final Produto produto;
  final Set<Perfil> perfis;
  final IconData icone;

  /// Rota da tela própria no lote 1. Sem rota → tela "Em construção" em `/m/<slug>`.
  final String? rota;
  final String descricao;
  final List<String> beneficios;

  /// Rótulo curto para o menu (o completo vai na dica).
  final String? menu;

  String get rotuloMenu => menu ?? rotulo;

  String get caminho => rota ?? '/m/$slug';
  bool get temTela => rota != null;

  static Modulo? porSlug(String slug) {
    for (final m in values) {
      if (m.slug == slug) return m;
    }
    return null;
  }

  /// Módulo dono de um caminho (`/comunicacao/c3` → comunicacao).
  static Modulo? doCaminho(String caminho) {
    if (caminho.startsWith('/m/')) return porSlug(caminho.substring(3).split('/').first);
    Modulo? melhor;
    for (final m in values) {
      final r = m.rota;
      if (r == null) continue;
      if (caminho == r || caminho.startsWith('$r/')) {
        if (melhor == null || r.length > melhor.rota!.length) melhor = m;
      }
    }
    return melhor;
  }
}
