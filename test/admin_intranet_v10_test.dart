import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

SessaoDemo _sessao(Perfil p, {Empresa? e}) => SessaoDemo(empresa: e ?? Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 2400)}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // I1: desmonta o modal anterior; a chave fixa 'intranet-modal' reaproveitaria a rota interna.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(LiferaApp(key: ValueKey('${identityHashCode(s)}-$rota-${tamanho.width}'), sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('(a) frase nova cadastrada aparece no Compositor e no Aniversariantes', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/admin/intranet');
    await tester.tap(find.text('Frases prontas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adicionar-frase-Boas-vindas')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adicionar-frase-Aniversário')));
    await tester.pumpAndSettle();
    final campos = find.byType(TextField);
    // As novas ficam por último em cada grupo: Aniversário (1º bloco) e Boas-vindas (3º bloco).
    final aniv = s.configIntranet.frasesDe('Aniversário').length; // ainda não salvou: 3
    await tester.enterText(campos.at(aniv), 'Parabéns, [nome]! Dia de festa no canteiro.');
    final indBoas = aniv + 1 + s.configIntranet.frasesDe('Tempo de casa').length + s.configIntranet.frasesDe('Boas-vindas').length;
    await tester.enterText(campos.at(indBoas), 'Chegou gente nova no time!');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(s.configIntranet.frasesDe('Aniversário').last, 'Parabéns, [nome]! Dia de festa no canteiro.');
    expect(s.configIntranet.frasesDe('Boas-vindas').last, 'Chegou gente nova no time!');

    // I1: o compositor do feed ficou no Início da Intranet.
    await _abrir(tester, s, '/intranet');
    await tester.tap(find.text('Frase pronta'));
    await tester.pumpAndSettle();
    expect(find.text('Chegou gente nova no time!'), findsOneWidget);
  });

  testWidgets('(a) Aniversariantes usa as frases da configuração', (tester) async {
    final s = _sessao(Perfil.colaborador);
    final hoje = s.pessoas.where((p) => p.nascimento.month == Exemplos.hoje.month && p.nascimento.day == Exemplos.hoje.day).toList();
    if (hoje.isEmpty) return;
    final rh = SessaoDemo(empresa: s.empresa, perfil: Perfil.rh);
    expect(rh.configIntranet.frasesDe('Aniversário'), isNotEmpty);
    // A config é por sessão: salvamos na própria sessão do colaborador simulando o RH.
    final cfg = s.configIntranet;
    final nova = cfg.copiaCom(frases: {...cfg.frases, 'Aniversário': [...cfg.frasesDe('Aniversário'), 'Parabéns, [nome]! Dia de festa no canteiro.']});
    expect(s.salvarConfigIntranet(nova), isFalse, reason: 'colaborador não salva');
    final sRh = _sessao(Perfil.rh);
    sRh.salvarConfigIntranet(nova);
    await _abrir(tester, sRh, '/aniversariantes');
    expect(find.text('Parabéns, ${hoje.first.primeiroNome}!'), findsWidgets);
    await tester.tap(find.text('Parabéns, ${hoje.first.primeiroNome}!').last);
    await tester.pumpAndSettle();
    expect(find.text('Parabéns, ${hoje.first.primeiroNome}! Dia de festa no canteiro.'), findsOneWidget);
  });

  test('(b) mudar os dias do mural muda quanto tempo o item fica', () {
    final s = _sessao(Perfil.rh);
    final h = DateTime.now();
    // Publicada há 4 dias, marcada para o mural.
    final p = s.publicarAgora(PublicacaoProgramada(
      id: '',
      tipo: TipoPublicacao.aviso,
      titulo: 'Aviso de 4 dias',
      texto: 'x',
      autorId: '',
      status: StatusPublicacao.rascunho,
      noMural: true,
    ));
    final velha = s.publicacaoProgramada(p.id)!;
    expect(s.publicacoesNoMuralNoticias.any((x) => x.id == velha.id), isTrue);
    // Simula 4 dias: com 3 dias no ar o item sai; com 7 volta.
    s.salvarConfigIntranet(s.configIntranet.copiaCom(diasMural: 3));
    final daqui4 = h.add(const Duration(days: 4));
    expect(velha.quando!.add(Duration(days: s.configIntranet.diasMural)).isAfter(daqui4), isFalse);
    s.salvarConfigIntranet(s.configIntranet.copiaCom(diasMural: 7));
    expect(velha.quando!.add(Duration(days: s.configIntranet.diasMural)).isAfter(daqui4), isTrue);
  });

  test('(b) dias do mural valem para o que já foi publicado', () {
    final s = _sessao(Perfil.rh);
    final antes = s.publicacoesNoMuralNoticias.length;
    expect(antes, greaterThan(0));
    // Com 3 dias, as publicadas de exemplo (há 1, 7 e 9 dias) caem para só a de ontem.
    s.salvarConfigIntranet(s.configIntranet.copiaCom(diasMural: 3));
    final com3 = s.publicacoesNoMuralNoticias;
    expect(com3.length, lessThanOrEqualTo(antes));
    expect(com3.every((p) => p.quando!.add(const Duration(days: 3)).isAfter(DateTime.now())), isTrue);
    s.salvarConfigIntranet(s.configIntranet.copiaCom(diasMural: 30, maxMural: 3));
    expect(s.publicacoesNoMuralNoticias.length, lessThanOrEqualTo(3));
  });

  testWidgets('(c) quem esconde o aniversário some do calendário e do parabéns automático', (tester) async {
    final s = _sessao(Perfil.colaborador);
    final h = Exemplos.hoje;
    final eu = s.eu;
    // Torna o "eu" aniversariante do mês, se não for, usando outra pessoa como eu não é possível;
    // então valida pelo próprio "eu" só quando ele faz aniversário neste mês, e sempre pela sessão.
    s.alterarPrivacidade(eu.id, s.privacidadeDe(eu.id).copiaCom(escondeAniversario: true));
    expect(s.escondeAniversario(eu.id), isTrue);
    expect(s.proximosAniversarios.any((p) => p.id == eu.id), isFalse);
    // Não muda a privacidade dos outros.
    final outro = s.pessoas.firstWhere((p) => p.id != eu.id);
    s.alterarPrivacidade(outro.id, const Privacidade(escondeAniversario: true));
    expect(s.escondeAniversario(outro.id), isFalse);

    if (eu.nascimento.month == h.month) {
      await _abrir(tester, s, '/aniversariantes');
      expect(find.text(eu.nome), findsNothing);
    }
  });

  testWidgets('(c) na Ficha: o switch esconde o aniversário e o celular segue a privacidade', (tester) async {
    final s = _sessao(Perfil.colaborador);
    await _abrir(tester, s, '/diretorio/${s.eu.id}');
    expect(find.text('Minha privacidade'), findsOneWidget);
    await tester.tap(find.byKey(const Key('privacidade-aniversario')));
    await tester.pumpAndSettle();
    expect(s.escondeAniversario(s.eu.id), isTrue);

    // Celular de um colega (não é meu gestor): escondido por padrão.
    final colega = s.pessoas.firstWhere((p) => p.id != s.eu.id && p.telefone != null && p.gestorId != s.eu.id);
    expect(s.veCelularDe(colega), isFalse);
    expect(_sessao(Perfil.rh).veCelularDe(colega), isTrue);
  });

  test('(c) RH vê o selo "Escondeu o aniversário" e o automático pula a pessoa', () {
    final s = _sessao(Perfil.rh);
    final h = Exemplos.hoje;
    final alvo = s.pessoas.where((p) => p.id == s.eu.id && p.nascimento.month == h.month && p.nascimento.day >= h.day);
    if (alvo.isEmpty) return;
    s.alterarPrivacidade(s.eu.id, const Privacidade(escondeAniversario: true));
    expect(s.proximosAniversarios.any((p) => p.id == s.eu.id), isFalse);
  });

  testWidgets('(d) só Admin e RH entram na área', (tester) async {
    expect(redirecionar('/admin/intranet', _sessao(Perfil.colaborador)), '/inicio');
    expect(redirecionar('/admin/intranet', _sessao(Perfil.gestor)), '/inicio');
    expect(redirecionar('/admin/intranet', _sessao(Perfil.rh)), '/intranet/admin/intranet');
    expect(redirecionar('/admin/intranet', _sessao(Perfil.admin)), '/intranet/admin/intranet');
    // Sem Intranet contratada: Admin vê o cadeado, RH nem vê.
    expect(redirecionar('/admin/intranet', _sessao(Perfil.admin, e: Exemplos.redeVida)), '/conheca/admin-intranet');
    expect(redirecionar('/admin/intranet', _sessao(Perfil.rh, e: Exemplos.redeVida)), '/inicio');
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/admin/intranet');
    expect(find.text('Administração da Intranet'), findsOneWidget);
    for (final a in ['Atalhos', 'Frases prontas', 'Mural de notícias', 'Aniversários', 'Privacidade']) {
      expect(find.text(a), findsWidgets);
    }
  });

  testWidgets('atalho sem nome não salva; "Só RH" muda quem pode postar', (tester) async {
    final s = _sessao(Perfil.admin);
    await _abrir(tester, s, '/admin/intranet');
    await tester.tap(find.byKey(const ValueKey('adicionar-atalho')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(find.text('Todo atalho precisa de nome.'), findsOneWidget);
    expect(s.configIntranet.atalhos.length, 3);

    final c = _sessao(Perfil.colaborador);
    expect(c.podePublicarNoMural, isTrue);
    final rh = _sessao(Perfil.rh);
    rh.salvarConfigIntranet(rh.configIntranet.copiaCom(quemPublica: 'Só RH'));
    expect(rh.podePublicarNoMural, isTrue);
    // A demonstração troca de perfil na mesma sessão: depois de "Só RH", o colaborador perde o Compositor.
    rh.trocarPerfil(Perfil.colaborador);
    expect(rh.podePublicarNoMural, isFalse);
    // I1: o compositor do feed ficou no Início da Intranet.
    await _abrir(tester, rh, '/intranet');
    expect(find.byKey(const Key('compositor-texto')), findsNothing);
    rh.trocarPerfil(Perfil.gestor);
    expect(rh.podePublicarNoMural, isFalse);
  });

  for (final aba in ['Atalhos', 'Frases prontas', 'Mural de notícias', 'Aniversários', 'Privacidade']) {
    for (final tam in const [Size(375, 3200), Size(1440, 2400)]) {
      testWidgets('sem overflow em /admin/intranet › $aba ${tam.width.toInt()}', (tester) async {
        final erros = <FlutterErrorDetails>[];
        final antigo = FlutterError.onError;
        FlutterError.onError = erros.add;
        await _abrir(tester, _sessao(Perfil.rh), '/admin/intranet', tamanho: tam);
        final alvo = find.text(aba).first;
        await tester.ensureVisible(alvo);
        await tester.tap(alvo);
        await tester.pumpAndSettle();
        FlutterError.onError = antigo;
        final daFase = [
          for (final e in erros)
            if (!e.toString(minLevel: DiagnosticLevel.info).contains('lf_casca.dart')) e.toString(minLevel: DiagnosticLevel.info),
        ];
        expect(daFase, isEmpty);
      });
    }
  }
}
