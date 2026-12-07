import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/acesso/acesso.dart';
import '../core/acesso/modulo.dart';
import '../core/casca/lf_casca.dart';
import '../core/sessao/sessao.dart';
import '../modulos/admin/admin_modulos_tela.dart';
import '../modulos/admin/admin_usuarios_tela.dart';
import '../modulos/conheca/conheca_tela.dart';
import '../modulos/em_construcao_tela.dart';
import '../modulos/intranet/aniversariantes/aniversariantes_tela.dart';
import '../modulos/intranet/comunicacao/comunicacao_tela.dart';
import '../modulos/intranet/comunicacao/comunicado_tela.dart';
import '../modulos/intranet/comunicacao/novo_comunicado_tela.dart';
import '../modulos/intranet/diretorio/diretorio_tela.dart';
import '../modulos/intranet/diretorio/ficha_pessoa_tela.dart';
import '../modulos/intranet/humorometro/humorometro_tela.dart';
import '../modulos/intranet/agenda/agenda_tela.dart';
import '../modulos/intranet/biblioteca/biblioteca_tela.dart';
import '../modulos/intranet/galeria/galeria_album_tela.dart';
import '../modulos/intranet/galeria/galeria_tela.dart';
import '../modulos/intranet/inicio/inicio_tela.dart';
import '../modulos/intranet/sobre/sobre_tela.dart';
import '../modulos/intranet/tarefas/tarefas_tela.dart';
import '../modulos/escalas/escala_editor_tela.dart';
import '../modulos/escalas/escalas_tela.dart';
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
      if (caminho == '/escalas/nova' && !(s.perfil == Perfil.admin || s.perfil == Perfil.rh)) return '/escalas';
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
          GoRoute(path: '/inicio', pageBuilder: (c, s) => _pagina(s, const InicioTela())),
          GoRoute(
            path: '/comunicacao',
            pageBuilder: (c, s) => _pagina(s, const ComunicacaoTela()),
            routes: [
              GoRoute(path: 'novo', pageBuilder: (c, s) => _pagina(s, const NovoComunicadoTela())),
              GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, ComunicadoTela(id: s.pathParameters['id']!))),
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
          GoRoute(path: '/biblioteca', pageBuilder: (c, s) => _pagina(s, const BibliotecaTela())),
          GoRoute(
            path: '/galeria',
            pageBuilder: (c, s) => _pagina(s, const GaleriaTela()),
            routes: [
              GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, GaleriaAlbumTela(id: s.pathParameters['id']!))),
            ],
          ),
          GoRoute(path: '/agenda', pageBuilder: (c, s) => _pagina(s, const AgendaTela())),
          GoRoute(path: '/tarefas', pageBuilder: (c, s) => _pagina(s, const TarefasTela())),
          GoRoute(path: '/pessoas', pageBuilder: (c, s) => _pagina(s, const ColaboradoresTela()), routes: [
            GoRoute(path: 'colaboradores', pageBuilder: (c, s) => _pagina(s, const ColaboradoresTela()), routes: [
              GoRoute(path: 'novo', pageBuilder: (c, s) => _pagina(s, const ColaboradorNovoTela())),
              GoRoute(path: ':id', pageBuilder: (c, s) => _pagina(s, ColaboradorPerfilTela(id: s.pathParameters['id']!))),
            ]),
            GoRoute(path: 'departamentos', pageBuilder: (c, s) => _pagina(s, const DepartamentosTela())),
            GoRoute(path: 'locais', pageBuilder: (c, s) => _pagina(s, const LocaisTela())),
            GoRoute(path: 'motivos', pageBuilder: (c, s) => _pagina(s, const MotivosTela())),
            GoRoute(path: 'campos', pageBuilder: (c, s) => _pagina(s, const CamposTela())),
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
          GoRoute(
            path: '/conheca/:modulo',
            pageBuilder: (c, s) => _pagina(s, ConhecaTela(modulo: Modulo.porSlug(s.pathParameters['modulo']!)!)),
          ),
          GoRoute(path: '/admin/modulos', pageBuilder: (c, s) => _pagina(s, const AdminModulosTela())),
          GoRoute(path: '/admin/usuarios', pageBuilder: (c, s) => _pagina(s, const AdminUsuariosTela())),
          GoRoute(
            path: '/m/:modulo',
            pageBuilder: (c, s) => _pagina(s, tela(Modulo.porSlug(s.pathParameters['modulo']!)!)),
          ),
        ],
      ),
    ],
  );
}
