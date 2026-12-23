import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/escalas_ponto.dart';
import '../../dados/ponto/espelho_ponto.dart';

const _diasCurtos = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];

const _txt = TextStyle(fontSize: 11, color: LfCores.texto, height: 1.35, fontFeatures: [FontFeature.tabularFigures()]);
final _neg = _txt.copyWith(fontWeight: FontWeight.w700);
final _tit = _txt.copyWith(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.4);

/// Prévia da folha individual de presença. Diálogo próprio, não [lfAbrirModal].
void abrirFolhaPresenca(BuildContext context, Pessoa pessoa, ResumoEspelho resumo) {
  final empresa = context.sessao.empresa.nome;
  showDialog<void>(
    context: context,
    barrierColor: LfCores.barreira,
    builder: (ctx) => Dialog(
      backgroundColor: LfCores.fundo,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoModal)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
              color: LfCores.superficie,
              child: Row(
                children: [
                  const Icon(Icons.print_outlined, color: LfCores.primaria),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Prévia da folha individual de presença', style: LfTexto.tituloCartao),
                        Text(
                          '${pessoa.nome} · ${Fmt.data(resumo.dias.first.data)} a ${Fmt.data(resumo.dias.last.data)} · A4 paisagem',
                          style: LfTexto.rotulo,
                        ),
                      ],
                    ),
                  ),
                  LfBotao.contorno(
                    rotulo: 'Baixar PDF',
                    icone: Icons.download_outlined,
                    pequeno: true,
                    aoTocar: () => lfAviso(ctx, 'No protótipo o PDF não é gerado; o app real baixa o arquivo.'),
                  ),
                  const SizedBox(width: 8),
                  LfBotaoIcone(icone: Icons.close, dica: 'Fechar', aoTocar: () => Navigator.of(ctx).pop()),
                ],
              ),
            ),
            const Divider(height: 1, color: LfCores.borda),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _FolhaImpressa(resumo: resumo, pessoa: pessoa, empresa: empresa),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FolhaImpressa extends StatelessWidget {
  const _FolhaImpressa({required this.resumo, required this.pessoa, required this.empresa});

  final ResumoEspelho resumo;
  final Pessoa pessoa;
  final String empresa;

  @override
  Widget build(BuildContext context) {
    final escalas = [...resumo.escalasPeriodo]..sort((a, b) => a.$1.inicio.compareTo(b.$1.inicio));
    final atual = resumo.escalasPeriodo.where((e) => e.$1.fim == null).firstOrNull ?? resumo.escalasPeriodo.lastOrNull;

    return Container(
      width: 1100,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: LfCores.superficie,
        border: Border.all(color: LfCores.borda),
        boxShadow: const [BoxShadow(color: LfCores.sombra, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: LfCores.primaria, borderRadius: BorderRadius.circular(4)),
                child: const Text(
                  'LIFERA',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FOLHA INDIVIDUAL DE PRESENÇA', style: _tit.copyWith(fontSize: 15)),
                    Text('Folha de ponto impressa em ${Fmt.data(Exemplos.hoje)} às ${Fmt.hora(Exemplos.hoje)}', style: _txt),
                    Text('Período de ${Fmt.data(resumo.dias.first.data)} até ${Fmt.data(resumo.dias.last.data)}', style: _txt),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _quadro('Dados do empregador', [
                ('Empregador', empresa),
                ('Endereço', 'Não cadastrado'),
                ('CNPJ/CPF', 'Não cadastrado'),
              ]),
              const SizedBox(width: 12),
              _quadro('Dados do colaborador', [
                ('Colaborador', pessoa.nome),
                ('Admissão', Fmt.data(pessoa.ingresso)),
                ('Cargo', pessoa.cargo),
                ('CPF', pessoa.cpf ?? 'Não preenchido'),
                ('PIS', 'Não preenchido'),
              ]),
            ],
          ),
          const SizedBox(height: 14),
          for (final esc in escalas) ...[_tabela(esc), const SizedBox(height: 12)],
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _horario(atual?.$2)),
              const SizedBox(width: 16),
              Expanded(child: _totais()),
            ],
          ),
          const SizedBox(height: 14),
          Text('LEGENDA', style: _tit),
          Text(
            'Falta: dia útil sem marcação, contabilizada à parte e em vermelho (não entra no saldo total). HE1: hora extra a 50%. HE2: hora extra a 100%. '
            'H.NOT: hora noturna (depois das 22:00). Crédito: saldo diário positivo após a compensação. Débito: saldo diário negativo após a compensação. Saldo total: crédito menos débito.',
            style: _txt,
          ),
          const SizedBox(height: 10),
          Text('OBSERVAÇÕES', style: _tit),
          Text(
            'Horários com * foram inseridos manualmente por justificativa e devem ser validados e rubricados pelo colaborador. Horários com ** foram pré-assinalados automaticamente pelo cadastro. '
            'Espelho emitido conforme a Portaria nº 671 do MTP e o art. 611-A da Lei 13.467/2017.',
            style: _txt,
          ),
          const SizedBox(height: 14),
          Text('Dados de exemplo do protótipo.', style: _txt.copyWith(color: LfCores.textoFraco)),
        ],
      ),
    );
  }

  Widget _quadro(String titulo, List<(String, String)> linhas) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(border: Border.all(color: LfCores.bordaForte)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo.toUpperCase(), style: _tit),
              const SizedBox(height: 6),
              for (final l in linhas)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l.$1}: ', style: _neg),
                      TextSpan(text: l.$2, style: _txt),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _cel(String t, {bool cab = false, Color? cor, TextAlign al = TextAlign.center}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Text(
          t,
          textAlign: al,
          style: (cab ? _neg.copyWith(fontSize: 10) : _txt).copyWith(color: cor),
        ),
      );

  bool _doPeriodo(DiaEspelho d, VigenciaEscala v) {
    if (d.escala?.id != v.escalaId) return false;
    final dia = DateTime(d.data.year, d.data.month, d.data.day);
    final ini = DateTime(v.inicio.year, v.inicio.month, v.inicio.day);
    if (dia.isBefore(ini)) return false;
    if (v.fim == null) return true;
    final fim = DateTime(v.fim!.year, v.fim!.month, v.fim!.day);
    return !dia.isAfter(fim);
  }

  String _obs(DiaEspelho d) {
    final base = d.ehHoje ? '' : d.observacao;
    final extra = d.marcacoes.length - 10;
    if (extra <= 0) return base;
    final sufixo = ' (+$extra marcações)';
    return base.isEmpty ? sufixo.trim() : '$base$sufixo';
  }

  Widget _tabela((VigenciaEscala, Escala) par) {
    final vig = par.$1;
    final esc = par.$2;
    final dias = resumo.dias.where((d) => _doPeriodo(d, vig)).toList();
    final faixa = vig.fim == null ? 'Em vigência' : '${Fmt.data(vig.inicio)} até ${Fmt.data(vig.fim!)}';
    final cabecalho = [
      'DATA/DIA',
      for (var i = 1; i <= 5; i++) ...['ENT. $i', 'SAÍ. $i'],
      'SALDO',
      'CRÉDITO',
      'DÉBITO',
      'HE1',
      'HE2',
      'H.NOT',
      'OBSERVAÇÕES',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: LfCores.superficie2,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text('${esc.nome} · $faixa', style: _neg),
        ),
        Table(
          border: TableBorder.all(color: LfCores.borda, width: 0.8),
          columnWidths: const {0: FixedColumnWidth(62), 17: FlexColumnWidth(2.6)},
          defaultColumnWidth: const FlexColumnWidth(1),
          children: [
            TableRow(
              decoration: const BoxDecoration(color: LfCores.regra),
              children: [for (final c in cabecalho) _cel(c, cab: true)],
            ),
            for (final d in dias)
              TableRow(
                children: [
                  _cel('${d.data.day.toString().padLeft(2, '0')}/${_diasCurtos[d.data.weekday - 1]}'),
                  for (var i = 0; i < 10; i++)
                    _cel(i < d.marcacoes.length ? '${Fmt.hora(d.marcacoes[i].quando)}${d.marcacoes[i].ajustada ? '*' : ''}' : '--:--'),
                  _cel(saldoHoras(d.saldo), cor: d.falta ? LfCores.erro : null),
                  _cel(saldoHoras(d.saldo > 0 ? d.saldo : 0)),
                  _cel(saldoHoras(d.saldo < 0 ? -d.saldo : 0)),
                  _cel(saldoHoras(d.he1)),
                  _cel(saldoHoras(d.he2)),
                  _cel(saldoHoras(d.noturno)),
                  _cel(_obs(d), al: TextAlign.left),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _horario(Escala? escala) {
    List<String> horas(int dia) {
      if (escala == null) return const ['--:--', '--:--', '--:--', '--:--'];
      final js = [...escala.jornadasDoDia(escala.tipo.cicloUnico ? 0 : dia)]..sort((a, b) => a.entrada.compareTo(b.entrada));
      if (js.isEmpty) return const ['--:--', '--:--', '--:--', '--:--'];
      String h(int? m) => m == null ? '--:--' : Fmt.horaDoDia(m);
      return [
        h(js.first.entrada),
        h(js.first.saida),
        h(js.length > 1 ? js[1].entrada : null),
        h(js.length > 1 ? js[1].saida : null),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('HORÁRIO DE TRABALHO', style: _tit),
        const SizedBox(height: 4),
        Table(
          border: TableBorder.all(color: LfCores.borda, width: 0.8),
          children: [
            TableRow(
              decoration: const BoxDecoration(color: LfCores.regra),
              children: [
                for (final c in ['DIA', '1ª ENT', '1ª SAI', '2ª ENT', '2ª SAI']) _cel(c, cab: true),
              ],
            ),
            for (var i = 1; i <= 7; i++)
              TableRow(
                children: [
                  _cel(_diasCurtos[i - 1]),
                  for (final h in horas(i)) _cel(h),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _totais() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('TOTAIS', style: _tit),
        const SizedBox(height: 4),
        Table(
          border: TableBorder.all(color: LfCores.borda, width: 0.8),
          children: [
            TableRow(
              decoration: const BoxDecoration(color: LfCores.regra),
              children: [
                for (final c in ['SALDO', 'CRÉDITO', 'DÉBITO', 'FALTAS', 'H.E. 1', 'H.E. 2', 'H.NOT']) _cel(c, cab: true),
              ],
            ),
            TableRow(
              children: [
                _cel(saldoHoras(resumo.saldoTotal, sinal: true)),
                _cel(saldoHoras(resumo.credito)),
                _cel(saldoHoras(-resumo.debito)),
                _cel('${resumo.faltas}', cor: resumo.faltas > 0 ? LfCores.erro : null),
                _cel(saldoHoras(resumo.he1)),
                _cel(saldoHoras(resumo.he2)),
                _cel(saldoHoras(resumo.noturno)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text('Total de carga horária cumprida: ${saldoHoras(resumo.trabalhado)}', style: _txt),
        Text('Saldo desconsiderado por tolerância: ${saldoHoras(resumo.desconsiderado)}', style: _txt),
      ],
    );
  }
}
