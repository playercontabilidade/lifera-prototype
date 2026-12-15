import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../dados/exemplos.dart';
import '../acesso/acesso.dart';
import '../acesso/modulo.dart';
import '../design_system/lf.dart';
import '../sessao/sessao.dart';
import '../../modulos/intranet/intranet_bloqueada.dart';
import 'busca_global.dart';

/// Cores translúcidas do topo (só aqui).
const _brancoBusca = Color(0x14FFFFFF);
const _bordaBusca = Color(0x29FFFFFF);
const _bordaAtalho = Color(0x40FFFFFF);
const _fileteAntigo = Color(0x33FFFFFF);

/// Itens visíveis do menu para a sessão, agrupados (grupo sem item some).
List<(GrupoMenu, List<(Modulo, EstadoAcesso)>)> itensDoMenu(SessaoDemo s) => [
      for (final g in GrupoMenu.values)
        if (_itens(s, g).isNotEmpty) (g, _itens(s, g)),
    ];

List<(Modulo, EstadoAcesso)> _itens(SessaoDemo s, GrupoMenu g) => [
      for (final m in Modulo.values)
        if (m.grupo == g && s.estado(m) != EstadoAcesso.oculto) (m, s.estado(m)),
    ];

/// Segunda tela (2026-12-14): a Intranet tem espaço próprio, com menu próprio.
/// Vale quando o módulo aberto é do grupo Intranet.
bool noEspacoIntranet(Modulo? ativo) => ativo?.grupo == GrupoMenu.intranet;

/// Algum módulo da Intranet está liberado para esta pessoa (R0c).
bool temIntranetLiberada(SessaoDemo s) =>
    Modulo.values.any((m) => m.produto == Produto.intranet && s.liberado(m));

/// Sem Intranet, o item Início some do menu. Com Intranet, fica.
bool mostraInicioNoMenu(SessaoDemo s) => temIntranetLiberada(s);

/// Botão do topo: quem tem Intranet, e o Admin mesmo sem ela. Celular fica de fora.
bool mostraBotaoIntranet(SessaoDemo s) => temIntranetLiberada(s) || s.perfil == Perfil.admin;

/// Sem Intranet, `/inicio` só redireciona. RH e Admin em Pessoas; Colaborador no Espelho;
/// Gestor na primeira rota liberada do menu dele.
String destinoSemIntranet(SessaoDemo s) {
  if (s.perfil == Perfil.admin || s.perfil == Perfil.rh) return '/pessoas';
  if (s.perfil == Perfil.colaborador) return '/espelho';
  for (final (_, itens) in itensDoMenu(s)) {
    for (final (m, e) in itens) {
      if (m == Modulo.inicio) continue;
      if (e == EstadoAcesso.liberado) return m.caminho;
    }
  }
  return '/espelho';
}

/// Para onde o item "Intranet" do menu leva: o primeiro módulo da Intranet que a pessoa vê.
(Modulo, EstadoAcesso)? entradaIntranet(SessaoDemo s) {
  final itens = _itens(s, GrupoMenu.intranet);
  return itens.isEmpty ? null : itens.first;
}

/// Pendências da Intranet somadas, para o contador do item "Intranet" (C9).
int pendenciasIntranet(SessaoDemo s) => [
      for (final (m, e) in _itens(s, GrupoMenu.intranet))
        if (e != EstadoAcesso.bloqueado) s.pendenciasDoMenu(m),
    ].fold(0, (a, b) => a + b);

Modulo? moduloAtivo(String caminho) {
  if (caminho.startsWith('/conheca/')) return Modulo.porSlug(caminho.substring(9));
  return Modulo.doCaminho(caminho);
}

void abrirModulo(BuildContext context, Modulo m, EstadoAcesso e) =>
    context.go(e == EstadoAcesso.bloqueado ? '/conheca/${m.slug}' : m.caminho);

Widget _comAtalhoBusca(BuildContext context, Widget filho) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () => abrirBuscaGlobal(context),
      },
      child: Focus(autofocus: true, child: filho),
    );

/// Casca do Lifera: barra de cenário, topo, menu lateral (desktop/tablet) ou barra inferior (celular).
class LfCasca extends StatefulWidget {
  const LfCasca({super.key, required this.caminho, required this.child});

  final String caminho;
  final Widget child;

  @override
  State<LfCasca> createState() => _LfCascaState();
}

class _LfCascaState extends State<LfCasca> {
  /// Recolhido à mão. Largura abaixo de [LfMedidas.pontoDesktop] recolhe sozinha e o item não abre.
  final _menuRecolhidoMao = ValueNotifier(false);

  @override
  void dispose() {
    _menuRecolhidoMao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _menuRecolhidoMao,
      builder: (context, mao, _) {
        final largura = MediaQuery.sizeOf(context).width;
        final celular = largura < LfMedidas.pontoCelular;
        final porLargura = !celular && largura < LfMedidas.pontoDesktop;
        final menuRecolhido = porLargura || mao;
        final ativo = moduloAtivo(widget.caminho);
        final child = widget.child;

        if (celular) {
          return _comAtalhoBusca(
            context,
            Scaffold(
              backgroundColor: LfCores.fundo,
              body: Column(
                children: [
                  const _BarraCenario(),
                  _Topo(compacto: true, marcaRecolhida: false, ativo: ativo),
                  Expanded(child: child),
                ],
              ),
              bottomNavigationBar: _BarraInferior(ativo: ativo),
            ),
          );
        }
        return _comAtalhoBusca(
          context,
          Scaffold(
            backgroundColor: LfCores.fundo,
            body: Column(
              children: [
                const _BarraCenario(),
                // Recolher à mão muda o menu e a célula da marca; a altura do topo e o perfil ficam.
                _Topo(compacto: porLargura, marcaRecolhida: menuRecolhido, ativo: ativo),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _MenuLateral(
                        ativo: ativo,
                        recolhido: menuRecolhido,
                        aoAlternarMenu: porLargura ? null : () => _menuRecolhidoMao.value = !_menuRecolhidoMao.value,
                      ),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Barra de cenário (só demonstração) ------------------------------------------
class _BarraCenario extends StatelessWidget {
  const _BarraCenario();

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final celular = MediaQuery.sizeOf(context).width < LfMedidas.pontoCelular;
    const decoracao = BoxDecoration(
      color: LfCores.nota,
      border: Border(bottom: BorderSide(color: LfCores.notaBorda)),
    );
    // Celular (C10): sem rolagem e sem os rótulos; os dois seletores dividem a largura (3 e 2).
    if (celular) {
      return Container(
        height: 40,
        width: double.infinity,
        alignment: Alignment.centerLeft,
        decoration: decoracao,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const Tooltip(
              message: 'Demonstração',
              child: Icon(Icons.science_outlined, size: 16, color: LfCores.avisoTexto),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 3,
              child: Semantics(
                label: 'Empresa da demonstração',
                child: LfSelecao<Empresa>(
                  valor: s.empresa,
                  opcoes: Exemplos.empresas,
                  rotuloDe: (e) => e.nome,
                  aoMudar: s.trocarEmpresa,
                  compacto: true,
                  escuro: true,
                  largura: double.infinity,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 2,
              child: Semantics(
                label: 'Perfil da demonstração',
                child: LfSelecao<Perfil>(
                  valor: s.perfil,
                  opcoes: Perfil.values,
                  rotuloDe: (p) => p.rotulo,
                  aoMudar: s.trocarPerfil,
                  compacto: true,
                  escuro: true,
                  largura: double.infinity,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      height: 40,
      width: double.infinity,
      alignment: Alignment.centerLeft,
      decoration: decoracao,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const Icon(Icons.science_outlined, size: 16, color: LfCores.avisoTexto),
            const SizedBox(width: 6),
            Text('Demonstração', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w700, color: LfCores.avisoTexto)),
            const SizedBox(width: 14),
            Text('Empresa', style: LfTexto.rotulo.copyWith(color: LfCores.avisoTexto)),
            const SizedBox(width: 6),
            LfSelecao<Empresa>(
              valor: s.empresa,
              opcoes: Exemplos.empresas,
              rotuloDe: (e) => e.nome,
              aoMudar: s.trocarEmpresa,
              compacto: true,
              escuro: true,
            ),
            const SizedBox(width: 14),
            Text('Perfil', style: LfTexto.rotulo.copyWith(color: LfCores.avisoTexto)),
            const SizedBox(width: 6),
            LfSelecao<Perfil>(
              valor: s.perfil,
              opcoes: Perfil.values,
              rotuloDe: (p) => p.rotulo,
              aoMudar: s.trocarPerfil,
              compacto: true,
              escuro: true,
            ),
          ],
        ),
      ),
    );
  }
}

// Topo ------------------------------------------------------------------------
class _Topo extends StatelessWidget {
  const _Topo({required this.compacto, required this.marcaRecolhida, required this.ativo});

  /// Altura menor e perfil sem nome: só quando a largura pede (não ao recolher à mão).
  final bool compacto;

  /// Célula da marca na largura do menu (228 ou 64).
  final bool marcaRecolhida;
  final Modulo? ativo;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final celular = MediaQuery.sizeOf(context).width < LfMedidas.pontoCelular;
    final naoLidas = s.notificacoes.where((n) => !n.lida).length;
    // Evita aviso de constante só declarada (spec T1 pede as 4 cores do topo).
    assert(_fileteAntigo.a >= 0);
    return Container(
      height: compacto ? LfMedidas.topoCompacto : LfMedidas.topoDesktop,
      // Pedido do Levi (2026-11-30): degradê do azul-escuro (moldura) para o azul do sistema.
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [LfCores.moldura, LfCores.moldura2, LfCores.primaria], stops: [0, 0.45, 1]),
      ),
      child: Row(
        children: [
          _Marca(recolhido: marcaRecolhida, celular: celular),
          if (!celular)
            const Flexible(
              child: Padding(
                padding: EdgeInsets.only(left: 16),
                child: _CampoBusca(),
              ),
            ),
          const Spacer(),
          if (celular) LfBotaoIcone(icone: Icons.search, dica: 'Buscar', cor: Colors.white, aoTocar: () => abrirBuscaGlobal(context)),
          // Botão Intranet no grupo da direita, à esquerda da Ajuda. No celular fica de fora.
          if (!celular && mostraBotaoIntranet(s)) const _BotaoIntranet(),
          if (!celular)
            LfBotaoIcone(
              icone: Icons.help_outline,
              dica: 'Ajuda',
              cor: Colors.white,
              aoTocar: () => lfAviso(context, 'A central de ajuda chega em breve ao Lifera', ok: false),
            ),
          LfBotaoIcone(
            icone: Icons.notifications_none,
            dica: 'Notificações',
            cor: Colors.white,
            selo: naoLidas,
            aoTocar: () => abrirNotificacoes(context),
          ),
          const SizedBox(width: 8),
          _Usuario(mostrarNome: !compacto),
        ],
      ),
    );
  }
}

/// Botão "Intranet" do topo: abre o modal da Intranet (R0b1). Sem Intranet contratada, leva ao "Conheça".
class _BotaoIntranet extends StatelessWidget {
  const _BotaoIntranet();

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final bloqueado = !temIntranetLiberada(s);
    final qtd = bloqueado ? 0 : pendenciasIntranet(s);
    final path = GoRouter.of(context).state.uri.path;
    final ativo = path == '/intranet' || path.startsWith('/intranet/');
    void abrir() {
      // Sem Intranet, só o Admin chega aqui: o modal mostra o que a empresa ganha.
      if (bloqueado) {
        abrirIntranetBloqueada(context);
        return;
      }
      if (ativo) return;
      // push: o fundo (casca) fica; voltar/Esc fecha o modal.
      context.push('/intranet');
    }
    final pend = qtd == 1 ? '1 pendente' : '$qtd pendentes';
    return Semantics(
      button: true,
      selected: ativo,
      label: bloqueado ? 'Intranet, não contratada' : (qtd > 0 ? 'Intranet, $pend' : 'Intranet'),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(right: 4),
        child: InkWell(
          onTap: abrir,
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: ativo ? _bordaBusca : _brancoBusca,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              border: Border.all(color: ativo ? _bordaAtalho : _bordaBusca),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Intranet', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                if (qtd > 0) ...[const SizedBox(width: 8), LfQtd(qtd: qtd)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca({required this.recolhido, required this.celular});

  final bool recolhido;
  final bool celular;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final texto = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Lifera', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2)),
        Text(
          s.empresa.nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: LfCores.molduraTextoFraco, height: 1.3),
        ),
      ],
    );
    return InkWell(
      onTap: () => context.go('/inicio'),
      child: Container(
        width: celular ? null : (recolhido ? LfMedidas.menuRecolhido : LfMedidas.menuLargura),
        padding: EdgeInsets.symmetric(horizontal: recolhido ? 18 : 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: LfCores.primaria, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
              child: const Text('L', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            if (!recolhido) ...[
              const SizedBox(width: 10),
              if (celular) texto else Flexible(child: texto),
            ],
          ],
        ),
      ),
    );
  }
}

class _CampoBusca extends StatelessWidget {
  const _CampoBusca();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buscar pessoas e comunicados',
      child: InkWell(
        onTap: () => abrirBuscaGlobal(context),
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: _brancoBusca,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            border: Border.all(color: _bordaBusca),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, size: 18, color: LfCores.molduraTexto),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Buscar pessoas e comunicados',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: LfCores.molduraTexto),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                  border: Border.all(color: _bordaAtalho),
                ),
                child: const Text('Ctrl K', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: LfCores.molduraTexto)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Usuario extends StatelessWidget {
  const _Usuario({required this.mostrarNome});

  final bool mostrarNome;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final eu = s.eu;
    return Tooltip(
      message: 'Minha ficha',
      child: InkWell(
        onTap: () => context.go('/diretorio/${eu.id}'),
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                child: Text(
                  LfAvatar.iniciais(eu.nome),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: LfCores.moldura),
                ),
              ),
              if (mostrarNome) ...[
                const SizedBox(width: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(eu.nome, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white, height: 1.2)),
                    Text(s.perfil.rotulo, style: const TextStyle(fontSize: 12, color: LfCores.molduraTexto, height: 1.3)),
                  ],
                ),
                const SizedBox(width: 4),
                const Icon(Icons.expand_more, size: 18, color: LfCores.molduraTexto),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Menu lateral ----------------------------------------------------------------
class _MenuLateral extends StatelessWidget {
  const _MenuLateral({required this.ativo, required this.recolhido, required this.aoAlternarMenu});

  final Modulo? ativo;
  final bool recolhido;

  /// Nulo abaixo de [LfMedidas.pontoDesktop]: o menu já está recolhido e o item não abre.
  final VoidCallback? aoAlternarMenu;

  @override
  Widget build(BuildContext context) {
    final grupos = itensDoMenu(context.sessao);
    final noEspaco = noEspacoIntranet(ativo);
    return Container(
      width: recolhido ? LfMedidas.menuRecolhido : LfMedidas.menuLargura,
      decoration: const BoxDecoration(
        color: LfCores.superficie,
        border: Border(right: BorderSide(color: LfCores.borda)),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(recolhido ? 10 : 12, 12, recolhido ? 10 : 12, 16),
        children: [
            LfItemRecolherMenu(recolhido: recolhido, aoTocar: aoAlternarMenu),
            const Padding(padding: EdgeInsets.only(top: 6), child: LfRegra()),
            if (noEspaco) ...[
                // Segunda tela (2026-12-14): dentro da Intranet o menu mostra só os módulos dela.
                _ItemMenu.espaco(
                  rotuloMenu: 'Voltar ao Lifera',
                  icone: Icons.arrow_back,
                  estado: EstadoAcesso.liberado,
                  recolhido: recolhido,
                  aoTocar: () => context.go('/inicio'),
                ),
                for (final (grupo, itens) in grupos)
                  if (grupo == GrupoMenu.intranet) ...[
                    _tituloGrupo(grupo.rotulo, recolhido),
                    for (final (m, e) in itens) _ItemMenu(modulo: m, estado: e, ativo: m == ativo, recolhido: recolhido),
                  ],
              ]
            // Fora dela o menu não tem a Intranet: a entrada é o botão "Intranet" do topo (pedido do Levi, 2026-12-14).
            else ...[
                for (final (grupo, itens) in grupos)
                  if (grupo != GrupoMenu.intranet) ...[
                    _tituloGrupo(grupo.rotulo, recolhido),
                    for (final (m, e) in itens)
                      if (m != Modulo.inicio || mostraInicioNoMenu(context.sessao))
                        _ItemMenu(modulo: m, estado: e, ativo: m == ativo, recolhido: recolhido),
                  ],
              ],
        ],
      ),
    );
  }

  Widget _tituloGrupo(String rotulo, bool recolhido) {
    if (rotulo.isEmpty) return const SizedBox.shrink();
    return recolhido
        ? const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: LfRegra())
        : Padding(
            padding: const EdgeInsets.fromLTRB(10, 18, 10, 6),
            child: Text(
              rotulo.toUpperCase(),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: LfCores.texto2),
            ),
          );
  }
}

class _ItemMenu extends StatefulWidget {
  const _ItemMenu({required this.modulo, required this.estado, required this.ativo, required this.recolhido})
      : rotuloMenu = null,
        icone = null,
        aoTocar = null;

  /// Item que não é um módulo ("Voltar ao Lifera", dentro do espaço da Intranet).
  const _ItemMenu.espaco({
    required this.rotuloMenu,
    required this.icone,
    required this.estado,
    required this.recolhido,
    required this.aoTocar,
  })  : modulo = null,
        ativo = false;

  final Modulo? modulo;
  final EstadoAcesso estado;
  final bool ativo;
  final bool recolhido;
  final String? rotuloMenu;
  final IconData? icone;
  final VoidCallback? aoTocar;

  @override
  State<_ItemMenu> createState() => _ItemMenuState();
}

class _ItemMenuState extends State<_ItemMenu> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final bloqueado = w.estado == EstadoAcesso.bloqueado;
    final qtd = bloqueado || w.modulo == null ? 0 : context.sessao.pendenciasDoMenu(w.modulo!);
    final rotuloCompleto = w.rotuloMenu ?? w.modulo!.rotulo;
    final corTexto = widget.ativo ? Colors.white : (bloqueado ? LfCores.texto2 : LfCores.texto);
    final corIcone = widget.ativo ? Colors.white : (bloqueado ? LfCores.texto2 : LfCores.primaria);
    final icone = Icon(w.icone ?? w.modulo!.icone, size: 18, color: corIcone);
    final item = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _sobre = true),
      onExit: (_) => setState(() => _sobre = false),
      child: GestureDetector(
        onTap: w.aoTocar ?? () => abrirModulo(context, w.modulo!, w.estado),
        // C9: altura mínima 36 com folga 6, rótulo em até 2 linhas (o contador nunca vira "…").
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: LfMedidas.itemMenu),
          margin: const EdgeInsets.only(bottom: 2),
          padding: EdgeInsets.symmetric(horizontal: widget.recolhido ? 0 : 10, vertical: widget.recolhido ? 0 : 6),
          decoration: BoxDecoration(
            color: widget.ativo ? LfCores.primaria : (_sobre ? LfCores.primaria50 : Colors.transparent),
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          ),
          child: widget.recolhido
              ? SizedBox(
                  height: LfMedidas.itemMenu,
                  child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                    icone,
                    if (qtd > 0) Positioned(top: 2, right: 2, child: LfQtd(qtd: qtd, ativo: widget.ativo, compacto: true)),
                  ]),
                )
              : Row(
                  children: [
                    icone,
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        w.rotuloMenu ?? w.modulo!.rotuloMenu,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.25,
                          fontWeight: widget.ativo ? FontWeight.w600 : FontWeight.w500,
                          color: corTexto,
                        ),
                      ),
                    ),
                    if (qtd > 0) ...[
                      const SizedBox(width: 8),
                      LfQtd(qtd: qtd, ativo: widget.ativo),
                    ],
                    if (bloqueado) Icon(Icons.lock_outline, size: 14, color: widget.ativo ? Colors.white : LfCores.texto2, semanticLabel: 'Não contratado'),
                  ],
                ),
        ),
      ),
    );
    final pend = qtd == 1 ? '1 pendente' : '$qtd pendentes';
    final rotulo = bloqueado ? '$rotuloCompleto, não contratado' : (qtd > 0 ? '$rotuloCompleto, $pend' : rotuloCompleto);
    return Semantics(
      button: true,
      selected: widget.ativo,
      label: rotulo,
      excludeSemantics: true,
      child: widget.recolhido
          ? Tooltip(
              message: bloqueado ? '$rotuloCompleto (não contratado)' : (qtd > 0 ? '$rotuloCompleto · ${LfQtd.texto(qtd)}' : rotuloCompleto),
              child: item,
            )
          : item,
    );
  }
}

// Barra inferior (celular) ----------------------------------------------------
class _BarraInferior extends StatelessWidget {
  const _BarraInferior({required this.ativo});

  final Modulo? ativo;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    (Modulo, EstadoAcesso)? primeiroPonto;
    for (final m in Modulo.values) {
      if (m.grupo == GrupoMenu.ponto && s.estado(m) != EstadoAcesso.oculto) {
        primeiroPonto = (m, s.estado(m));
        break;
      }
    }
    var qtdPonto = 0;
    for (final m in Modulo.values) {
      if (m.grupo == GrupoMenu.ponto) qtdPonto += s.pendenciasDoMenu(m);
    }
    final itens = <(String, IconData, bool, VoidCallback, int)>[
      ('Início', Icons.home_outlined, ativo == Modulo.inicio, () => context.go('/inicio'), 0),
      if (s.estado(Modulo.comunicacao) != EstadoAcesso.oculto)
        ('Comunicação', Icons.campaign_outlined, ativo == Modulo.comunicacao,
            () => abrirModulo(context, Modulo.comunicacao, s.estado(Modulo.comunicacao)), s.pendenciasDoMenu(Modulo.comunicacao)),
      if (primeiroPonto != null)
        ('Ponto', Icons.schedule_outlined, ativo?.grupo == GrupoMenu.ponto,
            () => abrirModulo(context, primeiroPonto!.$1, primeiroPonto.$2), qtdPonto),
      if (s.estado(Modulo.diretorio) != EstadoAcesso.oculto)
        ('Diretório', Icons.people_alt_outlined, ativo == Modulo.diretorio,
            () => abrirModulo(context, Modulo.diretorio, s.estado(Modulo.diretorio)), 0),
      ('Mais', Icons.menu, false, () => _abrirMais(context), 0),
    ];
    return Container(
      height: LfMedidas.barraInferior + MediaQuery.paddingOf(context).bottom,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: LfCores.superficie,
        border: Border(top: BorderSide(color: LfCores.borda)),
      ),
      child: Row(
        children: [
          for (final (rotulo, icone, sel, tocar, qtd) in itens)
            Expanded(
              child: Semantics(
                button: true,
                selected: sel,
                label: qtd > 0 ? '$rotulo, ${qtd == 1 ? '1 pendente' : '$qtd pendentes'}' : rotulo,
                excludeSemantics: true,
                child: InkWell(
                  onTap: tocar,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 26,
                        decoration: BoxDecoration(
                          color: sel ? LfCores.primaria50 : Colors.transparent,
                          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                        ),
                        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                          Icon(icone, size: 20, color: sel ? LfCores.primaria : LfCores.texto2),
                          if (qtd > 0) Positioned(top: -4, right: 2, child: LfQtd(qtd: qtd, compacto: true)),
                        ]),
                      ),
                      const SizedBox(height: 3),
                      Text(rotulo,
                          style: TextStyle(fontSize: 11, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: sel ? LfCores.primaria : LfCores.texto2)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _abrirMais(BuildContext context) {
    final grupos = itensDoMenu(context.sessao);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LfCores.superficie,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.92,
        builder: (ctx, controle) => ListView(
          controller: controle,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: LfCores.borda, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            for (final (grupo, itens) in grupos) ...[
              if (grupo.rotulo.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
                  child: Text(grupo.rotulo.toUpperCase(),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: LfCores.textoFraco)),
                ),
              for (final (m, e) in itens)
                InkWell(
                  borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    abrirModulo(context, m, e);
                  },
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        const SizedBox(width: 4),
                        Icon(m.icone, size: 20, color: e == EstadoAcesso.bloqueado ? LfCores.textoFraco : LfCores.primaria),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(m.rotulo,
                              style: LfTexto.corpo.copyWith(color: e == EstadoAcesso.bloqueado ? LfCores.textoFraco : LfCores.texto)),
                        ),
                        if (e == EstadoAcesso.bloqueado) const Icon(Icons.lock_outline, size: 16, color: LfCores.textoFraco),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
