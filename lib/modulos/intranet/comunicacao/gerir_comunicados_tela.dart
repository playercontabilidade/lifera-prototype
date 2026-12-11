import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';

enum _Aba {
  publicados('Publicados'),
  rascunhos('Rascunhos'),
  programados('Programados'),
  arquivados('Arquivados');

  const _Aba(this.rotulo);
  final String rotulo;
}

/// Uma linha da lista (comunicado ou publicação programada da V2).
typedef _Item = ({String id, String titulo, String info, bool fixado, IconData icone});

/// V9 · Gerenciar comunicados (`/comunicacao/gerir`), só RH e Admin.
class GerirComunicadosTela extends StatefulWidget {
  const GerirComunicadosTela({super.key, this.abaInicial = 'publicados'});
  final String abaInicial;

  @override
  State<GerirComunicadosTela> createState() => _GerirComunicadosTelaState();
}

class _GerirComunicadosTelaState extends State<GerirComunicadosTela> {
  late _Aba _aba = _Aba.values.firstWhere((a) => a.name == widget.abaInicial, orElse: () => _Aba.publicados);

  Map<_Aba, List<_Item>> _itens(SessaoDemo s) {
    String confirmaram(Comunicado c) =>
        c.exigeConfirmacao ? ' · ${s.confirmaram(c).length} de ${s.audiencia(c).length} confirmaram' : '';
    _Item doComunicado(Comunicado c, String prefixo) => (
          id: c.id,
          titulo: c.titulo,
          info: '$prefixo ${Fmt.data(c.publicadoEm)}${c.editado ? ' · editado' : ''}${confirmaram(c)}',
          fixado: c.fixado,
          icone: c.fixado ? Icons.push_pin : Icons.campaign_outlined,
        );
    return {
      _Aba.publicados: [for (final c in s.todosComunicados) doComunicado(c, 'Publicado em')],
      _Aba.rascunhos: [
        for (final c in s.rascunhosComunicado)
          (id: c.id, titulo: c.titulo, info: 'Rascunho salvo ${Fmt.data(c.publicadoEm)}', fixado: false, icone: Icons.edit_note_outlined),
      ],
      _Aba.programados: [
        for (final p in s.publicacoesProgramadas)
          if (p.status == StatusPublicacao.programada && p.quando != null)
            (id: p.id, titulo: p.titulo, info: 'Sai em ${Fmt.data(p.quando!)} às ${Fmt.hora(p.quando!)}', fixado: false, icone: Icons.schedule_send_outlined),
      ],
      _Aba.arquivados: [for (final c in s.comunicadosArquivados) doComunicado(c, 'Arquivado · publicado em')],
    };
  }

  void _excluir(SessaoDemo s, _Item c, {bool rascunho = false}) {
    lfAbrirModal<void>(
      context,
      titulo: 'Excluir comunicado?',
      subtitulo: 'Não dá para desfazer.',
      rotuloAcao: 'Excluir "${c.titulo}"',
      perigo: true,
      corpo: Text(
        rascunho ? 'O rascunho some de vez.' : 'Quem já confirmou a leitura perde esse registro.',
        style: LfTexto.corpo2,
      ),
      aoConfirmar: () {
        rascunho ? s.excluirRascunhoComunicado(c.id) : s.excluirComunicado(c.id);
        lfAviso(context, 'Comunicado excluído');
      },
    );
  }

  List<Widget> _acoes(SessaoDemo s, _Item c) => switch (_aba) {
        _Aba.publicados => [
            LfBotaoIcone(icone: Icons.edit_outlined, dica: 'Editar', aoTocar: () => context.go('/comunicacao/${c.id}/editar')),
            LfBotaoIcone(
              icone: c.fixado ? Icons.push_pin : Icons.push_pin_outlined,
              dica: c.fixado ? 'Desafixar' : 'Fixar no topo',
              aoTocar: () {
                s.alternarFixado(c.id);
                lfAviso(context, c.fixado ? 'Comunicado desafixado' : 'Comunicado fixado no topo');
              },
            ),
            LfBotaoIcone(
              icone: Icons.archive_outlined,
              dica: 'Arquivar',
              aoTocar: () {
                s.arquivarComunicado(c.id);
                lfAviso(context, 'Comunicado arquivado');
              },
            ),
            LfBotaoIcone(icone: Icons.delete_outline, dica: 'Excluir', aoTocar: () => _excluir(s, c)),
          ],
        _Aba.rascunhos => [
            LfBotaoIcone(
              icone: Icons.send_outlined,
              dica: 'Publicar',
              aoTocar: () {
                s.publicarRascunhoComunicado(c.id);
                lfAviso(context, 'Comunicado publicado');
              },
            ),
            LfBotaoIcone(icone: Icons.delete_outline, dica: 'Excluir', aoTocar: () => _excluir(s, c, rascunho: true)),
          ],
        _Aba.programados => [
            LfBotaoIcone(icone: Icons.edit_outlined, dica: 'Editar', aoTocar: () => context.go('/publicacoes/${c.id}')),
          ],
        _Aba.arquivados => [
            LfBotaoIcone(
              icone: Icons.unarchive_outlined,
              dica: 'Desarquivar',
              aoTocar: () {
                s.desarquivarComunicado(c.id);
                lfAviso(context, 'Comunicado de volta em Comunicação');
              },
            ),
            LfBotaoIcone(icone: Icons.delete_outline, dica: 'Excluir', aoTocar: () => _excluir(s, c)),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final itens = _itens(s);
    final lista = itens[_aba]!;
    final estreito = MediaQuery.sizeOf(context).width < 640;

    final abas = Wrap(spacing: 8, runSpacing: 8, children: [
      for (final a in _Aba.values)
        LfFiltroChip(
          key: ValueKey('gerir-aba-${a.name}'),
          rotulo: a.rotulo,
          ativo: _aba == a,
          contagem: itens[a]!.length,
          aoTocar: () => setState(() => _aba = a),
        ),
    ]);

    Widget linha(_Item c) {
      final texto = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: _aba == _Aba.programados || _aba == _Aba.rascunhos ? null : () => context.go('/comunicacao/${c.id}'),
          child: Text(c.titulo, style: LfTexto.forte),
        ),
        Text(c.info, style: LfTexto.rotulo),
      ]);
      final acoes = Row(mainAxisSize: MainAxisSize.min, children: _acoes(s, c));
      return Padding(
        key: ValueKey('gerir-${c.id}'),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: estreito
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(c.icone, color: c.fixado ? LfCores.primaria : LfCores.texto2),
                  const SizedBox(width: 12),
                  Expanded(child: texto),
                ]),
                Align(alignment: Alignment.centerRight, child: acoes),
              ])
            : Row(children: [
                Icon(c.icone, color: c.fixado ? LfCores.primaria : LfCores.texto2),
                const SizedBox(width: 12),
                Expanded(child: texto),
                acoes,
              ]),
      );
    }

    final principal = lista.isEmpty
        ? LfVazio(
            titulo: 'Nada em ${_aba.rotulo.toLowerCase()}',
            texto: 'Quando houver comunicados nesta aba, eles aparecem aqui.',
            icone: Icons.campaign_outlined,
          )
        : Container(
            decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(children: [
              for (final (i, c) in lista.indexed) ...[if (i > 0) const LfRegra(), linha(c)],
            ]),
          );

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Novo comunicado',
        icone: Icons.add_circle_outline,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfBotao(rotulo: 'Escrever comunicado', icone: Icons.edit_outlined, expandir: true, aoTocar: () => context.go('/comunicacao/novo')),
          const SizedBox(height: 8),
          LfBotao.contorno(rotulo: 'Programar publicação', icone: Icons.schedule_send_outlined, expandir: true, aoTocar: () => context.go('/publicacoes/nova')),
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Resumo',
        icone: Icons.insights_outlined,
        filho: Column(children: [
          for (final a in _Aba.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(child: Text(a.rotulo, style: LfTexto.rotulo)),
                Text('${itens[a]!.length}', style: LfTexto.forte),
              ]),
            ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Gerenciar comunicados',
        descricao: 'Rascunhos, programados, publicados e arquivados',
        voltar: () => context.go('/comunicacao'),
      ),
      const SizedBox(height: LfMedidas.e14),
      abas,
      const SizedBox(height: 14),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 340),
    ]);
  }
}

/// V9 · editar um comunicado já publicado (`/comunicacao/:id/editar`).
class EditarComunicadoTela extends StatefulWidget {
  const EditarComunicadoTela({super.key, required this.id});
  final String id;

  @override
  State<EditarComunicadoTela> createState() => _EditarComunicadoTelaState();
}

class _EditarComunicadoTelaState extends State<EditarComunicadoTela> {
  final _titulo = TextEditingController();
  final _texto = TextEditingController();
  bool _tentou = false;
  bool _carregou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregou) return;
    _carregou = true;
    final c = context.sessao.comunicado(widget.id);
    if (c == null) return;
    _titulo.text = c.titulo;
    _texto.text = c.conteudo;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final c = s.comunicado(widget.id);
    void voltar() => context.go('/comunicacao/gerir');
    final cab = LfCabecalhoTela(titulo: 'Editar comunicado', descricao: 'Mudanças em um comunicado já publicado', voltar: voltar);
    if (c == null) {
      return LfPagina(filhos: [cab, const SizedBox(height: LfMedidas.e14), const LfVazio(titulo: 'Comunicado não encontrado')]);
    }
    final semTitulo = _titulo.text.trim().isEmpty;
    final semTexto = _texto.text.trim().isEmpty;
    Widget erro(String t) => Padding(padding: const EdgeInsets.only(top: 6), child: Text(t, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)));

    final form = LfBlocoNumerado(
      numero: 1,
      titulo: 'O comunicado',
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfCampo(rotulo: 'Título', obrigatorio: true, controlador: _titulo, aoMudar: (_) => setState(() {})),
        if (_tentou && semTitulo) erro('Dê um título ao comunicado.'),
        const SizedBox(height: 12),
        LfCampo(rotulo: 'Texto', obrigatorio: true, linhas: 6, controlador: _texto, aoMudar: (_) => setState(() {})),
        if (_tentou && semTexto) erro('O texto não pode ficar vazio.'),
      ]),
    );

    final confirmados = c.exigeConfirmacao ? ' (${s.confirmaram(c).length} de ${s.audiencia(c).length})' : '';
    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: LfCores.nota, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.notaBorda)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline, size: 18, color: LfCores.avisoTexto),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Este comunicado já foi publicado. Ao salvar, aparece "editado" e a lista de quem já confirmou continua$confirmados.',
              style: LfTexto.rotulo,
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      LfBotao(
        rotulo: 'Salvar alterações',
        icone: Icons.check,
        expandir: true,
        aoTocar: () {
          setState(() => _tentou = true);
          if (semTitulo || semTexto) return;
          s.editarComunicado(c.id, titulo: _titulo.text.trim(), conteudo: _texto.text.trim());
          lfAviso(context, 'Comunicado atualizado');
          voltar();
        },
      ),
    ]);

    return LfPagina(filhos: [
      cab,
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: lateral, larguraLateral: 360),
    ]);
  }
}
