import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/capa.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Novo comunicado v2 (F9): formulário numerado + prévia ao vivo.
class NovoComunicadoTela extends StatefulWidget {
  const NovoComunicadoTela({super.key});

  @override
  State<NovoComunicadoTela> createState() => _NovoComunicadoTelaState();
}

class _NovoComunicadoTelaState extends State<NovoComunicadoTela> {
  final _chave = GlobalKey<FormState>();
  late final _titulo = TextEditingController();
  late final _conteudo = TextEditingController();

  CategoriaComunicado _categoria = CategoriaComunicado.aviso;
  TipoPublico _tipo = TipoPublico.todos;
  String? _valor;
  bool _confirmar = false;
  bool _fixar = false;

  @override
  void dispose() {
    _titulo.dispose();
    _conteudo.dispose();
    super.dispose();
  }

  List<String> _opcoes(SessaoDemo s, TipoPublico tipo) => switch (tipo) {
        TipoPublico.todos => const [],
        TipoPublico.unidade => s.empresa.unidades,
        TipoPublico.departamento => Exemplos.departamentos(s.empresa),
        TipoPublico.turno => Exemplos.turnos,
      };

  String? _validarTitulo(String? v) {
    final t = v?.trim() ?? '';
    if (t.length < 5 || t.length > 120) return 'Use de 5 a 120 caracteres';
    return null;
  }

  String? _validarConteudo(String? v) {
    if (v == null || v.trim().isEmpty) return 'Escreva o conteúdo';
    return null;
  }

  String _resumoDe(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return '';
    final ponto = t.indexOf('.');
    if (ponto > 0) return t.substring(0, ponto).trim();
    return t.length <= 140 ? t : '${t.substring(0, 139).trimRight()}…';
  }

  void _publicar() {
    if (!(_chave.currentState?.validate() ?? false)) return;
    final s = context.sessao;
    final titulo = _titulo.text.trim();
    final conteudo = _conteudo.text.trim();
    final opcoes = _opcoes(s, _tipo);
    final valor = _valor != null && opcoes.contains(_valor) ? _valor : (opcoes.isEmpty ? null : opcoes.first);
    final publico = _tipo == TipoPublico.todos || valor == null ? const Publico.todos() : Publico(_tipo, valor);
    s.publicar(Comunicado(
      id: 'n${DateTime.now().millisecondsSinceEpoch}',
      titulo: titulo,
      resumo: _resumoDe(conteudo),
      conteudo: conteudo,
      categoria: _categoria,
      autorId: s.eu.id,
      publicadoEm: DateTime.now(),
      publico: publico,
      fixado: _fixar,
      exigeConfirmacao: _confirmar,
    ));
    lfAviso(context, 'Comunicado publicado');
    context.go('/comunicacao');
  }

  BoxDecoration get _caixa => BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      );

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final opcoes = _opcoes(s, _tipo);
    final valor = _valor != null && opcoes.contains(_valor) ? _valor! : (opcoes.isEmpty ? null : opcoes.first);
    final publico = _tipo == TipoPublico.todos || valor == null ? const Publico.todos() : Publico(_tipo, valor);
    final alcance = s.pessoas.where(publico.inclui).toList();
    final titulo = _titulo.text;
    final texto = _conteudo.text;

    final formulario = Form(
      key: _chave,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const LfTituloGrupo.espaco(),
        _Bloco(
          n: 1,
          titulo: 'O que você quer comunicar',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LfCampo(
              rotulo: 'Título',
              obrigatorio: true,
              controlador: _titulo,
              validador: _validarTitulo,
              aoMudar: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            Text('Categoria', style: LfTexto.rotulo.copyWith(color: LfCores.texto, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in CategoriaComunicado.values)
                _Categoria(c: c, ativa: c == _categoria, aoTocar: () => setState(() => _categoria = c)),
            ]),
            const SizedBox(height: 14),
            LfCampo(
              rotulo: 'Conteúdo',
              obrigatorio: true,
              linhas: 6,
              controlador: _conteudo,
              validador: _validarConteudo,
              aoMudar: (_) => setState(() {}),
            ),
            const SizedBox(height: 6),
            Text(
              'Dica: a primeira frase vira o resumo na lista. Escreva o mais importante primeiro.',
              style: LfTexto.legenda,
            ),
          ]),
        ),
        const SizedBox(height: LfMedidas.e16),
        _Bloco(
          n: 2,
          titulo: 'Para quem',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.end, children: [
              LfSelecao<TipoPublico>(
                rotulo: 'Público',
                valor: _tipo,
                opcoes: TipoPublico.values,
                rotuloDe: (t) => t.rotulo,
                largura: 220,
                aoMudar: (t) => setState(() {
                  _tipo = t;
                  final proximas = _opcoes(s, t);
                  _valor = proximas.isEmpty ? null : proximas.first;
                }),
              ),
              if (valor != null)
                LfSelecao<String>(
                  rotulo: _tipo.rotulo,
                  valor: valor,
                  opcoes: opcoes,
                  rotuloDe: (x) => x,
                  largura: 240,
                  aoMudar: (v) => setState(() => _valor = v),
                ),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LfCores.superficie2,
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              ),
              child: Row(children: [
                LfFileiraAvatares(
                  pessoas: [for (final p in alcance.take(6)) (p.id, p.nome)],
                  tamanho: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Vai chegar para ${alcance.length} ${alcance.length == 1 ? 'pessoa' : 'pessoas'}',
                    style: LfTexto.forte,
                  ),
                ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: LfMedidas.e16),
        _Bloco(
          n: 3,
          titulo: 'Opções',
          filho: Column(children: [
            _Opcao(
              icone: Icons.task_alt,
              titulo: 'Pedir confirmação de leitura',
              texto: 'Cada pessoa toca em "Li e entendi". Você acompanha quem falta.',
              valor: _confirmar,
              aoMudar: (v) => setState(() => _confirmar = v),
            ),
            const LfRegra(),
            _Opcao(
              icone: Icons.push_pin_outlined,
              titulo: 'Fixar no topo',
              texto: 'Fica em primeiro na Comunicação e no mural até você desafixar.',
              valor: _fixar,
              aoMudar: (v) => setState(() => _fixar = v),
            ),
          ]),
        ),
      ]),
    );

    final previa = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Prévia · como as pessoas vão ver'),
      _Previa(
        titulo: titulo,
        texto: texto,
        cat: _categoria,
        confirmar: _confirmar,
        fixar: _fixar,
        autor: s.eu,
        publico: publico,
      ),
      const SizedBox(height: 16),
      Container(
        decoration: _caixa,
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.notifications_outlined, size: 18, color: LfCores.texto2),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${alcance.length} pessoas recebem uma notificação ao publicar.',
                style: LfTexto.rotulo,
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: LfBotao.contorno(
                rotulo: 'Cancelar',
                expandir: true,
                aoTocar: () => context.go('/comunicacao'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LfBotao(
                rotulo: 'Publicar',
                icone: Icons.send_outlined,
                expandir: true,
                aoTocar: _publicar,
              ),
            ),
          ]),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      InkWell(
        onTap: () => context.go('/comunicacao'),
        child: Row(children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Comunicação interna', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text('Novo comunicado', style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: 10),
      const LfCabecalhoTela(
        titulo: 'Novo comunicado',
        descricao: 'Escreva à esquerda e confira à direita como vai ficar',
      ),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: formulario, lateral: previa, larguraLateral: 400),
    ]);
  }
}

class _Bloco extends StatelessWidget {
  const _Bloco({required this.n, required this.titulo, required this.filho});
  final int n;
  final String titulo;
  final Widget filho;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: LfCores.primaria, shape: BoxShape.circle),
              child: Text('$n', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
            const SizedBox(width: 10),
            Text(titulo, style: LfTexto.tituloCartao),
          ]),
          const SizedBox(height: 14),
          filho,
        ]),
      );
}

class _Categoria extends StatelessWidget {
  const _Categoria({required this.c, required this.ativa, required this.aoTocar});
  final CategoriaComunicado c;
  final bool ativa;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final (cor, icone) = lfCapaDe(c);
    return Semantics(
      button: true,
      selected: ativa,
      label: c.rotulo,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
          decoration: BoxDecoration(
            color: ativa ? LfCores.primaria50 : LfCores.superficie,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            border: Border.all(color: ativa ? LfCores.primaria : LfCores.borda, width: ativa ? 1.5 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(4)),
              child: Icon(icone, size: 14, color: Colors.white),
            ),
            const SizedBox(width: 8),
            Text(
              c.rotulo,
              style: LfTexto.forte.copyWith(fontSize: 13, fontWeight: ativa ? FontWeight.w600 : FontWeight.w500),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.icone,
    required this.titulo,
    required this.texto,
    required this.valor,
    required this.aoMudar,
  });
  final IconData icone;
  final String titulo;
  final String texto;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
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

class _Previa extends StatelessWidget {
  const _Previa({
    required this.titulo,
    required this.texto,
    required this.cat,
    required this.confirmar,
    required this.fixar,
    required this.autor,
    required this.publico,
  });
  final String titulo;
  final String texto;
  final CategoriaComunicado cat;
  final bool confirmar;
  final bool fixar;
  final Pessoa autor;
  final Publico publico;

  @override
  Widget build(BuildContext context) {
    final (cor, icone) = lfCapaDe(cat);
    final resumo = texto.trim().isEmpty
        ? 'O resumo aparece aqui.'
        : (texto.contains('.') ? texto.split('.').first.trim() : texto.trim());
    return Container(
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
          child: Icon(icone, size: 22, color: Colors.white),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (fixar) ...[
                const Icon(Icons.push_pin_outlined, size: 14, color: LfCores.texto2),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  titulo.trim().isEmpty ? 'Título do comunicado' : titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LfTexto.forte.copyWith(
                    fontSize: 15,
                    color: titulo.trim().isEmpty ? LfCores.textoFraco : LfCores.texto,
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 3),
            Text(resumo, maxLines: 2, overflow: TextOverflow.ellipsis, style: LfTexto.corpo2),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('${autor.nome}  ·  ${cat.rotulo}  ·  agora  ·  ${publico.rotulo}', style: LfTexto.rotulo),
              if (confirmar) const LfEtiqueta(rotulo: 'Confirme a leitura', destaque: true),
            ]),
          ]),
        ),
      ]),
    );
  }
}
