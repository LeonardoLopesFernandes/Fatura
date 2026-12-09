import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EsquemaCores {
  final Color gradienteA;
  final Color gradienteB;
  final Color gradienteC;
  final Color superficie;
  final Color superficieElevada;
  final Color texto;
  final Color textoSuave;
  final Color textoMedio;
  final Color textoFraco;
  final Color primaria;
  final Color azulClaro;
  final Color textoSobreCor;
  final Color sucesso;
  final Color perigo;
  final Color perigoClaro;
  final Color tituloSecao;
  final Color navBar;
  final Color statusBar;
  final Color cinza;
  final bool claro;

  const EsquemaCores({
    required this.gradienteA,
    required this.gradienteB,
    required this.gradienteC,
    required this.superficie,
    required this.superficieElevada,
    required this.texto,
    required this.textoSuave,
    required this.textoMedio,
    required this.textoFraco,
    required this.primaria,
    required this.azulClaro,
    required this.textoSobreCor,
    required this.sucesso,
    required this.perigo,
    required this.perigoClaro,
    required this.tituloSecao,
    required this.navBar,
    required this.statusBar,
    required this.cinza,
    required this.claro,
  });
}

const EsquemaCores esquemaEscuro = EsquemaCores(
  gradienteA: Color(0xFF0A1128),
  gradienteB: Color(0xFF0F1E3A),
  gradienteC: Color(0xFF1C305C),
  superficie: Color(0xFF15244D),
  superficieElevada: Color(0xFF1D2F5E),
  texto: Color(0xFFFFFFFF),
  textoSuave: Color(0x8CFFFFFF),
  textoMedio: Color(0xB3FFFFFF),
  textoFraco: Color(0x61FFFFFF),
  primaria: Color(0xFF2563EB),
  azulClaro: Color(0xFF60A5FA),
  textoSobreCor: Color(0xFF0B1226),
  sucesso: Color(0xFF059669),
  perigo: Color(0xFFC62828),
  perigoClaro: Color(0xFFFF8A8A),
  tituloSecao: Color(0xFFA0B2D8),
  navBar: Color(0xFF0B1633),
  statusBar: Color(0xFF0B1129),
  cinza: Color(0xFF9AA4B2),
  claro: false,
);

const EsquemaCores esquemaClaro = EsquemaCores(
  gradienteA: Color(0xFFF1F5F9),
  gradienteB: Color(0xFFE2E8F0),
  gradienteC: Color(0xFFCBD5E1),
  superficie: Color(0xFFFFFFFF),
  superficieElevada: Color(0xFFF1F5F9),
  texto: Color(0xFF0B1226),
  textoSuave: Color(0x990B1226),
  textoMedio: Color(0xB30B1226),
  textoFraco: Color(0x610B1226),
  primaria: Color(0xFF2563EB),
  azulClaro: Color(0xFF1D6FF2),
  textoSobreCor: Color(0xFF0B1226),
  sucesso: Color(0xFF059669),
  perigo: Color(0xFFC62828),
  perigoClaro: Color(0xFFDC2626),
  tituloSecao: Color(0xFF47608F),
  navBar: Color(0xFFFFFFFF),
  statusBar: Color(0xFFFFFFFF),
  cinza: Color(0xFF64748B),
  claro: true,
);

const EsquemaCores esquemaAmoled = EsquemaCores(
  gradienteA: Color(0xFF000000),
  gradienteB: Color(0xFF000000),
  gradienteC: Color(0xFF000000),
  superficie: Color(0xFF0A0A0A),
  superficieElevada: Color(0xFF161616),
  texto: Color(0xFFFFFFFF),
  textoSuave: Color(0x8CFFFFFF),
  textoMedio: Color(0xB3FFFFFF),
  textoFraco: Color(0x61FFFFFF),
  primaria: Color(0xFF2563EA),
  azulClaro: Color(0xFFA8D3FF),
  textoSobreCor: Color(0xFF0B1226),
  sucesso: Color(0xFF059669),
  perigo: Color(0xFFFF5252),
  perigoClaro: Color(0xFFFF8A8A),
  tituloSecao: Color(0xFF8FB8F0),
  navBar: Color(0xFF000000),
  statusBar: Color(0xFF000000),
  cinza: Color(0xFF9AA4B2),
  claro: false,
);

const Map<String, EsquemaCores> esquemas = {
  'escuro': esquemaEscuro,
  'claro': esquemaClaro,
  'amoled': esquemaAmoled,
};

const Map<String, String> rotulosTemas = {
  'escuro': 'Escuro',
  'claro': 'Claro',
  'amoled': 'Amoled',
};

class TemaProvider extends ChangeNotifier {
  static const _chave = 'tema_app';
  String _nome = 'escuro';

  String get nome => _nome;
  EsquemaCores get cores => esquemas[_nome] ?? esquemaEscuro;
  bool get claro => cores.claro;

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    _nome = prefs.getString(_chave) ?? 'escuro';
    if (!esquemas.containsKey(_nome)) _nome = 'escuro';
    EsquemaAtual.valor = cores;
    aplicarSistema();
  }

  Future<void> definir(String nome) async {
    if (!esquemas.containsKey(nome) || nome == _nome) return;
    _nome = nome;
    EsquemaAtual.valor = cores;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chave, nome);
    aplicarSistema();
    notifyListeners();
  }

  void aplicarSistema() {
    final escuro = !cores.claro;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: cores.statusBar,
        statusBarIconBrightness: escuro ? Brightness.light : Brightness.dark,
        statusBarBrightness: escuro ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: cores.statusBar,
        systemNavigationBarIconBrightness: escuro
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }
}

class EsquemaAtual {
  static EsquemaCores valor = esquemaEscuro;
}

extension TemaContext on BuildContext {
  EsquemaCores get cores =>
      Provider.of<TemaProvider>(this, listen: false).cores;
}

ThemeData temaPara(EsquemaCores c) {
  final brilho = c.claro ? Brightness.light : Brightness.dark;
  final base = ThemeData(brightness: brilho, useMaterial3: true);
  final esquema =
      (c.claro ? const ColorScheme.light() : const ColorScheme.dark()).copyWith(
        primary: c.primaria,
        onPrimary: c.textoSobreCor,
        secondary: c.azulClaro,
        onSecondary: c.textoSobreCor,
        surface: c.superficie,
        onSurface: c.texto,
        error: c.perigo,
        onError: Colors.white,
      );
  final tipografia = base.textTheme
      .apply(bodyColor: c.texto, displayColor: c.texto)
      .copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(
          color: c.texto,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          color: c.texto,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: base.textTheme.titleSmall?.copyWith(
          color: c.texto,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          color: c.texto,
          height: 1.35,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          color: c.texto,
          height: 1.35,
        ),
        labelLarge: base.textTheme.labelLarge?.copyWith(
          color: c.texto,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      );
  return base.copyWith(
    colorScheme: esquema,
    primaryColor: c.primaria,
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: tipografia,
    iconTheme: IconThemeData(color: c.texto),
    dividerColor: c.texto.withValues(alpha: 0.08),
    splashColor: c.primaria.withValues(alpha: 0.08),
    highlightColor: c.primaria.withValues(alpha: 0.05),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: tipografia.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: c.texto,
      ),
      iconTheme: IconThemeData(color: c.texto),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.superficieElevada,
      contentTextStyle: tipografia.bodyMedium?.copyWith(color: c.texto),
      actionTextColor: c.azulClaro,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      elevation: 6,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.superficie,
      modalBackgroundColor: c.superficie,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: c.texto.withValues(alpha: 0.08),
      thickness: 1,
      space: 1,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.primaria,
        foregroundColor: c.textoSobreCor,
        textStyle: tipografia.labelLarge,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primaria,
        foregroundColor: c.textoSobreCor,
        textStyle: tipografia.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.azulClaro,
        textStyle: tipografia.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.azulClaro,
        textStyle: tipografia.labelLarge,
        side: BorderSide(color: c.texto.withValues(alpha: 0.18)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.navBar,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.primaria.withValues(alpha: 0.25),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (estados) => tipografia.labelMedium?.copyWith(
          color: estados.contains(WidgetState.selected)
              ? c.texto
              : c.textoSuave,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );
}
