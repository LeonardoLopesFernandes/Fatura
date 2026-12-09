import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/banco.dart';
import '../models/comprador.dart';
import '../models/compra.dart';
import '../models/mes.dart';
import '../models/grupo.dart';
import '../models/modo_visualizacao.dart';
import 'catalogo_cores.dart';
import 'catalogo_icones.dart';
import 'icones_recentes.dart';
import '../util/formatadores.dart';

class FaturaViewModel extends ChangeNotifier {
  FaturaViewModel() {
    _mesSelecionado = hojeMes();
  }

  late Mes _mesSelecionado;
  List<Banco> _bancos = [];
  List<Comprador> _compradores = [];
  List<Compra> _compras = [];
  List<Compra> _fixas = [];
  Map<String, double> _faturas = {};
  Map<String, bool> _faturasPagas = {};
  ModoVisualizacao _modoDevedores = ModoVisualizacao.lista;
  ModoVisualizacao _modoBancos = ModoVisualizacao.lista;

  int _sequencia = 0;

  static const String _chaveDados = 'fatura.dados.v1';
  static const String _chavePreImport = 'fatura.dados.pre-import';

  String? _ultimoJsonPersistido;
  Future<void> _filaPersistencia = Future<void>.value();

  Mes get mesSelecionado => _mesSelecionado;
  List<Banco> get bancos => _bancos;
  List<Comprador> get compradores => _compradores;
  List<Compra> get compras => _compras;
  List<Compra> get fixas => _fixas;
  Map<String, double> get faturas => _faturas;
  ModoVisualizacao get modoDevedores => _modoDevedores;
  ModoVisualizacao get modoBancos => _modoBancos;

  void definirMesSelecionado(Mes mes) {
    _mesSelecionado = mes;
    materializarFixas(mes);
    notifyListeners();
  }

  String _chaveFatura(String bancoId, Mes mes) =>
      '$bancoId|${mes.ano}-${mes.mes}';

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    _lembretesAtivos = prefs.getBool('fatura.lembretes') ?? false;
    _modoDevedores = modoVisualizacaoPorNome(
      prefs.getString('fatura.visao.devedores'),
    );
    _modoBancos = modoVisualizacaoPorNome(
      prefs.getString('fatura.visao.bancos'),
    );
    final texto = prefs.getString(_chaveDados);
    if (texto == null || texto.isEmpty) {
      _bancos = _bancosPadrao();
      _persistir();
      notifyListeners();
      return;
    }
    try {
      final json = jsonDecode(texto) as Map<String, dynamic>;
      final listaBancos = json['bancos'] as List?;
      if (listaBancos == null || listaBancos.isEmpty) {
        _bancos = _bancosPadrao();
      } else {
        _bancos = listaBancos
            .map((e) => Banco.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _compradores = (json['compradores'] as List? ?? [])
          .map((e) => Comprador.fromJson(e as Map<String, dynamic>))
          .toList();
      _compras = (json['compras'] as List? ?? [])
          .map((e) => Compra.fromJson(e as Map<String, dynamic>))
          .toList();
      _fixas = (json['fixas'] as List? ?? [])
          .map((e) => Compra.fromJson(e as Map<String, dynamic>))
          .toList();
      _faturas = {};
      final fat = json['faturas'] as Map<String, dynamic>? ?? {};
      fat.forEach((k, v) => _faturas[k] = (v as num).toDouble());
      _faturasPagas = {};
      final pagas = json['faturasPagas'] as Map<String, dynamic>? ?? {};
      pagas.forEach((k, v) => _faturasPagas[k] = v == true);
    } catch (_) {
      _bancos = _bancosPadrao();
    }
    materializarFixas(hojeMes());
    notifyListeners();
  }

  List<Banco> _bancosPadrao() {
    return [
      Banco(
        id: 'banco_nubank',
        nome: 'Nubank',
        cor: 0xFF8A05BE,
        iconeRes: 'ic_nubank',
      ),
      Banco(
        id: 'banco_mercado_pago',
        nome: 'Mercado Pago',
        cor: 0xFF00B1EA,
        iconeRes: 'ic_mercado_pago',
        corDoIcone: 0xFF00B1EA,
      ),
      Banco(
        id: 'banco_picpay',
        nome: 'PicPay',
        cor: 0xFF11C76F,
        iconeRes: 'ic_picpay',
      ),
      Banco(
        id: 'banco_santander',
        nome: 'Santander',
        cor: 0xFFCC0000,
        iconeRes: 'ic_santander',
      ),
      Banco(
        id: 'banco_inter',
        nome: 'Inter',
        cor: 0xFFFF7A00,
        iconeChave: 'account_balance',
      ),
      Banco(
        id: 'banco_brasilcard',
        nome: 'BrasilCard',
        cor: 0xFF00542B,
        iconeRes: 'ic_brasilcard',
      ),
      Banco(
        id: 'cobranca_internet',
        nome: 'Internet',
        cor: 0xFF06B6D4,
        iconeChave: 'wifi',
      ),
      Banco(
        id: 'cobranca_luz',
        nome: 'Luz',
        cor: 0xFFFACC15,
        iconeChave: 'lightbulb',
      ),
      Banco(
        id: 'cobranca_agua',
        nome: 'Água',
        cor: 0xFF22D3EE,
        iconeChave: 'water_drop',
      ),
      Banco(
        id: 'cobranca_aluguel',
        nome: 'Aluguel',
        cor: 0xFFC084FC,
        iconeChave: 'home_work',
      ),
    ];
  }

  String novoId(String prefixo) {
    _sequencia += 1;
    return '${prefixo}_${DateTime.now().microsecondsSinceEpoch}_$_sequencia';
  }

  void _alterado() {
    _persistir();
    notifyListeners();
  }

  void _persistir() {
    final json = exportarJson();
    if (json == _ultimoJsonPersistido) return;
    _ultimoJsonPersistido = json;
    _enfileirarEscrita(_chaveDados, json);
  }

  void _enfileirarEscrita(String chave, String json) {
    _filaPersistencia = _filaPersistencia.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(chave, json);
      } catch (e) {
        if (chave == _chaveDados) _ultimoJsonPersistido = null;
        debugPrint('Falha ao salvar "$chave": $e');
      }
    });
  }

  Map<String, dynamic> montarJson() {
    return {
      'bancos': _bancos.map((b) => b.toJson()).toList(),
      'compradores': _compradores.map((c) => c.toJson()).toList(),
      'compras': _compras.map((c) => c.toJson()).toList(),
      'fixas': _fixas.map((c) => c.toJson()).toList(),
      'faturas': _faturas,
      'faturasPagas': _faturasPagas,
    };
  }

  String exportarJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(montarJson());
  }

  bool importarJson(String jsonTexto) {
    try {
      final json = jsonDecode(jsonTexto) as Map<String, dynamic>;
      final bancos = (json['bancos'] as List? ?? [])
          .map((e) => Banco.fromJson(e as Map<String, dynamic>))
          .toList();
      final compradores = (json['compradores'] as List? ?? [])
          .map((e) => Comprador.fromJson(e as Map<String, dynamic>))
          .toList();
      final bancoIds = bancos.map((b) => b.id).toSet();
      final compradorIds = compradores.map((c) => c.id).toSet();
      List<Compra> lerCompras(String chave) => (json[chave] as List? ?? [])
          .map((e) => Compra.fromJson(e as Map<String, dynamic>))
          .where(
            (c) =>
                bancoIds.contains(c.bancoId) &&
                compradorIds.contains(c.compradorId),
          )
          .toList();
      final compras = lerCompras('compras');
      final fixas = lerCompras('fixas');
      final faturas = <String, double>{};
      final fat = json['faturas'] as Map<String, dynamic>? ?? {};
      fat.forEach((k, v) => faturas[k] = (v as num).toDouble());
      final faturasPagas = <String, bool>{};
      final pagas = json['faturasPagas'] as Map<String, dynamic>? ?? {};
      pagas.forEach((k, v) => faturasPagas[k] = v == true);

      final snapshot = exportarJson();
      _bancos = bancos;
      _compradores = compradores;
      _compras = compras;
      _fixas = fixas;
      _faturas = faturas;
      _faturasPagas = faturasPagas;
      _enfileirarEscrita(_chavePreImport, snapshot);
      _alterado();
      return true;
    } catch (e) {
      debugPrint('Importação inválida: $e');
      return false;
    }
  }

  Banco? bancoPorId(String id) => _bancos.where((b) => b.id == id).firstOrNull;

  Comprador? compradorPorId(String id) =>
      _compradores.where((c) => c.id == id).firstOrNull;

  Comprador? compradorPorNome(String nome) {
    final n = nome.trim().toLowerCase();
    for (final c in _compradores) {
      if (c.nome.trim().toLowerCase() == n) return c;
    }
    return null;
  }

  double faturaInformadaDoBancoNoMes(String bancoId, Mes mes) =>
      _faturas[_chaveFatura(bancoId, mes)] ?? 0.0;

  void definirFaturaDoBancoNoMes(String bancoId, Mes mes, double valor) {
    final chave = _chaveFatura(bancoId, mes);
    if (valor <= 0) {
      _faturas.remove(chave);
    } else {
      _faturas[chave] = valor;
    }
    _alterado();
  }

  double totalComprasDoBancoNoMes(String bancoId, Mes mes) {
    return _compras
        .where(
          (c) => c.bancoId == bancoId && c.ativaNoMes(mes) && !c.pagaNoMes(mes),
        )
        .fold(0.0, (s, c) => s + c.valorIndividual);
  }

  double saldoDoBancoNoMes(String bancoId, Mes mes) {
    return totalComprasDoBancoNoMes(bancoId, mes);
  }

  List<String> get iconesDisponiveis {
    final usados = _bancos.map((b) => b.iconeChave).whereType<String>().toSet();
    return IconesCatalogo.CHAVES_ESCOLHA
        .where((c) => !usados.contains(c))
        .toList();
  }

  List<String> iconesDisponiveisPara(String? ignorarBancoId) {
    final usados = _bancos
        .where((b) => b.id != ignorarBancoId)
        .map((b) => b.iconeChave)
        .whereType<String>()
        .toSet();
    return IconesCatalogo.CHAVES_ESCOLHA
        .where((c) => !usados.contains(c))
        .toList();
  }

  List<int> get coresDisponiveis {
    final usadas = _bancos.map((b) => b.cor).toSet();
    return CoresCatalogo.CORES.where((c) => !usadas.contains(c)).toList();
  }

  List<int> coresDisponiveisPara(String? ignorarBancoId) {
    final usadas = _bancos
        .where((b) => b.id != ignorarBancoId)
        .map((b) => b.cor)
        .toSet();
    final resultado = CoresCatalogo.CORES
        .where((c) => !usadas.contains(c))
        .toList();
    if (ignorarBancoId != null) {
      final atual = bancoPorId(ignorarBancoId);
      if (atual != null && !resultado.contains(atual.cor)) {
        resultado.insert(0, atual.cor);
      }
    }
    return resultado;
  }

  List<Compra> comprasDoComprador(String id) =>
      _compras.where((c) => c.compradorId == id).toList();

  List<Compra> comprasDoCompradorNoMes(String id, Mes mes) =>
      _compras.where((c) => c.compradorId == id && c.ativaNoMes(mes)).toList();

  List<Compra> comprasDoBanco(String id) =>
      _compras.where((c) => c.bancoId == id).toList();

  List<Compra> comprasDoBancoNoMes(String id, Mes mes) =>
      _compras.where((c) => c.bancoId == id && c.ativaNoMes(mes)).toList();

  List<Compra> comprasNoMes(Mes mes) =>
      _compras.where((c) => c.ativaNoMes(mes)).toList();

  double faturaDoComprador(String id) =>
      comprasDoComprador(id).fold(0.0, (s, c) => s + c.valorPendente);

  double faturaDoCompradorNoMes(String id, Mes mes) => comprasDoCompradorNoMes(
    id,
    mes,
  ).where((c) => !c.pagaNoMes(mes)).fold(0.0, (s, c) => s + c.valorIndividual);

  double faturaDoCompradorBrutoNoMes(String id, Mes mes) =>
      comprasDoCompradorNoMes(
        id,
        mes,
      ).fold(0.0, (s, c) => s + c.valorIndividual);

  double faturaDoCompradorBruto(String id) =>
      comprasDoComprador(id).fold(0.0, (s, c) => s + c.valorTotal);

  double faturaDoBanco(String id) =>
      comprasDoBanco(id).fold(0.0, (s, c) => s + c.valorPendente);

  double faturaDoBancoNoMes(String id, Mes mes) => comprasDoBancoNoMes(
    id,
    mes,
  ).where((c) => !c.pagaNoMes(mes)).fold(0.0, (s, c) => s + c.valorIndividual);

  double faturaDoBancoBrutoNoMes(String id, Mes mes) =>
      comprasDoBancoNoMes(id, mes).fold(0.0, (s, c) => s + c.valorIndividual);

  double faturaDoBancoBruto(String id) =>
      comprasDoBanco(id).fold(0.0, (s, c) => s + c.valorTotal);

  double get totalCartao => _compras.fold(0.0, (s, c) => s + c.valorPendente);

  double totalCartaoNoMes(Mes mes) => _compras
      .where((c) => c.ativaNoMes(mes) && !c.pagaNoMes(mes))
      .fold(0.0, (s, c) => s + c.valorIndividual);

  double totalFaturasBrutoNoMes(Mes mes) => _compras
      .where((c) => c.ativaNoMes(mes))
      .fold(0.0, (s, c) => s + c.valorIndividual);

  double totalRestanteBancosNoMes(Mes mes) => _bancos.fold(0.0, (s, b) {
    final inf = faturaInformadaDoBancoNoMes(b.id, mes);
    if (inf <= 0) return s;
    final resta = inf - faturaDoBancoBrutoNoMes(b.id, mes);
    return s + (resta > 0 ? resta : 0.0);
  });

  double diferencaDoCompradorNoMes(String id, Mes mes) =>
      totalCartaoNoMes(mes) - faturaDoCompradorNoMes(id, mes);

  Banco? bancoPrincipalDoComprador(String id) {
    final lista = comprasDoComprador(id);
    if (lista.isEmpty) return null;
    return bancoPorId(lista.last.bancoId);
  }

  bool temFaturaInformada(String bancoId) =>
      _faturas.keys.any((k) => k.startsWith('$bancoId|') && _faturas[k]! > 0);

  bool faturaPagaNoMes(String bancoId, Mes mes) =>
      _faturasPagas[_chaveFatura(bancoId, mes)] ?? false;

  void definirFaturaPagaNoMes(String bancoId, Mes mes, bool paga) {
    final chave = _chaveFatura(bancoId, mes);
    if (paga) {
      _faturasPagas[chave] = true;
    } else {
      _faturasPagas.remove(chave);
    }
    _alterado();
  }

  bool faturaFechada(String bancoId, Mes mes) {
    final atual = hojeMes();
    final comparacao = mes.compareTo(atual);
    if (comparacao < 0) return true;
    if (comparacao > 0) return false;
    final dia = bancoPorId(bancoId)?.diaFechamento;
    if (dia == null) return false;
    final agora = DateTime.now();
    final ultimoDia = DateTime(mes.ano, mes.mes + 1, 0).day;
    final fechamento = dia.clamp(1, ultimoDia);
    return agora.day > fechamento;
  }

  String statusFatura(String bancoId, Mes mes) {
    if (faturaPagaNoMes(bancoId, mes)) return 'Paga';
    return faturaFechada(bancoId, mes) ? 'Fechada' : 'Aberta';
  }

  Map<String, double> totaisPorCategoriaNoMes(Mes mes) {
    final mapa = <String, double>{};
    for (final compra in comprasNoMes(mes)) {
      final chave = compra.categoria ?? 'sem';
      mapa[chave] = (mapa[chave] ?? 0) + compra.valorIndividual;
    }
    return mapa;
  }

  Banco adicionarBanco({
    required String nome,
    required int cor,
    String? iconeChave,
    String? caminhoImagem,
    String? chavePix,
    int? diaVencimento,
    int? diaFechamento,
  }) {
    if (_bancos.any((b) => b.iconeChave == iconeChave && iconeChave != null)) {
      throw ArgumentError('Ícone já utilizado');
    }
    if (_bancos.any((b) => b.cor == cor)) {
      throw ArgumentError('Cor já utilizada');
    }
    final pix = chavePix?.trim();
    final banco = Banco(
      id: novoId('banco'),
      nome: nome,
      cor: cor,
      iconeChave: iconeChave,
      iconeArquivo: caminhoImagem,
      chavePix: (pix == null || pix.isEmpty) ? null : pix,
      diaVencimento: _diaValido(diaVencimento),
      diaFechamento: _diaValido(diaFechamento),
    );
    _bancos.add(banco);
    _alterado();
    return banco;
  }

  int? _diaValido(int? dia) =>
      (dia != null && dia >= 1 && dia <= 31) ? dia : null;

  bool removerBanco(String id) {
    _bancos.removeWhere((b) => b.id == id);
    _compras.removeWhere((c) => c.bancoId == id);
    _fixas.removeWhere((f) => f.bancoId == id);
    final prefixo = '$id|';
    _faturas.removeWhere((k, v) => k.startsWith(prefixo));
    _faturasPagas.removeWhere((k, v) => k.startsWith(prefixo));
    _alterado();
    return true;
  }

  void atualizarBanco({
    required String id,
    required String nome,
    required int cor,
    String? iconeChave,
    String? caminhoImagem,
    String? chavePix,
    int? diaVencimento,
    int? diaFechamento,
  }) {
    final atual = bancoPorId(id);
    if (atual == null) return;
    if (_bancos.any(
      (b) => b.id != id && b.iconeChave == iconeChave && iconeChave != null,
    )) {
      throw ArgumentError('Ícone já utilizado');
    }
    if (_bancos.any((b) => b.id != id && b.cor == cor)) {
      throw ArgumentError('Cor já utilizada');
    }
    final pix = chavePix?.trim();
    _bancos = _bancos.map((b) {
      if (b.id != id) return b;
      return Banco(
        id: b.id,
        nome: nome,
        cor: cor,
        iconeChave: iconeChave,
        iconeRes: atual.iconeRes,
        iconeArquivo: caminhoImagem ?? atual.iconeArquivo,
        corDoIcone: atual.corDoIcone,
        chavePix: (pix == null || pix.isEmpty) ? null : pix,
        diaVencimento: _diaValido(diaVencimento),
        diaFechamento: _diaValido(diaFechamento),
      );
    }).toList();
    _alterado();
  }

  void reordenarBancos(int indiceAntigo, int indiceNovo) {
    if (indiceNovo == indiceAntigo) return;
    final banco = _bancos.removeAt(indiceAntigo);
    var novo = indiceNovo;
    if (novo > indiceAntigo) novo -= 1;
    _bancos.insert(novo, banco);
    _alterado();
  }

  Comprador obterOuCriarComprador({required String nome}) {
    final existente = compradorPorNome(nome);
    if (existente != null) return existente;
    return adicionarComprador(nome);
  }

  Comprador adicionarComprador(String nome) {
    final comprador = Comprador(id: novoId('comprador'), nome: nome);
    _compradores.add(comprador);
    _alterado();
    return comprador;
  }

  void atualizarComprador(
    String id, {
    String? nome,
    String? avatarChave,
    String? avatarArquivo,
    bool limparAvatar = false,
  }) {
    _compradores = _compradores.map((c) {
      if (c.id != id) return c;
      if (limparAvatar) return Comprador(id: c.id, nome: nome ?? c.nome);
      return Comprador(
        id: c.id,
        nome: nome ?? c.nome,
        avatarChave:
            avatarChave ?? (avatarArquivo != null ? null : c.avatarChave),
        avatarArquivo:
            avatarArquivo ?? (avatarChave != null ? null : c.avatarArquivo),
      );
    }).toList();
    _alterado();
  }

  bool removerComprador(String id) {
    _compradores.removeWhere((c) => c.id == id);
    _compras.removeWhere((c) => c.compradorId == id);
    _fixas.removeWhere((f) => f.compradorId == id);
    _alterado();
    return true;
  }

  void adicionarCompra({
    required String compradorId,
    required String bancoId,
    required String descricao,
    required double valorIndividual,
    required int quantidadeParcelas,
    required Mes data,
    String? iconeChave,
    String? iconeArquivo,
    String? categoria,
    bool fixaMensal = false,
  }) {
    if (fixaMensal) {
      _fixas.add(
        Compra(
          id: novoId('fixa'),
          compradorId: compradorId,
          bancoId: bancoId,
          descricao: descricao,
          valorIndividual: valorIndividual,
          quantidadeParcelas: 1,
          data: data,
          iconeChave: iconeArquivo != null ? null : iconeChave,
          iconeArquivo: iconeArquivo,
          categoria: categoria,
        ),
      );
      materializarFixas(_mesSelecionado);
      _alterado();
      return;
    }
    _compras.add(
      Compra(
        id: novoId('compra'),
        compradorId: compradorId,
        bancoId: bancoId,
        descricao: descricao,
        valorIndividual: valorIndividual,
        quantidadeParcelas: quantidadeParcelas,
        data: data,
        iconeChave: iconeArquivo != null ? null : iconeChave,
        iconeArquivo: iconeArquivo,
        categoria: categoria,
      ),
    );
    IconesRecentes.registrar(iconeChave);
    _alterado();
  }

  void materializarFixas(Mes mes) {
    var mudou = false;
    for (final fixa in _fixas) {
      final inicio = fixa.data.indice();
      final fim = mes.indice();
      for (var indice = inicio; indice <= fim; indice++) {
        final existe = _compras.any(
          (c) => c.origemFixaId == fixa.id && c.data.indice() == indice,
        );
        if (existe) continue;
        _compras.add(
          Compra(
            id: novoId('compra'),
            compradorId: fixa.compradorId,
            bancoId: fixa.bancoId,
            descricao: fixa.descricao,
            valorIndividual: fixa.valorIndividual,
            quantidadeParcelas: 1,
            data: Mes.porIndice(indice),
            iconeChave: fixa.iconeChave,
            iconeArquivo: fixa.iconeArquivo,
            origemFixaId: fixa.id,
            categoria: fixa.categoria,
          ),
        );
        mudou = true;
      }
    }
    if (mudou) _alterado();
  }

  bool removerFixa(String id) {
    _fixas.removeWhere((f) => f.id == id);
    final hoje = hojeMes().indice();
    _compras.removeWhere(
      (c) => c.origemFixaId == id && c.data.indice() >= hoje,
    );
    _alterado();
    return true;
  }

  void removerCompra(String id) {
    _compras.removeWhere((c) => c.id == id);
    _alterado();
  }

  void removerCompras(Iterable<String> ids) {
    final conjunto = ids.toSet();
    _compras.removeWhere((c) => conjunto.contains(c.id));
    _alterado();
  }

  void editarCompra(
    String id, {
    String? descricao,
    double? valorIndividual,
    int? quantidadeParcelas,
    String? bancoId,
    Mes? data,
    String? iconeChave,
    String? iconeArquivo,
    String? categoria,
    bool limparIcone = false,
    bool limparCategoria = false,
  }) {
    _compras = _compras.map((c) {
      if (c.id != id) return c;
      final novoInicio = (data ?? c.data).indice();
      final novaQuantidade = quantidadeParcelas ?? c.quantidadeParcelas;
      // Preserva o pagamento pela parcela (1ª, 2ª...), não pelo mês antigo.
      // Assim, mudar a data/quantidade não marca o mês errado como pago.
      final novasPagas = <int>{};
      for (final indice in c.pagasPorMes) {
        final parcela = indice - c.data.indice() + 1;
        if (parcela >= 1 &&
            parcela <= c.quantidadeParcelas &&
            parcela <= novaQuantidade) {
          novasPagas.add(novoInicio + parcela - 1);
        }
      }
      if (limparIcone) {
        return Compra(
          id: c.id,
          compradorId: c.compradorId,
          bancoId: bancoId ?? c.bancoId,
          descricao: descricao ?? c.descricao,
          valorIndividual: valorIndividual ?? c.valorIndividual,
          quantidadeParcelas: novaQuantidade,
          data: data ?? c.data,
          pagasPorMes: novasPagas,
          origemFixaId: c.origemFixaId,
          categoria: limparCategoria ? null : (categoria ?? c.categoria),
        );
      }
      return Compra(
        id: c.id,
        compradorId: c.compradorId,
        bancoId: bancoId ?? c.bancoId,
        descricao: descricao ?? c.descricao,
        valorIndividual: valorIndividual ?? c.valorIndividual,
        quantidadeParcelas: novaQuantidade,
        data: data ?? c.data,
        pagasPorMes: novasPagas,
        iconeChave: iconeChave ?? (iconeArquivo != null ? null : c.iconeChave),
        iconeArquivo:
            iconeArquivo ?? (iconeChave != null ? null : c.iconeArquivo),
        origemFixaId: c.origemFixaId,
        categoria: limparCategoria ? null : (categoria ?? c.categoria),
      );
    }).toList();
    IconesRecentes.registrar(iconeChave);
    _alterado();
  }

  void marcarPaga(String id, Mes mes, bool paga) {
    marcarPagas([id], mes, paga);
  }

  void marcarPagas(Iterable<String> ids, Mes mes, bool paga) {
    final set = ids.toSet();
    _compras = _compras.map((c) {
      if (!set.contains(c.id)) return c;
      final conjunto = Set<int>.from(c.pagasPorMes);
      if (paga) {
        conjunto.add(mes.indice());
      } else {
        conjunto.remove(mes.indice());
      }
      return c.copyWith(pagasPorMes: conjunto);
    }).toList();
    _alterado();
  }

  void marcarPagaTodos(String id, bool paga) {
    _compras = _compras.map((c) {
      if (c.id != id) return c;
      final conjunto = paga
          ? c.mesesAtivos.map((m) => m.indice()).toSet()
          : <int>{};
      return c.copyWith(pagasPorMes: conjunto);
    }).toList();
    _alterado();
  }

  void limparTudo() {
    _bancos = [];
    _compradores = [];
    _compras = [];
    _fixas = [];
    _faturas = {};
    _faturasPagas = {};
    _alterado();
  }

  List<Banco> vencimentosProximos({int dias = 3}) {
    final hoje = DateTime.now();
    final resultado = <Banco>[];
    for (final banco in _bancos) {
      final dia = banco.diaVencimento;
      if (dia == null) continue;
      var venc = DateTime(hoje.year, hoje.month, dia > 28 ? 28 : dia);
      if (!venc.isAfter(hoje)) {
        final prox = hoje.month == 12
            ? DateTime(hoje.year + 1, 1, dia > 28 ? 28 : dia)
            : DateTime(hoje.year, hoje.month + 1, dia > 28 ? 28 : dia);
        venc = prox;
      }
      if (venc.difference(hoje).inDays <= dias &&
          faturaDoBancoNoMes(banco.id, hojeMes()) > 0) {
        resultado.add(banco);
      }
    }
    return resultado;
  }

  bool _lembretesAtivos = false;
  bool get lembretesAtivos => _lembretesAtivos;

  void definirLembretesAtivos(bool valor) {
    _lembretesAtivos = valor;
    SharedPreferences.getInstance().then(
      (p) => p.setBool('fatura.lembretes', valor),
    );
    notifyListeners();
  }

  void definirModoDevedores(ModoVisualizacao modo) {
    _modoDevedores = modo;
    SharedPreferences.getInstance().then(
      (p) => p.setString('fatura.visao.devedores', modo.name),
    );
    notifyListeners();
  }

  void definirModoBancos(ModoVisualizacao modo) {
    _modoBancos = modo;
    SharedPreferences.getInstance().then(
      (p) => p.setString('fatura.visao.bancos', modo.name),
    );
    notifyListeners();
  }

  List<Grupo> agruparPorBanco(List<Compra> compras) {
    final mapa = <String, Grupo>{};
    for (final compra in compras) {
      final banco = bancoPorId(compra.bancoId);
      if (banco == null) continue;
      if (mapa.containsKey(banco.id)) {
        mapa[banco.id]!.compras.add(compra);
      } else {
        mapa[banco.id] = Grupo(banco, [compra]);
      }
    }
    return mapa.values.toList();
  }
}
