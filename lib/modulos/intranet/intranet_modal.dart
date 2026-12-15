import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/rotas_intranet.dart';
import '../../core/acesso/acesso.dart';
import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';

/// Página-rota que abre a Intranet como modal (DialogRoute), por cima da casca.
class IntranetModalPage<T> extends Page<T> {
  const IntranetModalPage({super.key, required this.caminhoInterno});

  final String caminhoInterno;

  @override
  Route<T> createRoute(BuildContext context) {
    return DialogRoute<T>(
      context: context,
      settings: this,
      barrierDismissible: true,
      barrierColor: LfCores.barreira,
      builder: (_) => IntranetModal(caminhoInterno: caminhoInterno),
    );
  }
}

/// Modal grande da Intranet com GoRouter próprio (R0b1).
class IntranetModal extends StatefulWidget {
  const IntranetModal({super.key, required this.caminhoInterno});

  final String caminhoInterno;

  @override
  State<IntranetModal> createState() => _IntranetModalState();
}

class _IntranetModalState extends State<IntranetModal> {
  GoRouter? _interno;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _interno ??= criarRotasInternasIntranet(
      inicial: widget.caminhoInterno,
      refresh: context.sessao,
    );
  }

  @override
  void dispose() {
    _interno?.dispose();
    super.dispose();
  }

  void _fechar() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final celular = MediaQuery.sizeOf(context).width < LfMedidas.pontoCelular;
    final router = _interno;
    if (router == null) return const SizedBox.shrink();

    // Scaffold interno: deep link `/intranet/...` não tem casca atrás; `lfAviso` precisa de Scaffold.
    return Dialog(
      backgroundColor: LfCores.superficie,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      insetPadding: EdgeInsets.all(celular ? 0 : 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(celular ? 0 : LfMedidas.cantoModal)),
      child: Scaffold(
        backgroundColor: LfCores.superficie,
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [LfCores.primaria, LfCores.moldura2],
                  ),
                ),
                child: Semantics(
                  header: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Intranet',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.empresa.nome} · ${s.perfil.rotulo}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: LfCores.molduraTexto),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: _CorpoIntranet(router: router)),
              const Divider(height: 1, color: LfCores.regra),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    LfBotao.contorno(rotulo: 'Fechar', aoTocar: _fechar),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CorpoIntranet extends StatelessWidget {
  const _CorpoIntranet({required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final celular = MediaQuery.sizeOf(context).width < LfMedidas.pontoCelular;
    final conteudo = Router.withConfig(config: router);
    if (celular) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AbasIntranet(router: router),
          Expanded(child: conteudo),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MenuIntranet(router: router),
        Expanded(child: conteudo),
      ],
    );
  }
}

class _MenuIntranet extends StatefulWidget {
  const _MenuIntranet({required this.router});

  final GoRouter router;

  @override
  State<_MenuIntranet> createState() => _MenuIntranetState();
}

class _MenuIntranetState extends State<_MenuIntranet> {
  /// Recolhido por padrão (igual ao mockup).
  bool _aberto = false;

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_aoRota);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_aoRota);
    super.dispose();
  }

  /// O delegate avisa no meio do build do Router (irmão); reagimos no próximo frame.
  void _aoRota() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  String get _caminho {
    final uri = widget.router.routeInformationProvider.value.uri;
    return uri.path.isEmpty ? '/inicio' : uri.path;
  }

  bool _ativo(CampoIntranet c) {
    final p = _caminho;
    if (c.caminho == '/inicio') return p == '/inicio' || p.startsWith('/inicio/');
    return p == c.caminho || p.startsWith('${c.caminho}/');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final campos = camposVisiveisIntranet(s);
    return Container(
      width: _aberto ? LfMedidas.menuLargura : LfMedidas.menuRecolhido,
      decoration: const BoxDecoration(
        color: LfCores.superficie,
        border: Border(right: BorderSide(color: LfCores.borda)),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(_aberto ? 12 : 10, 12, _aberto ? 12 : 10, 16),
        children: [
          LfItemRecolherMenu(
            recolhido: !_aberto,
            aoTocar: () => setState(() => _aberto = !_aberto),
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: LfRegra()),
          for (final c in campos) ...[
            if (c.modulo == Modulo.adminIntranet) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LfRegra()),
            _ItemCampo(
              campo: c,
              aberto: _aberto,
              ativo: _ativo(c),
              aoTocar: () => widget.router.go(c.caminho),
            ),
          ],
        ],
      ),
    );
  }
}

class _AbasIntranet extends StatefulWidget {
  const _AbasIntranet({required this.router});

  final GoRouter router;

  @override
  State<_AbasIntranet> createState() => _AbasIntranetState();
}

class _AbasIntranetState extends State<_AbasIntranet> {
  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_aoRota);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_aoRota);
    super.dispose();
  }

  void _aoRota() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  String get _caminho {
    final uri = widget.router.routeInformationProvider.value.uri;
    return uri.path.isEmpty ? '/inicio' : uri.path;
  }

  bool _ativo(CampoIntranet c) {
    final p = _caminho;
    if (c.caminho == '/inicio') return p == '/inicio' || p.startsWith('/inicio/');
    return p == c.caminho || p.startsWith('${c.caminho}/');
  }

  @override
  Widget build(BuildContext context) {
    final campos = camposVisiveisIntranet(context.sessao);
    return Container(
      height: 48,
      decoration: const BoxDecoration(color: LfCores.superficie, border: Border(bottom: BorderSide(color: LfCores.borda))),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        children: [
          for (final c in campos)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                onTap: () => widget.router.go(c.caminho),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _ativo(c) ? LfCores.primaria : LfCores.superficie2,
                    borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(c.icone, size: 16, color: _ativo(c) ? Colors.white : LfCores.texto2),
                      const SizedBox(width: 6),
                      Text(
                        c.rotulo,
                        style: LfTexto.rotulo.copyWith(
                          color: _ativo(c) ? Colors.white : LfCores.texto,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemCampo extends StatelessWidget {
  const _ItemCampo({
    required this.campo,
    required this.aberto,
    required this.ativo,
    required this.aoTocar,
  });

  final CampoIntranet campo;
  final bool aberto;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final qtd = campo.modulo == null || s.estado(campo.modulo!) != EstadoAcesso.liberado
        ? 0
        : s.pendenciasDoMenu(campo.modulo!);
    return Tooltip(
      message: campo.rotulo,
      waitDuration: const Duration(milliseconds: 250),
      child: Semantics(
        button: true,
        selected: ativo,
        label: campo.rotulo,
        child: InkWell(
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          hoverColor: LfCores.primaria50,
          onTap: aoTocar,
          child: Container(
            constraints: const BoxConstraints(minHeight: LfMedidas.itemMenu),
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(
              color: ativo ? LfCores.primaria : Colors.transparent,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            ),
            child: aberto
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Row(
                      children: [
                        Icon(campo.icone, size: 18, color: ativo ? Colors.white : LfCores.primaria),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            campo.rotulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
                              color: ativo ? Colors.white : LfCores.texto,
                            ),
                          ),
                        ),
                        if (qtd > 0) ...[
                          const SizedBox(width: 8),
                          LfQtd(qtd: qtd, ativo: ativo),
                        ],
                      ],
                    ),
                  )
                : SizedBox(
                    height: LfMedidas.itemMenu,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Icon(campo.icone, size: 18, color: ativo ? Colors.white : LfCores.primaria),
                        if (qtd > 0) Positioned(top: 2, right: 2, child: LfQtd(qtd: qtd, ativo: ativo, compacto: true)),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
