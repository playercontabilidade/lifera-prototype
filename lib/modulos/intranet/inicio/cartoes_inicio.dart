import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'foto_exemplo.dart';
import 'mural_modais.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/capa.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

class PilhaInicio extends StatelessWidget {
  const PilhaInicio(this.itens, {super.key});
  final List<Widget> itens;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < itens.length; i++) ...[if (i > 0) const SizedBox(height: LfMedidas.e16), itens[i]],
      ]);
}

BoxDecoration get _caixa => BoxDecoration(
      color: LfCores.superficie,
      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
      border: Border.all(color: LfCores.borda),
    );

Widget _avatarTocavel(BuildContext context, Pessoa p, {double tamanho = 36, bool anel = false}) => InkWell(
      onTap: () => context.go('/diretorio/${p.id}'),
      customBorder: const CircleBorder(),
      child: LfAvatar(id: p.id, nome: p.nome, tamanho: tamanho, anel: anel),
    );

List<(String id, String nome)> _fileiraDe(List<Pessoa> pessoas) =>
    [for (final p in pessoas) (p.id, p.nome)];

class SaudacaoInicio extends StatelessWidget {
  const SaudacaoInicio({super.key, required this.gestao});
  final bool gestao;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final agora = DateTime.now();
    final data = Fmt.dataLonga(agora);
    return LfCabecalhoTela(
      titulo: '${Fmt.saudacao(agora)}, ${s.eu.primeiroNome}',
      descricao: '${data[0].toUpperCase()}${data.substring(1)} · ${s.empresa.nome}',
    );
  }
}

/// Decisão do Levi (2026-12-14): os números de hora (presentes, hora extra, jornada, banco de horas)
/// saem do Início da Intranet até a validação geral. Mude para `true` para voltar.
const _mostrarHorasNaFaixa = false;

class FaixaTrabalho extends StatelessWidget {
  const FaixaTrabalho({super.key});

  void _abrirPendencias(BuildContext context) {
    final s = context.sessao;
    final lista = Exemplos.pendencias(s.perfil).where((p) => s.liberado(p.modulo)).toList();
    lfAbrirModal(
      context,
      titulo: 'Precisa de você',
      soFechar: true,
      corpo: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < lista.length; i++)
            InkWell(
              onTap: () {
                context.go(lista[i].modulo.caminho);
                Navigator.of(context).pop();
              },
              child: Padding(
                padding: EdgeInsets.only(bottom: i < lista.length - 1 ? 12 : 0),
                child: Row(children: [
                  Icon(lista[i].modulo.icone, size: 20, color: LfCores.primaria),
                  const SizedBox(width: 12),
                  Expanded(child: Text(lista[i].titulo, style: LfTexto.corpo)),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil != Perfil.colaborador;
    final pend = Exemplos.pendencias(s.perfil).where((p) => s.liberado(p.modulo)).length;
    final itens = <Widget>[];
    if (!_mostrarHorasNaFaixa) {
      // sem números de hora por ora: um rótulo curto + o botão de pendências
      itens.add(_Dado(icone: Icons.task_alt, rotulo: 'Hoje', valor: pend > 0 ? 'Aguardando você' : 'Tudo em dia'));
    } else if (gestao) {
      final equipe = s.perfil == Perfil.gestor ? s.pessoas.where((p) => p.gestorId == s.eu.id).toList() : s.pessoas;
      final presentes = equipe.where((p) => p.situacao == SituacaoPonto.presente).length;
      itens.add(_Dado(
        icone: Icons.groups_outlined,
        rotulo: s.perfil == Perfil.gestor ? 'Equipe presente' : 'Presentes agora',
        valor: '$presentes de ${equipe.length}',
        progresso: equipe.isEmpty ? 0 : presentes / equipe.length,
      ));
      itens.add(_Dado(
        icone: Icons.more_time_outlined,
        rotulo: 'Hora extra no mês',
        valor: s.perfil == Perfil.gestor ? '18h' : '126h',
      ));
    } else {
      final j = Exemplos.jornada(s.eu);
      final saldo = Exemplos.saldoBanco(s.eu);
      itens.add(_Dado(icone: Icons.schedule_outlined, rotulo: 'Hoje', valor: '${j.horasFeitas} de ${j.horasPrevistas}', progresso: 0.58));
      itens.add(_Dado(icone: Icons.arrow_forward, rotulo: 'Próxima marcação', valor: j.proxima?.split(' às ').last ?? '—'));
      itens.add(_Dado(icone: Icons.hourglass_bottom_outlined, rotulo: 'Banco de horas', valor: saldo));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: _caixa,
      child: LayoutBuilder(builder: (context, c) {
        final botao = pend > 0
            ? LfBotao(
                rotulo: '$pend ${pend == 1 ? 'pendência' : 'pendências'}',
                icone: Icons.task_alt,
                pequeno: true,
                aoTocar: () => _abrirPendencias(context),
              )
            : const LfStatus(rotulo: 'Tudo em dia', tom: LfTom.ok);
        if (c.maxWidth < 640) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(spacing: 20, runSpacing: 12, children: itens),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: botao),
          ]);
        }
        return Row(children: [
          for (final i in itens) ...[i, const SizedBox(width: 28)],
          const Spacer(),
          botao,
        ]);
      }),
    );
  }
}

class _Dado extends StatelessWidget {
  const _Dado({required this.icone, required this.rotulo, required this.valor, this.progresso});
  final IconData icone;
  final String rotulo;
  final String valor;
  final double? progresso;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
          child: Icon(icone, size: 18, color: LfCores.primaria),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(rotulo, style: LfTexto.rotulo),
          Text(valor, style: LfTexto.forte.copyWith(fontSize: 15, fontFeatures: const [FontFeature.tabularFigures()])),
          if (progresso != null)
            Container(
              width: 96,
              height: 4,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(color: LfCores.regra, borderRadius: BorderRadius.circular(2)),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progresso!.clamp(0, 1),
                child: Container(decoration: BoxDecoration(color: LfCores.secundaria, borderRadius: BorderRadius.circular(2))),
              ),
            ),
        ]),
      ]);
}

class Destaque extends StatefulWidget {
  const Destaque({super.key});

  @override
  State<Destaque> createState() => _DestaqueState();
}

class _DestaqueState extends State<Destaque> {
  final _pagina = PageController();
  Timer? _timer;
  int _atual = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!MediaQuery.of(context).disableAnimations) {
      _timer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!mounted || !_pagina.hasClients) return;
        final total = _slides(context.sessao).length;
        if (total == 0) return;
        _pagina.animateToPage((_atual + 1) % total, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pagina.dispose();
    super.dispose();
  }

  List<Comunicado> _slides(SessaoDemo s) =>
      s.comunicados.where((c) => c.fixado || c.exigeConfirmacao || c.categoria == CategoriaComunicado.evento).take(3).toList();

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final slides = _slides(s);
    if (slides.isEmpty) return const SizedBox.shrink();
    final estreito = MediaQuery.sizeOf(context).width < 640;
    final dotDur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 250);
    return ClipRRect(
      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
      child: SizedBox(
        height: estreito ? 230 : 196,
        child: Stack(children: [
          PageView.builder(
            controller: _pagina,
            itemCount: slides.length,
            onPageChanged: (i) => setState(() => _atual = i),
            itemBuilder: (context, i) => _Slide(c: slides[i]),
          ),
          Positioned(
            right: 16,
            bottom: 14,
            child: Row(children: [
              for (var i = 0; i < slides.length; i++)
                GestureDetector(
                  onTap: () => _pagina.animateToPage(i, duration: dotDur == Duration.zero ? Duration.zero : const Duration(milliseconds: 350), curve: Curves.easeOut),
                  child: AnimatedContainer(
                    duration: dotDur,
                    width: i == _atual ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.only(left: 6),
                    decoration: BoxDecoration(
                      color: i == _atual ? Colors.white : LfCores.sobreCapaPontoInativo,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.c});
  final Comunicado c;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final (cor, icone) = lfCapaDe(c.categoria);
    final falta = c.exigeConfirmacao && !s.confirmou(c);
    return Container(
      color: cor,
      child: Stack(children: [
        Positioned(right: -18, top: -10, child: Icon(icone, size: 190, color: LfCores.sobreCapaIcone)),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: LfCores.sobreCapaEtiqueta, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
                child: Text(c.categoria.rotulo.toUpperCase(),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Colors.white)),
              ),
              const SizedBox(width: 8),
              Text(Fmt.quando(c.publicadoEm), style: const TextStyle(fontSize: 12, color: LfCores.sobreCapaTexto)),
            ]),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(c.titulo,
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2)),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(c.resumo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, color: LfCores.sobreCapaTexto2, height: 1.4)),
            ),
            const Spacer(),
            LfBotao.claro(
              rotulo: falta ? 'Ler e confirmar' : 'Ler comunicado',
              icone: falta ? Icons.check : Icons.arrow_forward,
              iconeDireita: true,
              aoTocar: () {
                if (falta) {
                  s.confirmarLeitura(c.id);
                  lfAviso(context, 'Leitura confirmada');
                } else {
                  context.go('/comunicacao/${c.id}');
                }
              },
            ),
          ]),
        ),
      ]),
    );
  }
}

class Compositor extends StatefulWidget {
  const Compositor({super.key});

  @override
  State<Compositor> createState() => _CompositorState();
}

class _CompositorState extends State<Compositor> {
  final _texto = TextEditingController();
  final _op1 = TextEditingController();
  final _op2 = TextEditingController();
  bool _comFotos = false;
  bool _enquete = false;
  bool _soEquipe = false;

  @override
  void dispose() {
    _texto.dispose();
    _op1.dispose();
    _op2.dispose();
    super.dispose();
  }

  void _publicar() {
    final s = context.sessao;
    if (_texto.text.trim().isEmpty) {
      lfAviso(context, _enquete ? 'Escreva a pergunta da enquete' : 'Escreva algo antes de publicar', ok: false);
      return;
    }
    if (_enquete && (_op1.text.trim().isEmpty || _op2.text.trim().isEmpty)) {
      lfAviso(context, 'Preencha as duas opções da enquete', ok: false);
      return;
    }
    s.postar(
      texto: _texto.text,
      soMinhaEquipe: _soEquipe,
      fotos: _comFotos ? Exemplos.fotosConfra.take(3).toList() : const [],
      enquete: _enquete ? [_op1.text, _op2.text] : const [],
    );
    setState(() {
      _texto.clear();
      _op1.clear();
      _op2.clear();
      _comFotos = false;
      _enquete = false;
    });
    lfAviso(context, _soEquipe ? 'Publicado para a sua equipe' : 'Publicado no mural');
  }

  void _abrirFrases() {
    lfAbrirModal<void>(
      context,
      titulo: 'Frases prontas',
      soFechar: true,
      corpo: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Cadastradas pelo RH em Administração. Escolha uma e ajuste do seu jeito.', style: LfTexto.rotulo),
          const SizedBox(height: 12),
          for (final g in [
            FraseProntaGrupo('Boas-vindas', Icons.waving_hand_outlined, context.sessao.configIntranet.frasesDe('Boas-vindas')),
            FraseProntaGrupo('Reconhecimento', Icons.workspace_premium_outlined, context.sessao.configIntranet.frasesDe('Reconhecimento')),
          ]) ...[
            Row(children: [
              Icon(g.icone, size: 16, color: LfCores.primaria),
              const SizedBox(width: 6),
              Text(g.titulo.toUpperCase(), style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
            ]),
            const SizedBox(height: 6),
            for (final f in g.frases)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Builder(
                  builder: (ctx) => InkWell(
                    onTap: () {
                      setState(() => _texto.text = f);
                      Navigator.of(ctx).pop();
                    },
                    borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(border: Border.all(color: LfCores.borda), borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                      child: Text(f, style: LfTexto.corpo),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final publica = s.perfil == Perfil.admin || s.perfil == Perfil.rh;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _caixa,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _avatarTocavel(context, s.eu, tamanho: 36),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const Key('compositor-texto'),
              controller: _texto,
              minLines: 1,
              maxLines: 4,
              style: LfTexto.corpo,
              decoration: const InputDecoration(hintText: 'Compartilhe algo com a empresa…'),
            ),
          ),
        ]),
        if (_comFotos) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 72,
            child: Row(children: [
              for (final f in Exemplos.fotosConfra.take(3)) ...[
                SizedBox(width: 96, child: ClipRRect(borderRadius: BorderRadius.circular(6), child: FotoExemploImagem(foto: f))),
                const SizedBox(width: 8),
              ],
              Container(
                width: 72,
                decoration: BoxDecoration(border: Border.all(color: LfCores.borda), borderRadius: BorderRadius.circular(6)),
                child: const Icon(Icons.add_photo_alternate_outlined, color: LfCores.texto2),
              ),
            ]),
          ),
        ],
        if (_enquete) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: LfCores.superficie2, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Enquete · o texto acima vira a pergunta', style: LfTexto.forte),
              const SizedBox(height: 6),
              LfCampo(rotulo: 'Opção 1', controlador: _op1),
              const SizedBox(height: 6),
              LfCampo(rotulo: 'Opção 2', controlador: _op2),
              const SizedBox(height: 6),
              Text('Encerra em 3 dias', style: LfTexto.rotulo),
            ]),
          ),
        ],
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: Wrap(spacing: 4, runSpacing: 4, children: [
              if (publica) LfBotao.fantasma(rotulo: 'Comunicado', icone: Icons.campaign_outlined, pequeno: true, aoTocar: () => context.go('/comunicacao/novo')),
              LfBotao.fantasma(rotulo: 'Foto', icone: Icons.photo_library_outlined, pequeno: true, aoTocar: () => setState(() => _comFotos = !_comFotos)),
              LfBotao.fantasma(rotulo: 'Enquete', icone: Icons.poll_outlined, pequeno: true, aoTocar: () => setState(() => _enquete = !_enquete)),
              LfBotao.fantasma(rotulo: 'Frase pronta', icone: Icons.format_quote_outlined, pequeno: true, aoTocar: _abrirFrases),
              LfBotao.fantasma(
                rotulo: 'Reconhecimento',
                icone: Icons.workspace_premium_outlined,
                pequeno: true,
                aoTocar: () => abrirReconhecimentoModal(context, soMinhaEquipe: _soEquipe),
              ),
              LfFiltroChip(
                key: const Key('compositor-equipe'),
                rotulo: _soEquipe ? 'Só minha equipe' : 'Toda a empresa',
                ativo: _soEquipe,
                aoTocar: () => setState(() => _soEquipe = !_soEquipe),
              ),
            ]),
          ),
          LfBotao(rotulo: 'Publicar', pequeno: true, aoTocar: _publicar),
        ]),
      ]),
    );
  }
}

class PostInicio extends StatelessWidget {
  const PostInicio({super.key, required this.post});
  final Publicacao post;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final autor = s.pessoa(post.autorId);
    if (autor == null) return const SizedBox.shrink();
    final acao = switch (post.tipo) {
      TipoPost.comunicado => 'publicou um comunicado',
      TipoPost.reconhecimento => 'reconheceu colegas',
      TipoPost.boasVindas => 'deu as boas-vindas',
      TipoPost.aniversario => 'faz aniversário hoje',
      TipoPost.fotos => 'publicou ${post.fotos.length} ${post.fotos.length == 1 ? 'foto' : 'fotos'}',
      TipoPost.enquete => 'criou uma enquete',
      TipoPost.texto => 'publicou',
    };
    final gestao = s.perfil == Perfil.admin || s.perfil == Perfil.rh;
    final meu = s.podeEditarPost(post);
    final info = [
      autor.cargo,
      Fmt.quando(post.quando),
      if (post.editado) 'editado',
      if (post.publico.tipo != TipoPublico.todos) 'Equipe ${post.publico.valor}',
    ].join(' · ');
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _caixa,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(children: [
            _avatarTocavel(context, autor, tamanho: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text.rich(TextSpan(children: [
                  TextSpan(text: autor.nome, style: LfTexto.forte),
                  TextSpan(text: '  $acao', style: LfTexto.corpo2),
                ])),
                Text(info, style: LfTexto.rotulo),
              ]),
            ),
            if (post.tipo != TipoPost.comunicado && post.tipo != TipoPost.aniversario) ...[
              if (meu)
                LfBotaoIcone(icone: Icons.edit_outlined, dica: 'Editar publicação', aoTocar: () => context.go('/inicio/post/${post.id}/editar'))
              else
                LfBotaoIcone(icone: Icons.flag_outlined, dica: 'Denunciar', aoTocar: () => abrirDenunciaModal(context, post.id)),
              if (gestao && !meu)
                LfBotaoIcone(icone: Icons.visibility_off_outlined, dica: 'Tirar do ar', aoTocar: () => abrirTirarDoArModal(context, post.id)),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        switch (post.tipo) {
          TipoPost.comunicado => _CorpoComunicado(c: post.comunicado!),
          TipoPost.reconhecimento => _CorpoReconhecimento(post: post),
          TipoPost.boasVindas => _CorpoBoasVindas(post: post),
          TipoPost.aniversario => _CorpoAniversario(pessoa: autor),
          TipoPost.fotos => _CorpoFotos(post: post, autor: autor),
          TipoPost.enquete => _CorpoEnquete(post: post),
          TipoPost.texto => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(post.texto ?? '', style: LfTexto.corpo),
            ),
        },
        if (post.tipo != TipoPost.enquete)
          _Reacoes(post: post, pessoaAniversarioId: post.tipo == TipoPost.aniversario ? autor.id : null),
      ]),
    );
  }
}

class _CorpoComunicado extends StatelessWidget {
  const _CorpoComunicado({required this.c});
  final Comunicado c;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final (cor, icone) = lfCapaDe(c.categoria);
    final falta = c.exigeConfirmacao && !s.confirmou(c);
    final aud = s.audiencia(c);
    final leram = aud.where((p) => s.confirmaram(c).contains(p.id)).length;
    final anim = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 250);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        height: 84,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Positioned(right: 12, top: -14, child: Icon(icone, size: 110, color: LfCores.sobreCapaFaixa)),
          Positioned(
            left: 14,
            bottom: 12,
            child: Text(c.categoria.rotulo.toUpperCase(),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Colors.white)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          InkWell(
            onTap: () => context.go('/comunicacao/${c.id}'),
            child: Text(c.titulo, style: LfTexto.tituloCartao.copyWith(fontSize: 16)),
          ),
          const SizedBox(height: 4),
          Text(c.resumo, style: LfTexto.corpo2),
          if (c.exigeConfirmacao) ...[
            const SizedBox(height: 12),
            Row(children: [
              AnimatedSwitcher(
                duration: anim,
                child: falta
                    ? LfBotao(key: const ValueKey('c'), rotulo: 'Confirmar leitura', icone: Icons.check, pequeno: true, aoTocar: () {
                        s.confirmarLeitura(c.id);
                        lfAviso(context, 'Leitura confirmada');
                      })
                    : const LfStatus(key: ValueKey('ok'), rotulo: 'Você confirmou a leitura', tom: LfTom.ok),
              ),
              const Spacer(),
              Text('lido por $leram de ${aud.length}', style: LfTexto.rotulo),
            ]),
          ],
        ]),
      ),
    ]);
  }
}

class _CorpoReconhecimento extends StatelessWidget {
  const _CorpoReconhecimento({required this.post});
  final Publicacao post;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final alvos = [for (final id in post.alvoIds) s.pessoa(id)].whereType<Pessoa>().toList();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LfCores.secundaria50,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        border: Border.all(color: LfCores.secundaria200),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.workspace_premium_outlined, size: 20, color: LfCores.secundariaTexto),
          const SizedBox(width: 8),
          Text(post.valor ?? 'Reconhecimento', style: LfTexto.forte.copyWith(color: LfCores.secundariaTexto)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          LfFileiraAvatares(pessoas: _fileiraDe(alvos), tamanho: 32),
          const SizedBox(width: 10),
          Expanded(child: Text(alvos.map((p) => p.primeiroNome).join(' e '), style: LfTexto.forte)),
        ]),
        const SizedBox(height: 8),
        Text('"${post.texto}"', style: LfTexto.corpo.copyWith(fontStyle: FontStyle.italic)),
      ]),
    );
  }
}

class _CorpoBoasVindas extends StatelessWidget {
  const _CorpoBoasVindas({required this.post});
  final Publicacao post;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final alvos = [for (final id in post.alvoIds) s.pessoa(id)].whereType<Pessoa>().toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(post.texto ?? '', style: LfTexto.corpo),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final p in alvos)
            Container(
              width: 150,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: LfCores.superficie2, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa), border: Border.all(color: LfCores.borda)),
              child: Column(children: [
                _avatarTocavel(context, p, tamanho: 48),
                const SizedBox(height: 8),
                Text(p.nome, style: LfTexto.forte.copyWith(fontSize: 13), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(p.cargo, style: LfTexto.rotulo, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                _BotaoBoasVindas(pessoaId: p.id),
              ]),
            ),
        ]),
      ]),
    );
  }
}

class _CorpoAniversario extends StatelessWidget {
  const _CorpoAniversario({required this.pessoa});
  final Pessoa pessoa;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: LfCores.nota, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa), border: Border.all(color: LfCores.notaBorda)),
        child: Row(children: [
          _avatarTocavel(context, pessoa, tamanho: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hoje é dia de ${pessoa.primeiroNome}!', style: LfTexto.tituloCartao.copyWith(color: LfCores.avisoTexto)),
              Text('${pessoa.departamento} · deixe uma mensagem', style: LfTexto.rotulo.copyWith(color: LfCores.avisoTexto)),
            ]),
          ),
          const Icon(Icons.cake_outlined, size: 32, color: LfCores.avisoTexto),
        ]),
      );
}

class _Reacoes extends StatelessWidget {
  const _Reacoes({required this.post, this.pessoaAniversarioId});
  final Publicacao post;
  final String? pessoaAniversarioId;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
  final p = post;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      child: Column(children: [
        const LfRegra(),
        const SizedBox(height: 4),
        Row(children: [
          LfReacao(
            icone: Icons.thumb_up_outlined,
            iconeAtivo: Icons.thumb_up,
            rotulo: 'Curtir',
            total: s.totalReacao(p, Reacao.curtir),
            ativo: s.reagiu(p.id, Reacao.curtir),
            aoTocar: () => s.alternarReacao(p.id, Reacao.curtir),
          ),
          LfReacao(
            icone: Icons.celebration_outlined,
            iconeAtivo: Icons.celebration,
            rotulo: 'Aplaudir',
            total: s.totalReacao(p, Reacao.aplaudir),
            ativo: s.reagiu(p.id, Reacao.aplaudir),
            aoTocar: () => s.alternarReacao(p.id, Reacao.aplaudir),
          ),
          LfReacao(
            icone: Icons.chat_bubble_outline,
            iconeAtivo: Icons.chat_bubble,
            rotulo: 'Comentar',
            total: s.comentariosDe(p.id).length,
            ativo: false,
            aoTocar: () => context.go('/inicio/post/${p.id}'),
          ),
          const Spacer(),
          if (pessoaAniversarioId != null) _BotaoParabens(pessoaId: pessoaAniversarioId!, primario: true),
        ]),
      ]),
    );
  }
}

class _BotaoParabens extends StatelessWidget {
  const _BotaoParabens({required this.pessoaId, this.primario = false});
  final String pessoaId;
  final bool primario;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final feito = s.deuParabens(pessoaId);
    final anim = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 220);
    return AnimatedSwitcher(
      duration: anim,
      child: feito
          ? Padding(key: const ValueKey('f'), padding: const EdgeInsets.symmetric(vertical: 8), child: const LfStatus(rotulo: 'Parabéns enviado', tom: LfTom.ok))
          : LfBotao(
              key: const ValueKey('b'),
              rotulo: 'Dar parabéns',
              icone: Icons.cake_outlined,
              pequeno: true,
              variante: primario ? LfBotaoVariante.primario : LfBotaoVariante.contorno,
              aoTocar: () => s.darParabens(pessoaId),
            ),
    );
  }
}

class _BotaoBoasVindas extends StatelessWidget {
  const _BotaoBoasVindas({required this.pessoaId});
  final String pessoaId;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final feito = s.deuBoasVindas(pessoaId);
    final anim = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 220);
    return AnimatedSwitcher(
      duration: anim,
      child: feito
          ? const Padding(key: ValueKey('f'), padding: EdgeInsets.symmetric(vertical: 8), child: LfStatus(rotulo: 'Enviado', tom: LfTom.ok))
          : LfBotao(
              key: const ValueKey('b'),
              rotulo: 'Dar boas-vindas',
              icone: Icons.waving_hand_outlined,
              pequeno: true,
              variante: LfBotaoVariante.contorno,
              aoTocar: () => s.darBoasVindas(pessoaId),
            ),
    );
  }
}

class _CorpoFotos extends StatefulWidget {
  const _CorpoFotos({required this.post, required this.autor});
  final Publicacao post;
  final Pessoa autor;

  @override
  State<_CorpoFotos> createState() => _CorpoFotosState();
}

class _CorpoFotosState extends State<_CorpoFotos> {
  final _pagina = PageController();
  int _i = 0;

  @override
  void dispose() {
    _pagina.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fotos = widget.post.fotos;
    final varias = fotos.length > 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.post.texto != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.post.texto!, style: LfTexto.corpo),
            if (widget.post.texto!.contains('Galeria')) ...[
              const SizedBox(height: 6),
              // Compensa o padding h do LfBotao.fantasma para alinhar o texto com o corpo (regra 9).
              Transform.translate(
                offset: const Offset(-12, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: LfBotao.fantasma(rotulo: 'Mais fotos na Galeria', pequeno: true, aoTocar: () => context.go('/galeria')),
                ),
              ),
            ],
          ]),
        ),
      LayoutBuilder(builder: (context, c) {
        final hAspect = c.maxWidth * 8 / 16;
        final h = hAspect > 480 ? 480.0 : hAspect;
        return SizedBox(
          height: h,
          width: c.maxWidth,
          child: Stack(fit: StackFit.expand, children: [
            PageView.builder(
              controller: _pagina,
              itemCount: fotos.length,
              onPageChanged: (k) => setState(() => _i = k),
              itemBuilder: (_, k) => MouseRegion(
                cursor: SystemMouseCursors.zoomIn,
                child: GestureDetector(
                  onTap: () => lfAbrirVisualizador(context, fotos, k, autor: widget.autor.nome),
                  child: FotoExemploImagem(foto: fotos[k]),
                ),
              ),
            ),
            if (varias) ...[
              Positioned(
                right: 10,
                top: 10,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(10)),
                    child: Text('${_i + 1}/${fotos.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
              ),
              if (_i > 0)
                _SetaCarrosselFotos(esquerda: true, aoTocar: () => _pagina.previousPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut)),
              if (_i < fotos.length - 1)
                _SetaCarrosselFotos(esquerda: false, aoTocar: () => _pagina.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut)),
            ],
            Positioned(
              right: 10,
              bottom: 10,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(6)),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.open_in_full, size: 13, color: Colors.white),
                    SizedBox(width: 4),
                    Text('Toque para ampliar', style: TextStyle(fontSize: 11.5, color: Colors.white)),
                  ]),
                ),
              ),
            ),
          ]),
        );
      }),
      if (varias)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var k = 0; k < fotos.length; k++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: k == _i ? 16 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(color: k == _i ? LfCores.primaria : LfCores.bordaForte, borderRadius: BorderRadius.circular(3)),
              ),
          ]),
        ),
    ]);
  }
}

class _SetaCarrosselFotos extends StatelessWidget {
  const _SetaCarrosselFotos({required this.esquerda, required this.aoTocar});
  final bool esquerda;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Positioned(
        left: esquerda ? 8 : null,
        right: esquerda ? null : 8,
        top: 0,
        bottom: 0,
        child: Center(
          child: Material(
            color: Colors.white.withValues(alpha: 0.9),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: esquerda ? 'Foto anterior' : 'Próxima foto',
              icon: Icon(esquerda ? Icons.chevron_left : Icons.chevron_right, color: LfCores.texto),
              onPressed: aoTocar,
            ),
          ),
        ),
      );
}

class _CorpoEnquete extends StatelessWidget {
  const _CorpoEnquete({required this.post});
  final Publicacao post;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final voto = s.votoEm(post.id);
    final votos = [
      for (var k = 0; k < post.opcoes.length; k++) post.opcoes[k].$2 + (voto == k ? 1 : 0),
    ];
    final total = votos.fold<int>(0, (a, b) => a + b);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.poll_outlined, size: 14, color: LfCores.primaria),
              const SizedBox(width: 4),
              Text('Enquete', style: LfTexto.rotulo.copyWith(color: LfCores.primaria, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Text(post.pergunta ?? '', style: LfTexto.tituloCartao),
        const SizedBox(height: 10),
        for (var k = 0; k < post.opcoes.length; k++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: voto == null
                ? InkWell(
                    key: Key('enquete-op-$k'),
                    onTap: () => s.votar(post.id, k),
                    borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(border: Border.all(color: LfCores.borda), borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                      child: Row(children: [
                        Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: LfCores.bordaForte, width: 1.5))),
                        const SizedBox(width: 10),
                        Text(post.opcoes[k].$1, style: LfTexto.corpo),
                      ]),
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                    child: Stack(children: [
                      Container(height: 40, color: LfCores.superficie2),
                      FractionallySizedBox(
                        widthFactor: total == 0 ? 0 : votos[k] / total,
                        child: Container(height: 40, color: voto == k ? LfCores.primaria100 : LfCores.regra),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(children: [
                            if (voto == k) ...[const Icon(Icons.check_circle, size: 16, color: LfCores.primaria), const SizedBox(width: 8)],
                            Expanded(child: Text(post.opcoes[k].$1, style: LfTexto.corpo.copyWith(fontWeight: voto == k ? FontWeight.w600 : FontWeight.w400))),
                            Text('${total == 0 ? 0 : (votos[k] * 100 / total).round()}%', style: LfTexto.forte.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                          ]),
                        ),
                      ),
                    ]),
                  ),
          ),
        Row(children: [
          Text('$total votos · encerra em ${post.encerraEm ?? ''}', style: LfTexto.rotulo),
          const Spacer(),
          if (voto != null)
            LfBotao.fantasma(
              key: const Key('mudar-voto'),
              rotulo: 'Mudar voto',
              pequeno: true,
              aoTocar: () => s.votar(post.id, null),
            ),
        ]),
      ]),
    );
  }
}

class AtalhosInicio extends StatelessWidget {
  const AtalhosInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.sessao.perfil == Perfil.admin;
    return Container(
      decoration: _caixa,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.apps, size: 18, color: LfCores.primaria),
          const SizedBox(width: 8),
          const Expanded(child: Text('Atalhos', style: LfTexto.tituloCartao)),
          if (admin) LfBotao.fantasma(rotulo: 'Editar', icone: Icons.edit_outlined, pequeno: true, aoTocar: () {}),
        ]),
        const SizedBox(height: 10),
        LfGrade(
          larguraMinima: 160,
          filhos: [for (final a in Exemplos.atalhos) _AtalhoItem(atalho: a)],
        ),
        const SizedBox(height: 8),
        Text('Abrem em outra aba. Quem cadastra é o Administrador.', style: LfTexto.legenda),
      ]),
    );
  }
}

class _AtalhoItem extends StatefulWidget {
  const _AtalhoItem({required this.atalho});
  final AtalhoSistema atalho;

  @override
  State<_AtalhoItem> createState() => _AtalhoItemState();
}

class _AtalhoItemState extends State<_AtalhoItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: InkWell(
          onTap: () => lfAviso(context, 'Abrindo ${widget.atalho.nome}'),
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _hover ? LfCores.superficie2 : LfCores.superficie,
              border: Border.all(color: _hover ? LfCores.bordaForte : LfCores.regra),
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            ),
            child: Row(children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: widget.atalho.cor, borderRadius: BorderRadius.circular(6)),
                child: Icon(widget.atalho.icone, size: 17, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.atalho.nome, style: LfTexto.forte.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(widget.atalho.descricao, style: LfTexto.legenda, maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class AniversarioHoje extends StatelessWidget {
  const AniversarioHoje({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final hoje = Exemplos.hoje;
    final mes = s.pessoas.where((p) => p.nascimento.month == hoje.month).toList()..sort((a, b) => a.nascimento.day.compareTo(b.nascimento.day));
    final doDia = mes.where((p) => p.nascimento.day == hoje.day).toList();
    final proximos = mes.where((p) => p.nascimento.day > hoje.day).take(3).toList();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _caixa,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: LfCores.nota,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(children: [
            if (doDia.isEmpty)
              Text('Ninguém faz aniversário hoje', style: LfTexto.corpo2)
            else ...[
              LfFileiraAvatares(pessoas: _fileiraDe(doDia), tamanho: 64),
              const SizedBox(height: 10),
              Text(doDia.length == 1 ? 'Aniversário de ${doDia.first.primeiroNome}' : '${doDia.length} aniversariantes hoje',
                  style: LfTexto.tituloCartao.copyWith(color: LfCores.avisoTexto)),
              Text(doDia.first.departamento, style: LfTexto.rotulo.copyWith(color: LfCores.avisoTexto)),
              const SizedBox(height: 4),
              Text('31 colegas já deram parabéns', style: LfTexto.rotulo.copyWith(color: LfCores.avisoTexto)),
              const SizedBox(height: 12),
              _BotaoParabens(pessoaId: doDia.first.id, primario: true),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(children: [
            Text('Próximos em ${Fmt.mes(hoje.month)}', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w700, color: LfCores.texto)),
            const Spacer(),
            LfBotao.fantasma(rotulo: 'Ver todos', pequeno: true, aoTocar: () => context.go('/aniversariantes')),
          ]),
        ),
        for (final p in proximos)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Row(children: [
              _avatarTocavel(context, p, tamanho: 30),
              const SizedBox(width: 10),
              Expanded(child: Text(p.nome, style: LfTexto.corpo.copyWith(fontSize: 13.5), overflow: TextOverflow.ellipsis)),
              Text(Fmt.diaMes(p.nascimento), style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
        const SizedBox(height: 10),
      ]),
    );
  }
}

class Eventos extends StatelessWidget {
  const Eventos({super.key});

  @override
  Widget build(BuildContext context) {
    final eventos = Exemplos.eventos();
    return Container(
      decoration: _caixa,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Text('Próximos eventos', style: LfTexto.tituloCartao),
          const Spacer(),
          LfBotao.fantasma(rotulo: 'Agenda', pequeno: true, aoTocar: () => context.go('/agenda')),
        ]),
        const SizedBox(height: 6),
        for (final e in eventos) _LinhaEvento(e: e),
      ]),
    );
  }
}

class _LinhaEvento extends StatelessWidget {
  const _LinhaEvento({required this.e});
  final Evento e;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final participa = s.vai(e.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LfBlocoData(data: e.data, ativo: participa),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.titulo, style: LfTexto.forte.copyWith(fontSize: 13.5)),
            Text('${e.hora} · ${e.local}', style: LfTexto.rotulo),
            const SizedBox(height: 4),
            Row(children: [
              InkWell(
                onTap: () => s.alternarPresenca(e.id),
                borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(participa ? Icons.check_circle : Icons.add_circle_outline, size: 16, color: participa ? LfCores.secundariaTexto : LfCores.primaria),
                    const SizedBox(width: 4),
                    Text(participa ? 'Você vai' : 'Vou participar',
                        style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w700, color: participa ? LfCores.secundariaTexto : LfCores.primaria)),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Text('· ${e.vao + (participa ? 1 : 0)} confirmados', style: LfTexto.rotulo),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// Cartão de resposta do humor (Início e Humorômetro). Spec §8.7 / F5.
class CartaoHumor extends StatelessWidget {
  const CartaoHumor({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final r = s.humorHoje;
    final dur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 160);
    return Container(
      decoration: _caixa,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Como você está hoje?', style: LfTexto.tituloCartao),
        const SizedBox(height: 2),
        Row(children: [
          Icon(s.humorIdentificado ? Icons.visibility_outlined : Icons.lock_outline, size: 14, color: LfCores.texto2),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              r != null
                  ? 'Obrigado! Você respondeu ${r.rotulo}.'
                  : s.humorIdentificado
                      ? 'O RH vê a sua resposta, para poder ajudar quando precisar.'
                      : 'Ninguém vê o seu nome, nem o RH.',
              style: LfTexto.rotulo,
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
          for (final h in Humor.values)
            Semantics(
              button: true,
              selected: r == h,
              label: h.rotulo,
              child: InkWell(
                onTap: () => s.responderHumor(h),
                borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                child: AnimatedContainer(
                  duration: dur,
                  width: 104,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: r == h ? fundoDoHumor(h) : LfCores.superficie,
                    borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                    border: Border.all(color: r == h ? corDoHumor(h) : LfCores.borda, width: r == h ? 2 : 1),
                  ),
                  child: Opacity(
                    opacity: r != null && r != h ? 0.5 : 1,
                    child: Column(children: [
                      Icon(h.icone, size: 28, color: corDoHumor(h)),
                      const SizedBox(height: 4),
                      Text(h.rotulo, style: LfTexto.forte.copyWith(fontSize: 13)),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

/// Nome do mural v3 (F2c) — mesmo cartão.
typedef HumorCompacto = CartaoHumor;


/// Barras da semana (Humorômetro e reuso pela gestão). Spec F5.
class CartaoHumorSemana extends StatelessWidget {
  const CartaoHumorSemana({super.key});

  @override
  Widget build(BuildContext context) {
    final dados = Exemplos.humorSemana(context.sessao.empresa);
    final total = dados.values.fold<int>(0, (a, b) => a + b);
    final positivo = ((dados[Humor.otimo]! + dados[Humor.bom]!) * 100 / total).round();
    return LfCartao(
      titulo: 'Esta semana',
      descricao: '$total respostas',
      icone: Icons.sentiment_satisfied_outlined,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('$positivo%', style: LfTexto.kpi),
          const SizedBox(width: 6),
          Padding(padding: const EdgeInsets.only(bottom: 3), child: Text('positivo (Ótimo + Bom)', style: LfTexto.rotulo)),
        ]),
        const SizedBox(height: 12),
        for (final e in dados.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              SizedBox(width: 100, child: Text(e.key?.rotulo ?? 'Não informou', style: LfTexto.rotulo.copyWith(color: LfCores.texto))),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                  child: LinearProgressIndicator(
                    value: e.value / total,
                    minHeight: 8,
                    backgroundColor: LfCores.regra,
                    valueColor: AlwaysStoppedAnimation(corDoHumor(e.key)),
                  ),
                ),
              ),
              SizedBox(
                width: 44,
                child: Text('${(e.value * 100 / total).round()}%',
                    textAlign: TextAlign.right,
                    style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
              ),
            ]),
          ),
      ]),
    );
  }
}

class NovosColegas extends StatelessWidget {
  const NovosColegas({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final pessoas = Exemplos.novosColegas(s.empresa);
    return Container(
      decoration: _caixa,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Chegaram este mês', style: LfTexto.tituloCartao),
        const SizedBox(height: 10),
        Row(children: [
          GestureDetector(
            onTap: () {
              if (pessoas.isNotEmpty) context.go('/diretorio/${pessoas.first.id}');
            },
            child: LfFileiraAvatares(pessoas: _fileiraDe(pessoas), tamanho: 36),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(pessoas.map((p) => p.primeiroNome).join(', '), style: LfTexto.corpo2, overflow: TextOverflow.ellipsis)),
        ]),
      ]),
    );
  }
}

/// Convite à Intranet no Início sem produto contratado (F12, só Admin).
class ConviteIntranet extends StatelessWidget {
  const ConviteIntranet({super.key});

  @override
  Widget build(BuildContext context) => LfHeroi(
        cor: LfCores.secundariaTexto,
        icone: Icons.forum_outlined,
        etiqueta: 'Intranet · disponível para contratar',
        titulo: 'Traga a empresa inteira para o Lifera',
        texto:
            'Mural com fotos, comunicados com confirmação de leitura, aniversariantes, agenda e salas, biblioteca de integração e mais.',
        rodape: Wrap(spacing: 8, runSpacing: 6, children: [
          for (final t in ['Comunicação', 'Mural e fotos', 'Agenda e salas', 'Biblioteca', '+4 módulos'])
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: LfCores.sobreCapaFaixa,
                borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
              ),
              child: Text(t, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
        ]),
        acao: LfBotao.claro(
          rotulo: 'Conhecer a Intranet',
          icone: Icons.arrow_forward,
          iconeDireita: true,
          aoTocar: () => context.go('/conheca/comunicacao'),
        ),
      );
}

/// Atalhos aos módulos do Ponto liberados (Início sem Intranet).
class AtalhosSeuPonto extends StatelessWidget {
  const AtalhosSeuPonto({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final mods = Modulo.values.where((m) => m.grupo == GrupoMenu.ponto && s.liberado(m)).toList();
    return LfCartao(
      titulo: 'Seu ponto',
      descricao: 'Acesso rápido ao que você mais usa',
      icone: Icons.schedule_outlined,
      filho: LfGrade(
        larguraMinima: 220,
        filhos: [
          for (final m in mods)
            InkWell(
                onTap: () => context.go(m.caminho),
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: LfCores.regra),
                    borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                  ),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: LfCores.primaria50,
                        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                      ),
                      child: Icon(m.icone, size: 19, color: LfCores.primaria),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        m.rotuloMenu,
                        style: LfTexto.forte.copyWith(fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ]),
                ),
              ),
        ],
      ),
    );
  }
}

/// Linhas de aviso do Ponto (Início sem Intranet).
class ProximosNoPonto extends StatelessWidget {
  const ProximosNoPonto({super.key});

  @override
  Widget build(BuildContext context) => LfCartao(
        titulo: 'Próximos no ponto',
        icone: Icons.event_note_outlined,
        filho: Column(children: [
          for (var i = 0; i < Exemplos.proximosPonto.length; i++) ...[
            if (i > 0) const LfRegra(),
            LfLinhaDado(
              icone: Exemplos.proximosPonto[i].$1,
              rotulo: Exemplos.proximosPonto[i].$2,
              valor: Exemplos.proximosPonto[i].$3,
            ),
          ],
        ]),
      );
}