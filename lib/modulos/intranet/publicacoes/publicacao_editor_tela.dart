import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Intranet V2 · editor de publicação (nova ou existente), no padrão do Novo comunicado:
/// 5 blocos numerados à esquerda e prévia com as ações à direita.
class PublicacaoEditorTela extends StatefulWidget {
  const PublicacaoEditorTela({super.key, this.id});

  final String? id;

  @override
  State<PublicacaoEditorTela> createState() => _PublicacaoEditorTelaState();
}

class _PublicacaoEditorTelaState extends State<PublicacaoEditorTela> {
  final _titulo = TextEditingController();
  final _texto = TextEditingController();
  final _data = TextEditingController();
  TipoPublicacao _tipo = TipoPublicacao.aviso;
  String _quando = 'programar';
  int _hora = 8;
  Repeticao _repetir = Repeticao.nunca;
  TipoPublico _publico = TipoPublico.todos;
  String? _valor;
  bool _mural = true;
  bool _reacoes = true;
  bool _comentarios = true;
  bool _confirmar = false;
  bool _notificar = true;
  bool _tentou = false;
  String _id = '';
  String _autorId = '';
  bool _carregou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregou) return;
    _carregou = true;
    final s = context.sessao;
    final amanha = DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day + 1);
    _data.text = LfCampoData.formatar(amanha);
    if (s.perfil == Perfil.gestor) {
      // Gestor publica só para a própria equipe.
      _publico = TipoPublico.departamento;
      _valor = s.eu.departamento;
      _mural = false;
    }
    final p = widget.id == null ? null : s.publicacaoProgramada(widget.id!);
    if (p == null) return;
    _id = p.id;
    _autorId = p.autorId;
    _tipo = p.tipo;
    _titulo.text = p.titulo;
    _texto.text = p.texto;
    _publico = p.publico.tipo;
    _valor = p.publico.valor;
    _mural = p.noMural;
    _reacoes = p.reacoes;
    _comentarios = p.comentarios;
    _confirmar = p.pedeConfirmacao;
    _notificar = p.notificar;
    _repetir = p.repetir;
    if (p.quando != null && p.status == StatusPublicacao.programada) {
      _data.text = LfCampoData.formatar(p.quando!);
      _hora = p.quando!.hour.clamp(6, 20);
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    _texto.dispose();
    _data.dispose();
    super.dispose();
  }

  DateTime? get _saida {
    final d = LfCampoData.ler(_data.text.trim());
    return d == null ? null : DateTime(d.year, d.month, d.day, _hora);
  }

  bool get _dataNoPassado => _saida != null && !_saida!.isAfter(DateTime.now());

  PublicacaoProgramada _montar(SessaoDemo s, List<String> opcoes) => PublicacaoProgramada(
        id: _id,
        tipo: _tipo,
        titulo: _titulo.text.trim(),
        texto: _texto.text.trim(),
        autorId: _autorId,
        status: StatusPublicacao.rascunho,
        quando: _saida,
        repetir: _repetir,
        publico: _publico == TipoPublico.todos ? const Publico.todos() : Publico(_publico, _valorEm(opcoes)),
        noMural: _mural,
        reacoes: _reacoes,
        comentarios: _comentarios,
        pedeConfirmacao: _confirmar,
        notificar: _notificar,
      );

  String? _valorEm(List<String> opcoes) => opcoes.isEmpty ? null : (_valor != null && opcoes.contains(_valor) ? _valor : opcoes.first);

  void _salvar(SessaoDemo s, List<String> opcoes, {required bool rascunho}) {
    setState(() => _tentou = true);
    final semTexto = _titulo.text.trim().isEmpty || _texto.text.trim().isEmpty;
    if (semTexto) return;
    final p = _montar(s, opcoes);
    if (rascunho) {
      s.salvarRascunho(p);
      lfAviso(context, 'Rascunho salvo');
    } else if (_quando == 'agora') {
      s.publicarAgora(p);
      lfAviso(context, 'Publicado');
    } else {
      if (_saida == null || _dataNoPassado) return;
      s.programar(p);
      lfAviso(context, 'Publicação programada');
    }
    context.go('/publicacoes');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestor = s.perfil == Perfil.gestor;
    final opcoes = switch (_publico) {
      TipoPublico.todos => <String>[],
      TipoPublico.unidade => s.empresa.unidades,
      TipoPublico.departamento => gestor ? [s.eu.departamento] : Exemplos.departamentos(s.empresa),
      TipoPublico.turno => Exemplos.turnos,
    };
    final valor = _valorEm(opcoes);
    final alcance = s.pessoas.where(Publico(_publico, valor).inclui).length;
    final saida = _saida;
    String hh(int h) => '${h.toString().padLeft(2, '0')}:00';
    Widget erro(String t) => Padding(padding: const EdgeInsets.only(top: 6), child: Text(t, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)));

    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      LfBlocoNumerado(
        numero: 1,
        titulo: 'Tipo',
        filho: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in TipoPublicacao.values)
            InkWell(
              key: ValueKey('tipo-${t.name}'),
              onTap: () => setState(() => _tipo = t),
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              child: Container(
                padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                decoration: BoxDecoration(
                  color: _tipo == t ? LfCores.primaria50 : LfCores.superficie,
                  borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                  border: Border.all(color: _tipo == t ? LfCores.primaria : LfCores.borda, width: _tipo == t ? 1.5 : 1),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: t.cor, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
                    child: Icon(t.icone, size: 14, color: LfCores.superficie),
                  ),
                  const SizedBox(width: 8),
                  Text(t.rotulo, style: LfTexto.forte.copyWith(fontSize: 13)),
                ]),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 2,
        titulo: 'Conteúdo',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfCampo(rotulo: 'Título', obrigatorio: true, controlador: _titulo, aoMudar: (_) => setState(() {})),
          if (_tentou && _titulo.text.trim().isEmpty) erro('Título é obrigatório'),
          const SizedBox(height: 12),
          LfCampo(rotulo: 'Texto', obrigatorio: true, linhas: 4, controlador: _texto, aoMudar: (_) => setState(() {})),
          if (_tentou && _texto.text.trim().isEmpty) erro('Texto é obrigatório'),
          const SizedBox(height: 10),
          Wrap(spacing: 6, children: [
            LfBotao.fantasma(rotulo: 'Fotos', icone: Icons.add_photo_alternate_outlined, pequeno: true, aoTocar: () => lfAviso(context, 'Protótipo: fotos de exemplo')),
            LfBotao.fantasma(
              rotulo: 'Frase pronta',
              icone: Icons.format_quote_outlined,
              pequeno: true,
              aoTocar: () => setState(() => _texto.text = '${_texto.text}${_texto.text.isEmpty ? '' : ' '}Obrigado a todos pelo empenho!'),
            ),
            LfBotao.fantasma(rotulo: 'Marcar pessoas', icone: Icons.alternate_email, pequeno: true, aoTocar: () => lfAviso(context, 'Protótipo: marcar pessoas')),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 3,
        titulo: 'Quem pode ver',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (gestor)
            LfLinhaDado(icone: Icons.groups_outlined, rotulo: 'Público', valor: 'Minha equipe · ${s.eu.departamento}')
          else
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: 220,
                child: LfSelecao<TipoPublico>(
                  rotulo: 'Público',
                  largura: double.infinity,
                  valor: _publico,
                  opcoes: TipoPublico.values,
                  rotuloDe: (t) => t.rotulo,
                  aoMudar: (t) => setState(() => _publico = t),
                ),
              ),
              if (valor != null)
                SizedBox(
                  width: 240,
                  child: LfSelecao<String>(
                    rotulo: _publico.rotulo,
                    largura: double.infinity,
                    valor: valor,
                    opcoes: opcoes,
                    rotuloDe: (x) => x,
                    aoMudar: (v) => setState(() => _valor = v),
                  ),
                ),
            ]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: LfCores.superficie2, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
            child: Row(children: [
              const Icon(Icons.groups_outlined, size: 18, color: LfCores.texto2),
              const SizedBox(width: 8),
              Text(Fmt.plural(alcance, 'pessoa vai ver', 'pessoas vão ver'), style: LfTexto.forte),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 4,
        titulo: 'Quando publicar',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfAbas<String>(
            abas: const [LfAba('agora', 'Agora'), LfAba('programar', 'Programar')],
            selecionada: _quando,
            aoTrocar: (v) => setState(() => _quando = v),
          ),
          if (_quando == 'programar') ...[
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: 170,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  LfCampoData(rotulo: 'Data', obrigatorio: true, controlador: _data, aoMudar: (_) => setState(() {})),
                  if (_tentou && saida == null) erro('Data é obrigatória'),
                  if (_tentou && _dataNoPassado) erro('Escolha uma data no futuro'),
                ]),
              ),
              SizedBox(
                width: 120,
                child: LfSelecao<int>(
                  rotulo: 'Hora',
                  largura: double.infinity,
                  valor: _hora,
                  opcoes: [for (var h = 6; h <= 20; h++) h],
                  rotuloDe: hh,
                  aoMudar: (h) => setState(() => _hora = h),
                ),
              ),
              SizedBox(
                width: 180,
                child: LfSelecao<Repeticao>(
                  rotulo: 'Repetir',
                  largura: double.infinity,
                  valor: _repetir,
                  opcoes: Repeticao.values,
                  rotuloDe: (r) => r.rotulo,
                  aoMudar: (v) => setState(() => _repetir = v),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            if (saida != null)
              Text(
                'Sai em ${Fmt.data(saida)} às ${hh(_hora)}${_repetir == Repeticao.nunca ? '' : ' · ${_repetir.rotulo.toLowerCase()}'}. '
                'Você pode editar ou cancelar até lá.',
                style: LfTexto.rotulo,
              ),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 5,
        titulo: 'Destaque e interação',
        filho: Column(children: [
          if (!gestor) ...[
            _Liga(
              icone: Icons.view_carousel_outlined,
              titulo: 'Mostrar no mural de notícias do Início',
              texto: 'Fica passando no topo do Início por 7 dias.',
              valor: _mural,
              aoMudar: (v) => setState(() => _mural = v),
            ),
            const LfRegra(),
          ],
          _Liga(icone: Icons.thumb_up_outlined, titulo: 'Permitir reações', texto: 'Curtir e aplaudir.', valor: _reacoes, aoMudar: (v) => setState(() => _reacoes = v)),
          const LfRegra(),
          _Liga(
            icone: Icons.chat_bubble_outline,
            titulo: 'Permitir comentários',
            texto: 'O RH pode apagar comentários.',
            valor: _comentarios,
            aoMudar: (v) => setState(() => _comentarios = v),
          ),
          const LfRegra(),
          _Liga(
            icone: Icons.task_alt,
            titulo: 'Pedir confirmação de leitura',
            texto: 'Cada pessoa toca em "Li e entendi".',
            valor: _confirmar,
            aoMudar: (v) => setState(() => _confirmar = v),
          ),
          const LfRegra(),
          _Liga(
            icone: Icons.notifications_outlined,
            titulo: 'Avisar por notificação',
            texto: 'Na hora em que publicar.',
            valor: _notificar,
            aoMudar: (v) => setState(() => _notificar = v),
          ),
        ]),
      ),
    ]);

    final previa = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Prévia'),
      LfCartao(
        filho: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: _tipo.cor, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
            child: Icon(_tipo.icone, color: LfCores.superficie),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_titulo.text.isEmpty ? 'Título' : _titulo.text, style: LfTexto.forte.copyWith(fontSize: 15)),
              const SizedBox(height: 4),
              Text(_texto.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: LfTexto.corpo2),
              const SizedBox(height: 8),
              Text(
                '${s.eu.nome} · ${_tipo.rotulo} · ${_quando == 'agora' || saida == null ? 'agora' : '${Fmt.diaMes(saida)} ${hh(_hora)}'}',
                style: LfTexto.rotulo,
              ),
            ]),
          ),
        ]),
      ),
      if (_mural && !gestor) ...[
        const SizedBox(height: 10),
        Container(
          height: 120,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: _tipo.cor, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('NO MURAL DE NOTÍCIAS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: LfCores.sobreCapaTexto)),
            const SizedBox(height: 6),
            Text(
              _titulo.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: LfCores.superficie),
            ),
          ]),
        ),
      ],
      const SizedBox(height: 16),
      LfCartao(
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            _quando == 'agora' || saida == null
                ? 'Publica agora para ${Fmt.plural(alcance, 'pessoa', 'pessoas')}.'
                : 'Programada para ${Fmt.data(saida)} às ${hh(_hora)}, para ${Fmt.plural(alcance, 'pessoa', 'pessoas')}.',
            style: LfTexto.rotulo,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: LfBotao.contorno(rotulo: 'Salvar rascunho', expandir: true, aoTocar: () => _salvar(s, opcoes, rascunho: true)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LfBotao(
                rotulo: _quando == 'agora' ? 'Publicar' : 'Programar',
                icone: _quando == 'agora' ? Icons.send_outlined : Icons.schedule_send_outlined,
                expandir: true,
                aoTocar: () => _salvar(s, opcoes, rascunho: false),
              ),
            ),
          ]),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: _id.isEmpty ? 'Nova publicação' : 'Editar publicação',
        descricao: 'Escreva, escolha quem vê e quando sai',
        voltar: () => context.go('/publicacoes'),
      ),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: previa, larguraLateral: 400),
    ]);
  }
}

class _Liga extends StatelessWidget {
  const _Liga({required this.icone, required this.titulo, required this.texto, required this.valor, required this.aoMudar});
  final IconData icone;
  final String titulo;
  final String texto;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(icone, size: 20, color: valor ? LfCores.primaria : LfCores.texto2),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: LfTexto.forte),
              Text(texto, style: LfTexto.rotulo),
            ]),
          ),
          Switch(value: valor, onChanged: aoMudar),
        ]),
      );
}
