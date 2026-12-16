import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/capa.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import 'foto_exemplo.dart';

class _Noticia {
  const _Noticia({
    required this.etiqueta,
    required this.titulo,
    required this.texto,
    required this.cor,
    required this.icone,
    required this.acao,
    this.foto,
    this.pessoa,
    this.quando,
    this.aoTocar,
  });
  final String etiqueta;
  final String titulo;
  final String texto;
  final Color cor;
  final IconData icone;
  final FotoExemplo? foto;
  final Pessoa? pessoa;
  final String acao;
  final String? quando;
  final VoidCallback? aoTocar;
}

/// Mural de notícias: destaque grande que passa sozinho a cada 7 s (V1).
class MuralNoticias extends StatefulWidget {
  const MuralNoticias({super.key});

  @override
  State<MuralNoticias> createState() => _MuralNoticiasState();
}

class _MuralNoticiasState extends State<MuralNoticias> {
  final _pagina = PageController();
  Timer? _timer;
  int _atual = 0;
  bool _pausado = false;

  List<_Noticia> _noticias(SessaoDemo s) {
    // V10: o parabéns automático segue a configuração (ligado, hora, arte, foto) e pula quem escondeu ou foi pulado.
    final cfg = s.configAniversarios;
    final ci = s.configIntranet;
    final h = Exemplos.hoje;
    final hoje = cfg.ligado
        ? s.pessoas
            .where((p) => p.nascimento.month == h.month && p.nascimento.day == h.day && !s.escondeAniversario(p.id) && !s.pulouAniversario(p.id))
            .toList()
        : const <Pessoa>[];
    final casaHoje = cfg.ligado
        ? s.pessoas.where((p) => p.ingresso.month == h.month && p.ingresso.day == h.day && p.ingresso.year < h.year).toList()
        : const <Pessoa>[];
    String arteRotulo(String? modelo, int i) => modelo != null ? 'arte da empresa' : 'arte ${artesParabens[i].$1}';
    final fixado = s.comunicados.where((c) => c.fixado).toList();
    return [
      if (hoje.isNotEmpty)
        _Noticia(
          etiqueta: 'Aniversário · publicado às ${cfg.hora} pelo RH',
          titulo: 'Parabéns, ${hoje.first.primeiroNome}!',
          texto:
              'Hoje é dia de ${hoje.first.nome}, ${hoje.first.cargo.toLowerCase()} do ${hoje.first.departamento}. Deixe sua mensagem!',
          cor: ci.modeloIdade != null ? LfCores.secundariaTexto : artesParabens[ci.arteIdade].$2,
          icone: Icons.cake_outlined,
          pessoa: ci.fotoNaArte ? hoje.first : null,
          foto: ci.fotoNaArte ? null : FotoExemplo(arteRotulo(ci.modeloIdade, ci.arteIdade), Icons.cake_outlined, artesParabens[ci.arteIdade].$2, artesParabens[ci.arteIdade].$3),
          acao: 'Dar parabéns',
          aoTocar: () => s.darParabens(hoje.first.id),
        ),
      for (final p in casaHoje.take(1))
        _Noticia(
          etiqueta: 'Tempo de casa · publicado às ${cfg.hora} pelo RH',
          titulo: '${h.year - p.ingresso.year} ${h.year - p.ingresso.year == 1 ? 'ano' : 'anos'} de casa, ${p.primeiroNome}!',
          texto: 'Obrigado por construir esta história com a gente. Deixe sua mensagem para ${p.primeiroNome}.',
          cor: ci.modeloCasa != null ? LfCores.primaria : artesParabens[ci.arteCasa].$2,
          icone: Icons.workspace_premium_outlined,
          pessoa: ci.fotoNaArte ? p : null,
          foto: ci.fotoNaArte ? null : FotoExemplo(arteRotulo(ci.modeloCasa, ci.arteCasa), Icons.workspace_premium_outlined, artesParabens[ci.arteCasa].$2, artesParabens[ci.arteCasa].$3),
          acao: 'Dar parabéns',
          aoTocar: () => s.darParabens(p.id),
        ),
      for (final c in fixado.take(1))
        _Noticia(
          etiqueta: '${c.categoria.rotulo} · fixado',
          titulo: c.titulo,
          texto: c.resumo,
          cor: lfCapaDe(c.categoria).$1,
          icone: lfCapaDe(c.categoria).$2,
          acao: 'Ler comunicado',
          aoTocar: () => context.go('/comunicacao/${c.id}'),
        ),
      // V2: publicações com "Mostrar no mural de notícias" (no lugar dos 2 exemplos fixos).
      for (final p in s.publicacoesNoMuralNoticias)
        _Noticia(
          etiqueta: p.tipo.rotulo,
          quando: p.quando == null ? null : Fmt.quando(p.quando!),
          titulo: p.titulo,
          texto: p.texto == p.titulo ? 'Publicado por ${s.pessoa(p.autorId)?.nome ?? 'RH'} para ${p.publico.rotulo.toLowerCase()}.' : p.texto,
          cor: p.tipo.cor,
          icone: p.tipo.icone,
          foto: FotoExemplo(p.tipo.rotulo, p.tipo.icone, p.tipo.cor, LfCores.primaria2),
          acao: switch (p.tipo) {
            TipoPublicacao.fotos => 'Ver fotos',
            TipoPublicacao.evento => 'Ver na Agenda',
            _ => 'Ver no Início',
          },
          aoTocar: () => context.go(switch (p.tipo) {
            TipoPublicacao.fotos => '/galeria',
            TipoPublicacao.evento => '/agenda',
            _ => '/inicio',
          }),
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!MediaQuery.of(context).disableAnimations) {
      _timer = Timer.periodic(const Duration(seconds: 7), (_) {
        if (!mounted || _pausado || !_pagina.hasClients) return;
        final total = _noticias(context.sessao).length;
        if (total == 0) return;
        _pagina.animateToPage((_atual + 1) % total, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pagina.dispose();
    super.dispose();
  }

  void _ir(int i, int total) =>
      _pagina.animateToPage(i.clamp(0, total - 1), duration: const Duration(milliseconds: 350), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final lista = _noticias(context.sessao);
    if (lista.isEmpty) return const SizedBox.shrink();
    final estreito = MediaQuery.sizeOf(context).width < 760;
    return MouseRegion(
      onEnter: (_) => setState(() => _pausado = true),
      onExit: (_) => setState(() => _pausado = false),
      child: Container(
        height: estreito ? 360 : 320,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
        child: Stack(children: [
          PageView.builder(
            controller: _pagina,
            itemCount: lista.length,
            onPageChanged: (i) => setState(() => _atual = i),
            itemBuilder: (_, i) => _Slide(n: lista[i], estreito: estreito),
          ),
          Positioned(
            left: 24,
            bottom: 16,
            child: Row(children: [
              for (var i = 0; i < lista.length; i++)
                GestureDetector(
                  onTap: () => _ir(i, lista.length),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: i == _atual ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: i == _atual ? Colors.white : LfCores.sobreCapaPontoInativo,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Text(
                '${_atual + 1} de ${lista.length}${_pausado ? ' · pausado' : ''}',
                key: const Key('mural-contador'),
                style: const TextStyle(fontSize: 12, color: LfCores.sobreCapaTexto),
              ),
            ]),
          ),
          if (!estreito)
            Positioned(
              right: 16,
              bottom: 12,
              child: Row(children: [
                _Seta(icone: Icons.chevron_left, dica: 'Notícia anterior', aoTocar: () => _ir(_atual - 1, lista.length)),
                const SizedBox(width: 8),
                _Seta(icone: Icons.chevron_right, dica: 'Próxima notícia', aoTocar: () => _ir(_atual + 1, lista.length)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.n, required this.estreito});
  final _Noticia n;
  final bool estreito;

  @override
  Widget build(BuildContext context) {
    final texto = Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, estreito ? 44 : 48),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        // Na tela estreita o rosto vai pequeno acima do texto (atrás dele ficava ilegível).
        if (estreito && n.pessoa != null) ...[
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: LfAvatar(id: n.pessoa!.id, nome: n.pessoa!.nome, tamanho: 44),
          ),
          const SizedBox(height: 10),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: LfCores.sobreCapaEtiqueta, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
          child: Text(
            n.etiqueta.toUpperCase(),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Colors.white),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          n.titulo,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: estreito ? 22 : 28, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2),
        ),
        const SizedBox(height: 8),
        Text(
          n.texto,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, color: LfCores.sobreCapaTexto2, height: 1.45),
        ),
        const SizedBox(height: 16),
        Row(children: [
          LfBotao.claro(rotulo: n.acao, icone: Icons.arrow_forward, iconeDireita: true, aoTocar: n.aoTocar ?? () {}),
          if (n.quando != null) ...[
            const SizedBox(width: 12),
            Text(n.quando!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
          ],
        ]),
      ]),
    );
    final Widget visual;
    if (n.pessoa != null) {
      visual = Container(
        color: LfCores.sobreCapaFaixa,
        alignment: Alignment.center,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: LfAvatar(id: n.pessoa!.id, nome: n.pessoa!.nome, tamanho: 150),
          ),
          const SizedBox(height: 10),
          const Text('foto do colaborador', style: TextStyle(fontSize: 11, color: LfCores.sobreCapaTexto)),
        ]),
      );
    } else if (n.foto != null) {
      visual = FotoExemploImagem(foto: n.foto!);
    } else {
      visual = Container(color: LfCores.sobreCapaFaixa, child: Center(child: Icon(n.icone, size: 120, color: LfCores.sobreCapaTexto)));
    }
    return Container(
      color: n.cor,
      child: estreito
          ? Stack(fit: StackFit.expand, children: [
              if (n.pessoa == null) Opacity(opacity: 0.25, child: visual),
              texto,
            ])
          : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(flex: 11, child: texto),
              Expanded(flex: 9, child: visual),
            ]),
    );
  }
}

class _Seta extends StatelessWidget {
  const _Seta({required this.icone, required this.dica, required this.aoTocar});
  final IconData icone;
  final String dica;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: IconButton(tooltip: dica, onPressed: aoTocar, icon: Icon(icone, color: LfCores.texto)),
      );
}
