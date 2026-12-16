import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/acesso/acesso.dart';
import '../core/acesso/modulo.dart';
import '../core/casca/lf_casca.dart';
import '../core/sessao/sessao.dart';
import '../modulos/admin/admin_intranet_tela.dart';
import '../modulos/admin/admin_modulos_tela.dart';
import '../modulos/admin/admin_usuarios_tela.dart';
import '../modulos/conheca/conheca_tela.dart';
import '../modulos/em_construcao_tela.dart';
import '../modulos/intranet/aniversariantes/aniversariantes_tela.dart';
import '../modulos/intranet/comunicacao/comunicacao_tela.dart';
import '../modulos/intranet/comunicacao/comunicado_tela.dart';
import '../modulos/intranet/comunicacao/gerir_comunicados_tela.dart';
import '../modulos/intranet/comunicacao/novo_comunicado_tela.dart';
import '../modulos/intranet/diretorio/diretorio_tela.dart';
import '../modulos/intranet/diretorio/ficha_pessoa_tela.dart';
import '../modulos/intranet/humorometro/humorometro_tela.dart';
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
import '../modulos/intranet/publicacoes/publicacao_editor_tela.dart';
import '../modulos/intranet/publicacoes/publicacoes_tela.dart';
import '../modulos/intranet/galeria/fila_aprovacao_tela.dart';
import '../modulos/intranet/galeria/galeria_album_tela.dart';
import '../modulos/intranet/galeria/galeria_tela.dart';
import '../modulos/intranet/inicio/inicio_tela.dart';
import '../modulos/intranet/inicio/mural_post_tela.dart';
import '../modulos/intranet/sobre/sobre_tela.dart';
import '../modulos/intranet/tarefas/checklist_gerado_tela.dart';
import '../modulos/intranet/tarefas/minhas_tarefas_tela.dart';
import '../modulos/intranet/tarefas/modelo_editor_tela.dart';
import '../modulos/intranet/tarefas/tarefas_tela.dart';
import '../modulos/escalas/escala_editor_tela.dart';
import '../modulos/escalas/escalas_tela.dart';
import '../modulos/espelho/espelho_tela.dart';
import '../modulos/feriados/feriados_tela.dart';
import '../modulos/ferias/ferias_tela.dart';
import '../modulos/substituicoes/substituicoes_tela.dart';
import '../modulos/pessoas/auditoria_tela.dart';
import '../modulos/pessoas/campos_tela.dart';
import '../modulos/pessoas/colaborador_novo_tela.dart';
import '../modulos/pessoas/colaborador_perfil_tela.dart';
import '../modulos/pessoas/colaboradores_tela.dart';
import '../modulos/pessoas/departamentos_tela.dart';
import '../modulos/pessoas/locais_tela.dart';
import '../modulos/pessoas/motivos_tela.dart';

/// Guarda de acesso (spec §8.2 e §9.1). Função pura para poder ser testada.
String? redirecionar(String caminho, SessaoDemo s) {
  if (caminho == '/' || caminho.isEmpty) return '/inicio';

  if (caminho.startsWith('/conheca/')) {
    final m = Modulo.porSlug(caminho.substring('/conheca/'.length));
    if (m == null) return '/inicio';
    return switch (s.estado(m)) {
      EstadoAcesso.bloqueado => null,
      EstadoAcesso.liberado => m.caminho,
      EstadoAcesso.oculto => '/inicio',
    };
  }

  final m = Modulo.doCaminho(caminho);
  if (m == null) return '/inicio';
  switch (s.estado(m)) {
    case EstadoAcesso.oculto:
      return '/inicio';
    case EstadoAcesso.bloqueado:
      return '/conheca/${m.slug}';
    case EstadoAcesso.liberado:
      if (caminho.startsWith('/m/') && m.temTela) return m.caminho;
      if (caminho == '/comunicacao/novo' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/comunicacao';
      if ((caminho == '/comunicacao/gerir' || caminho.endsWith('/editar') && caminho.startsWith('/comunicacao/')) && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/comunicacao';
      if (caminho == '/inicio/denuncias' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/inicio';
      if (caminho == '/escalas/nova' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/escalas';
      if (caminho == '/galeria/novo' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/galeria';
      if (caminho == '/agenda/novo' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/agenda';
      if (caminho == '/agenda/salas' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/agenda';
      if ((caminho == '/biblioteca/novo' || caminho == '/biblioteca/trilha') && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/biblioteca';
      if (caminho == '/tarefas/modelo' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/tarefas';
      if (caminho == '/pessoas') return '/pessoas/colaboradores';
      return null;
  }
}

Page<void> _pagina(GoRouterState state, Widget tela) => NoTransitionPage(key: state.pageKey, child: tela);

GoRouter criarRotas(SessaoDemo sessao, {String inicial = '/inicio'}) {
  Widget tela(Modulo m) => EmConstrucaoTela(modulo: m);
  return GoRouter(
    initialLocation: inicial,
    refreshListenable: sessao,
    redirect: (context, state) => redirecionar(state.uri.path, sessao),
    routes: [
      ShellRoute(
        builder: (context, state, child) => LfCasca(caminho: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/inicio',
            pageBuilder: (c, s) => _pagina(s, const InicioTela()),
            routes: [
              GoRoute(path: 'denuncias', pageBuilder: (c, s) => _pagina(s, const DenunciasTela())),
              GoRoute(
                path: 'post/:id',
                pageBuilder: (c, s) => _pagina(s, PostAbertoTela(id: s.pathParameters['id']!)),
                routes: [GoRoute(path: 'editar', pageBuilder: (c, s) => _pagina(s, EditarPostTela(id: s.pathParameters['id']!)))],
              ),
            ],
          ),
          GoRoute(
            path: '/comunicacao',
            pageBuilder: (c, s) => _pagina(s, const ComunicacaoTela()),
            routes: [
              GoRoute(path: 'novo', pageBuilder: (c, s) => _pagina(s, const NovoComunicadoTela())),
              GoRoute(path: 'gerir', pageBuilder: (c, s) => _pagina(s, const GerirComunicadosTela())),
              GoRoute(
                path: ':id',
                pageBuilder: (c, s) => _pagina(s, ComunicadoTela(id: s.pathParameters['id']!)),
                routes: [GoRoute(path: 'editar', pageBuilder: (c, s) => _pagina(s, EditarComunicadoTela(id: s.pathParameters['id']!)))],
              ),
            ],
          ),
          GoRoute(
            path: '/publicacoes',
            pageBuilder: (c, s) => _pagina(s, const PublicacoesTela()),
            routes: [
              GoRoute(path: 'nova', pageBuilder: (c, s) => _pagina(s, const PublicacaoEditorTela())),
              GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, PublicacaoEditorTela(id: s.pathParameters['id']))),
            ],
          ),
          GoRoute(path: '/aniversariantes', pageBuilder: (c, s) => _pagina(s, const AniversariantesTela())),
          GoRoute(
            path: '/diretorio',
            pageBuilder: (c, s) => _pagina(s, const DiretorioTela()),
            routes: [GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, FichaPessoaTela(id: s.pathParameters['id']!)))],
          ),
          GoRoute(path: '/humorometro', pageBuilder: (c, s) => _pagina(s, const HumorometroTela())),
          GoRoute(path: '/sobre', pageBuilder: (c, s) => _pagina(s, const SobreTela())),
          GoRoute(
            path: '/biblioteca',
            pageBuilder: (c, s) => _pagina(s, const BibliotecaTela()),
            routes: [
              GoRoute(path: 'progresso', pageBuilder: (c, s) => _pagina(s, const MeuProgressoTela())),
              GoRoute(path: 'novo', pageBuilder: (c, s) => _pagina(s, const ConteudoEditorTela())),
              GoRoute(path: 'trilha', pageBuilder: (c, s) => _pagina(s, const TrilhaEditorTela())),
              GoRoute(path: 'quiz/:id', pageBuilder: (c, s) => _pagina(s, QuizTela(id: s.pathParameters['id']!))),
            ],
          ),
          GoRoute(
            path: '/galeria',
            pageBuilder: (c, s) => _pagina(s, const GaleriaTela()),
            routes: [
              GoRoute(path: 'novo', pageBuilder: (c, s) => _pagina(s, const AlbumEditorTela())),
              GoRoute(path: 'aprovar', pageBuilder: (c, s) => _pagina(s, const FilaAprovacaoTela())),
              GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, GaleriaAlbumTela(id: s.pathParameters['id']!))),
            ],
          ),
          GoRoute(
            path: '/agenda',
            pageBuilder: (c, s) => _pagina(s, const AgendaTela()),
            routes: [
              GoRoute(path: 'novo', pageBuilder: (c, s) => _pagina(s, const EventoEditorTela())),
              GoRoute(path: 'salas', pageBuilder: (c, s) => _pagina(s, const SalasAdminTela())),
              GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, EventoPainelTela(id: s.pathParameters['id']!))),
            ],
          ),
          GoRoute(
            path: '/tarefas',
            pageBuilder: (c, s) => _pagina(s, const TarefasTela()),
            routes: [
              GoRoute(path: 'minhas', pageBuilder: (c, s) => _pagina(s, const MinhasTarefasTela())),
              GoRoute(path: 'modelo', pageBuilder: (c, s) => _pagina(s, const ModeloEditorTela())),
              GoRoute(path: 'gerado/:id', pageBuilder: (c, s) => _pagina(s, ChecklistGeradoTela(pessoaId: s.pathParameters['id']!))),
            ],
          ),
          GoRoute(path: '/pessoas', pageBuilder: (c, s) => _pagina(s, const ColaboradoresTela()), routes: [
            GoRoute(path: 'colaboradores', pageBuilder: (c, s) => _pagina(s, const ColaboradoresTela()), routes: [
              GoRoute(path: 'novo', pageBuilder: (c, s) => _pagina(s, const ColaboradorNovoTela())),
              GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, ColaboradorPerfilTela(id: s.pathParameters['id']!))),
            ]),
            GoRoute(path: 'departamentos', pageBuilder: (c, s) => _pagina(s, const DepartamentosTela())),
            GoRoute(path: 'locais', pageBuilder: (c, s) => _pagina(s, const LocaisTela())),
            GoRoute(path: 'motivos', pageBuilder: (c, s) => _pagina(s, const MotivosTela())),
            GoRoute(path: 'campos', pageBuilder: (c, s) => _pagina(s, const CamposTela())),
            GoRoute(path: 'auditoria', pageBuilder: (c, s) => _pagina(s, const AuditoriaTela())),
          ]),
          GoRoute(
            path: '/escalas',
            pageBuilder: (c, s) => _pagina(s, const EscalasTela()),
            routes: [
              GoRoute(
                path: 'nova',
                pageBuilder: (c, s) => _pagina(s, EscalaEditorTela(escalaId: s.uri.queryParameters['id'])),
              ),
            ],
          ),
          GoRoute(path: '/feriados', pageBuilder: (c, s) => _pagina(s, const FeriadosTela())),
          GoRoute(path: '/ferias', pageBuilder: (c, s) => _pagina(s, const FeriasTela())),
          GoRoute(path: '/substituicoes', pageBuilder: (c, s) => _pagina(s, const SubstituicoesTela())),
          GoRoute(path: '/espelho', pageBuilder: (c, s) => _pagina(s, const EspelhoTela())),
          GoRoute(
            path: '/conheca/:modulo',
            pageBuilder: (c, s) => _pagina(s, ConhecaTela(modulo: Modulo.porSlug(s.pathParameters['modulo']!)!)),
          ),
          GoRoute(path: '/admin/modulos', pageBuilder: (c, s) => _pagina(s, const AdminModulosTela())),
          GoRoute(path: '/admin/usuarios', pageBuilder: (c, s) => _pagina(s, const AdminUsuariosTela())),
          GoRoute(
            path: '/admin/intranet',
            pageBuilder: (c, s) => _pagina(
              s,
              AdminIntranetTela(
                abaInicial: AbaAdminIntranet.values.where((a) => a.name == s.uri.queryParameters['aba']).firstOrNull ?? AbaAdminIntranet.atalhos,
              ),
            ),
          ),
          GoRoute(
            path: '/m/:modulo',
            pageBuilder: (c, s) => _pagina(s, tela(Modulo.porSlug(s.pathParameters['modulo']!)!)),
          ),
        ],
      ),
    ],
  );
}
