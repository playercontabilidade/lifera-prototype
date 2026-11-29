import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'lf_tokens.dart';

ThemeData lfTema() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LfCores.primaria,
      primary: LfCores.primaria,
      secondary: LfCores.secundaria,
      surface: LfCores.superficie,
      error: LfCores.erro,
    ),
    scaffoldBackgroundColor: LfCores.fundo,
    dividerColor: LfCores.regra,
    splashFactory: NoSplash.splashFactory,
  );
  return base.copyWith(
    textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
      bodyColor: LfCores.texto,
      displayColor: LfCores.texto,
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 400),
      decoration: BoxDecoration(
        color: LfCores.moldura,
        borderRadius: BorderRadius.all(Radius.circular(LfMedidas.cantoEtiqueta)),
      ),
      textStyle: TextStyle(color: Colors.white, fontSize: 12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: LfCores.superficie,
      hintStyle: LfTexto.corpo2.copyWith(color: LfCores.textoFraco),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: _borda(LfCores.borda),
      enabledBorder: _borda(LfCores.borda),
      focusedBorder: _borda(LfCores.primaria2, 1.5),
      errorBorder: _borda(LfCores.erro),
      focusedErrorBorder: _borda(LfCores.erro, 1.5),
      errorStyle: const TextStyle(fontSize: 12, color: LfCores.erroTexto),
    ),
    scrollbarTheme: const ScrollbarThemeData(thickness: WidgetStatePropertyAll(6)),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? LfCores.primaria : LfCores.bordaForte),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbIcon: const WidgetStatePropertyAll(null),
    ),
  );
}

OutlineInputBorder _borda(Color cor, [double largura = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
      borderSide: BorderSide(color: cor, width: largura),
    );
