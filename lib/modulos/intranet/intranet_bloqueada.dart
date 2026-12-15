import 'package:flutter/material.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';

/// Campos do modal sem Intranet. Tarefas fica de fora (foi para o RH).
List<(String, IconData, Modulo?)> _campos() => [
      ('Início', Icons.home_outlined, null),
      ('Comunicação', Modulo.comunicacao.icone, Modulo.comunicacao),
      ('Publicações', Modulo.publicacoes.icone, Modulo.publicacoes),
      ('Sobre a empresa', Modulo.sobre.icone, Modulo.sobre),
      ('Diretório', Modulo.diretorio.icone, Modulo.diretorio),
      ('Aniversariantes', Modulo.aniversariantes.icone, Modulo.aniversariantes),
      ('Agenda e salas', Modulo.agenda.icone, Modulo.agenda),
      ('Galeria', Modulo.galeria.icone, Modulo.galeria),
      ('Biblioteca', Modulo.biblioteca.icone, Modulo.biblioteca),
      ('Configurar a Intranet', Modulo.adminIntranet.icone, Modulo.adminIntranet),
    ];

/// Modal grande da Intranet quando a empresa não contratou. Só o Admin abre.
void abrirIntranetBloqueada(BuildContext context) {
  final s = context.sessao;
  lfAbrirModal<void>(
    context,
    grande: true,
    titulo: 'Intranet',
    subtitulo: '${s.empresa.nome} · não contratada: veja o que a empresa ganha',
    corpo: const _CorpoBloqueado(),
    botoes: [
      LfBotao.contorno(rotulo: 'Fechar', aoTocar: () => Navigator.of(context).pop()),
      LfBotao(
        rotulo: 'Falar com vendas',
        // O Conheça confirma com este aviso; não há modal "Pedido enviado".
        aoTocar: () => lfAviso(context, 'Pedido enviado para o comercial'),
      ),
    ],
  );
}

class _CorpoBloqueado extends StatefulWidget {
  const _CorpoBloqueado();

  @override
  State<_CorpoBloqueado> createState() => _CorpoBloqueadoState();
}

class _CorpoBloqueadoState extends State<_CorpoBloqueado> {
  int _ativo = 0;
  bool _aberto = false;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final campos = [
      for (final c in _campos())
        if (c.$3 == null || c.$3!.perfis.contains(s.perfil)) c,
    ];
    final i = _ativo.clamp(0, campos.length - 1);
    final campo = campos[i];
    final celular = MediaQuery.sizeOf(context).width < LfMedidas.pontoCelular;
    final conteudo = _ConhecaCampo(modulo: campo.$3);
    if (celular) {
      return Column(children: [
        _Abas(campos: campos, ativo: i, aoEscolher: (n) => setState(() => _ativo = n)),
        Expanded(child: conteudo),
      ]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Trilho(
        aberto: _aberto,
        campos: campos,
        ativo: i,
        aoAlternar: () => setState(() => _aberto = !_aberto),
        aoEscolher: (n) => setState(() => _ativo = n),
      ),
      Expanded(child: conteudo),
    ]);
  }
}

class _Trilho extends StatelessWidget {
  const _Trilho({
    required this.aberto,
    required this.campos,
    required this.ativo,
    required this.aoAlternar,
    required this.aoEscolher,
  });

  final bool aberto;
  final List<(String, IconData, Modulo?)> campos;
  final int ativo;
  final VoidCallback aoAlternar;
  final ValueChanged<int> aoEscolher;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: aberto ? LfMedidas.menuLargura : LfMedidas.menuRecolhido,
      decoration: const BoxDecoration(color: LfCores.superficie, border: Border(right: BorderSide(color: LfCores.borda))),
      child: ListView(
        padding: EdgeInsets.fromLTRB(aberto ? 12 : 10, 12, aberto ? 12 : 10, 16),
        children: [
          LfItemRecolherMenu(recolhido: !aberto, aoTocar: aoAlternar),
          const Padding(padding: EdgeInsets.only(top: 6), child: LfRegra()),
          for (var n = 0; n < campos.length; n++) _ItemCampo(campo: campos[n], ativo: n == ativo, aberto: aberto, aoTocar: () => aoEscolher(n)),
        ],
      ),
    );
  }
}

class _ItemCampo extends StatelessWidget {
  const _ItemCampo({required this.campo, required this.ativo, required this.aberto, required this.aoTocar});

  final (String, IconData, Modulo?) campo;
  final bool ativo;
  final bool aberto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final rotulo = campo.$1;
    final icone = Icon(campo.$2, size: 18, color: ativo ? Colors.white : LfCores.texto2);
    final item = InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
      hoverColor: LfCores.primaria50,
      child: Container(
        constraints: const BoxConstraints(minHeight: LfMedidas.itemMenu),
        margin: const EdgeInsets.only(bottom: 2),
        padding: EdgeInsets.symmetric(horizontal: aberto ? 10 : 0, vertical: 6),
        decoration: BoxDecoration(
          color: ativo ? LfCores.primaria : Colors.transparent,
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        ),
        child: aberto
            ? Row(children: [
                icone,
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    rotulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, fontWeight: ativo ? FontWeight.w600 : FontWeight.w500, color: ativo ? Colors.white : LfCores.texto),
                  ),
                ),
                Icon(Icons.lock_outline, size: 14, color: ativo ? Colors.white : LfCores.texto2),
              ])
            : SizedBox(
                height: LfMedidas.itemMenu,
                child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                  icone,
                  Positioned(top: 2, right: 2, child: Icon(Icons.lock_outline, size: 12, color: ativo ? Colors.white : LfCores.texto2)),
                ]),
              ),
      ),
    );
    return Semantics(
      button: true,
      selected: ativo,
      label: '$rotulo, não contratado',
      child: aberto ? item : Tooltip(message: rotulo, child: item),
    );
  }
}

class _Abas extends StatelessWidget {
  const _Abas({required this.campos, required this.ativo, required this.aoEscolher});

  final List<(String, IconData, Modulo?)> campos;
  final int ativo;
  final ValueChanged<int> aoEscolher;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: const BoxDecoration(color: LfCores.superficie, border: Border(bottom: BorderSide(color: LfCores.borda))),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        children: [
          for (var n = 0; n < campos.length; n++)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InkWell(
                onTap: () => aoEscolher(n),
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: n == ativo ? LfCores.primaria : LfCores.superficie2,
                    borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.lock_outline, size: 16, color: n == ativo ? Colors.white : LfCores.texto2),
                    const SizedBox(width: 6),
                    Text(campos[n].$1, style: LfTexto.rotulo.copyWith(color: n == ativo ? Colors.white : LfCores.texto, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Visão geral ou um campo: o que a empresa ganha ao contratar.
class _ConhecaCampo extends StatelessWidget {
  const _ConhecaCampo({required this.modulo});

  final Modulo? modulo;

  @override
  Widget build(BuildContext context) {
    final m = modulo;
    final titulo = m == null ? 'Intranet' : m.rotulo;
    final descricao = m == null
        ? 'Mural de notícias, comunicados com confirmação de leitura, diretório, aniversariantes, agenda e salas, galeria, biblioteca de integração e mais.'
        : m.descricao;
    final ganhos = m == null
        ? [
            for (final x in Modulo.values)
              if (x.produto == Produto.intranet && x != Modulo.tarefas && x != Modulo.adminIntranet) '${x.rotulo}: ${x.descricao}',
          ]
        : m.beneficios;
    return LfPagina(filhos: [
      LfHeroi(
        cor: LfCores.primaria,
        icone: m?.icone ?? Icons.hub_outlined,
        titulo: titulo,
        texto: descricao,
        etiqueta: 'Intranet · disponível para contratar',
      ),
      const SizedBox(height: LfMedidas.e16),
      LfCartao(
        titulo: 'O que sua empresa ganha',
        icone: Icons.verified_outlined,
        filho: Column(children: [
          for (final g in ganhos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check_circle_outline, size: 18, color: LfCores.ok)),
                const SizedBox(width: 10),
                Expanded(child: Text(g, style: LfTexto.corpo)),
              ]),
            ),
        ]),
      ),
    ]);
  }
}
