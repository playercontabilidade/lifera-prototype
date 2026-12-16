import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../../dados/ponto/agenda_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'pessoas_moldura.dart';

/// Ponto F6 · Auditoria de bloqueios (`/pessoas/auditoria`). Só leitura (D2); nada grava.
class AuditoriaTela extends StatefulWidget {
  const AuditoriaTela({super.key});

  @override
  State<AuditoriaTela> createState() => _AuditoriaTelaState();
}

class _AuditoriaTelaState extends State<AuditoriaTela> {
  static DateTime get _hoje => DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day);

  String _pessoa = 'todos';
  final _ini = TextEditingController(text: LfCampoData.formatar(_hoje.subtract(const Duration(days: 30))));
  final _fim = TextEditingController(text: LfCampoData.formatar(_hoje));
  var _aplicado = (pessoa: 'todos', ini: _hoje.subtract(const Duration(days: 30)), fim: _hoje);
  final _abertos = <String>{};

  @override
  void dispose() {
    _ini.dispose();
    _fim.dispose();
    super.dispose();
  }

  /// O filtro só vale ao tocar em "Filtrar" (D5).
  void _filtrar() => setState(() => _aplicado = (
        pessoa: _pessoa,
        ini: LfCampoData.ler(_ini.text.trim()) ?? _aplicado.ini,
        fim: LfCampoData.ler(_fim.text.trim()) ?? _aplicado.fim,
      ));

  static String _hora(DateTime d) => Fmt.horaDoDia(d.hour * 60 + d.minute);

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    String nome(String id) => s.pessoa(id)?.nome ?? '—';
    final todos = s.bloqueios;
    final fimDia = DateTime(_aplicado.fim.year, _aplicado.fim.month, _aplicado.fim.day, 23, 59, 59);
    final lista = [
      for (final b in todos)
        if ((_aplicado.pessoa == 'todos' || b.pessoaId == _aplicado.pessoa) &&
            !b.quando.isBefore(_aplicado.ini) &&
            !b.quando.isAfter(fimDia))
          b,
    ]..sort((a, b) => b.quando.compareTo(a.quando));

    final colaborador = LfSelecao<String>(
      largura: double.infinity,
      rotulo: 'Colaborador',
      valor: _pessoa,
      // D5: só quem tem bloqueio, mais "Todos".
      opcoes: {'todos', for (final b in todos) b.pessoaId}.toList(),
      rotuloDe: (id) => id == 'todos' ? 'Todos' : nome(id),
      aoMudar: (v) => setState(() => _pessoa = v),
    );
    final inicio = LfCampoData(rotulo: 'Data início', controlador: _ini);
    final fim = LfCampoData(rotulo: 'Data fim', controlador: _fim);
    final filtrar = LfBotao.contorno(rotulo: 'Filtrar', icone: Icons.filter_alt_outlined, aoTocar: _filtrar);

    final filtros = LfCartao(
      filho: LayoutBuilder(builder: (context, c) {
        if (c.maxWidth < 640) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            colaborador,
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: inicio),
              const SizedBox(width: 12),
              Expanded(child: fim),
            ]),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: filtrar),
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(flex: 2, child: colaborador),
          const SizedBox(width: 12),
          Expanded(child: inicio),
          const SizedBox(width: 12),
          Expanded(child: fim),
          const SizedBox(width: 12),
          filtrar,
        ]);
      }),
    );

    final tabela = LfCartao(
      titulo: 'Acessos bloqueados',
      descricao: 'Mais recentes primeiro',
      icone: Icons.gpp_bad_outlined,
      semPadding: true,
      filho: lista.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: LfVazio(
                icone: Icons.verified_user_outlined,
                titulo: 'Nenhum bloqueio no período',
                texto: 'Ninguém tentou registrar o ponto por um canal não permitido.',
              ),
            )
          : Column(children: [
              for (final b in lista) ...[
                const Divider(height: 1, color: LfCores.borda),
                _LinhaBloqueio(
                  bloqueio: b,
                  nome: nome(b.pessoaId),
                  quando: '${Fmt.data(b.quando)} ${_hora(b.quando)}',
                  aberto: _abertos.contains(b.id),
                  aoTocar: () => setState(() => _abertos.contains(b.id) ? _abertos.remove(b.id) : _abertos.add(b.id)),
                ),
              ],
            ]),
    );

    // D3 e §5: resumo por canal a partir do cadastro das pessoas.
    final pessoas = s.pessoas;
    final semCanal = pessoas.where((p) => p.controlePonto && p.canais.isEmpty).length;
    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Canais permitidos',
        descricao: 'Quantos colaboradores podem bater o ponto por cada canal',
        icone: Icons.devices_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final c in CanalPonto.values)
            LfLinhaDado(
              key: ValueKey('canal-${c.name}'),
              icone: Icons.check_circle_outline,
              rotulo: c.rotulo,
              valor: Fmt.plural(pessoas.where((p) => p.canais.contains(c)).length, 'pessoa', 'pessoas'),
            ),
          const SizedBox(height: 6),
          const LfRegra(),
          const SizedBox(height: 10),
          Text(
            semCanal == 0
                ? 'Ninguém está sem canal.'
                : semCanal == 1
                    ? '1 colaborador está sem canal e não consegue registrar o ponto.'
                    : '$semCanal colaboradores estão sem canal e não conseguem registrar o ponto.',
            style: LfTexto.rotulo,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: LfBotao.fantasma(
              rotulo: 'Ver colaboradores',
              icone: Icons.groups_outlined,
              pequeno: true,
              aoTocar: () => context.go('/pessoas/colaboradores'),
            ),
          ),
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
              'Esta tela só lê. Para liberar um canal, mude o cadastro do colaborador; a tentativa bloqueada continua registrada aqui.',
              style: LfTexto.corpo2.copyWith(color: LfCores.avisoTexto),
            ),
          ),
        ]),
      ),
    ]);

    return PessoasMoldura(
      aba: 'audit',
      // A busca fica visível para as abas não mudarem de largura; não filtra nesta fase.
      busca: 'Buscar',
      hero: LfHeroi(
        cor: LfCores.secundariaEscura,
        icone: Icons.gpp_bad_outlined,
        etiqueta: 'Pessoas · Auditoria de bloqueios',
        titulo: '${Fmt.plural(todos.length, 'acesso bloqueado', 'acessos bloqueados')} por dispositivo não permitido',
        texto: 'Quem tenta registrar o ponto por um canal que o cadastro não permite fica registrado aqui, com IP e origem.',
      ),
      principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [filtros, const SizedBox(height: 16), tabela]),
      lateral: lateral,
    );
  }
}

class _LinhaBloqueio extends StatelessWidget {
  const _LinhaBloqueio({
    required this.bloqueio,
    required this.nome,
    required this.quando,
    required this.aberto,
    required this.aoTocar,
  });

  final BloqueioAcesso bloqueio;
  final String nome;
  final String quando;
  final bool aberto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final b = bloqueio;
    final selo = LfSelo(texto: 'Bloqueado', cor: LfCores.erroTexto, fundo: LfCores.erro.withValues(alpha: 0.08));
    final seta = Icon(aberto ? Icons.expand_less : Icons.expand_more, color: LfCores.textoFraco);
    return InkWell(
      key: ValueKey('bloqueio-${b.id}'),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LayoutBuilder(builder: (context, c) {
            final pessoa = Row(children: [
              LfAvatar(nome: nome, tamanho: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nome, style: LfTexto.forte, overflow: TextOverflow.ellipsis),
                  Text('${b.origemUtilizada.rotulo} · IP ${b.ip}', style: LfTexto.rotulo, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]);
            if (c.maxWidth < 520) {
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [Expanded(child: pessoa), seta]),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 46),
                  child: Wrap(spacing: 10, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(quando, style: LfTexto.corpo2),
                    selo,
                  ]),
                ),
              ]);
            }
            return Row(children: [
              Expanded(child: pessoa),
              Text(quando, style: LfTexto.corpo2),
              const SizedBox(width: 10),
              selo,
              const SizedBox(width: 6),
              seta,
            ]);
          }),
          if (aberto) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: LfCores.superficie2, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                LfLinhaDado(icone: Icons.info_outline, rotulo: 'Motivo', valor: b.motivo),
                LfLinhaDado(icone: Icons.smartphone, rotulo: 'Origem utilizada', valor: b.origemUtilizada.rotulo),
                LfLinhaDado(icone: Icons.travel_explore, rotulo: 'Origem identificada', valor: b.origemIdentificada),
                LfLinhaDado(
                  icone: Icons.verified_user_outlined,
                  rotulo: 'Origens permitidas',
                  valor: b.origensPermitidas.isEmpty ? 'Nenhuma (ponto bloqueado)' : b.origensPermitidas.map((c) => c.rotulo).join(', '),
                ),
                LfLinhaDado(icone: Icons.terminal, rotulo: 'User-Agent', valor: b.userAgent),
              ]),
            ),
          ],
        ]),
      ),
    );
  }
}
