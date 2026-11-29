# Graph Report - Lifera  (2026-11-25)

## Corpus Check
- 39 files · ~19,289 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 676 nodes · 873 edges · 33 communities (27 shown, 3 thin omitted)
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
- ../../../core/design_system/lf.dart
- acesso_test.dart
- rotas.dart
- lf.dart
- manifest.json
- MainActivity.kt
- lifera
- StatelessWidget
- lf_marcadores.dart
- lifera_app.dart
- comunicacao_tela.dart
- comunicado_tela.dart
- package:flutter/material.dart
- inicio_tela.dart
- SessaoDemo
- build
- SessaoContexto

## God Nodes (most connected - your core abstractions)
1. `Perfil` - 4 edges
2. `Modulo` - 4 edges
3. `SessaoDemo` - 4 edges
4. `Comunicado` - 4 edges
5. `LiferaApp` - 3 edges
6. `_LiferaAppState` - 3 edges
7. `Empresa` - 3 edges
8. `_Busca` - 3 edges
9. `_BuscaState` - 3 edges
10. `_ItemMenu` - 3 edges

## Surprising Connections (you probably didn't know these)
- `_ItemMenu` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/casca/lf_casca.dart → None  _Bridges community 12 → community 9_
- `LfBotao` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_botao.dart → None  _Bridges community 12 → community 8_
- `LfBusca` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_campos.dart → None  _Bridges community 12 → community 10_
- `NovoComunicadoTela` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/modulos/intranet/comunicacao/novo_comunicado_tela.dart → None  _Bridges community 12 → community 7_
- `_Titulo` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/core/casca/busca_global.dart → None  _Bridges community 12 → community 23_

## Import Cycles
- None detected.

## Communities (33 total, 3 thin omitted)

### Community 0 - "lf_tokens.dart"
Cohesion: 0.03
Nodes (75): aviso, avisoTexto, barraInferior, barreira, barreiraLeve, borda, bordaForte, botao (+67 more)

### Community 1 - "modelos.dart"
Cohesion: 0.03
Nodes (62): alvoIds, aplausos, autorId, caminho, cargo, categoria, comentarios, comPerfil (+54 more)

### Community 2 - "package:go_router/go_router.dart"
Cohesion: 0.33
Nodes (5): ../../../core/acesso/modulo.dart, Modulo, EmConstrucaoTela, modulo, package:go_router/go_router.dart

### Community 3 - "modulo.dart"
Cohesion: 0.05
Nodes (39): bool get, Acesso, contratado, contratados, Empresa, estado, EstadoAcesso, id (+31 more)

### Community 4 - "sessao.dart"
Cohesion: 0.04
Nodes (47): Humor? get, alterarPerfil, alternarPresenca, alternarReacao, audiencia, _boasVindas, _chave, _chaveReacao (+39 more)

### Community 5 - "exemplos.dart"
Cohesion: 0.05
Nodes (40): ../core/design_system/componentes/lf_marcadores.dart, anos, _d2, data, dataLonga, diaMes, Fmt, hora (+32 more)

### Community 6 - "lf_cartao.dart"
Cohesion: 0.05
Nodes (42): IconData, acao, aoTocar, build, cor, descricao, destaque, filho (+34 more)

### Community 7 - "novo_comunicado_tela.dart"
Cohesion: 0.09
Nodes (24): FormState, TipoPublico, build, aoMudar, build, _categoria, _chave, _confirmar (+16 more)

### Community 8 - "lf_botao.dart"
Cohesion: 0.09
Nodes (22): Color?, int?, aoTocar, build, claro, contorno, cor, createState (+14 more)

### Community 9 - "lf_casca.dart"
Cohesion: 0.06
Nodes (36): ../acesso/acesso.dart, busca_global.dart, _abrirMais, abrirModulo, ativo, _BarraCenario, _BarraInferior, _bordaAtalho (+28 more)

### Community 10 - "lf_campos.dart"
Cohesion: 0.08
Nodes (25): double?, aoMudar, aoTocar, ativo, build, compacto, contagem, controlador (+17 more)

### Community 11 - "cartoes_inicio.dart"
Cohesion: 0.06
Nodes (31): BoxDecoration get, ../../../dados/capa.dart, dart:async, Evento, Pessoa, Publicacao, _abrirPendencias, _atual (+23 more)

### Community 12 - "busca_global.dart"
Cohesion: 0.08
Nodes (29): ../acesso/modulo.dart, ../design_system/lf.dart, LiferaApp, _LiferaAppState, abrirBuscaGlobal, abrirNotificacoes, aoAbrir, aoTocar (+21 more)

### Community 13 - "../../../core/design_system/lf.dart"
Cohesion: 0.50
Nodes (3): ../../../core/design_system/lf.dart, lfCapaDe, modelos.dart

### Community 14 - "acesso_test.dart"
Cohesion: 0.11
Nodes (20): Container, package:flutter_test/flutter_test.dart, package:google_fonts/google_fonts.dart, package:lifera/app/rotas.dart, package:lifera/core/acesso/acesso.dart, package:lifera/core/acesso/modulo.dart, package:lifera/core/casca/lf_casca.dart, package:lifera/core/design_system/lf.dart (+12 more)

### Community 15 - "rotas.dart"
Cohesion: 0.12
Nodes (15): ../core/acesso/acesso.dart, ../core/casca/lf_casca.dart, criarRotas, inicial, m, _pagina, redirecionar, sessao (+7 more)

### Community 16 - "lf.dart"
Cohesion: 0.08
Nodes (21): componentes/lf_botao.dart, componentes/lf_campos.dart, componentes/lf_capa.dart, componentes/lf_cartao.dart, componentes/lf_estrutura.dart, componentes/lf_marcadores.dart, componentes/lf_modal.dart, componentes/lf_reacao.dart (+13 more)

### Community 17 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 23 - "StatelessWidget"
Cohesion: 0.10
Nodes (20): AniversarioHoje, _BotaoBoasVindas, _BotaoParabens, Compositor, _CorpoAniversario, _CorpoBoasVindas, _CorpoComunicado, _CorpoReconhecimento (+12 more)

### Community 24 - "lf_marcadores.dart"
Cohesion: 0.08
Nodes (24): DateTime, anel, ativo, build, corDoAvatar, data, destaque, icone (+16 more)

### Community 25 - "lifera_app.dart"
Cohesion: 0.22
Nodes (8): GoRouter, build, createState, inicial, _rotas, sessao, package:flutter_localizations/flutter_localizations.dart, rotas.dart

### Community 26 - "comunicacao_tela.dart"
Cohesion: 0.22
Nodes (8): CategoriaComunicado, c, _categoria, createState, _limpar, _LinhaComunicado, _naoLido, _soNaoLidos

### Community 27 - "comunicado_tela.dart"
Cohesion: 0.25
Nodes (7): ../../../core/util/formatos.dart, ../../../dados/modelos.dart, Comunicado, c, ComunicadoTela, _Confirmacoes, id

### Community 28 - "package:flutter/material.dart"
Cohesion: 0.29
Nodes (5): app/lifera_app.dart, LfCapa, main, package:flutter/material.dart, typedef

### Community 29 - "inicio_tela.dart"
Cohesion: 0.33
Nodes (5): cartoes_inicio.dart, ../../../core/sessao/sessao.dart, ../../../dados/exemplos.dart, build, InicioTela

### Community 30 - "SessaoDemo"
Cohesion: 0.50
Nodes (4): ChangeNotifier, InheritedNotifier, SessaoDemo, SessaoEscopo

### Community 31 - "build"
Cohesion: 0.50
Nodes (4): build, build, Route /aniversariantes, Route /comunicacao/novo

## Knowledge Gaps
- **453 isolated node(s):** `sessao`, `inicial`, `_rotas`, `createState`, `build` (+448 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 503 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Perfil` connect `modulo.dart` to `lf_casca.dart`, `sessao.dart`, `modelos.dart`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Why does `SessaoDemo` connect `SessaoDemo` to `lifera_app.dart`, `sessao.dart`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **Why does `Empresa` connect `modulo.dart` to `lf_casca.dart`, `sessao.dart`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **What connects `sessao`, `inicial`, `_rotas` to the rest of the system?**
  _453 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `lf_tokens.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.02631578947368421 - nodes in this community are weakly interconnected._
- **Should `modelos.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.031746031746031744 - nodes in this community are weakly interconnected._
- **Should `modulo.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05121951219512195 - nodes in this community are weakly interconnected._