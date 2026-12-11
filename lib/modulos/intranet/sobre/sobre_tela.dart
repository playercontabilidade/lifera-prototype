import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import 'sobre_edicao.dart';
import 'sobre_historico.dart';
import '../../../dados/modelos.dart';

BoxDecoration get _caixaSobre => BoxDecoration(
      color: LfCores.superficie,
      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
      border: Border.all(color: LfCores.borda),
    );

enum _Modo { ver, editar, previa, historico }

/// Sobre a empresa (F10 e V8): a página, o modo edição na mesma rota, a prévia e o histórico.
class SobreTela extends StatefulWidget {
  const SobreTela({super.key});

  @override
  State<SobreTela> createState() => _SobreTelaState();
}

class _SobreTelaState extends State<SobreTela> {
  _Modo _modo = _Modo.ver;

  void _ir(_Modo m) => setState(() => _modo = m);

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.admin || s.perfil == Perfil.rh;
    final modo = gestao ? _modo : _Modo.ver;
    return switch (modo) {
      _Modo.ver => SobrePagina(dados: s.sobre(), aoEditar: gestao ? () => _ir(_Modo.editar) : null, mostrarAtualizacao: true),
      _Modo.editar => SobreEdicao(aoSair: () => _ir(_Modo.ver), aoPrevia: () => _ir(_Modo.previa), aoHistorico: () => _ir(_Modo.historico)),
      _Modo.previa => SobrePagina(dados: s.rascunhoSobre ?? s.sobre(), aoVoltarEditar: () => _ir(_Modo.editar)),
      _Modo.historico => SobreHistorico(aoVoltar: () => _ir(_Modo.editar)),
    };
  }
}

/// A página em si. Reaproveitada pela prévia (sem "Editar página", com faixa de aviso).
class SobrePagina extends StatelessWidget {
  const SobrePagina({super.key, required this.dados, this.aoEditar, this.aoVoltarEditar, this.mostrarAtualizacao = false});

  final DadosSobre dados;
  final VoidCallback? aoEditar;
  final VoidCallback? aoVoltarEditar;
  final bool mostrarAtualizacao;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LayoutBuilder(builder: (context, c) {
        final missao = _BlocoInstitucional(icone: Icons.flag_outlined, titulo: 'Missão', texto: dados.missao);
        final visao = _BlocoInstitucional(icone: Icons.visibility_outlined, titulo: 'Visão', texto: dados.visao);
        if (c.maxWidth < 640) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [missao, const SizedBox(height: 12), visao]);
        }
        return IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: missao),
            const SizedBox(width: 12),
            Expanded(child: visao),
          ]),
        );
      }),
      LfTituloGrupo('Nossos valores', topo: 22),
      LfGrade(
        larguraMinima: 260,
        filhos: [
          for (final v in dados.valores)
            Container(
              constraints: const BoxConstraints(minHeight: 116),
              padding: const EdgeInsets.all(14),
              decoration: _caixaSobre,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: LfCores.secundaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                  child: Icon(v.icone, size: 19, color: LfCores.secundariaTexto),
                ),
                const SizedBox(height: 8),
                Text(v.titulo, style: LfTexto.forte),
                Text(v.texto, style: LfTexto.rotulo, maxLines: 2, overflow: TextOverflow.ellipsis),
              ]),
            ),
        ],
      ),
      LfTituloGrupo('Nossa história', topo: 22),
      Container(
        decoration: _caixaSobre,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(
          children: [
            for (var i = 0; i < dados.historia.length; i++)
              _LinhaHistoria(m: dados.historia[i], ultima: i == dados.historia.length - 1, primeira: i == 0),
          ],
        ),
      ),
      LfTituloGrupo('Organograma', topo: 22),
      const _Organograma(),
      if (mostrarAtualizacao) ...[
        const SizedBox(height: 14),
        Text(
          'Atualizado em ${Fmt.diaMes(s.ultimaAlteracaoSobre.em)} por ${s.ultimaAlteracaoSobre.por}',
          key: const ValueKey('sobre-atualizado'),
          style: LfTexto.legenda,
        ),
      ],
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Unidades',
        descricao: '${s.empresa.unidades.length} endereços',
        icone: Icons.place_outlined,
        filho: Column(children: [
          for (var i = 0; i < s.empresa.unidades.length; i++) ...[
            if (i > 0) const LfRegra(),
            LfLinhaDado(
              icone: i == 0 ? Icons.apartment_outlined : Icons.store_outlined,
              rotulo: i == 0 ? 'Sede' : 'Unidade',
              valor: s.empresa.unidades[i],
              direita: Text('${s.pessoas.where((p) => p.unidade == s.empresa.unidades[i]).length} pessoas', style: LfTexto.rotulo),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Políticas e documentos',
        icone: Icons.folder_outlined,
        filho: Column(children: [
          for (var i = 0; i < dados.documentos.length; i++) ...[
            if (i > 0) const LfRegra(),
            InkWell(
              onTap: () => lfAviso(context, 'Abrindo ${dados.documentos[i].nome}'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(children: [
                  const Icon(Icons.picture_as_pdf_outlined, size: 20, color: LfCores.erroTexto),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(dados.documentos[i].nome, style: LfTexto.forte.copyWith(fontWeight: FontWeight.w500)),
                      Text(dados.documentos[i].info, style: LfTexto.legenda),
                    ]),
                  ),
                  const Icon(Icons.open_in_new, size: 16, color: LfCores.texto2),
                ]),
              ),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Contatos úteis',
        icone: Icons.support_agent_outlined,
        filho: Column(children: [
          for (var i = 0; i < dados.contatos.length; i++) ...[
            if (i > 0) const LfRegra(),
            LfLinhaDado(icone: dados.contatos[i].icone, rotulo: dados.contatos[i].rotulo, valor: dados.contatos[i].valor, copiar: dados.contatos[i].copiar),
          ],
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      if (aoVoltarEditar != null) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(color: LfCores.nota, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
          child: Row(children: [
            const Icon(Icons.visibility_outlined, size: 18, color: LfCores.avisoTexto),
            const SizedBox(width: 10),
            Expanded(child: Text('Prévia: é assim que os colaboradores vão ver. Ainda não foi publicada.', style: LfTexto.rotulo)),
            LfBotao.contorno(rotulo: 'Voltar a editar', icone: Icons.edit_outlined, pequeno: true, aoTocar: aoVoltarEditar),
          ]),
        ),
        const SizedBox(height: LfMedidas.e14),
      ],
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.apartment_outlined,
        etiqueta: 'Sobre a empresa',
        titulo: s.empresa.nome,
        texto: dados.tagline,
        inicio: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
          child: Text(s.empresa.nome.substring(0, 1), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: LfCores.primaria)),
        ),
        rodape: Wrap(spacing: 8, runSpacing: 6, children: [
          for (final t in ['Desde ${dados.desde}', '${s.pessoas.length} pessoas', '${s.empresa.unidades.length} unidades'])
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: LfCores.sobreCapaFaixa, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
              child: Text(t, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
        ]),
        acao: aoEditar != null ? LfBotao.claro(rotulo: 'Editar página', icone: Icons.edit_outlined, aoTocar: aoEditar) : null,
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 360),
    ]);
  }
}

class _BlocoInstitucional extends StatelessWidget {
  const _BlocoInstitucional({required this.icone, required this.titulo, required this.texto});
  final IconData icone;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: _caixaSobre,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icone, size: 20, color: LfCores.primaria),
            const SizedBox(width: 8),
            Text(titulo.toUpperCase(), style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7, color: LfCores.primaria)),
          ]),
          const SizedBox(height: 8),
          Text(texto, style: LfTexto.corpo.copyWith(fontSize: 16, height: 1.5, fontWeight: FontWeight.w500)),
        ]),
      );
}

class _LinhaHistoria extends StatelessWidget {
  const _LinhaHistoria({required this.m, required this.ultima, required this.primeira});
  final MarcoHistoria m;
  final bool ultima;
  final bool primeira;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: ultima ? 0 : 16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 52,
            child: Text(m.ano, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: LfCores.primaria, fontFeatures: [FontFeature.tabularFigures()])),
          ),
          Column(children: [
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: primeira ? LfCores.primaria : LfCores.superficie,
                shape: BoxShape.circle,
                border: Border.all(color: LfCores.primaria, width: 2),
              ),
            ),
            if (!ultima) Container(width: 2, height: 48, color: LfCores.primaria100),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.titulo, style: LfTexto.forte),
              Text(m.texto, style: LfTexto.corpo2),
            ]),
          ),
        ]),
      );
}

class _Organograma extends StatelessWidget {
  const _Organograma();

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final topo = s.pessoas.where((p) => p.gestorId == null).toList();
    final raiz = topo.isEmpty ? s.pessoas.first : topo.first;
    final gestores = s.pessoas.where((p) => p.gestorId == raiz.id && s.pessoas.any((x) => x.gestorId == p.id)).toList();
    return Container(
      decoration: _caixaSobre,
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        _NoOrganograma(p: raiz, destaque: true),
        Container(width: 2, height: 18, color: LfCores.borda),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final g in gestores)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(children: [
                  _NoOrganograma(p: g),
                  const SizedBox(height: 8),
                  Text('${s.pessoas.where((x) => x.gestorId == g.id).length} na equipe · ${g.departamento}', style: LfTexto.legenda),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 10),
        Text('Toque numa pessoa para abrir a ficha. Montado com quem responde a quem no Diretório.', style: LfTexto.legenda),
      ]),
    );
  }
}

class _NoOrganograma extends StatelessWidget {
  const _NoOrganograma({required this.p, this.destaque = false});
  final Pessoa p;
  final bool destaque;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => context.go('/diretorio/${p.id}'),
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: Container(
          width: 170,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: destaque ? LfCores.primaria50 : LfCores.superficie,
            border: Border.all(color: destaque ? LfCores.primaria : LfCores.borda),
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          ),
          child: Row(children: [
            LfAvatar(id: p.id, nome: p.nome, tamanho: 32),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.nome, style: LfTexto.forte.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(p.cargo, style: LfTexto.legenda, maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
        ),
      );
}