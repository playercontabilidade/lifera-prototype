import 'package:flutter/widgets.dart';

/// Cores do Lifera. Valores de `tema-ponto-agil.css` (protótipo novo do Ponto Ágil).
/// Verde (`secundaria`) só em detalhes: item ativo, destaque, estados positivos.
abstract final class LfCores {
  static const primaria = Color(0xFF28519C);
  static const primariaForte = Color(0xFF1E3F7A);
  static const primaria2 = Color(0xFF4A72C2);
  static const primaria50 = Color(0xFFEAF0FA);
  static const primaria100 = Color(0xFFD3E0F5);

  /// Halo do campo com foco (`primaria2` com 15%), o `--foco` do tema do Ponto Ágil. Desde a C8.
  static const foco = Color(0x264A72C2);

  static const secundaria = Color(0xFF1F9D55);
  static const secundariaTexto = Color(0xFF15803D);
  static const secundaria50 = Color(0xFFE8F5EC);
  static const secundaria200 = Color(0xFFBFE3CB);
  static const secundariaEscura = Color(0xFF178A4A);

  // Humorômetro v2 (F8).
  static const humorBomFundo = Color(0xFFE6F4EC);
  static const humorNeutroFundo = Color(0xFFFBF1E0);
  static const humorRuimFundo = Color(0xFFF8E7EA);
  static const calorMedio = Color(0xFF7CC59A);
  static const calorBaixo = Color(0xFFF3D9A4);
  static const calorRuim = Color(0xFFEFB3BC);
  static const motivoRuim = Color(0xFFF1C9CF);

  static const moldura = Color(0xFF0D2350);
  static const moldura2 = Color(0xFF1A3A73);
  static const molduraTexto = Color(0xD9FFFFFF);
  static const molduraTextoFraco = Color(0x8CFFFFFF);
  static const itemAtivo = Color(0xFF4ADE80);

  static const texto = Color(0xFF0D2350);
  static const texto2 = Color(0xFF56657B);
  static const textoFraco = Color(0xFF6B7C93);

  static const fundo = Color(0xFFF5F7F8);
  static const superficie = Color(0xFFFFFFFF);
  static const superficie2 = Color(0xFFF5F8FC);
  static const borda = Color(0xFFD4DCE8);
  static const bordaForte = Color(0xFFB9C4D4);
  static const regra = Color(0xFFEDF0F4);

  static const ok = Color(0xFF2F9E6B);
  static const okTexto = Color(0xFF1A6B45);
  static const aviso = Color(0xFFC47F16);
  static const avisoTexto = Color(0xFF9A5F0C);
  static const erro = Color(0xFFB33A4A);
  static const erroTexto = Color(0xFF9A2F3C);
  static const neutro = Color(0xFF475569);

  static const nota = Color(0xFFFFF8E1);
  static const notaBorda = Color(0xFFF2D27A);

  static const sombra = Color(0x240D2350);
  static const barreira = Color(0x660D2350);
  static const barreiraLeve = Color(0x330D2350);

  // Sobre capa colorida (intranet v3).
  static const sobreCapaIcone = Color(0x1FFFFFFF);
  static const sobreCapaFaixa = Color(0x24FFFFFF);
  static const sobreCapaEtiqueta = Color(0x2EFFFFFF);
  static const sobreCapaPontoInativo = Color(0x80FFFFFF);
  static const sobreCapaTexto = Color(0xE6FFFFFF);
  static const sobreCapaTexto2 = Color(0xF2FFFFFF);
}

/// Medidas do Lifera (cantos, alturas, espaços).
abstract final class LfMedidas {
  static const cantoCaixa = 6.0;
  static const cantoEtiqueta = 4.0;
  static const cantoKpi = 8.0;
  static const cantoModal = 8.0;

  static const botao = 36.0;
  static const botaoPequeno = 32.0;
  static const campo = 40.0;
  static const itemMenu = 36.0;

  static const e4 = 4.0;
  static const e8 = 8.0;
  static const e12 = 12.0;
  static const e14 = 14.0;
  static const e16 = 16.0;
  static const e20 = 20.0;
  static const e24 = 24.0;
  static const e32 = 32.0;

  static const topoDesktop = 60.0;
  static const topoCompacto = 56.0;
  static const menuLargura = 228.0;
  static const menuRecolhido = 64.0;
  static const barraInferior = 64.0;

  /// Largura de texto corrido (corpo do comunicado). A página em si não tem teto.
  static const leitura = 680.0;

  /// Em tela larga o painel lateral cresce este tanto, até [painelTeto].
  static const painelExtra = 60.0;
  static const painelTeto = 440.0;

  @Deprecated('C6: a página usa a largura toda. Não use.')
  static const conteudoMax = 1280.0;

  static const pontoCelular = 768.0;
  static const pontoDesktop = 1024.0;
  static const pontoLargo = 1600.0;
}

/// Tamanhos de texto (fonte DM Sans no tema).
abstract final class LfTexto {
  static const tituloTela = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: LfCores.texto, height: 1.25);
  static const tituloCartao = TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: LfCores.texto, height: 1.3);
  static const corpo = TextStyle(fontSize: 14, color: LfCores.texto, height: 1.45);
  static const corpo2 = TextStyle(fontSize: 13, color: LfCores.texto2, height: 1.45);
  static const rotulo = TextStyle(fontSize: 12, color: LfCores.texto2, height: 1.35);
  static const legenda = TextStyle(fontSize: 11, color: LfCores.texto2, height: 1.3);
  static const kpi = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: LfCores.texto, height: 1.15);
  static const forte = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: LfCores.texto, height: 1.4);
}
