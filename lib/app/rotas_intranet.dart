import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/acesso/acesso.dart';
import '../core/acesso/modulo.dart';
import '../core/sessao/sessao.dart';
import '../modulos/admin/admin_intranet_tela.dart';
import '../modulos/intranet/aniversariantes/aniversariantes_tela.dart';
import '../modulos/intranet/comunicacao/comunicacao_tela.dart';
import '../modulos/intranet/comunicacao/comunicado_tela.dart';
import '../modulos/intranet/comunicacao/gerir_comunicados_tela.dart';
import '../modulos/intranet/comunicacao/novo_comunicado_tela.dart';
import '../modulos/intranet/diretorio/diretorio_tela.dart';
import '../modulos/intranet/diretorio/ficha_pessoa_tela.dart';
import '../modulos/intranet/agenda/agenda_tela.dart';
import '../modulos/intranet/agenda/evento_editor_tela.dart';
import '../modulos/intranet/agenda/evento_painel.dart';
import '../modulos/intranet/agenda/salas_admin_tela.dart';
import '../modulos/intranet/biblioteca/biblioteca_tela.dart';
import '../modulos/intranet/biblioteca/conteudo_editor_tela.dart';
import '../modulos/intranet/biblioteca/meu_progresso_tela.dart';
import '../modulos/intranet/biblioteca/quiz_tela.dart';
import '../modulos/intranet/biblioteca/trilha_editor_tela.dart';
import '../modulos/intranet/galeria/album_editor_tela.dart';
import '../modulos/intranet/galeria/fila_aprovacao_tela.dart';
import '../modulos/intranet/galeria/galeria_album_tela.dart';
import '../modulos/intranet/galeria/galeria_tela.dart';
import '../modulos/intranet/inicio/inicio_tela.dart';
import '../modulos/intranet/inicio/mural_post_tela.dart';
import '../modulos/intranet/publicacoes/publicacao_editor_tela.dart';
import '../modulos/intranet/publicacoes/publicacoes_tela.dart';
import '../modulos/intranet/sobre/sobre_tela.dart';

/// Campos do menu da Intranet (sem Tarefas). `modulo == null` = Início.
class CampoIntranet {
  const CampoIntranet(this.rotulo, this.icone, this.caminho, this.modulo);

  final String rotulo;
  final IconData icone;
  final String caminho;
  final Modulo? modulo;
}

const camposIntranet = <CampoIntranet>[
  CampoIntranet('Início', Icons.home_outlined, '/inicio', null),
  CampoIntranet('Comunicação', Icons.campaign_outlined, '/comunicacao', Modulo.comunicacao),
  CampoIntranet('Publicações', Icons.schedule_send_outlined, '/publicacoes', Modulo.publicacoes),
  CampoIntranet('Sobre a empresa', Icons.apartment_outlined, '/sobre', Modulo.sobre),
  CampoIntranet('Diretório', Icons.people_alt_outlined, '/diretorio', Modulo.diretorio),
  CampoIntranet('Aniversariantes', Icons.cake_outlined, '/aniversariantes', Modulo.aniversariantes),
  CampoIntranet('Agenda e salas', Icons.event_outlined, '/agenda', Modulo.agenda),
  CampoIntranet('Galeria', Icons.photo_library_outlined, '/galeria', Modulo.galeria),
  CampoIntranet('Biblioteca', Icons.local_library_outlined, '/biblioteca', Modulo.biblioteca),
  CampoIntranet('Configurar a Intranet', Icons.tune, '/admin/intranet', Modulo.adminIntranet),
];

/// Colaborador Início+7, Gestor Início+8, RH/Admin Início+9.
List<CampoIntranet> camposVisiveisIntranet(SessaoDemo s) => [
      for (final c in camposIntranet)
        if (c.modulo == null || s.estado(c.modulo!) != EstadoAcesso.oculto) c,
    ];

/// Prefixo das rotas que saíram do roteador principal (agora vivem em `/intranet/...`).
const prefixosRotasIntranet = <String>[
  '/comunicacao',
  '/publicacoes',
  '/aniversariantes',
  '/diretorio',
  '/sobre',
  '/biblioteca',
  '/galeria',
  '/agenda',
  '/admin/intranet',
];

/// Se [caminho] é de um campo da Intranet (fora do Início do fundo), devolve `/intranet` + caminho.
String? caminhoNaIntranet(String caminho) {
  if (caminho.startsWith('/intranet')) return null;
  for (final p in prefixosRotasIntranet) {
    if (caminho == p || caminho.startsWith('$p/')) return '/intranet$caminho';
  }
  return null;
}

/// Caminho interno a partir de `/intranet` ou `/intranet/comunicacao/...`.
String caminhoInternoDaIntranet(String caminhoExterno) {
  if (caminhoExterno == '/intranet' || caminhoExterno == '/intranet/') return '/inicio';
  if (caminhoExterno.startsWith('/intranet/')) {
    final resto = caminhoExterno.substring('/intranet'.length);
    return resto.isEmpty ? '/inicio' : resto;
  }
  return '/inicio';
}

Page<void> paginaIntranet(GoRouterState state, Widget tela) =>
    NoTransitionPage<void>(key: state.pageKey, child: tela);

/// Tabela única das rotas da Intranet. Usada pelo GoRouter interno do modal (R0b2).
List<RouteBase> rotasDosCamposIntranet() {
  return [
    GoRoute(
      path: '/inicio',
      pageBuilder: (c, s) => paginaIntranet(s, const InicioTela()),
      routes: [
        GoRoute(path: 'denuncias', pageBuilder: (c, s) => paginaIntranet(s, const DenunciasTela())),
        GoRoute(
          path: 'post/:id',
          pageBuilder: (c, s) => paginaIntranet(s, PostAbertoTela(id: s.pathParameters['id']!)),
          routes: [GoRoute(path: 'editar', pageBuilder: (c, s) => paginaIntranet(s, EditarPostTela(id: s.pathParameters['id']!)))],
        ),
      ],
    ),
    GoRoute(
      path: '/comunicacao',
      pageBuilder: (c, s) => paginaIntranet(s, const ComunicacaoTela()),
      routes: [
        GoRoute(path: 'novo', pageBuilder: (c, s) => paginaIntranet(s, const NovoComunicadoTela())),
        GoRoute(path: 'gerir', pageBuilder: (c, s) => paginaIntranet(s, const GerirComunicadosTela())),
        GoRoute(
          path: ':id',
          pageBuilder: (c, s) => paginaIntranet(s, ComunicadoTela(id: s.pathParameters['id']!)),
          routes: [GoRoute(path: 'editar', pageBuilder: (c, s) => paginaIntranet(s, EditarComunicadoTela(id: s.pathParameters['id']!)))],
        ),
      ],
    ),
    GoRoute(
      path: '/publicacoes',
      pageBuilder: (c, s) => paginaIntranet(s, const PublicacoesTela()),
      routes: [
        GoRoute(path: 'nova', pageBuilder: (c, s) => paginaIntranet(s, const PublicacaoEditorTela())),
        GoRoute(path: ':id', pageBuilder: (c, s) => paginaIntranet(s, PublicacaoEditorTela(id: s.pathParameters['id']))),
      ],
    ),
    GoRoute(path: '/aniversariantes', pageBuilder: (c, s) => paginaIntranet(s, const AniversariantesTela())),
    GoRoute(
      path: '/diretorio',
      pageBuilder: (c, s) => paginaIntranet(s, const DiretorioTela()),
      routes: [GoRoute(path: ':id', pageBuilder: (c, s) => paginaIntranet(s, FichaPessoaTela(id: s.pathParameters['id']!)))],
    ),
    GoRoute(path: '/sobre', pageBuilder: (c, s) => paginaIntranet(s, const SobreTela())),
    GoRoute(
      path: '/biblioteca',
      pageBuilder: (c, s) => paginaIntranet(s, const BibliotecaTela()),
      routes: [
        GoRoute(path: 'progresso', pageBuilder: (c, s) => paginaIntranet(s, const MeuProgressoTela())),
        GoRoute(path: 'novo', pageBuilder: (c, s) => paginaIntranet(s, const ConteudoEditorTela())),
        GoRoute(path: 'trilha', pageBuilder: (c, s) => paginaIntranet(s, const TrilhaEditorTela())),
        GoRoute(path: 'quiz/:id', pageBuilder: (c, s) => paginaIntranet(s, QuizTela(id: s.pathParameters['id']!))),
      ],
    ),
    GoRoute(
      path: '/galeria',
      pageBuilder: (c, s) => paginaIntranet(s, const GaleriaTela()),
      routes: [
        GoRoute(path: 'novo', pageBuilder: (c, s) => paginaIntranet(s, const AlbumEditorTela())),
        GoRoute(path: 'aprovar', pageBuilder: (c, s) => paginaIntranet(s, const FilaAprovacaoTela())),
        GoRoute(path: ':id', pageBuilder: (c, s) => paginaIntranet(s, GaleriaAlbumTela(id: s.pathParameters['id']!))),
      ],
    ),
    GoRoute(
      path: '/agenda',
      pageBuilder: (c, s) => paginaIntranet(s, const AgendaTela()),
      routes: [
        GoRoute(path: 'novo', pageBuilder: (c, s) => paginaIntranet(s, const EventoEditorTela())),
        GoRoute(path: 'salas', pageBuilder: (c, s) => paginaIntranet(s, const SalasAdminTela())),
        GoRoute(path: ':id', pageBuilder: (c, s) => paginaIntranet(s, EventoPainelTela(id: s.pathParameters['id']!))),
      ],
    ),
    GoRoute(
      path: '/admin/intranet',
      pageBuilder: (c, s) => paginaIntranet(
        s,
        AdminIntranetTela(
          abaInicial: AbaAdminIntranet.values.where((a) => a.name == s.uri.queryParameters['aba']).firstOrNull ?? AbaAdminIntranet.atalhos,
        ),
      ),
    ),
  ];
}

/// GoRouter interno do modal. Não disputa o histórico do navegador com o roteador principal.
GoRouter criarRotasInternasIntranet({String inicial = '/inicio', Listenable? refresh}) {
  return GoRouter(
    initialLocation: inicial,
    refreshListenable: refresh,
    routes: rotasDosCamposIntranet(),
  );
}
