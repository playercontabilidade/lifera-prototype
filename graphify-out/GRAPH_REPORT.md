# Graph Report - Lifera  (2026-11-29)

## Corpus Check
- 60 files · ~288,668 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1109 nodes · 1608 edges · 52 communities (45 shown, 4 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- lf_tokens.dart
- modelos.dart
- ../../../core/acesso/modulo.dart
- modulo.dart
- sessao.dart
- exemplos.dart
- lf_cartao.dart
- novo_comunicado_tela.dart
- lf_botao.dart
- lf_casca.dart
- lf_campos.dart
- cartoes_inicio.dart
- busca_global.dart
- lf_padrao_v2.dart
- f10_test.dart
- rotas.dart
- lf.dart
- manifest.json
- MainActivity.kt
- lifera
- StatelessWidget
- lf_marcadores.dart
- comunicacao_tela.dart
- humorometro_tela.dart
- agenda_tela.dart
- diretorio_tela.dart
- ../../../core/sessao/sessao.dart
- SessaoDemo
- sobre_tela.dart
- SessaoContexto
- biblioteca_tela.dart
- lf_abas.dart
- aniversariantes_tela.dart
- lf_modal.dart
- ficha_pessoa_tela.dart
- lf_tokens.dart
- build
- tarefas_tela.dart
- lifera_app.dart
- lf_visualizador.dart
- _ItemMenu
- State
- formatos.dart
- lf_estrutura.dart
- acesso.dart
- IconData
- admin_usuarios_tela.dart
- package:flutter/material.dart
- ../../../core/design_system/lf.dart

## God Nodes (most connected - your core abstractions)
1. `Pessoa` - 8 edges
2. `Modulo` - 6 edges
3. `Perfil` - 5 edges
4. `build` - 5 edges
5. `SessaoDemo` - 4 edges
6. `Comunicado` - 4 edges
7. `LiferaApp` - 3 edges
8. `_LiferaAppState` - 3 edges
9. `Empresa` - 3 edges
10. `_Busca` - 3 edges

## Surprising Connections (you probably didn't know these)
- `_Busca` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/casca/busca_global.dart → None  _Bridges community 44 → community 12_
- `_ItemMenu` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/casca/lf_casca.dart → None  _Bridges community 44 → community 43_
- `_LfAbaItem` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_abas.dart → None  _Bridges community 44 → community 34_
- `LfBotao` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_botao.dart → None  _Bridges community 44 → community 8_
- `LfBusca` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_campos.dart → None  _Bridges community 44 → community 10_

## Import Cycles
- None detected.

## Communities (52 total, 4 thin omitted)

### Community 0 - "lf_tokens.dart"
Cohesion: 0.02
Nodes (83): aviso, avisoTexto, barraInferior, barreira, barreiraLeve, borda, bordaForte, botao (+75 more)

### Community 1 - "modelos.dart"
Cohesion: 0.02
Nodes (106): alvoIds, AndamentoTrilha, ano, aplausos, assunto, atrasada, autorId, caminho (+98 more)

### Community 2 - "../../../core/acesso/modulo.dart"
Cohesion: 0.13
Nodes (17): ../../core/acesso/acesso.dart, ../../../core/acesso/modulo.dart, Modulo, AdminModulosTela, build, _CartaoModulo, contratado, m (+9 more)

### Community 3 - "modulo.dart"
Cohesion: 0.08
Nodes (23): bool get, _admin, beneficios, caminho, descricao, doCaminho, gereEquipe, _gestao (+15 more)

### Community 4 - "sessao.dart"
Cohesion: 0.03
Nodes (66): Humor? get, alterarPerfil, alternarMotivo, alternarPresenca, alternarReacao, audiencia, _boasVindas, cancelarReserva (+58 more)

### Community 5 - "exemplos.dart"
Cohesion: 0.05
Nodes (42): ../core/design_system/componentes/lf_marcadores.dart, ../core/design_system/lf_tokens.dart, albuns, andamentoNovosColaboradores, atalhos, checklist, comunicados, construtora (+34 more)

### Community 6 - "lf_cartao.dart"
Cohesion: 0.11
Nodes (18): Color, acao, aoTocar, build, cor, descricao, destaque, filho (+10 more)

### Community 7 - "novo_comunicado_tela.dart"
Cohesion: 0.05
Nodes (38): FormState, Publico, TipoPublico, build, aoMudar, aoTocar, ativa, autor (+30 more)

### Community 8 - "lf_botao.dart"
Cohesion: 0.10
Nodes (20): aoTocar, build, claro, contorno, cor, createState, dica, expandir (+12 more)

### Community 9 - "lf_casca.dart"
Cohesion: 0.06
Nodes (30): ../acesso/acesso.dart, busca_global.dart, _abrirMais, abrirModulo, ativo, _BarraCenario, _BarraInferior, _bordaAtalho (+22 more)

### Community 10 - "lf_campos.dart"
Cohesion: 0.07
Nodes (27): double?, aoMudar, aoTocar, ativo, build, compacta, compacto, contagem (+19 more)

### Community 11 - "cartoes_inicio.dart"
Cohesion: 0.05
Nodes (41): dart:async, foto_exemplo.dart, AtalhoSistema, Publicacao, _abrirFrases, _abrirPendencias, aoTocar, atalho (+33 more)

### Community 12 - "busca_global.dart"
Cohesion: 0.10
Nodes (20): ../acesso/modulo.dart, ../design_system/lf.dart, abrirBuscaGlobal, abrirNotificacoes, aoAbrir, aoTocar, build, _Busca (+12 more)

### Community 13 - "lf_padrao_v2.dart"
Cohesion: 0.04
Nodes (45): lf_modal.dart, acao, build, copiar, cor, corDoHumor, _corpo, direita (+37 more)

### Community 14 - "f10_test.dart"
Cohesion: 0.11
Nodes (30): Container, dart:ui, package:flutter/services.dart, package:flutter_test/flutter_test.dart, package:google_fonts/google_fonts.dart, package:lifera/app/lifera_app.dart, package:lifera/app/rotas.dart, package:lifera/core/acesso/acesso.dart (+22 more)

### Community 15 - "rotas.dart"
Cohesion: 0.07
Nodes (27): ../core/casca/lf_casca.dart, criarRotas, inicial, m, _pagina, redirecionar, sessao, state (+19 more)

### Community 16 - "lf.dart"
Cohesion: 0.15
Nodes (12): componentes/lf_abas.dart, componentes/lf_botao.dart, componentes/lf_campos.dart, componentes/lf_capa.dart, componentes/lf_cartao.dart, componentes/lf_estrutura.dart, componentes/lf_marcadores.dart, componentes/lf_modal.dart (+4 more)

### Community 17 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 23 - "StatelessWidget"
Cohesion: 0.08
Nodes (25): AniversarioHoje, AtalhosInicio, AtalhosSeuPonto, _BotaoBoasVindas, _BotaoParabens, CartaoHumorSemana, ConviteIntranet, _CorpoAniversario (+17 more)

### Community 24 - "lf_marcadores.dart"
Cohesion: 0.08
Nodes (24): DateTime, anel, ativo, build, corDoAvatar, data, destaque, icone (+16 more)

### Community 25 - "comunicacao_tela.dart"
Cohesion: 0.05
Nodes (40): ../../../dados/capa.dart, ../../../dados/modelos.dart, CategoriaComunicado, Comunicado, FotoExemplo, _aba, _AlternadorNaoLidos, aoMudar (+32 more)

### Community 26 - "humorometro_tela.dart"
Cohesion: 0.08
Nodes (24): Humor, aoTocar, apagada, ativa, atual, build, _caixa, _Calor (+16 more)

### Community 27 - "agenda_tela.dart"
Cohesion: 0.08
Nodes (26): Evento, _abrirReserva, _agenda, AgendaTela, _AgendaTelaState, aoEscolher, assunto, build (+18 more)

### Community 28 - "diretorio_tela.dart"
Cohesion: 0.13
Nodes (16): BoxDecoration get, aoTocar, ativa, build, _busca, _caixa, createState, _dep (+8 more)

### Community 29 - "../../../core/sessao/sessao.dart"
Cohesion: 0.20
Nodes (9): cartoes_inicio.dart, ../../../core/sessao/sessao.dart, ../../../dados/exemplos.dart, ../inicio/foto_exemplo.dart, GaleriaAlbumTela, id, build, InicioTela (+1 more)

### Community 30 - "SessaoDemo"
Cohesion: 0.50
Nodes (4): ChangeNotifier, InheritedNotifier, SessaoDemo, SessaoEscopo

### Community 31 - "sobre_tela.dart"
Cohesion: 0.12
Nodes (16): MarcoHistoria, _BlocoInstitucional, build, _caixaSobre, destaque, icone, _LinhaHistoria, m (+8 more)

### Community 33 - "biblioteca_tela.dart"
Cohesion: 0.12
Nodes (18): int?, ConteudoBiblioteca, _abrirQuiz, BibliotecaTela, _BibliotecaTelaState, build, _busca, c (+10 more)

### Community 34 - "lf_abas.dart"
Cohesion: 0.12
Nodes (17): abas, aoTocar, aoTrocar, ativa, build, contagem, createState, direita (+9 more)

### Community 35 - "aniversariantes_tela.dart"
Cohesion: 0.15
Nodes (13): AniversariantesTela, _AniversariantesTelaState, _anosTexto, build, _Calendario, _casa, createState, dias (+5 more)

### Community 36 - "lf_modal.dart"
Cohesion: 0.25
Nodes (7): lf_botao.dart, lfAviso, perigo, rotuloCancelar, soFechar, T, VoidCallback? aoConfirmar,
  String

### Community 37 - "ficha_pessoa_tela.dart"
Cohesion: 0.14
Nodes (13): ../../../core/util/formatos.dart, anos, build, _Capa, _Contato, _Equipe, FichaPessoaTela, _Gestao (+5 more)

### Community 38 - "lf_tokens.dart"
Cohesion: 0.33
Nodes (5): lf_tokens.dart, base, _borda, copyWith, lfTema

### Community 39 - "build"
Cohesion: 0.67
Nodes (3): build, build, Route /inicio

### Community 40 - "tarefas_tela.dart"
Cohesion: 0.12
Nodes (16): Tarefa, build, createState, gestao, _LinhaTarefa, _ListaTarefas, _novoIdx, onChange (+8 more)

### Community 41 - "lifera_app.dart"
Cohesion: 0.22
Nodes (8): GoRouter, build, createState, inicial, _rotas, sessao, package:flutter_localizations/flutter_localizations.dart, rotas.dart

### Community 42 - "lf_visualizador.dart"
Cohesion: 0.13
Nodes (14): aoTocar, ativa, autor, build, createState, dica, fotos, _i (+6 more)

### Community 44 - "State"
Cohesion: 0.13
Nodes (21): LiferaApp, _LiferaAppState, _LfVisualizador, _LfVisualizadorState, _SalasPainel, _SalasPainelState, _Linha, _LinhaState (+13 more)

### Community 45 - "formatos.dart"
Cohesion: 0.14
Nodes (13): anos, _d2, data, dataLonga, diaMes, Fmt, hora, mes (+5 more)

### Community 46 - "lf_estrutura.dart"
Cohesion: 0.13
Nodes (14): acao, acoes, build, descricao, filhos, icone, LfCabecalhoTela, LfPagina (+6 more)

### Community 47 - "acesso.dart"
Cohesion: 0.15
Nodes (12): Acesso, contratado, contratados, Empresa, estado, EstadoAcesso, id, liberado (+4 more)

### Community 48 - "IconData"
Cohesion: 0.18
Nodes (10): IconData, aoTocar, ativo, build, icone, iconeAtivo, LfReacao, rotulo (+2 more)

### Community 49 - "admin_usuarios_tela.dart"
Cohesion: 0.20
Nodes (10): Perfil, Pessoa, AdminUsuariosTela, _AdminUsuariosTelaState, build, _busca, createState, _Linha (+2 more)

### Community 50 - "package:flutter/material.dart"
Cohesion: 0.29
Nodes (5): app/lifera_app.dart, LfCapa, main, package:flutter/material.dart, typedef

### Community 51 - "../../../core/design_system/lf.dart"
Cohesion: 0.50
Nodes (3): ../../../core/design_system/lf.dart, lfCapaDe, modelos.dart

## Knowledge Gaps
- **728 isolated node(s):** `sessao`, `inicial`, `_rotas`, `createState`, `build` (+723 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 797 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Perfil` connect `admin_usuarios_tela.dart` to `lf_casca.dart`, `modulo.dart`, `sessao.dart`, `modelos.dart`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Why does `_LinhaState` connect `State` to `aniversariantes_tela.dart`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Why does `SessaoContexto` connect `SessaoContexto` to `sessao.dart`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **What connects `sessao`, `inicial`, `_rotas` to the rest of the system?**
  _728 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `lf_tokens.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.023809523809523808 - nodes in this community are weakly interconnected._
- **Should `modelos.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.018691588785046728 - nodes in this community are weakly interconnected._
- **Should `../../../core/acesso/modulo.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.12631578947368421 - nodes in this community are weakly interconnected._