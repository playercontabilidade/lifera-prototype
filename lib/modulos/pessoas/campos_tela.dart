import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'interruptor_linha.dart';
import 'pessoas_moldura.dart';

class CamposTela extends StatefulWidget {
  const CamposTela({super.key});

  @override
  State<CamposTela> createState() => _CamposTelaState();
}

class _CamposLocal {
  _CamposLocal({
    required this.id,
    required this.nome,
    required this.tipo,
    this.opcoes = const [],
    this.obrigatorio = false,
    this.ativo = true,
  });

  factory _CamposLocal.de(CampoPersonalizado c) => _CamposLocal(
        id: c.id,
        nome: c.nome,
        tipo: c.tipo,
        opcoes: List<String>.from(c.opcoes),
        obrigatorio: c.obrigatorio,
        ativo: c.ativo,
      );

  final String id;
  String nome;
  TipoCampo tipo;
  List<String> opcoes;
  bool obrigatorio;
  bool ativo;
}

(IconData, String) _metaTipo(TipoCampo t) => switch (t) {
      TipoCampo.texto => (Icons.notes_outlined, 'Aceita um valor em texto.'),
      TipoCampo.data => (Icons.event_outlined, 'Armazena uma data.'),
      TipoCampo.simNao => (Icons.toggle_on_outlined, 'Armazena uma resposta afirmativa ou negativa.'),
      TipoCampo.selecao => (Icons.list_alt_outlined, 'Permite escolher uma opção de uma lista.'),
    };

class _CamposTelaState extends State<CamposTela> {
  late List<_CamposLocal> _campos;
  var _iniciado = false;
  String _busca = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    _campos = [for (final c in context.sessao.camposPersonalizados) _CamposLocal.de(c)];
  }

  void _novo(BuildContext context, {String titulo = 'Novo campo'}) {
    lfAbrirModal(
      context,
      titulo: titulo,
      subtitulo: 'Campo personalizado de colaborador',
      formulario: true,
      rotuloAcao: 'Salvar',
      aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
      corpo: const _FormCampo(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ativos = _campos.where((c) => c.ativo).toList();
    final obrig = ativos.where((c) => c.obrigatorio).length;
    final filtrados = [for (final c in _campos) if (Fmt.casa(_busca, [c.nome])) c];
    final buscaVazia = _busca.trim().isNotEmpty && filtrados.isEmpty;

    return PessoasMoldura(
      aba: 'campos',
      busca: 'Buscar campo',
      aoBuscar: (v) => setState(() => _busca = v),
      hero: LfHeroi(
        cor: LfCores.primariaForte,
        icone: Icons.dynamic_form_outlined,
        etiqueta: 'Pessoas · Campos personalizados',
        titulo: '${Fmt.plural(ativos.length, 'campo ativo', 'campos ativos')} no perfil do colaborador',
        texto: obrig == 0
            ? 'Nenhum campo é obrigatório. Arraste para mudar a ordem.'
            : '${Fmt.plural(obrig, 'campo é obrigatório', 'campos são obrigatórios')}. Arraste para mudar a ordem.',
        acao: LfBotao.claro(rotulo: 'Novo campo', icone: Icons.add, aoTocar: () => _novo(context)),
      ),
      principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfTituloGrupo('Campos', n: filtrados.length),
        if (buscaVazia)
          LfVazio(
            icone: Icons.search_off,
            titulo: 'Nenhum campo encontrado',
            texto: 'Nada combina com "$_busca".',
          )
        else
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: lfCaixa,
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: filtrados.length,
              onReorderItem: _busca.trim().isEmpty
                  ? (a, b) => setState(() {
                        _campos.insert(b, _campos.removeAt(a));
                      })
                  : (a, b) {},
              itemBuilder: (context, i) {
                final c = filtrados[i];
                final (icone, _) = _metaTipo(c.tipo);
                return Container(
                  key: ValueKey(c.id),
                  decoration: BoxDecoration(
                    color: LfCores.superficie,
                    border: i == 0 ? null : const Border(top: BorderSide(color: LfCores.regra)),
                  ),
                  padding: const EdgeInsets.fromLTRB(8, 10, 10, 10),
                  child: Row(children: [
                    if (_busca.trim().isEmpty)
                      ReorderableDragStartListener(
                        index: i,
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.drag_indicator, size: 20, color: LfCores.texto2),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 36),
                    SizedBox(width: 22, child: Text('${_campos.indexOf(c) + 1}', style: LfTexto.rotulo)),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          c.nome,
                          style: LfTexto.forte.copyWith(color: c.ativo ? LfCores.texto : LfCores.texto2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          LfSelo(icone: icone, texto: c.tipo.rotulo),
                          if (c.obrigatorio)
                            const LfSelo(
                              icone: Icons.priority_high,
                              texto: 'Obrigatório',
                              cor: LfCores.avisoTexto,
                              fundo: LfCores.nota,
                            ),
                          if (c.tipo == TipoCampo.selecao) Text('${c.opcoes.length} opções', style: LfTexto.rotulo),
                        ]),
                      ]),
                    ),
                    Text(c.ativo ? 'Ativo' : 'Inativo', style: LfTexto.rotulo),
                    Switch(value: c.ativo, onChanged: (v) => setState(() => c.ativo = v)),
                    LfBotaoIcone(icone: Icons.edit_outlined, dica: 'Editar campo', aoTocar: () => _novo(context, titulo: 'Editar campo')),
                  ]),
                );
              },
            ),
          ),
        const SizedBox(height: 14),
        LfCartao(
          titulo: 'Legenda',
          icone: Icons.info_outline,
          filho: Wrap(spacing: 24, runSpacing: 10, children: [
            for (final t in TipoCampo.values)
              SizedBox(
                width: 260,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  LfSelo(icone: _metaTipo(t).$1, texto: t.rotulo),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_metaTipo(t).$2, style: LfTexto.rotulo)),
                ]),
              ),
            const SizedBox(
              width: 260,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                LfSelo(icone: Icons.priority_high, texto: 'Obrigatório', cor: LfCores.avisoTexto, fundo: LfCores.nota),
                SizedBox(width: 8),
                Expanded(child: Text('Exigido no perfil.', style: LfTexto.rotulo)),
              ]),
            ),
          ]),
        ),
      ]),
      lateral: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const LfTituloGrupo.espaco(),
        LfCartao(
          key: const Key('previa-cadastro'),
          titulo: 'Prévia no cadastro',
          descricao: 'Passo 4 do novo colaborador · só campos ativos',
          icone: Icons.visibility_outlined,
          filho: ativos.isEmpty
              ? Text('Nenhum campo ativo. O passo 4 não aparece.', style: LfTexto.corpo2)
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final (i, c) in ativos.indexed) ...[
                    if (i > 0) const SizedBox(height: 14),
                    _PreviaCampo(c: c),
                  ],
                ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LfCores.nota,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
            border: Border.all(color: LfCores.notaBorda),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.info_outline, size: 18, color: LfCores.avisoTexto),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Campo inativo some do perfil e dos filtros, mas o valor já preenchido continua guardado.',
                style: LfTexto.corpo2.copyWith(color: LfCores.avisoTexto),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _FormCampo extends StatefulWidget {
  const _FormCampo();

  @override
  State<_FormCampo> createState() => _FormCampoState();
}

class _FormCampoState extends State<_FormCampo> {
  TipoCampo _tipo = TipoCampo.texto;
  bool _obrig = false;
  bool _ativo = true;
  int _opcoes = 2;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('IDENTIFICAÇÃO', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
        const SizedBox(height: 8),
        const LfCampo(rotulo: 'Nome do campo', obrigatorio: true, dica: 'Até 100 caracteres'),
        const SizedBox(height: 14),
        LfSelecao<TipoCampo>(
          largura: double.infinity,
          rotulo: 'Tipo de campo',
          valor: _tipo,
          opcoes: TipoCampo.values,
          rotuloDe: (t) => t.rotulo,
          aoMudar: (v) => setState(() => _tipo = v),
        ),
        const SizedBox(height: 18),
        if (_tipo == TipoCampo.texto) ...[
          Text('VALOR PADRÃO', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
          const SizedBox(height: 8),
          const LfCampo(rotulo: 'Valor padrão (opcional)', linhas: 2, dica: 'Até 1.000 caracteres'),
          const SizedBox(height: 18),
        ],
        if (_tipo == TipoCampo.selecao) ...[
          Text('OPÇÕES DA LISTA', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
          const SizedBox(height: 8),
          for (var i = 0; i < _opcoes; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            LfCampo(rotulo: 'Opção ${i + 1}', dica: 'Até 100 caracteres'),
          ],
          const SizedBox(height: 8),
          Row(children: [
            LfBotao.fantasma(rotulo: 'Adicionar opção', icone: Icons.add, pequeno: true, aoTocar: () => setState(() => _opcoes++)),
            if (_opcoes > 1) LfBotao.fantasma(rotulo: 'Remover opção', pequeno: true, aoTocar: () => setState(() => _opcoes--)),
          ]),
          const SizedBox(height: 10),
        ],
        Text('DISPONIBILIDADE', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
        const SizedBox(height: 4),
        InterruptorLinha(rotulo: 'Obrigatório', ajuda: 'Exige um valor no perfil.', valor: _obrig, aoMudar: (v) => setState(() => _obrig = v)),
        InterruptorLinha(rotulo: 'Ativo', ajuda: 'Disponível no perfil e nos filtros.', valor: _ativo, aoMudar: (v) => setState(() => _ativo = v)),
      ]);
}

class _PreviaCampo extends StatelessWidget {
  const _PreviaCampo({required this.c});

  final _CamposLocal c;

  @override
  Widget build(BuildContext context) {
    final rotulo = c.nome;
    return switch (c.tipo) {
      TipoCampo.texto => LfCampo(rotulo: rotulo, obrigatorio: c.obrigatorio),
      TipoCampo.data => LfCampo(rotulo: rotulo, obrigatorio: c.obrigatorio, dica: 'dd/mm/aaaa'),
      TipoCampo.simNao => LfSelecao<String>(
          largura: double.infinity,
          rotulo: c.obrigatorio ? '$rotulo *' : rotulo,
          valor: 'Não informado',
          opcoes: const ['Não informado', 'Sim', 'Não'],
          rotuloDe: (v) => v,
          aoMudar: (_) {},
        ),
      TipoCampo.selecao => LfSelecao<String>(
          largura: double.infinity,
          rotulo: c.obrigatorio ? '$rotulo *' : rotulo,
          valor: c.opcoes.first,
          opcoes: c.opcoes,
          rotuloDe: (v) => v,
          aoMudar: (_) {},
        ),
    };
  }
}
