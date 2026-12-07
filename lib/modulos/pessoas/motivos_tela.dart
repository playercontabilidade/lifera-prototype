import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'interruptor_linha.dart';
import 'pessoas_moldura.dart';

class MotivosTela extends StatefulWidget {
  const MotivosTela({super.key});

  @override
  State<MotivosTela> createState() => _MotivosTelaState();
}

class _MotivosTelaState extends State<MotivosTela> {
  final Set<String> _inativos = {};
  TipoDesligamento? _filtro;
  String _busca = '';

  bool _ativo(MotivoDesligamento m) => !_inativos.contains(m.id);

  (IconData, Color, Color) _estilo(TipoDesligamento t) => switch (t) {
        TipoDesligamento.voluntario => (Icons.directions_walk_outlined, LfCores.primaria, LfCores.primaria50),
        TipoDesligamento.involuntario => (Icons.event_busy_outlined, LfCores.avisoTexto, LfCores.nota),
      };

  void _motivo(BuildContext context, {String titulo = 'Novo motivo de desligamento'}) {
    var tipo = TipoDesligamento.voluntario;
    var ativo = true;
    lfAbrirModal(
      context,
      titulo: titulo,
      subtitulo: 'Motivos de desligamento',
      formulario: true,
      rotuloAcao: 'Salvar',
      aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
      corpo: StatefulBuilder(builder: (context, setModal) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const LfCampo(rotulo: 'Descrição', obrigatorio: true, linhas: 2, dica: 'Até 200 caracteres'),
          const SizedBox(height: 14),
          LfSelecao<TipoDesligamento>(
            largura: double.infinity,
            rotulo: 'Tipo de desligamento',
            valor: tipo,
            opcoes: TipoDesligamento.values,
            rotuloDe: (t) => t.rotulo,
            aoMudar: (v) => setModal(() => tipo = v),
          ),
          const SizedBox(height: 14),
          InterruptorLinha(
            rotulo: 'Motivo ativo',
            ajuda: 'Disponível na hora de registrar o desligamento.',
            valor: ativo,
            aoMudar: (v) => setModal(() => ativo = v),
          ),
        ]);
      }),
    );
  }

  Widget _grupo(TipoDesligamento t, List<MotivoDesligamento> filtrados) {
    final itens = [for (final m in filtrados) if (m.tipo == t) m];
    if (itens.isEmpty) return const SizedBox.shrink();
    final (icone, cor, fundo) = _estilo(t);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfTituloGrupo('${t.rotulo}s', n: itens.length, topo: t == TipoDesligamento.voluntario ? 0 : 14),
      Container(
        key: t == TipoDesligamento.voluntario ? const Key('caixa-voluntarios') : null,
        clipBehavior: Clip.antiAlias,
        decoration: lfCaixa,
        child: Column(children: [
          for (final (j, m) in itens.indexed) ...[
            if (j > 0) const Padding(padding: EdgeInsets.only(left: 58), child: LfRegra()),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
              child: Row(children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                  child: Icon(icone, size: 16, color: cor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    m.descricao,
                    style: LfTexto.corpo.copyWith(color: _ativo(m) ? LfCores.texto : LfCores.texto2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!_ativo(m)) const Padding(padding: EdgeInsets.only(right: 8), child: LfSelo(texto: 'Inativo')),
                Switch(
                  value: _ativo(m),
                  onChanged: (v) => setState(() => v ? _inativos.remove(m.id) : _inativos.add(m.id)),
                ),
                LfBotaoIcone(icone: Icons.edit_outlined, dica: 'Editar motivo', aoTocar: () => _motivo(context, titulo: 'Editar motivo')),
                LfBotaoIcone(
                  icone: Icons.delete_outline,
                  dica: 'Excluir motivo',
                  cor: LfCores.erro,
                  aoTocar: () => lfAviso(context, 'Protótipo: nada foi alterado'),
                ),
              ]),
            ),
          ],
        ]),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todos = s.motivosDesligamento;
    final motivos = [for (final m in todos) if (Fmt.casa(_busca, [m.descricao])) m];
    final vol = todos.where((m) => m.tipo == TipoDesligamento.voluntario).length;
    final inv = todos.length - vol;
    final ativos = todos.where(_ativo).length;
    final buscaVazia = _busca.trim().isNotEmpty && motivos.isEmpty;

    Pessoa? desligado;
    for (final p in s.pessoas) {
      if (p.cadastro != SituacaoCadastro.inativo || p.dataDesligamento == null) continue;
      if (desligado == null || p.dataDesligamento!.isAfter(desligado.dataDesligamento!)) desligado = p;
    }
    MotivoDesligamento? motivoDesligado;
    if (desligado?.motivoDesligamentoId != null) {
      for (final m in todos) {
        if (m.id == desligado!.motivoDesligamentoId) {
          motivoDesligado = m;
          break;
        }
      }
    }

    return PessoasMoldura(
      aba: 'motivos',
      busca: 'Buscar motivo',
      aoBuscar: (v) => setState(() => _busca = v),
      hero: LfHeroi(
        cor: LfCores.moldura2,
        icone: Icons.logout_outlined,
        etiqueta: 'Pessoas · Motivos de desligamento',
        titulo: '${Fmt.plural(ativos, 'motivo ativo', 'motivos ativos')} de ${todos.length}',
        texto: '$vol voluntários e $inv involuntários. Eles aparecem na escolha do desligamento.',
        acao: LfBotao.claro(rotulo: 'Novo motivo', icone: Icons.add, aoTocar: () => _motivo(context)),
      ),
      principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          LfFiltroChip(rotulo: 'Todos', ativo: _filtro == null, contagem: todos.length, aoTocar: () => setState(() => _filtro = null)),
          LfFiltroChip(
            rotulo: 'Voluntários',
            ativo: _filtro == TipoDesligamento.voluntario,
            contagem: vol,
            aoTocar: () => setState(() => _filtro = TipoDesligamento.voluntario),
          ),
          LfFiltroChip(
            rotulo: 'Involuntários',
            ativo: _filtro == TipoDesligamento.involuntario,
            contagem: inv,
            aoTocar: () => setState(() => _filtro = TipoDesligamento.involuntario),
          ),
        ]),
        const SizedBox(height: 14),
        if (buscaVazia)
          LfVazio(
            icone: Icons.search_off,
            titulo: 'Nenhum motivo encontrado',
            texto: 'Nada combina com "$_busca".',
          )
        else ...[
          if (_filtro != TipoDesligamento.involuntario) _grupo(TipoDesligamento.voluntario, motivos),
          if (_filtro != TipoDesligamento.voluntario) _grupo(TipoDesligamento.involuntario, motivos),
        ],
      ]),
      lateral: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 32 + 14),
        const LfTituloGrupo.espaco(),
        LfCartao(
          key: const Key('cartao-desligamentos-recentes'),
          titulo: 'Desligamentos recentes',
          descricao: 'Quem saiu e por qual motivo',
          icone: Icons.logout_outlined,
          filho: desligado == null
              ? const LfVazio(titulo: 'Nenhum desligamento registrado', icone: Icons.logout_outlined)
              : Column(children: [
                  Row(children: [
                    LfAvatar(nome: desligado.nome, id: desligado.id, tamanho: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(desligado.nome, style: LfTexto.forte),
                        Text(
                          '${desligado.cargo} · ${desligado.departamento}',
                          style: LfTexto.rotulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ]),
                    ),
                    LfSelo(texto: Fmt.haDias(desligado.dataDesligamento!)),
                  ]),
                  if (motivoDesligado != null) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Builder(builder: (_) {
                        final (icone, cor, fundo) = _estilo(motivoDesligado!.tipo);
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: LfSelo(icone: icone, texto: motivoDesligado.descricao, cor: cor, fundo: fundo),
                        );
                      }),
                    ),
                  ],
                ]),
        ),
        const SizedBox(height: 16),
        LfCartao(
          titulo: 'Como funciona',
          icone: Icons.help_outline,
          filho: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _Passo(
              icone: Icons.person_search_outlined,
              texto: 'O motivo é escolhido no perfil do colaborador, quando o RH registra o desligamento.',
            ),
            const SizedBox(height: 10),
            const _Passo(
              icone: Icons.toggle_on_outlined,
              texto: 'Os 13 motivos padrão já vêm cadastrados. Dá para inativar, editar ou criar novos.',
            ),
            const SizedBox(height: 14),
            const LfRegra(),
            const SizedBox(height: 12),
            Text('LEGENDA', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: [
              for (final t in TipoDesligamento.values)
                Builder(builder: (_) {
                  final (icone, cor, fundo) = _estilo(t);
                  return LfSelo(icone: icone, texto: t.rotulo, cor: cor, fundo: fundo);
                }),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _Passo extends StatelessWidget {
  const _Passo({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icone, size: 18, color: LfCores.primaria),
        const SizedBox(width: 10),
        Expanded(child: Text(texto, style: LfTexto.corpo2)),
      ]);
}
