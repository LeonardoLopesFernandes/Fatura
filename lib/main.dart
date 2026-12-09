import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'data/fatura_view_model.dart';
import 'ui/navegacao/app.dart';
import 'ui/temas.dart';
import 'util/formatadores.dart';
import 'util/notificacoes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final vm = FaturaViewModel();
  await vm.carregar();
  final tema = TemaProvider();
  await tema.carregar();
  await inicializarNotificacoes();
  if (vm.lembretesAtivos) {
    await agendarLembretes(true);
    final proximos = vm.vencimentosProximos();
    if (proximos.isNotEmpty) {
      await notificarVencimentos([
        for (final b in proximos)
          '${b.nome} vence dia ${b.diaVencimento}: ${formatarMoeda(vm.faturaDoBancoNoMes(b.id, vm.mesSelecionado))}',
      ]);
    }
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: vm),
        ChangeNotifierProvider.value(value: tema),
      ],
      child: Consumer<TemaProvider>(
        builder: (_, temaProv, _) {
          final cores = temaProv.cores;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: temaPara(cores),
            home: Consumer<TemaProvider>(
              builder: (_, _, _) => const AppNavegacao(),
            ),
          );
        },
      ),
    ),
  );
}
