import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Ficha da pessoa v2 (F8): capa, Contato / Na empresa / Só para a gestão / Equipe.
class FichaPessoaTela extends StatelessWidget {
  const FichaPessoaTela({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final p = s.pessoa(id);
    if (p == null) {
      return LfPagina(filhos: [
        LfCartao(
          filho: LfVazio(
            icone: Icons.person_off_outlined,
            titulo: 'Pessoa não encontrada',
            acao: LfBotao.contorno(rotulo: 'Voltar ao Diretório', aoTocar: () => context.go('/diretorio')),
          ),
        ),
      ]);
    }
    final gestao = s.perfil != Perfil.colaborador;
    final gestor = p.gestorId == null ? null : s.pessoa(p.gestorId!);
    final equipe = s.pessoas.where((x) => x.gestorId == p.id).toList()..sort((a, b) => a.nome.compareTo(b.nome));
    final anos = Fmt.anos(p.ingresso, Exemplos.hoje);

    final esquerda = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (p.id == s.eu.id) ...[const MinhaPrivacidade(), const SizedBox(height: LfMedidas.e16)],
      _Contato(p: p),
      const SizedBox(height: LfMedidas.e16),
      _NaEmpresa(p: p, gestor: gestor),
    ]);
    final direita = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (gestao) ...[_Gestao(p: p), const SizedBox(height: LfMedidas.e16)],
      if (equipe.isNotEmpty) _Equipe(equipe: equipe, gestao: gestao),
    ]);

    return LfPagina(filhos: [
      Row(children: [
        InkWell(
          onTap: () => context.go('/diretorio'),
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
              const SizedBox(width: 6),
              Text('Diretório', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
            ]),
          ),
        ),
        const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
        Text(p.primeiroNome, style: LfTexto.rotulo),
      ]),
      const SizedBox(height: LfMedidas.e14),
      _Capa(p: p, gestao: gestao, anos: anos),
      const SizedBox(height: LfMedidas.e16),
      if (gestao || equipe.isNotEmpty)
        LfLayoutLateral(quebra: 900, larguraLateral: 380, principal: esquerda, lateral: direita)
      else
        esquerda,
    ]);
  }
}

class _Capa extends StatelessWidget {
  const _Capa({required this.p, required this.gestao, required this.anos});
  final Pessoa p;
  final bool gestao;
  final int anos;

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.sizeOf(context).width < 640;
    final acoes = Wrap(spacing: 8, runSpacing: 8, children: [
      LfBotao(
        rotulo: 'Enviar e-mail',
        icone: Icons.mail_outline,
        aoTocar: () {
          Clipboard.setData(ClipboardData(text: p.email));
          lfAviso(context, 'E-mail copiado');
        },
      ),
      LfBotao.contorno(
        rotulo: 'Ramal ${p.ramal}',
        icone: Icons.call_outlined,
        aoTocar: () {
          Clipboard.setData(ClipboardData(text: p.ramal));
          lfAviso(context, 'Ramal copiado');
        },
      ),
    ]);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          height: 88,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [LfCores.primaria, LfCores.primaria2],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Stack(children: [
            Positioned(right: 24, top: -20, child: Icon(Icons.badge_outlined, size: 130, color: LfCores.sobreCapaIcone)),
          ]),
        ),
        Stack(clipBehavior: Clip.none, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 18),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.nome, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: LfCores.texto)),
                  const SizedBox(height: 2),
                  Text('${p.cargo} · ${p.departamento}', style: LfTexto.corpo2.copyWith(fontSize: 14)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    LfPilula(icone: Icons.place_outlined, texto: p.unidade),
                    LfPilula(icone: Icons.schedule_outlined, texto: 'Turno ${p.turno.toLowerCase()}'),
                    if (anos > 0)
                      LfPilula(
                        icone: Icons.workspace_premium_outlined,
                        texto: '${anos == 1 ? '1 ano' : '$anos anos'} de casa',
                      ),
                    if (gestao) LfStatus(rotulo: p.situacao.rotulo, tom: p.situacao.tom),
                  ]),
                  if (estreito) ...[const SizedBox(height: 14), acoes],
                ]),
              ),
              if (!estreito) ...[const SizedBox(width: 16), acoes],
            ]),
          ),
          Positioned(
            left: 16,
            top: -48,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: LfCores.superficie, shape: BoxShape.circle),
              child: LfAvatar(id: p.id, nome: p.nome, tamanho: 92, anel: true),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _Contato extends StatelessWidget {
  const _Contato({required this.p});
  final Pessoa p;

  @override
  Widget build(BuildContext context) => LfCartao(
        titulo: 'Contato',
        descricao: 'Visível para todos os colegas',
        icone: Icons.contact_mail_outlined,
        filho: Column(children: [
          LfLinhaDado(icone: Icons.mail_outline, rotulo: 'E-mail', valor: p.email, copiar: p.email),
          const LfRegra(),
          LfLinhaDado(icone: Icons.call_outlined, rotulo: 'Ramal', valor: p.ramal, copiar: p.ramal),
          const LfRegra(),
          // V10: o celular só aparece se a pessoa deixar (ou para ela, RH, Admin e o gestor dela).
          if (p.telefone != null && context.sessao.veCelularDe(p)) ...[
            LfLinhaDado(icone: Icons.smartphone_outlined, rotulo: 'Celular', valor: p.telefone!, copiar: p.telefone),
            const LfRegra(),
          ],
          LfLinhaDado(icone: Icons.place_outlined, rotulo: 'Unidade', valor: p.unidade),
          const LfRegra(),
          LfLinhaDado(icone: Icons.schedule_outlined, rotulo: 'Turno', valor: p.turno),
        ]),
      );
}

class _NaEmpresa extends StatelessWidget {
  const _NaEmpresa({required this.p, required this.gestor});
  final Pessoa p;
  final Pessoa? gestor;

  @override
  Widget build(BuildContext context) => LfCartao(
        titulo: 'Na empresa',
        icone: Icons.apartment_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfLinhaDado(icone: Icons.domain_outlined, rotulo: 'Departamento', valor: p.departamento),
          const LfRegra(),
          LfLinhaDado(
            icone: Icons.cake_outlined,
            rotulo: 'Aniversário',
            valor: '${p.nascimento.day} de ${Fmt.mes(p.nascimento.month)}',
          ),
          if (gestor != null) ...[
            const LfRegra(),
            const SizedBox(height: 10),
            Text('Responde a', style: LfTexto.legenda),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => context.go('/diretorio/${gestor!.id}'),
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: LfCores.superficie2,
                  borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                  border: Border.all(color: LfCores.regra),
                ),
                child: Row(children: [
                  LfAvatar(id: gestor!.id, nome: gestor!.nome, tamanho: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(gestor!.nome, style: LfTexto.forte),
                      Text(gestor!.cargo, style: LfTexto.rotulo),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, color: LfCores.textoFraco),
                ]),
              ),
            ),
          ],
        ]),
      );
}

class _Gestao extends StatelessWidget {
  const _Gestao({required this.p});
  final Pessoa p;

  @override
  Widget build(BuildContext context) => LfCartao(
        titulo: 'Só para a gestão',
        descricao: 'Gestor, RH e Administrador',
        icone: Icons.lock_outline,
        destaque: LfCores.aviso,
        filho: Column(children: [
          LfLinhaDado(icone: Icons.tag, rotulo: 'Matrícula', valor: p.matricula, copiar: p.matricula),
          const LfRegra(),
          LfLinhaDado(icone: Icons.event_outlined, rotulo: 'Admissão', valor: Fmt.data(p.ingresso)),
          const LfRegra(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: LfCores.primaria50,
                  borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                ),
                child: const Icon(Icons.fingerprint, size: 18, color: LfCores.primaria),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Ponto agora', style: LfTexto.legenda),
                  const SizedBox(height: 3),
                  LfStatus(rotulo: p.situacao.rotulo, tom: p.situacao.tom),
                ]),
              ),
              LfBotao.fantasma(
                rotulo: 'Ver espelho',
                pequeno: true,
                icone: Icons.arrow_forward,
                iconeDireita: true,
                aoTocar: () => context.go(Modulo.espelho.caminho),
              ),
            ]),
          ),
        ]),
      );
}

class _Equipe extends StatelessWidget {
  const _Equipe({required this.equipe, required this.gestao});
  final List<Pessoa> equipe;
  final bool gestao;

  @override
  Widget build(BuildContext context) => LfCartao(
        titulo: 'Equipe',
        descricao: '${equipe.length} ${equipe.length == 1 ? 'pessoa' : 'pessoas'} respondem a ela',
        icone: Icons.groups_outlined,
        filho: Column(children: [
          for (final (i, x) in equipe.indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            InkWell(
              onTap: () => context.go('/diretorio/${x.id}'),
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                  border: Border.all(color: LfCores.regra),
                ),
                child: Row(children: [
                  LfAvatar(id: x.id, nome: x.nome, tamanho: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(x.nome, style: LfTexto.forte),
                      Text('${x.cargo} · ramal ${x.ramal}', style: LfTexto.rotulo, overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                  if (gestao) LfStatus(rotulo: x.situacao.rotulo, tom: x.situacao.tom),
                ]),
              ),
            ),
          ],
        ]),
      );
}

/// V10 · "Minha privacidade" na própria Ficha: esconder aniversário e celular.
class MinhaPrivacidade extends StatelessWidget {
  const MinhaPrivacidade({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final pv = s.privacidadeDe(s.eu.id);
    Widget linha(String titulo, String texto, bool valor, Key chave, ValueChanged<bool> aoMudar) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: LfTexto.forte),
                Text(texto, style: LfTexto.rotulo),
              ]),
            ),
            Switch(key: chave, value: valor, onChanged: aoMudar),
          ]),
        );
    return LfCartao(
      titulo: 'Minha privacidade',
      descricao: 'Você escolhe o que aparece na sua Ficha',
      icone: Icons.lock_outline,
      filho: Column(children: [
        linha('Esconder meu aniversário', 'Você não aparece em Aniversariantes nem recebe o parabéns automático.', pv.escondeAniversario,
            const Key('privacidade-aniversario'), (v) {
          s.alterarPrivacidade(s.eu.id, pv.copiaCom(escondeAniversario: v));
          lfAviso(context, 'Privacidade salva');
        }),
        const LfRegra(),
        linha('Esconder meu celular', 'Só você, o RH e o seu gestor veem o número.', pv.escondeCelular, const Key('privacidade-celular'), (v) {
          s.alterarPrivacidade(s.eu.id, pv.copiaCom(escondeCelular: v));
          lfAviso(context, 'Privacidade salva');
        }),
      ]),
    );
  }
}
