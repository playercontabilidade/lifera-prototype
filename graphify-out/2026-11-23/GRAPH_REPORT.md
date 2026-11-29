# Graph Report - Lifera  (2026-11-23)

## Corpus Check
- 34 files · ~16,773 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 570 nodes · 737 edges · 26 communities (21 shown, 2 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- lf_tokens.dart
- modelos.dart
- comunicacao_tela.dart
- modulo.dart
- sessao.dart
- exemplos.dart
- lf_estrutura.dart
- novo_comunicado_tela.dart
- lf_cartao.dart
- StatelessWidget
- lf_campos.dart
- lf.dart
- busca_global.dart
- formatos.dart
- acesso_test.dart
- rotas.dart
- lf_marcadores.dart
- manifest.json
- MainActivity.kt
- lifera
- lf_modal.dart
- lf_tokens.dart
- package:flutter/material.dart

## God Nodes (most connected - your core abstractions)
1. `build` - 9 edges
2. `Perfil` - 4 edges
3. `Modulo` - 4 edges
4. `SessaoDemo` - 4 edges
5. `Comunicado` - 4 edges
6. `LiferaApp` - 3 edges
7. `_LiferaAppState` - 3 edges
8. `Empresa` - 3 edges
9. `_Busca` - 3 edges
10. `_BuscaState` - 3 edges

## Surprising Connections (you probably didn't know these)
- `LfBotao` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_botao.dart → None  _Bridges community 2 → community 8_
- `LfBusca` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_campos.dart → None  _Bridges community 2 → community 10_
- `NovoComunicadoTela` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/modulos/intranet/comunicacao/novo_comunicado_tela.dart → None  _Bridges community 2 → community 7_
- `_Titulo` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/core/casca/busca_global.dart → None  _Bridges community 12 → community 9_
- `LfBotaoIcone` --inherits--> `StatelessWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_botao.dart → None  _Bridges community 9 → community 8_

## Import Cycles
- None detected.

## Communities (26 total, 2 thin omitted)

### Community 0 - "lf_tokens.dart"
Cohesion: 0.03
Nodes (66): aviso, avisoTexto, barraInferior, borda, bordaForte, botao, botaoPequeno, campo (+58 more)

### Community 1 - "modelos.dart"
Cohesion: 0.04
Nodes (53): DateTime, autorId, caminho, cargo, categoria, comPerfil, confirmaramIds, conteudo (+45 more)

### Community 2 - "comunicacao_tela.dart"
Cohesion: 0.06
Nodes (38): cartoes_inicio.dart, ../../../core/design_system/lf.dart, ../../../core/sessao/sessao.dart, GoRouter, build, createState, inicial, LiferaApp (+30 more)

### Community 3 - "modulo.dart"
Cohesion: 0.05
Nodes (38): bool get, Acesso, contratado, contratados, Empresa, estado, EstadoAcesso, id (+30 more)

### Community 4 - "sessao.dart"
Cohesion: 0.05
Nodes (39): BuildContext, ChangeNotifier, Humor? get, InheritedNotifier, alterarPerfil, audiencia, _chave, comunicado (+31 more)

### Community 5 - "exemplos.dart"
Cohesion: 0.08
Nodes (23): ../core/design_system/componentes/lf_marcadores.dart, comunicados, construtora, departamentos, _diaNoMes, empresas, Exemplos, hoje (+15 more)

### Community 6 - "lf_estrutura.dart"
Cohesion: 0.12
Nodes (15): acao, acoes, build, descricao, filhos, icone, LfCabecalhoTela, LfPagina (+7 more)

### Community 7 - "novo_comunicado_tela.dart"
Cohesion: 0.06
Nodes (33): FormState, TipoPublico, build, aoMudar, build, _categoria, _chave, _confirmar (+25 more)

### Community 8 - "lf_cartao.dart"
Cohesion: 0.05
Nodes (38): Color?, int?, aoTocar, build, contorno, cor, createState, dica (+30 more)

### Community 9 - "StatelessWidget"
Cohesion: 0.05
Nodes (54): ../acesso/acesso.dart, busca_global.dart, ../../../core/acesso/modulo.dart, ../../../core/util/formatos.dart, ../../../dados/modelos.dart, Modulo, _abrirMais, abrirModulo (+46 more)

### Community 10 - "lf_campos.dart"
Cohesion: 0.08
Nodes (25): double?, aoMudar, aoTocar, ativo, build, compacto, contagem, controlador (+17 more)

### Community 11 - "lf.dart"
Cohesion: 0.25
Nodes (7): componentes/lf_botao.dart, componentes/lf_campos.dart, componentes/lf_cartao.dart, componentes/lf_estrutura.dart, componentes/lf_marcadores.dart, componentes/lf_modal.dart, lf_tema.dart

### Community 12 - "busca_global.dart"
Cohesion: 0.10
Nodes (19): ../acesso/modulo.dart, ../../../dados/exemplos.dart, ../design_system/lf.dart, abrirBuscaGlobal, abrirNotificacoes, aoAbrir, aoTocar, build (+11 more)

### Community 13 - "formatos.dart"
Cohesion: 0.13
Nodes (14): anos, _d2, data, dataLonga, diaMes, Fmt, hora, mes (+6 more)

### Community 14 - "acesso_test.dart"
Cohesion: 0.14
Nodes (15): package:flutter_test/flutter_test.dart, package:lifera/app/rotas.dart, package:lifera/core/acesso/acesso.dart, package:lifera/core/acesso/modulo.dart, package:lifera/core/casca/lf_casca.dart, package:lifera/core/sessao/sessao.dart, package:lifera/dados/exemplos.dart, package:lifera/dados/modelos.dart (+7 more)

### Community 15 - "rotas.dart"
Cohesion: 0.12
Nodes (15): ../../../core/acesso/acesso.dart, ../core/casca/lf_casca.dart, criarRotas, inicial, m, _pagina, redirecionar, sessao (+7 more)

### Community 16 - "lf_marcadores.dart"
Cohesion: 0.13
Nodes (14): IconData, build, destaque, icone, iniciais, LfAvatar, lfCorDoTom, LfEtiqueta (+6 more)

### Community 17 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 23 - "lf_modal.dart"
Cohesion: 0.25
Nodes (7): lf_botao.dart, lfAviso, perigo, rotuloCancelar, soFechar, T, VoidCallback? aoConfirmar,
  String

### Community 24 - "lf_tokens.dart"
Cohesion: 0.29
Nodes (6): lf_tokens.dart, base, _borda, copyWith, lfTema, package:google_fonts/google_fonts.dart

### Community 25 - "package:flutter/material.dart"
Cohesion: 0.50
Nodes (3): app/lifera_app.dart, main, package:flutter/material.dart

## Knowledge Gaps
- **369 isolated node(s):** `sessao`, `inicial`, `_rotas`, `createState`, `build` (+364 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 420 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Perfil` connect `modulo.dart` to `StatelessWidget`, `sessao.dart`, `modelos.dart`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Why does `build` connect `novo_comunicado_tela.dart` to `StatelessWidget`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._
- **Why does `SessaoDemo` connect `sessao.dart` to `comunicacao_tela.dart`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **What connects `sessao`, `inicial`, `_rotas` to the rest of the system?**
  _369 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `lf_tokens.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.029850746268656716 - nodes in this community are weakly interconnected._
- **Should `modelos.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.037037037037037035 - nodes in this community are weakly interconnected._
- **Should `comunicacao_tela.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.05853658536585366 - nodes in this community are weakly interconnected._