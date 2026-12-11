import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import '../../../core/acesso/modulo.dart';
import '../publicacoes/publicacoes_tela.dart' show seloParabensAutomatico;

/// Aniversariantes v2 (F8): Hoje em herói, próximos / já passaram, calendário lateral.
class AniversariantesTela extends StatefulWidget {
  const AniversariantesTela({super.key});

  @override
  State<AniversariantesTela> createState() => _AniversariantesTelaState();
}

class _AniversariantesTelaState extends State<AniversariantesTela> {
  bool _casa = false;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final hoje = Exemplos.hoje;
    DateTime chave(Pessoa p) => _casa ? p.ingresso : p.nascimento;
    // V10: quem escondeu o aniversário não aparece na aba Aniversários nem no calendário dela.
    bool doMes(Pessoa p) => chave(p).month == hoje.month && (_casa ? p.ingresso.year < hoje.year : !s.escondeAniversario(p.id));
    final lista = s.pessoas.where(doMes).toList()..sort((a, b) => chave(a).day.compareTo(chave(b).day));
    final deHoje = lista.where((p) => chave(p).day == hoje.day).toList();
    final proximos = lista.where((p) => chave(p).day > hoje.day).toList();
    final passaram = lista.where((p) => chave(p).day < hoje.day).toList();
    final nAniv = s.pessoas.where((p) => p.nascimento.month == hoje.month && !s.escondeAniversario(p.id)).length;
    final nCasa = s.pessoas.where((p) => p.ingresso.month == hoje.month && p.ingresso.year < hoje.year).length;

    final listas = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (deHoje.isNotEmpty) ...[
        for (final p in deHoje) ...[_Hoje(p: p, casa: _casa), const SizedBox(height: LfMedidas.e16)],
      ] else ...[
        _NinguemHoje(casa: _casa),
        const SizedBox(height: LfMedidas.e16),
      ],
      if (proximos.isNotEmpty) ...[
        LfTituloGrupo('Próximos dias', n: proximos.length),
        for (final p in proximos) _Linha(p: p, casa: _casa, dias: chave(p).day - hoje.day),
        const SizedBox(height: LfMedidas.e16),
      ],
      if (passaram.isNotEmpty) ...[
        LfTituloGrupo('Já passaram este mês', n: passaram.length),
        for (final p in passaram) _Linha(p: p, casa: _casa, dias: chave(p).day - hoje.day),
      ],
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Aniversariantes de ${Fmt.mes(hoje.month)}',
        descricao: _casa
            ? 'Quem completa mais um ano de empresa neste mês'
            : 'Quem faz aniversário neste mês · toque para mandar parabéns',
      ),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<bool>(
        abas: [
          LfAba(false, 'Aniversários', contagem: nAniv),
          LfAba(true, 'Tempo de casa', contagem: nCasa),
        ],
        selecionada: _casa,
        aoTrocar: (v) => setState(() => _casa = v),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(
        quebra: 900,
        larguraLateral: 300,
        principal: listas,
        lateral: _Calendario(dias: {for (final p in lista) chave(p).day}, casa: _casa),
      ),
    ]);
  }
}

String _anosTexto(int n) => n == 1 ? '1 ano' : '$n anos';

/// Rótulo curto do chip: a frase até o primeiro "!" ou ".", com o nome já trocado.
String rotuloFrase(String frase) {
  final i = frase.indexOf(RegExp(r'[!.]'));
  final t = i < 0 ? frase : frase.substring(0, i + 1);
  return t.length <= 34 ? t : '${t.substring(0, 33).trimRight()}…';
}

/// Cartão de quem faz aniversário hoje: herói verde + painel branco "Deseje algo a {nome}" (V2 item 9).
class _Hoje extends StatefulWidget {
  const _Hoje({required this.p, required this.casa});
  final Pessoa p;
  final bool casa;

  @override
  State<_Hoje> createState() => _HojeState();
}

class _HojeState extends State<_Hoje> {
  final _msg = TextEditingController();

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final p = widget.p;
    final casa = widget.casa;
    final anos = Exemplos.hoje.year - p.ingresso.year;
    final enviado = s.deuParabens(p.id);
    final enviada = s.mensagemParabens(p.id);
    final outros = s.pessoas.where((x) => x.id != p.id).take(5).toList();
    final gestao = s.perfil == Perfil.admin || s.perfil == Perfil.rh;
    String troca(String f) => f.replaceAll('[nome]', p.primeiroNome).replaceAll('[anos]', '$anos');
    // V10: as frases vêm da Administração da Intranet (grupos Aniversário e Tempo de casa).
    final frases = [for (final f in s.configIntranet.frasesDe(casa ? 'Tempo de casa' : 'Aniversário')) troca(f)];
    final estreito = MediaQuery.sizeOf(context).width < 640;
    void enviar() {
      s.darParabens(p.id, mensagem: _msg.text);
      lfAviso(context, 'Parabéns enviado para ${p.primeiroNome}');
    }

    final heroi = LfHeroi(
      cor: LfCores.secundaria,
      icone: casa ? Icons.workspace_premium_outlined : Icons.celebration_outlined,
      etiqueta: casa ? 'Hoje · ${_anosTexto(anos)} de casa' : 'Hoje é aniversário',
      titulo: p.nome,
      texto: '${p.cargo} · ${p.departamento}',
      inicio: Container(
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(color: LfCores.superficie, shape: BoxShape.circle),
        child: LfAvatar(id: p.id, nome: p.nome, tamanho: 68),
      ),
      rodape: Row(children: [
        LfFileiraAvatares(pessoas: [for (final x in outros) (x.id, x.nome)], tamanho: 24),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            enviado ? 'Você e mais 5 pessoas deram parabéns' : '5 pessoas já deram parabéns',
            style: const TextStyle(fontSize: 12.5, color: LfCores.sobreCapaTexto),
          ),
        ),
      ]),
    );

    final painel = Container(
      key: ValueKey('parabens-painel-${p.id}'),
      color: LfCores.superficie,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text('Deseje algo a ${p.primeiroNome}', style: LfTexto.forte),
          if (gestao && !casa && s.configAniversarios.ligado && !s.pulouAniversario(p.id))
            LfSelo(
              icone: Icons.schedule_send_outlined,
              texto: 'Parabéns automático · ${s.configAniversarios.hora}',
              cor: LfCores.primaria,
              fundo: LfCores.primaria50,
            ),
        ]),
        const SizedBox(height: 10),
        if (enviado) ...[
          const LfStatus(rotulo: 'Parabéns enviado', tom: LfTom.ok),
          if (enviada != null) ...[
            const SizedBox(height: 8),
            Text('“$enviada”', style: LfTexto.corpo2),
          ],
        ] else ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final texto in frases)
              LfFiltroChip(
                rotulo: rotuloFrase(texto),
                ativo: _msg.text == texto,
                aoTocar: () => setState(() => _msg.text = texto),
              ),
          ]),
          const SizedBox(height: 10),
          Flex(
            direction: estreito ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: estreito ? CrossAxisAlignment.stretch : CrossAxisAlignment.end,
            children: [
              Flexible(
                fit: estreito ? FlexFit.loose : FlexFit.tight,
                child: LfCampo(
                  rotulo: 'Mensagem',
                  dica: 'Escreva algo para ${p.primeiroNome} ou toque numa frase pronta',
                  controlador: _msg,
                  aoMudar: (_) => setState(() {}),
                ),
              ),
              SizedBox(width: estreito ? 0 : 12, height: estreito ? 10 : 0),
              LfBotao(
                rotulo: _msg.text.trim().isEmpty ? 'Dar parabéns' : 'Enviar parabéns',
                icone: Icons.send_outlined,
                aoTocar: enviar,
              ),
            ],
          ),
        ],
      ]),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [heroi, painel]),
    );
  }
}

class _NinguemHoje extends StatelessWidget {
  const _NinguemHoje({required this.casa});
  final bool casa;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        child: Row(children: [
          const Icon(Icons.event_available_outlined, color: LfCores.texto2),
          const SizedBox(width: 10),
          Text(casa ? 'Ninguém completa ano de casa hoje.' : 'Ninguém faz aniversário hoje.', style: LfTexto.corpo2),
        ]),
      );
}

class _Linha extends StatefulWidget {
  const _Linha({required this.p, required this.casa, required this.dias});
  final Pessoa p;
  final bool casa;
  final int dias;

  @override
  State<_Linha> createState() => _LinhaState();
}

class _LinhaState extends State<_Linha> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final hoje = Exemplos.hoje;
    final passou = widget.dias < 0;
    final data = DateTime(hoje.year, hoje.month, (widget.casa ? p.ingresso : p.nascimento).day);
    final anos = hoje.year - p.ingresso.year;
    final quando = passou
        ? 'há ${-widget.dias} ${widget.dias == -1 ? 'dia' : 'dias'}'
        : widget.dias == 1
            ? 'amanhã'
            : 'em ${widget.dias} dias';
    final dur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 120);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _sobre = true),
      onExit: (_) => setState(() => _sobre = false),
      child: GestureDetector(
        onTap: () => context.go('/diretorio/${p.id}'),
        child: AnimatedContainer(
          duration: dur,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _sobre ? LfCores.superficie2 : LfCores.superficie,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
            border: Border.all(color: LfCores.borda),
          ),
          child: Opacity(
            opacity: passou ? 0.7 : 1,
            child: Row(children: [
              LfBlocoData(data: data),
              const SizedBox(width: 14),
              LfAvatar(id: p.id, nome: p.nome, tamanho: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.nome, style: LfTexto.forte),
                  Text('${p.cargo} · ${p.departamento}', style: LfTexto.rotulo, overflow: TextOverflow.ellipsis),
                ]),
              ),
              const SizedBox(width: 12),
              if (widget.casa) ...[
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('$anos', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: LfCores.primaria, height: 1)),
                  Text(anos == 1 ? 'ano' : 'anos', style: LfTexto.legenda),
                ]),
                const SizedBox(width: 14),
              ],
              if (!widget.casa && !passou && MediaQuery.sizeOf(context).width >= 640 && (context.sessao.perfil == Perfil.admin || context.sessao.perfil == Perfil.rh)) ...[
                seloParabensAutomatico(context.sessao, p),
                const SizedBox(width: 12),
              ],
              SizedBox(
                width: 86,
                child: Text(
                  quando,
                  textAlign: TextAlign.right,
                  style: LfTexto.rotulo.copyWith(
                    fontWeight: FontWeight.w600,
                    color: !passou && widget.dias <= 3 ? LfCores.secundariaTexto : LfCores.texto2,
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Calendario extends StatelessWidget {
  const _Calendario({required this.dias, required this.casa});
  final Set<int> dias;
  final bool casa;

  @override
  Widget build(BuildContext context) {
    final hoje = Exemplos.hoje;
    final primeiro = DateTime(hoje.year, hoje.month, 1);
    final ultimo = DateTime(hoje.year, hoje.month + 1, 0).day;
    final vazio = primeiro.weekday % 7;
    const semana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];
    return LfCartao(
      titulo: '${Fmt.mes(hoje.month)} de ${hoje.year}',
      descricao: '${dias.length} ${casa ? 'aniversários de empresa' : 'aniversários'} no mês',
      icone: Icons.calendar_month_outlined,
      filho: Column(children: [
        Row(children: [
          for (final d in semana) Expanded(child: Center(child: Text(d, style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700)))),
        ]),
        const SizedBox(height: 6),
        for (var linha = 0; linha * 7 < vazio + ultimo; linha++)
          Row(children: [
            for (var col = 0; col < 7; col++)
              Expanded(
                child: Builder(builder: (context) {
                  final dia = linha * 7 + col - vazio + 1;
                  if (dia < 1 || dia > ultimo) return const SizedBox(height: 34);
                  final marcado = dias.contains(dia);
                  final ehHoje = dia == hoje.day;
                  return Container(
                    height: 34,
                    margin: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: marcado ? (ehHoje ? LfCores.secundaria : LfCores.secundaria50) : null,
                      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                      border: ehHoje && !marcado ? Border.all(color: LfCores.primaria) : null,
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(
                        '$dia',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: marcado || ehHoje ? FontWeight.w700 : FontWeight.w400,
                          color: marcado
                              ? (ehHoje ? Colors.white : LfCores.secundariaTexto)
                              : (dia < hoje.day ? LfCores.textoFraco : LfCores.texto),
                        ),
                      ),
                      if (marcado)
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: ehHoje ? Colors.white : LfCores.secundaria),
                        ),
                    ]),
                  );
                }),
              ),
          ]),
        const SizedBox(height: 10),
        Row(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: LfCores.secundaria50, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 6),
          Text('tem comemoração', style: LfTexto.legenda),
          const SizedBox(width: 14),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(border: Border.all(color: LfCores.primaria), borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 6),
          Text('hoje', style: LfTexto.legenda),
        ]),
      ]),
    );
  }
}
