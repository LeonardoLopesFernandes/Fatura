import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/fatura_view_model.dart';
import '../../ui/tema.dart';
import '../../ui/temas.dart';
import '../../ui/telas/resumo_tela.dart';
import '../../ui/telas/devedores_tela.dart';
import '../../ui/telas/comprador_detalhe_tela.dart';
import '../../ui/telas/bancos_tela.dart';
import '../../ui/telas/nova_compra_tela.dart';
import '../../ui/telas/fatura_banco_tela.dart';
import '../../ui/telas/banco_formulario_tela.dart';
import '../../ui/telas/configuracoes_tela.dart';
import '../../ui/telas/estatisticas_tela.dart';

Route<dynamic> _rotaAnimada(RouteSettings settings, WidgetBuilder builder) {
  return PageRouteBuilder(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curva = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final deslocamento = Tween<Offset>(
        begin: const Offset(0, 0.02),
        end: Offset.zero,
      ).animate(curva);
      return FadeTransition(
        opacity: curva,
        child: SlideTransition(position: deslocamento, child: child),
      );
    },
  );
}

class AppNavegacao extends StatefulWidget {
  const AppNavegacao({super.key});

  @override
  State<AppNavegacao> createState() => _AppNavegacaoState();
}

class _AppNavegacaoState extends State<AppNavegacao> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final List<String> _abas = ['resumo', 'devedores', 'bancos'];
  String _rotaAtual = 'resumo';
  int _indice = 0;

  bool _ehAba(String rota) => _abas.contains(rota);

  String get _tituloAba {
    switch (_indice) {
      case 0:
        return 'Resumo';
      case 1:
        return 'Devedores';
      case 2:
        return 'Bancos';
      default:
        return 'Fatura';
    }
  }

  void _push(String rota, {Object? arguments}) {
    _navigatorKey.currentState!.pushNamed(rota, arguments: arguments);
  }

  void _irParaAba(int i) {
    if (i != _indice) HapticFeedback.selectionClick();
    setState(() => _indice = i);
    _navigatorKey.currentState!.pushNamedAndRemoveUntil(
      _abas[i],
      (route) => false,
    );
  }

  void _onMudancaRota(Route<dynamic> route) {
    final nome = route.settings.name;
    if (nome != null) {
      setState(() {
        _rotaAtual = nome;
        final idx = _abas.indexOf(nome);
        if (idx >= 0) _indice = idx;
      });
    }
  }

  Future<void> _aoTentarVoltar(bool didPop, Object? result) async {
    if (didPop) return;
    final nav = _navigatorKey.currentState!;
    if (nav.canPop()) {
      nav.pop();
      return;
    }
    if (_ehAba(_rotaAtual)) {
      final sair = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: context.cores.superficie,
          title: Text(
            'Sair do Faturas?',
            style: TextStyle(color: context.cores.texto),
          ),
          content: Text(
            'Deseja sair do aplicativo',
            style: TextStyle(color: context.cores.textoSuave),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.cores.perigo,
                foregroundColor: context.cores.texto,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('NÃO', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.cores.sucesso,
                foregroundColor: context.cores.texto,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('SIM', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      if (sair == true) {
        SystemNavigator.pop();
      }
    }
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final vm = Provider.of<FaturaViewModel>(context, listen: false);
    switch (settings.name) {
      case 'resumo':
        return _rotaAnimada(
          settings,
          (_) => ResumoScreen(
            onAdicionarCompra: (nome) => _push('novaCompra', arguments: nome),
            onDetalharComprador: (id) => _push('detalhe', arguments: id),
            onEditarFaturaBanco: (id) => _push('faturaBanco', arguments: id),
            onEditarBanco: (id) => _push('editarBanco', arguments: id),
          ),
        );
      case 'devedores':
        return _rotaAnimada(
          settings,
          (_) => SafeArea(
            top: true,
            bottom: false,
            child: DevedoresScreen(
              onAdicionarCompra: (nome) => _push('novaCompra', arguments: nome),
              onDetalharComprador: (id) => _push('detalhe', arguments: id),
              onConfiguracoes: () => _push('configuracoes'),
            ),
          ),
        );
      case 'bancos':
        return _rotaAnimada(
          settings,
          (_) => SafeArea(
            top: true,
            bottom: false,
            child: BancosScreen(
              onNovoBanco: () => _push('novoBanco'),
              onEditarBanco: (id) => _push('editarBanco', arguments: id),
              onConfiguracoes: () => _push('configuracoes'),
            ),
          ),
        );
      case 'detalhe':
        return _rotaAnimada(
          settings,
          (_) => CompradorDetalheScreen(
            compradorId: settings.arguments as String,
            onAdicionarCompra: (nome) => _push('novaCompra', arguments: nome),
            onVoltar: () => _navigatorKey.currentState!.pop(),
          ),
        );
      case 'novaCompra':
        return _rotaAnimada(
          settings,
          (_) => NovaCompraScreen(
            nomePadrao: settings.arguments as String?,
            onNovoBanco: () => _push('novoBanco'),
            onVoltar: () => _navigatorKey.currentState!.pop(),
          ),
        );
      case 'faturaBanco':
        return _rotaAnimada(
          settings,
          (_) => FaturaBancoScreen(
            bancoId: settings.arguments as String,
            mes: vm.mesSelecionado,
            onVoltar: () => _navigatorKey.currentState!.pop(),
          ),
        );
      case 'novoBanco':
        return _rotaAnimada(
          settings,
          (_) => NovoBancoScreen(
            onVoltar: () => _navigatorKey.currentState!.pop(),
          ),
        );
      case 'editarBanco':
        return _rotaAnimada(
          settings,
          (_) => EditarBancoScreen(
            bancoId: settings.arguments as String,
            onVoltar: () => _navigatorKey.currentState!.pop(),
          ),
        );
      case 'configuracoes':
        return _rotaAnimada(settings, (_) => const ConfiguracoesScreen());
      case 'estatisticas':
        return _rotaAnimada(
          settings,
          (_) => EstatisticasScreen(
            onVoltar: () => _navigatorKey.currentState!.pop(),
          ),
        );
      default:
        return _rotaAnimada(
          settings,
          (_) => ResumoScreen(
            onAdicionarCompra: (nome) => _push('novaCompra', arguments: nome),
            onDetalharComprador: (id) => _push('detalhe', arguments: id),
            onEditarFaturaBanco: (id) => _push('faturaBanco', arguments: id),
            onEditarBanco: (id) => _push('editarBanco', arguments: id),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _aoTentarVoltar,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _rotaAtual == 'resumo'
            ? AppBar(
                backgroundColor: context.cores.gradienteA,
                elevation: 0,
                scrolledUnderElevation: 0,
                centerTitle: true,
                title: Text(
                  _tituloAba,
                  style: TextStyle(
                    color: context.cores.texto,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () => _push('estatisticas'),
                    icon: const _IconeEstatistica(),
                  ),
                  IconButton(
                    onPressed: () => _push('configuracoes'),
                    icon: Icon(Icons.settings, color: context.cores.primaria),
                  ),
                ],
              )
            : null,
        body: AppBackground(
          child: Navigator(
            key: _navigatorKey,
            initialRoute: 'resumo',
            observers: [_Observer(_onMudancaRota)],
            onGenerateRoute: _onGenerateRoute,
          ),
        ),
        bottomNavigationBar: _ehAba(_rotaAtual)
            ? NavigationBarTheme(
                data: NavigationBarThemeData(
                  labelTextStyle: WidgetStateProperty.resolveWith(
                    (states) => TextStyle(
                      color: states.contains(WidgetState.selected)
                          ? context.cores.texto
                          : context.cores.textoSuave,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                child: NavigationBar(
                  backgroundColor: context.cores.navBar,
                  indicatorColor: context.cores.primaria.withValues(
                    alpha: 0.25,
                  ),
                  selectedIndex: _indice,
                  onDestinationSelected: _irParaAba,
                  destinations: [
                    NavigationDestination(
                      icon: Icon(
                        Icons.dashboard_outlined,
                        color: context.cores.textoSuave,
                      ),
                      selectedIcon: Icon(
                        Icons.dashboard,
                        color: context.cores.texto,
                      ),
                      label: 'Resumo',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.people_outlined,
                        color: context.cores.textoSuave,
                      ),
                      selectedIcon: Icon(
                        Icons.people,
                        color: context.cores.texto,
                      ),
                      label: 'Devedores',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.account_balance_outlined,
                        color: context.cores.textoSuave,
                      ),
                      selectedIcon: Icon(
                        Icons.account_balance,
                        color: context.cores.texto,
                      ),
                      label: 'Bancos',
                    ),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}

class _IconeEstatistica extends StatelessWidget {
  const _IconeEstatistica();

  @override
  Widget build(BuildContext context) {
    Widget barra(double altura, Color cor) {
      return Container(
        width: 5,
        height: altura,
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(2.5),
        ),
      );
    }

    return SizedBox(
      width: 24,
      height: 24,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          barra(10, const Color(0xFF2563EB)),
          const SizedBox(width: 3),
          barra(17, const Color(0xFFFACC15)),
          const SizedBox(width: 3),
          barra(22, const Color(0xFFEF4444)),
        ],
      ),
    );
  }
}

class _Observer extends NavigatorObserver {
  final void Function(Route<dynamic>) onMudanca;
  _Observer(this.onMudanca);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previous) =>
      onMudanca(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) onMudanca(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previous) {
    if (previous != null) onMudanca(previous);
  }
}
