import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'biblioteca_pecas.dart';

/// Campo que guarda o próprio controlador a partir de um texto inicial.
class _Txt extends StatefulWidget {
  const _Txt({super.key, required this.inicial, required this.aoMudar, required this.rotulo, this.dica, this.obrigatorio = false, this.validador});

  final String inicial;
  final ValueChanged<String> aoMudar;
  final String rotulo;
  final String? dica;
  final bool obrigatorio;
  final String? Function(String?)? validador;

  @override
  State<_Txt> createState() => _TxtState();
}

class _TxtState extends State<_Txt> {
  late final _c = TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LfCampo(
        rotulo: widget.rotulo,
        obrigatorio: widget.obrigatorio,
        controlador: _c,
        dica: widget.dica,
        validador: widget.validador,
        aoMudar: widget.aoMudar,
      );
}

class _Liga extends StatelessWidget {
  const _Liga({required this.titulo, required this.texto, required this.valor, required this.aoMudar});

  final String titulo;
  final String texto;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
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

/// Novo conteúdo (V6): 3 blocos com prévia; se for quiz, segue para as perguntas.
class ConteudoEditorTela extends StatefulWidget {
  const ConteudoEditorTela({super.key});

  @override
  State<ConteudoEditorTela> createState() => _ConteudoEditorTelaState();
}

class _ConteudoEditorTelaState extends State<ConteudoEditorTela> {
  int _passo = 0;
  TipoConteudoBiblioteca _tipo = TipoConteudoBiblioteca.video;
  String _cat = 'Integração';
  String _publico = publicosBiblioteca.first;
  String _titulo = '';
  String _descricao = '';
  String _link = '';
  String? _arquivo;
  bool _trilha = false;
  int _etapa = 1;
  bool _obrig = false;
  int _prazo = 7;
  bool _tentou = false;
  bool _tentouQuiz = false;
  final _quiz = ConfigQuiz(perguntas: [PerguntaQuiz()]);
  final _form = GlobalKey<FormState>();

  String? get _erroTitulo {
    final t = _titulo.trim();
    if (t.isEmpty) return 'Dê um título ao conteúdo.';
    if (t.length < 3) return 'Use ao menos 3 letras.';
    return null;
  }

  void _publicar(SessaoDemo s) {
    final c = s.criarConteudo(
      tipo: _tipo,
      titulo: _titulo,
      categoria: _cat,
      descricao: _descricao,
      link: _link,
      arquivo: _arquivo,
      publico: _publico,
      naTrilha: _trilha,
      etapa: _etapa,
      obrigatorio: _obrig,
      prazoDias: _obrig ? _prazo : null,
      quiz: _tipo == TipoConteudoBiblioteca.quiz ? _quiz : null,
    );
    if (c == null) {
      lfAviso(context, 'Não foi possível publicar o conteúdo', ok: false);
      return;
    }
    lfAviso(context, _tipo == TipoConteudoBiblioteca.quiz ? 'Quiz publicado' : 'Conteúdo publicado');
    context.go('/biblioteca');
  }

  // ----------------------------------------------------------------- passo 1

  Widget _passoConteudo(SessaoDemo s) {
    final etapas = s.etapasDaTrilha().length;
    final titulo = _titulo.trim().isEmpty ? 'Título do conteúdo' : _titulo.trim();
    final ok = _erroTitulo == null;
    final quiz = _tipo == TipoConteudoBiblioteca.quiz;

    final form = Form(
      key: _form,
      autovalidateMode: _tentou ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const LfTituloGrupo.espaco(),
        LfBlocoNumerado(
          numero: 1,
          titulo: 'O conteúdo',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(spacing: 12, runSpacing: 12, children: [
              LfSelecao<TipoConteudoBiblioteca>(
                rotulo: 'Tipo',
                valor: _tipo,
                opcoes: TipoConteudoBiblioteca.values,
                rotuloDe: (t) => t.rotulo,
                largura: 240,
                aoMudar: (t) => setState(() => _tipo = t),
              ),
              LfSelecao<String>(rotulo: 'Categoria', valor: _cat, opcoes: categoriasBiblioteca, rotuloDe: (x) => x, largura: 220, aoMudar: (v) => setState(() => _cat = v)),
            ]),
            const SizedBox(height: 12),
            LfCampo(
              rotulo: 'Título',
              obrigatorio: true,
              dica: 'Ex.: Uso correto do cinto de segurança',
              controlador: _tituloCtrl,
              validador: (_) => _tentou ? _erroTitulo : null,
              aoMudar: (v) => setState(() => _titulo = v),
            ),
            const SizedBox(height: 12),
            LfCampo(rotulo: 'Descrição', linhas: 3, dica: 'O que a pessoa vai aprender', controlador: _descCtrl, aoMudar: (v) => _descricao = v),
            const SizedBox(height: 12),
            if (_tipo == TipoConteudoBiblioteca.video) LfCampo(rotulo: 'Link do vídeo', dica: 'https://…', controlador: _linkCtrl, aoMudar: (v) => _link = v),
            if (_tipo == TipoConteudoBiblioteca.documento)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: LfCores.primaria50,
                  borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                  border: Border.all(color: LfCores.primaria100),
                ),
                child: Column(children: [
                  const Icon(Icons.upload_file_outlined, color: LfCores.primaria, size: 26),
                  const SizedBox(height: 6),
                  Text(_arquivo ?? 'Escolha o arquivo', style: LfTexto.forte),
                  Text('PDF, DOCX ou PPTX · até 20 MB · de exemplo', style: LfTexto.legenda),
                  const SizedBox(height: 10),
                  LfBotao.contorno(rotulo: 'Escolher arquivo', icone: Icons.attach_file, pequeno: true, aoTocar: () => setState(() => _arquivo = 'documento-exemplo.pdf')),
                ]),
              ),
            if (quiz) Text('As perguntas vêm no próximo passo.', style: LfTexto.rotulo),
          ]),
        ),
        const SizedBox(height: 16),
        LfBlocoNumerado(
          numero: 2,
          titulo: 'Quem vê e onde entra',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LfSelecao<String>(rotulo: 'Público', valor: _publico, opcoes: publicosBiblioteca, rotuloDe: (x) => x, largura: 260, aoMudar: (v) => setState(() => _publico = v)),
            const SizedBox(height: 4),
            _Liga(
              titulo: 'Faz parte da trilha de integração',
              texto: 'Aparece como uma etapa para quem entra.',
              valor: _trilha,
              aoMudar: (v) => setState(() => _trilha = v),
            ),
            if (_trilha)
              LfSelecao<int>(
                rotulo: 'Etapa da trilha',
                valor: _etapa.clamp(1, etapas + 1),
                opcoes: [for (var i = 1; i <= etapas + 1; i++) i],
                rotuloDe: (i) => i == etapas + 1 ? '$iª · no fim da trilha' : '$iª etapa',
                largura: 260,
                aoMudar: (v) => setState(() => _etapa = v),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        LfBlocoNumerado(
          numero: 3,
          titulo: 'Obrigatoriedade',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Liga(
              titulo: 'Obrigatório',
              texto: 'Conta para a "Integração concluída" e avisa o RH se atrasar.',
              valor: _obrig,
              aoMudar: (v) => setState(() => _obrig = v),
            ),
            if (_obrig)
              LfSelecao<int>(
                rotulo: 'Prazo (dias após a entrada)',
                valor: _prazo,
                opcoes: prazosBiblioteca,
                rotuloDe: prazoDiasRotulo,
                largura: 260,
                aoMudar: (v) => setState(() => _prazo = v),
              ),
          ]),
        ),
      ]),
    );

    final previa = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Prévia'),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
            child: Icon(_tipo.iconeTipo, color: LfCores.primaria),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: LfTexto.forte, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${_tipo.curto} · $_cat', style: LfTexto.rotulo),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                if (_trilha) LfSelo(icone: Icons.route_outlined, texto: '${_etapa.clamp(1, etapas + 1)}ª etapa'),
                if (_obrig) LfSelo(icone: Icons.flag_outlined, texto: 'Obrigatório · ${prazoDiasRotulo(_prazo)}', cor: LfCores.avisoTexto),
              ]),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Vai para: $_publico.', style: LfTexto.rotulo),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: LfBotao.contorno(rotulo: 'Cancelar', expandir: true, aoTocar: () => context.go('/biblioteca'))),
            const SizedBox(width: 8),
            Expanded(
              child: LfBotao(
                rotulo: quiz ? 'Continuar' : 'Publicar',
                icone: quiz ? Icons.arrow_forward : Icons.check,
                iconeDireita: quiz,
                expandir: true,
                aoTocar: () {
                  setState(() => _tentou = true);
                  if (!ok) return;
                  if (quiz) {
                    setState(() => _passo = 1);
                  } else {
                    _publicar(s);
                  }
                },
              ),
            ),
          ]),
          if (_tentou && !ok) ...[
            const SizedBox(height: 8),
            Text('Falta o título do conteúdo.', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
          ],
        ]),
      ),
    ]);

    return LfLayoutLateral(principal: form, lateral: previa, larguraLateral: 400);
  }

  late final _tituloCtrl = TextEditingController(text: _titulo);
  late final _descCtrl = TextEditingController(text: _descricao);
  late final _linkCtrl = TextEditingController(text: _link);

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------------- passo 2

  int get _faltam => _quiz.perguntas.where((p) => !p.valida).length;

  Widget _pergunta(int i) {
    final p = _quiz.perguntas[i];
    final semCerta = _tentouQuiz && p.certa == null;
    final k = identityHashCode(p);
    return LfBlocoNumerado(
      numero: i + 2,
      titulo: 'Pergunta ${i + 1}',
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Txt(
          key: ValueKey('t$k'),
          rotulo: 'Pergunta',
          obrigatorio: true,
          inicial: p.texto,
          validador: (_) => _tentouQuiz && p.texto.trim().isEmpty ? 'Escreva a pergunta.' : null,
          aoMudar: (v) => setState(() => p.texto = v),
        ),
        const SizedBox(height: 12),
        Text('Alternativas · marque a certa', style: LfTexto.rotulo),
        const SizedBox(height: 6),
        for (final (j, a) in p.alternativas.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Semantics(
                button: true,
                label: 'Marcar alternativa ${j + 1} da pergunta ${i + 1} como certa',
                child: InkWell(
                  onTap: () => setState(() => p.certa = j),
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(p.certa == j ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: p.certa == j ? LfCores.ok : LfCores.textoFraco),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _Txt(
                  key: ValueKey('a$k$j${p.alternativas.length}'),
                  rotulo: 'Alternativa ${j + 1}',
                  inicial: a,
                  validador: (_) => _tentouQuiz && a.trim().isEmpty ? 'Preencha a alternativa.' : null,
                  aoMudar: (v) => setState(() => p.alternativas[j] = v),
                ),
              ),
              LfBotaoIcone(
                icone: Icons.close,
                dica: 'Remover alternativa',
                aoTocar: p.alternativas.length <= 2
                    ? null
                    : () => setState(() {
                          p.alternativas.removeAt(j);
                          if (p.certa == j) {
                            p.certa = null;
                          } else if (p.certa != null && p.certa! > j) {
                            p.certa = p.certa! - 1;
                          }
                        }),
              ),
            ]),
          ),
        if (semCerta)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('Marque a alternativa certa.', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
          ),
        Row(children: [
          if (p.alternativas.length < 5) LfBotao.fantasma(rotulo: 'Adicionar alternativa', icone: Icons.add, pequeno: true, aoTocar: () => setState(() => p.alternativas.add(''))),
          const Spacer(),
          LfBotao.fantasma(
            rotulo: 'Remover pergunta',
            icone: Icons.delete_outline,
            pequeno: true,
            aoTocar: _quiz.perguntas.length <= 1 ? null : () => setState(() => _quiz.perguntas.removeAt(i)),
          ),
        ]),
        const SizedBox(height: 8),
        _Txt(key: ValueKey('e$k'), rotulo: 'Explicação (opcional)', inicial: p.explicacao, dica: 'Aparece depois da resposta', aoMudar: (v) => p.explicacao = v),
      ]),
    );
  }

  Widget _passoQuiz(SessaoDemo s) {
    final form = Form(
      autovalidateMode: _tentouQuiz ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const LfTituloGrupo.espaco(),
        LfBlocoNumerado(
          numero: 1,
          titulo: 'Regras do quiz',
          filho: Wrap(spacing: 12, runSpacing: 12, children: [
            LfSelecao<int>(
              rotulo: 'Nota mínima',
              valor: _quiz.notaMinima,
              opcoes: const [50, 60, 70, 80, 90, 100],
              rotuloDe: (n) => '$n%',
              largura: 200,
              aoMudar: (v) => setState(() => _quiz.notaMinima = v),
            ),
            LfSelecao<int>(
              rotulo: 'Tentativas',
              valor: _quiz.tentativas ?? 0,
              opcoes: const [1, 3, 0],
              rotuloDe: (x) => x == 0 ? 'Ilimitadas' : Fmt.plural(x, 'tentativa', 'tentativas'),
              largura: 200,
              aoMudar: (v) => setState(() => _quiz.tentativas = v == 0 ? null : v),
            ),
          ]),
        ),
        for (var i = 0; i < _quiz.perguntas.length; i++) ...[const SizedBox(height: 16), _pergunta(i)],
        const SizedBox(height: 16),
        LfBotao.contorno(rotulo: 'Adicionar pergunta', icone: Icons.add, expandir: true, aoTocar: () => setState(() => _quiz.perguntas.add(PerguntaQuiz()))),
      ]),
    );

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Resumo'),
      LfCartao(
        titulo: _titulo.trim().isEmpty ? 'Quiz' : _titulo.trim(),
        descricao: _trilha ? '$_etapaª etapa da trilha' : 'Fora da trilha',
        icone: Icons.quiz_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final e in [
            ('Perguntas', '${_quiz.perguntas.length}'),
            ('Nota mínima', '${_quiz.notaMinima}%'),
            ('Tentativas', _quiz.tentativas == null ? 'Ilimitadas' : '${_quiz.tentativas}'),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [Expanded(child: Text(e.$1, style: LfTexto.rotulo)), Text(e.$2, style: LfTexto.forte)]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            _faltam == 0 ? 'Tudo certo para publicar.' : '${_faltam == 1 ? '1 pergunta precisa' : '$_faltam perguntas precisam'} de ajuste.',
            style: LfTexto.rotulo.copyWith(color: _faltam == 0 ? LfCores.okTexto : (_tentouQuiz ? LfCores.erroTexto : null)),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: LfBotao.contorno(rotulo: 'Voltar', expandir: true, aoTocar: () => setState(() => _passo = 0))),
            const SizedBox(width: 8),
            Expanded(
              child: LfBotao(
                rotulo: 'Publicar quiz',
                icone: Icons.check,
                expandir: true,
                aoTocar: () {
                  setState(() => _tentouQuiz = true);
                  if (_faltam == 0) _publicar(s);
                },
              ),
            ),
          ]),
        ]),
      ),
    ]);

    return LfLayoutLateral(principal: form, lateral: lateral, larguraLateral: 400);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (s.perfil != Perfil.rh && s.perfil != Perfil.admin) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Só RH e Admin criam conteúdo',
          icone: Icons.lock_outline,
          acao: LfBotao.contorno(rotulo: 'Voltar', aoTocar: () => context.go('/biblioteca')),
        ),
      ]);
    }
    return LfPagina(filhos: [
      BibliotecaTrilha(folha: _passo == 0 ? 'Novo conteúdo' : 'Perguntas do quiz', voltar: () => _passo == 0 ? context.go('/biblioteca') : setState(() => _passo = 0)),
      const SizedBox(height: 10),
      LfCabecalhoTela(
        titulo: _passo == 0 ? 'Novo conteúdo' : 'Perguntas do quiz',
        descricao: _passo == 0 ? 'Vídeo, documento ou quiz para a Biblioteca' : 'Cada pergunta tem de 2 a 5 alternativas e uma certa',
      ),
      const SizedBox(height: LfMedidas.e14),
      _passo == 0 ? _passoConteudo(s) : _passoQuiz(s),
    ]);
  }
}
