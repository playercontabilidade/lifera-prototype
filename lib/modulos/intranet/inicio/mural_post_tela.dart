import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'cartoes_inicio.dart';
import 'mural_modais.dart';

bool _gestao(SessaoDemo s) => s.perfil == Perfil.admin || s.perfil == Perfil.rh;

String _trecho(String t, [int n = 80]) => t.length > n ? '${t.substring(0, n).trimRight()}…' : t;

String _textoDoPost(Publicacao p) => p.comunicado?.titulo ?? p.pergunta ?? p.texto ?? '';

// --------------------------------------------------------------- Post aberto

/// V9 · post aberto com comentários e respostas (`/inicio/post/:id`).
class PostAbertoTela extends StatefulWidget {
  const PostAbertoTela({super.key, required this.id});
  final String id;

  @override
  State<PostAbertoTela> createState() => _PostAbertoTelaState();
}

class _PostAbertoTelaState extends State<PostAbertoTela> {
  final _novo = TextEditingController();
  String? _respondendo;

  @override
  void dispose() {
    _novo.dispose();
    super.dispose();
  }

  void _enviar(SessaoDemo s, Publicacao p) {
    final c = s.comentar(p.id, _novo.text, respostaDe: _respondendo);
    if (c == null) {
      lfAviso(context, 'Escreva um comentário', ok: false);
      return;
    }
    final autor = s.pessoa(p.autorId);
    setState(() {
      _novo.clear();
      _respondendo = null;
    });
    lfAviso(context, p.autorId == s.eu.id ? 'Comentário enviado' : 'Comentário enviado. ${autor?.primeiroNome ?? 'O autor'} foi avisado.');
  }

  Widget _comentario(SessaoDemo s, Comentario c, {bool resposta = false}) {
    final autor = s.pessoa(c.autorId);
    final meu = c.autorId == s.eu.id;
    final acao = LfTexto.legenda.copyWith(color: LfCores.primaria, fontWeight: FontWeight.w600);
    return Padding(
      key: ValueKey('comentario-${c.id}'),
      padding: EdgeInsets.only(top: 12, left: resposta ? 44 : 0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LfAvatar(id: c.autorId, nome: autor?.nome ?? '?', tamanho: resposta ? 28 : 34),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: LfCores.superficie2, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(autor?.nome ?? '', style: LfTexto.forte),
                Text(c.texto, style: LfTexto.corpo2),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 4),
              child: Wrap(spacing: 12, children: [
                Text(Fmt.quando(c.quando), style: LfTexto.legenda),
                if (!resposta)
                  InkWell(onTap: () => setState(() => _respondendo = c.id), child: Text('Responder', style: acao)),
                if (meu)
                  InkWell(
                    onTap: () {
                      s.apagarComentario(c.id);
                      lfAviso(context, 'Comentário apagado');
                    },
                    child: Text('Apagar', style: acao.copyWith(color: LfCores.erroTexto)),
                  ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final p = s.post(widget.id);
    final cab = LfCabecalhoTela(titulo: 'Publicação', descricao: 'Comentários, respostas e ações do mural', voltar: () => context.go('/inicio'));
    if (p == null || s.postApagado(p.id)) {
      return LfPagina(filhos: [
        cab,
        const SizedBox(height: LfMedidas.e14),
        const LfVazio(titulo: 'Publicação não encontrada', texto: 'Ela pode ter sido apagada por quem postou.', icone: Icons.search_off_outlined),
      ]);
    }
    final motivo = s.motivoRemocao(p.id);
    if (motivo != null) {
      final ve = _gestao(s) || p.autorId == s.eu.id;
      return LfPagina(filhos: [
        cab,
        const SizedBox(height: LfMedidas.e14),
        LfVazio(
          titulo: 'Publicação fora do ar',
          texto: ve ? 'Tirada do ar pelo RH. Motivo: $motivo' : 'Esta publicação não está mais no mural.',
          icone: Icons.visibility_off_outlined,
        ),
      ]);
    }

    final coms = s.comentariosDe(p.id);
    final raiz = [for (final c in coms) if (c.respostaDe == null) c];
    final respondendo = _respondendo == null ? null : s.pessoa(coms.firstWhere((c) => c.id == _respondendo, orElse: () => coms.first).autorId);

    final comentarios = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(Fmt.plural(coms.length, 'comentário', 'comentários'), style: LfTexto.tituloCartao),
        if (coms.isEmpty)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text('Seja a primeira pessoa a comentar.', style: LfTexto.rotulo)),
        for (final c in raiz) ...[
          _comentario(s, c),
          for (final r in coms) if (r.respostaDe == c.id) _comentario(s, r, resposta: true),
        ],
        const SizedBox(height: 16),
        if (respondendo != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Expanded(child: Text('Respondendo a ${respondendo.primeiroNome}', style: LfTexto.rotulo)),
              InkWell(
                onTap: () => setState(() => _respondendo = null),
                child: Text('Cancelar', style: LfTexto.legenda.copyWith(color: LfCores.primaria, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          LfAvatar(id: s.eu.id, nome: s.eu.nome, tamanho: 34),
          const SizedBox(width: 10),
          Expanded(child: LfCampo(key: const Key('comentario-novo'), rotulo: 'Comentar', controlador: _novo, dica: 'Escreva um comentário')),
          const SizedBox(width: 8),
          LfBotao(rotulo: 'Enviar', icone: Icons.send_outlined, aoTocar: () => _enviar(s, p)),
        ]),
      ]),
    );

    final abertas = s.denunciasAbertas;
    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Quem vê',
        icone: Icons.groups_outlined,
        filho: Text(
          p.publico.tipo == TipoPublico.todos
              ? 'Toda a empresa. Quem posta escolhe entre toda a empresa e a própria equipe.'
              : 'Só a equipe ${p.publico.valor}.',
          style: LfTexto.rotulo,
        ),
      ),
      if (_gestao(s)) ...[
        const SizedBox(height: 16),
        LfCartao(
          titulo: 'Moderação',
          descricao: abertas == 0 ? 'Nenhuma denúncia aguardando' : Fmt.plural(abertas, 'denúncia aguardando', 'denúncias aguardando'),
          icone: Icons.shield_outlined,
          destaque: abertas == 0 ? null : LfCores.aviso,
          filho: LfBotao.contorno(rotulo: 'Ver denúncias', icone: Icons.flag_outlined, expandir: true, aoTocar: () => context.go('/inicio/denuncias')),
        ),
      ],
    ]);

    return LfPagina(filhos: [
      cab,
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(
        principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PostInicio(post: p),
          const SizedBox(height: 16),
          comentarios,
        ]),
        lateral: lateral,
        larguraLateral: 360,
      ),
    ]);
  }
}

// ------------------------------------------------------ Editar o próprio post

/// V9 · editar ou apagar o próprio post (`/inicio/post/:id/editar`).
class EditarPostTela extends StatefulWidget {
  const EditarPostTela({super.key, required this.id});
  final String id;

  @override
  State<EditarPostTela> createState() => _EditarPostTelaState();
}

class _EditarPostTelaState extends State<EditarPostTela> {
  final _texto = TextEditingController();
  bool _soEquipe = false;
  bool _tentou = false;
  bool _carregou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregou) return;
    _carregou = true;
    final p = context.sessao.post(widget.id);
    if (p == null) return;
    _texto.text = p.texto ?? p.pergunta ?? '';
    _soEquipe = p.publico.tipo != TipoPublico.todos;
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final p = s.post(widget.id);
    void voltar() => context.go('/inicio/post/${widget.id}');
    final cab = LfCabecalhoTela(titulo: 'Editar publicação', descricao: 'Só você edita ou apaga o que postou', voltar: voltar);
    if (p == null || s.postApagado(p.id) || !s.podeEditarPost(p)) {
      return LfPagina(filhos: [
        cab,
        const SizedBox(height: LfMedidas.e14),
        const LfVazio(titulo: 'Você não pode editar esta publicação', texto: 'Só quem postou edita ou apaga.', icone: Icons.lock_outline),
      ]);
    }
    final vazio = _texto.text.trim().isEmpty;

    final form = LfBlocoNumerado(
      numero: 1,
      titulo: 'Sua publicação',
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfCampo(rotulo: 'Texto', obrigatorio: true, linhas: 4, controlador: _texto, aoMudar: (_) => setState(() {})),
        if (_tentou && vazio)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('A publicação não pode ficar vazia.', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: 260,
          child: LfSelecao<bool>(
            rotulo: 'Quem vê',
            largura: double.infinity,
            valor: _soEquipe,
            opcoes: const [false, true],
            rotuloDe: (x) => x ? 'Minha equipe' : 'Toda a empresa',
            aoMudar: (v) => setState(() => _soEquipe = v),
          ),
        ),
      ]),
    );

    final lateral = LfCartao(
      titulo: 'Salvar',
      icone: Icons.edit_outlined,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('A publicação passa a mostrar "editado". Comentários e curtidas ficam.', style: LfTexto.rotulo),
        const SizedBox(height: 12),
        LfBotao(
          rotulo: 'Salvar alterações',
          icone: Icons.check,
          expandir: true,
          aoTocar: () {
            setState(() => _tentou = true);
            if (vazio) return;
            s.editarPost(p.id, texto: _texto.text, soMinhaEquipe: _soEquipe);
            lfAviso(context, 'Publicação atualizada');
            voltar();
          },
        ),
        const SizedBox(height: 8),
        LfBotao.contorno(
          rotulo: 'Apagar publicação',
          icone: Icons.delete_outline,
          expandir: true,
          aoTocar: () => lfAbrirModal<void>(
            context,
            titulo: 'Apagar publicação?',
            subtitulo: 'Os comentários também somem. Não dá para desfazer.',
            rotuloAcao: 'Apagar publicação',
            perigo: true,
            corpo: Text('"${_trecho(_textoDoPost(p), 60)}"', style: LfTexto.corpo2),
            aoConfirmar: () {
              s.apagarPost(p.id);
              lfAviso(context, 'Publicação apagada');
              context.go('/inicio');
            },
          ),
        ),
      ]),
    );

    return LfPagina(filhos: [
      cab,
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: lateral, larguraLateral: 360),
    ]);
  }
}

// ------------------------------------------------------------------ Denúncias

/// V9 · fila de denúncias do mural (`/inicio/denuncias`), só RH e Admin.
class DenunciasTela extends StatelessWidget {
  const DenunciasTela({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todas = s.denuncias;
    final abertas = [for (final d in todas) if (d.estado == EstadoDenuncia.aberta) d];
    final resolvidas = [for (final d in todas) if (d.estado != EstadoDenuncia.aberta) d];

    Widget cartao(Denuncia d) {
      final p = s.post(d.postId);
      final autor = s.pessoa(p?.autorId ?? '');
      final cor = switch (d.estado) {
        EstadoDenuncia.removida => LfCores.erroTexto,
        EstadoDenuncia.mantida => LfCores.okTexto,
        EstadoDenuncia.aberta => LfCores.avisoTexto,
      };
      return Container(
        key: ValueKey('denuncia-${d.id}'),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            LfAvatar(id: autor?.id, nome: autor?.nome ?? '?', tamanho: 32),
            const SizedBox(width: 10),
            Expanded(child: Text(autor?.nome ?? 'Publicação apagada', style: LfTexto.forte)),
            LfSelo(texto: d.estado == EstadoDenuncia.aberta ? d.motivo : d.estado.rotulo, cor: cor),
          ]),
          const SizedBox(height: 8),
          if (p != null) Text('"${_trecho(_textoDoPost(p))}"', style: LfTexto.corpo2),
          const SizedBox(height: 4),
          Text(
            [
              'Denunciada por ${Fmt.plural(d.quantas, 'pessoa', 'pessoas')}',
              if (d.explicacao.isNotEmpty) d.explicacao,
              if (d.motivoRemocao != null) 'Motivo enviado: ${d.motivoRemocao}',
            ].join(' · '),
            style: LfTexto.legenda,
          ),
          if (d.estado == EstadoDenuncia.aberta && p != null) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              LfBotao.contorno(rotulo: 'Ver publicação', icone: Icons.open_in_new, pequeno: true, aoTocar: () => context.go('/inicio/post/${p.id}')),
              LfBotao.contorno(
                rotulo: 'Manter',
                icone: Icons.check,
                pequeno: true,
                aoTocar: () {
                  s.manterDenuncia(d.id);
                  lfAviso(context, 'Publicação mantida');
                },
              ),
              LfBotao(
                rotulo: 'Remover com motivo',
                icone: Icons.delete_outline,
                pequeno: true,
                variante: LfBotaoVariante.perigo,
                aoTocar: () => abrirTirarDoArModal(context, p.id),
              ),
            ]),
          ],
        ]),
      );
    }

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (abertas.isEmpty) ...[
        const LfTituloGrupo.espaco(),
        const LfVazio(titulo: 'Nenhuma denúncia aberta', texto: 'Quando alguém denunciar uma publicação, ela aparece aqui.', icone: Icons.shield_outlined),
      ] else ...[
        LfTituloGrupo('Aguardando', n: abertas.length),
        for (final d in abertas) cartao(d),
      ],
      if (resolvidas.isNotEmpty) ...[
        LfTituloGrupo('Resolvidas', n: resolvidas.length, topo: 8),
        for (final d in resolvidas) cartao(d),
      ],
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      LfCartao(
        titulo: 'Como funciona',
        icone: Icons.info_outline,
        filho: Text(
          'Manter deixa a publicação no ar. Remover exige um motivo, que o autor lê. Só RH e Admin veem esta fila.',
          style: LfTexto.rotulo,
        ),
      ),
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(titulo: 'Denúncias', descricao: 'Publicações que as pessoas apontaram', voltar: () => context.go('/inicio')),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 360),
    ]);
  }
}
