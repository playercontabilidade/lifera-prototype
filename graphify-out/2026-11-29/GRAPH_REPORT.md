# Graph Report - Lifera  (2026-11-29)

## Corpus Check
- 60 files · ~205,909 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1105 nodes · 1604 edges · 49 communities (41 shown, 5 thin omitted)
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
- package:flutter/material.dart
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
- ../../../core/design_system/lf.dart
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
- comunicado_tela.dart
- lf_estrutura.dart
- IconData
- CartaoHumor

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
- `LiferaApp` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/app/lifera_app.dart → None  _Bridges community 41 → community 44_
- `_ItemMenu` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/casca/lf_casca.dart → None  _Bridges community 44 → community 43_
- `_LfAbaItem` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_abas.dart → None  _Bridges community 44 → community 34_
- `LfBusca` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_campos.dart → None  _Bridges community 44 → community 10_
- `_LfVisualizador` --inherits--> `StatefulWidget`  [EXTRACTED]
  lib/core/design_system/componentes/lf_visualizador.dart → None  _Bridges community 44 → community 42_

## Import Cycles
- None detected.

## Communities (49 total, 5 thin omitted)

### Community 0 - "lf_tokens.dart"
Cohesion: 0.02
Nodes (83): aviso, avisoTexto, barraInferior, barreira, barreiraLeve, borda, bordaForte, botao (+75 more)

### Community 1 - "modelos.dart"
Cohesion: 0.02
Nodes (106): alvoIds, AndamentoTrilha, ano, aplausos, assunto, atrasada, autorId, caminho (+98 more)

### Community 2 - "../../../core/acesso/modulo.dart"
Cohesion: 0.13
Nodes (16): ../../core/acesso/acesso.dart, ../../../core/acesso/modulo.dart, Modulo, AdminModulosTela, build, _CartaoModulo, contratado, m (+8 more)

### Community 3 - "modulo.dart"
Cohesion: 0.06
Nodes (33): bool get, _admin, beneficios, caminho, descricao, doCaminho, gereEquipe, _gestao (+25 more)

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
Cohesion: 0.11
Nodes (18): aoTocar, build, claro, contorno, cor, createState, dica, expandir (+10 more)

### Community 9 - "lf_casca.dart"
Cohesion: 0.06
Nodes (30): ../acesso/acesso.dart, busca_global.dart, _abrirMais, abrirModulo, ativo, _BarraCenario, _BarraInferior, _bordaAtalho (+22 more)

### Community 10 - "lf_campos.dart"
Cohesion: 0.07
Nodes (27): double?, aoMudar, aoTocar, ativo, build, compacta, compacto, contagem (+19 more)

### Community 11 - "cartoes_inicio.dart"
Cohesion: 0.05
Nodes (39): dart:async, foto_exemplo.dart, AtalhoSistema, Publicacao, _abrirFrases, _abrirPendencias, aoTocar, atalho (+31 more)

### Community 12 - "busca_global.dart"
Cohesion: 0.11
Nodes (18): ../acesso/modulo.dart, ../design_system/lf.dart, abrirBuscaGlobal, abrirNotificacoes, aoAbrir, aoTocar, build, createState (+10 more)

### Community 13 - "lf_padrao_v2.dart"
Cohesion: 0.06
Nodes (30): lf_modal.dart, acao, build, copiar, cor, corDoHumor, direita, etiqueta (+22 more)

### Community 14 - "package:flutter/material.dart"
Cohesion: 0.09
Nodes (34): app/lifera_app.dart, Container, dart:ui, LfCapa, main, package:flutter/material.dart, package:flutter/services.dart, package:flutter_test/flutter_test.dart (+26 more)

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
Cohesion: 0.06
Nodes (36): DateTime, anel, ativo, build, corDoAvatar, data, destaque, icone (+28 more)

### Community 25 - "comunicacao_tela.dart"
Cohesion: 0.09
Nodes (23): CategoriaComunicado, _aba, _AlternadorNaoLidos, aoMudar, build, c, ComunicacaoTela, _ComunicacaoTelaState (+15 more)

### Community 26 - "humorometro_tela.dart"
Cohesion: 0.05
Nodes (40): anos, _d2, data, dataLonga, diaMes, Fmt, hora, mes (+32 more)

### Community 27 - "agenda_tela.dart"
Cohesion: 0.07
Nodes (28): Evento, _abrirReserva, _agenda, AgendaTela, _AgendaTelaState, aoEscolher, assunto, build (+20 more)

### Community 28 - "diretorio_tela.dart"
Cohesion: 0.13
Nodes (16): BoxDecoration get, aoTocar, ativa, build, _busca, _caixa, createState, _dep (+8 more)

### Community 29 - "../../../core/design_system/lf.dart"
Cohesion: 0.15
Nodes (12): cartoes_inicio.dart, ../../../core/design_system/lf.dart, ../../../core/sessao/sessao.dart, ../../../dados/exemplos.dart, ../inicio/foto_exemplo.dart, lfCapaDe, GaleriaAlbumTela, id (+4 more)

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
Cohesion: 0.13
Nodes (15): AniversariantesTela, _AniversariantesTelaState, _anosTexto, build, _Calendario, _casa, createState, dias (+7 more)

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
Cohesion: 0.09
Nodes (22): ../../../dados/modelos.dart, FotoExemplo, Tarefa, build, foto, FotoExemploImagem, grande, build (+14 more)

### Community 41 - "lifera_app.dart"
Cohesion: 0.20
Nodes (10): GoRouter, build, createState, inicial, LiferaApp, _LiferaAppState, _rotas, sessao (+2 more)

### Community 42 - "lf_visualizador.dart"
Cohesion: 0.07
Nodes (28): Acesso, contratado, contratados, Empresa, estado, EstadoAcesso, id, liberado (+20 more)

### Community 44 - "State"
Cohesion: 0.18
Nodes (15): _Busca, _BuscaState, LfBotao, _LfBotaoState, _Linha, _AtalhoItem, _AtalhoItemState, Compositor (+7 more)

### Community 45 - "comunicado_tela.dart"
Cohesion: 0.17
Nodes (11): ../../../dados/capa.dart, Comunicado, atual, c, ComunicadoTela, _Confirmacoes, icone, id (+3 more)

### Community 46 - "lf_estrutura.dart"
Cohesion: 0.13
Nodes (14): acao, acoes, build, descricao, filhos, icone, LfCabecalhoTela, LfPagina (+6 more)

### Community 48 - "IconData"
Cohesion: 0.18
Nodes (10): IconData, aoTocar, ativo, build, icone, iconeAtivo, LfReacao, rotulo (+2 more)

## Knowledge Gaps
- **725 isolated node(s):** `sessao`, `inicial`, `_rotas`, `createState`, `build` (+720 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 793 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Perfil` connect `modulo.dart` to `lf_casca.dart`, `sessao.dart`, `modelos.dart`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Why does `build` connect `comunicacao_tela.dart` to `cartoes_inicio.dart`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Why does `_LinhaState` connect `aniversariantes_tela.dart` to `State`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **What connects `sessao`, `inicial`, `_rotas` to the rest of the system?**
  _725 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `lf_tokens.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.023809523809523808 - nodes in this community are weakly interconnected._
- **Should `modelos.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.018691588785046728 - nodes in this community are weakly interconnected._
- **Should `../../../core/acesso/modulo.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.13450292397660818 - nodes in this community are weakly interconnected._