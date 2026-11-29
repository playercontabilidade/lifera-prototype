# Graph Report - Lifera  (2026-11-26)

## Corpus Check
- 47 files · ~22,241 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 740 nodes · 1005 edges · 40 communities (31 shown, 6 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- lf_tokens.dart
- modelos.dart
- package:go_router/go_router.dart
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
- formatos.dart
- acesso_test.dart
- rotas.dart
- lf.dart
- manifest.json
- MainActivity.kt
- lifera
- StatelessWidget
- lf_marcadores.dart
- comunicacao_tela.dart
- lifera_app.dart
- ../../../core/sessao/sessao.dart
- lf_capa.dart
- package:flutter/material.dart
- SessaoDemo
- _ItemMenu
- SessaoContexto
- diretorio_tela.dart
- lf_estrutura.dart
- lf_reacao.dart
- lf_modal.dart
- CartaoHumor
- lf_tokens.dart
- build

## God Nodes (most connected - your core abstractions)
1. `Modulo` - 6 edges
2. `Perfil` - 5 edges
3. `Pessoa` - 5 edges
4. `SessaoDemo` - 4 edges
5. `Comunicado` - 4 edges
6. `LiferaApp` - 3 edges
7. `_LiferaAppState` - 3 edges
8. `Empresa` - 3 edges
9. `_Busca` - 3 edges
10. `_BuscaState` - 3 edges

## Surprising Connections (you probably didn't know these)
- `_Busca` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/casca/busca_global.dart → None  _Bridges community 25 → community 12_
- `_ItemMenu` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/casca/lf_casca.dart → None  _Bridges community 25 → community 31_
- `LfBotao` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_botao.dart → None  _Bridges community 25 → community 8_
- `LfBusca` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_campos.dart → None  _Bridges community 25 → community 10_
- `NovoComunicadoTela` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/modulos/intranet/comunicacao/novo_comunicado_tela.dart → None  _Bridges community 25 → community 7_

## Import Cycles
- None detected.

## Communities (40 total, 6 thin omitted)

### Community 0 - "lf_tokens.dart"
Cohesion: 0.03
Nodes (75): aviso, avisoTexto, barraInferior, barreira, barreiraLeve, borda, bordaForte, botao (+67 more)

### Community 1 - "modelos.dart"
Cohesion: 0.03
Nodes (62): alvoIds, aplausos, autorId, caminho, cargo, categoria, comentarios, comPerfil (+54 more)

### Community 2 - "package:go_router/go_router.dart"
Cohesion: 0.15
Nodes (14): ../../core/acesso/acesso.dart, ../../../core/acesso/modulo.dart, Modulo, AdminModulosTela, build, _Linha, m, build (+6 more)

### Community 3 - "modulo.dart"
Cohesion: 0.05
Nodes (38): bool get, Acesso, contratado, contratados, Empresa, estado, EstadoAcesso, id (+30 more)

### Community 4 - "sessao.dart"
Cohesion: 0.04
Nodes (47): Humor? get, alterarPerfil, alternarPresenca, alternarReacao, audiencia, _boasVindas, _chave, _chaveReacao (+39 more)

### Community 5 - "exemplos.dart"
Cohesion: 0.07
Nodes (26): ../core/design_system/componentes/lf_marcadores.dart, comunicados, construtora, departamentos, _diaNoMes, empresas, eventos, Exemplos (+18 more)

### Community 6 - "lf_cartao.dart"
Cohesion: 0.11
Nodes (17): acao, aoTocar, build, cor, descricao, destaque, filho, icone (+9 more)

### Community 7 - "novo_comunicado_tela.dart"
Cohesion: 0.09
Nodes (24): FormState, TipoPublico, build, aoMudar, build, _categoria, _chave, _confirmar (+16 more)

### Community 8 - "lf_botao.dart"
Cohesion: 0.09
Nodes (22): Color?, int?, aoTocar, build, claro, contorno, cor, createState (+14 more)

### Community 9 - "lf_casca.dart"
Cohesion: 0.06
Nodes (31): ../acesso/acesso.dart, busca_global.dart, _abrirMais, abrirModulo, ativo, _BarraCenario, _BarraInferior, _bordaAtalho (+23 more)

### Community 10 - "lf_campos.dart"
Cohesion: 0.08
Nodes (25): double?, aoMudar, aoTocar, ativo, build, compacto, contagem, controlador (+17 more)

### Community 11 - "cartoes_inicio.dart"
Cohesion: 0.06
Nodes (31): BoxDecoration get, ../../../dados/capa.dart, dart:async, Evento, Publicacao, _abrirPendencias, _atual, _avatarTocavel (+23 more)

### Community 12 - "busca_global.dart"
Cohesion: 0.10
Nodes (21): ../acesso/modulo.dart, ../design_system/lf.dart, abrirBuscaGlobal, abrirNotificacoes, aoAbrir, aoTocar, build, _Busca (+13 more)

### Community 13 - "formatos.dart"
Cohesion: 0.14
Nodes (13): anos, _d2, data, dataLonga, diaMes, Fmt, hora, mes (+5 more)

### Community 14 - "acesso_test.dart"
Cohesion: 0.11
Nodes (21): Container, package:flutter_test/flutter_test.dart, package:google_fonts/google_fonts.dart, package:lifera/app/rotas.dart, package:lifera/core/acesso/acesso.dart, package:lifera/core/acesso/modulo.dart, package:lifera/core/casca/lf_casca.dart, package:lifera/core/design_system/lf.dart (+13 more)

### Community 15 - "rotas.dart"
Cohesion: 0.09
Nodes (21): ../core/casca/lf_casca.dart, criarRotas, inicial, m, _pagina, redirecionar, sessao, state (+13 more)

### Community 16 - "lf.dart"
Cohesion: 0.20
Nodes (9): componentes/lf_botao.dart, componentes/lf_campos.dart, componentes/lf_capa.dart, componentes/lf_cartao.dart, componentes/lf_estrutura.dart, componentes/lf_marcadores.dart, componentes/lf_modal.dart, componentes/lf_reacao.dart (+1 more)

### Community 17 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 23 - "StatelessWidget"
Cohesion: 0.10
Nodes (20): AniversarioHoje, _BotaoBoasVindas, _BotaoParabens, CartaoHumorSemana, Compositor, _CorpoAniversario, _CorpoBoasVindas, _CorpoComunicado (+12 more)

### Community 24 - "lf_marcadores.dart"
Cohesion: 0.08
Nodes (24): DateTime, anel, ativo, build, corDoAvatar, data, destaque, icone (+16 more)

### Community 25 - "comunicacao_tela.dart"
Cohesion: 0.05
Nodes (45): ../../../core/util/formatos.dart, ../../../dados/modelos.dart, LiferaApp, _LiferaAppState, Perfil, CategoriaComunicado, Comunicado, Pessoa (+37 more)

### Community 26 - "lifera_app.dart"
Cohesion: 0.22
Nodes (8): GoRouter, build, createState, inicial, _rotas, sessao, package:flutter_localizations/flutter_localizations.dart, rotas.dart

### Community 27 - "../../../core/sessao/sessao.dart"
Cohesion: 0.33
Nodes (5): ../../../core/sessao/sessao.dart, build, FichaPessoaTela, id, Route /diretorio

### Community 29 - "package:flutter/material.dart"
Cohesion: 0.13
Nodes (14): app/lifera_app.dart, cartoes_inicio.dart, ../../../core/design_system/lf.dart, ../../../dados/exemplos.dart, ../inicio/cartoes_inicio.dart, lfCapaDe, main, build (+6 more)

### Community 30 - "SessaoDemo"
Cohesion: 0.50
Nodes (4): ChangeNotifier, InheritedNotifier, SessaoDemo, SessaoEscopo

### Community 33 - "diretorio_tela.dart"
Cohesion: 0.14
Nodes (14): build, _busca, _chaveBusca, createState, _departamento, DiretorioTela, _DiretorioTelaState, _limpar (+6 more)

### Community 34 - "lf_estrutura.dart"
Cohesion: 0.12
Nodes (15): acao, acoes, build, descricao, filhos, icone, LfCabecalhoTela, LfPagina (+7 more)

### Community 35 - "lf_reacao.dart"
Cohesion: 0.18
Nodes (10): IconData, aoTocar, ativo, build, icone, iconeAtivo, LfReacao, rotulo (+2 more)

### Community 36 - "lf_modal.dart"
Cohesion: 0.25
Nodes (7): lf_botao.dart, lfAviso, perigo, rotuloCancelar, soFechar, T, VoidCallback? aoConfirmar,
  String

### Community 38 - "lf_tokens.dart"
Cohesion: 0.33
Nodes (5): lf_tokens.dart, base, _borda, copyWith, lfTema

### Community 39 - "build"
Cohesion: 0.67
Nodes (3): build, build, Route /inicio

## Knowledge Gaps
- **480 isolated node(s):** `sessao`, `inicial`, `_rotas`, `createState`, `build` (+475 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 538 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Perfil` connect `comunicacao_tela.dart` to `lf_casca.dart`, `modulo.dart`, `sessao.dart`, `modelos.dart`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Why does `Pessoa` connect `comunicacao_tela.dart` to `modelos.dart`, `cartoes_inicio.dart`, `diretorio_tela.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Why does `Modulo` connect `package:go_router/go_router.dart` to `lf_casca.dart`, `modulo.dart`, `modelos.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **What connects `sessao`, `inicial`, `_rotas` to the rest of the system?**
  _480 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `lf_tokens.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.02631578947368421 - nodes in this community are weakly interconnected._
- **Should `modelos.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.031746031746031744 - nodes in this community are weakly interconnected._
- **Should `modulo.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.052564102564102565 - nodes in this community are weakly interconnected._