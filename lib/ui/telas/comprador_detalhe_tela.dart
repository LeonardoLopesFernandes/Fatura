import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/fatura_view_model.dart';
import '../../data/icones_compra.dart';
import '../../models/banco.dart';
import '../../models/compra.dart';
import '../../models/grupo.dart';
import '../../models/mes.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/banco_logo.dart';
import '../../ui/componentes/compra_item.dart';
import '../../ui/componentes/elementos.dart';
import '../../ui/componentes/menu_compra.dart';
import '../../ui/componentes/cobranca_individual.dart';
import '../../util/formatadores.dart';
import '../../compartilhar/gerar_imagem.dart';
import '../../compartilhar/gerar_pdf.dart';
import '../../compartilhar/compartilhar_arquivo.dart';

class CompradorDetalheScreen extends StatelessWidget {
  final String compradorId;
  final void Function(String) onAdicionarCompra;
  final VoidCallback onVoltar;

  const CompradorDetalheScreen({
    super.key,
    required this.compradorId,
    required this.onAdicionarCompra,
    required this.onVoltar,
  });

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context);
    final comprador = vm.compradorPorId(compradorId);

    if (comprador == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Text(
            'Devedor não encontrado.',
            style: TextStyle(color: context.cores.textoSuave, fontSize: 14),
          ),
        ),
      );
    }

    final mes = vm.mesSelecionado;
    final faturaBruta = vm.faturaDoCompradorBrutoNoMes(comprador.id, mes);
    final faturaRestante = vm.faturaDoCompradorNoMes(comprador.id, mes);
    final grupos = vm.agruparPorBanco(
      vm.comprasDoCompradorNoMes(comprador.id, mes),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: context.cores.gradienteA,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: onVoltar,
          icon: Icon(Icons.arrow_back, color: context.cores.texto),
        ),
        title: Text(
          comprador.nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.cores.texto,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => mostrarCobrancaIndividual(
              context,
              nome: comprador.nome,
              grupos: grupos,
              valorTotal: faturaRestante,
              mes: mes,
            ),
            icon: const Icon(Icons.pix, color: Color(0xFF4DB6AC)),
          ),
          IconButton(
            onPressed: () => _mostrarCompartilhar(
              context,
              vm,
              comprador.nome,
              faturaBruta,
              grupos,
            ),
            icon: Icon(Icons.share, color: context.cores.azulClaro),
          ),
          IconButton(
            onPressed: () => _confirmarApagar(context, vm, comprador.id),
            icon: Icon(Icons.delete_outline, color: context.cores.perigo),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.cores.superficie,
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CabecalhoMes(
                      mes,
                      () => vm.definirMesSelecionado(mes.maisMeses(-1)),
                      () => vm.definirMesSelecionado(mes.maisMeses(1)),
                      aoSelecionar: vm.definirMesSelecionado,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'FATURA INDIVIDUAL',
                      style: TextStyle(
                        color: context.cores.tituloSecao,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatarMoeda(faturaBruta),
                      style: TextStyle(
                        color: context.cores.texto,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'Restante a receber',
                          style: TextStyle(
                            color: context.cores.textoSuave,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            color: context.cores.texto,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            formatarMoeda(faturaRestante),
                            style: TextStyle(
                              color: context.cores.perigo,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: vm.bancos.isEmpty
                            ? null
                            : () => onAdicionarCompra(comprador.nome),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.cores.primaria,
                          foregroundColor: context.cores.texto,
                          disabledForegroundColor: context.cores.textoSuave,
                          disabledBackgroundColor:
                              context.cores.superficieElevada,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_shopping_cart),
                            SizedBox(width: 8),
                            Text(
                              'Nova Compra',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (grupos.isEmpty)
                      Text(
                        'Nenhuma compra registrada para este devedor.',
                        style: TextStyle(
                          color: context.cores.textoSuave,
                          fontSize: 14,
                        ),
                      )
                    else
                      ...grupos.map((grupo) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GrupoCard(
                            banco: grupo.banco,
                            compras: grupo.compras,
                            mes: mes,
                            onRemove: (compra) => vm.removerCompra(compra.id),
                            onPagaChanged: (compra, paga) =>
                                vm.marcarPaga(compra.id, mes, paga),
                            onEdit: (compra) =>
                                editarCompraAcesso(context, compra),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarCompartilhar(
    BuildContext context,
    FaturaViewModel vm,
    String nome,
    double fatura,
    List<Grupo> grupos,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cores.superficie,
      isScrollControlled: true,
      builder: (_) => _PreviewCompartilhar(
        nome: nome,
        fatura: fatura,
        grupos: grupos,
        mes: vm.mesSelecionado,
        onCompartilhar: () => _mostrarOpcoes(context, nome, fatura, grupos),
      ),
    );
  }

  void _mostrarOpcoes(
    BuildContext context,
    String nome,
    double fatura,
    List<Grupo> grupos,
  ) {
    final mes = Provider.of<FaturaViewModel>(
      context,
      listen: false,
    ).mesSelecionado;
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cores.superficie,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compartilhar como',
              style: TextStyle(
                color: context.cores.texto,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.image, color: context.cores.texto),
              title: Text(
                'Imagem (PNG)',
                style: TextStyle(color: context.cores.texto),
              ),
              subtitle: Text(
                'Captura visual da fatura',
                style: TextStyle(color: context.cores.textoSuave),
              ),
              onTap: () async {
                final caminho = await gerarImagem(
                  nome: nome,
                  fatura: fatura,
                  grupos: grupos,
                  mes: mes,
                );
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                  compartilharArquivo(sheetContext, caminho, 'image/png', nome);
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.picture_as_pdf, color: context.cores.texto),
              title: Text('PDF', style: TextStyle(color: context.cores.texto)),
              subtitle: Text(
                'Documento formatado',
                style: TextStyle(color: context.cores.textoSuave),
              ),
              onTap: () async {
                final caminho = await gerarPdf(
                  nome: nome,
                  fatura: fatura,
                  grupos: grupos,
                  mes: mes,
                );
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                  compartilharArquivo(
                    sheetContext,
                    caminho,
                    'application/pdf',
                    nome,
                  );
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.text_snippet, color: context.cores.texto),
              title: Text(
                'Texto',
                style: TextStyle(color: context.cores.texto),
              ),
              subtitle: Text(
                'Compartilhar como mensagem',
                style: TextStyle(color: context.cores.textoSuave),
              ),
              onTap: () {
                final texto = StringBuffer();
                texto.writeln('Fatura - $nome');
                texto.writeln('Mês: ${rotuloMesLongo(mes)}');
                texto.writeln('');
                for (final g in grupos) {
                  final subtotal = g.compras.fold(
                    0.0,
                    (s, c) => s + c.valorIndividual,
                  );
                  texto.writeln(
                    '${g.banco.nome} (${formatarMoeda(subtotal)}):',
                  );
                  for (final c in g.compras) {
                    texto.writeln(
                      '  - ${c.descricao}: ${formatarMoeda(c.valorIndividual)}',
                    );
                  }
                  texto.writeln('');
                }
                texto.writeln('Total: ${formatarMoeda(fatura)}');
                Navigator.of(sheetContext).pop();
                Share.share(texto.toString(), subject: 'Fatura - $nome');
              },
            ),
            ListTile(
              leading: Icon(Icons.table_chart, color: context.cores.texto),
              title: Text('CSV', style: TextStyle(color: context.cores.texto)),
              subtitle: Text(
                'Planilha separada por vírgulas',
                style: TextStyle(color: context.cores.textoSuave),
              ),
              onTap: () async {
                try {
                  final dir = Directory(
                    '${(await getTemporaryDirectory()).path}/compartilhamento',
                  );
                  await dir.create(recursive: true);
                  final csv = StringBuffer();
                  csv.writeln('banco,descricao,valor');
                  for (final g in grupos) {
                    for (final c in g.compras) {
                      csv.writeln(
                        '"${g.banco.nome.replaceAll('"', "'")}",'
                        '"${c.descricao.replaceAll('"', "'")}",'
                        '${c.valorIndividual.toStringAsFixed(2).replaceAll('.', ',')}',
                      );
                    }
                  }
                  final arquivo = File(
                    '${dir.path}/fatura_${limparNome(nome)}.csv',
                  );
                  await arquivo.writeAsString(csv.toString());
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                    await Share.shareXFiles([
                      XFile(arquivo.path, mimeType: 'text/csv'),
                    ], subject: 'Fatura - $nome');
                  }
                } catch (_) {
                  if (sheetContext.mounted) {
                    ScaffoldMessenger.of(sheetContext).showSnackBar(
                      const SnackBar(
                        content: Text('Não foi possível gerar o CSV.'),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmarApagar(BuildContext context, FaturaViewModel vm, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cores.superficie,
        title: Text(
          'Apagar devedor?',
          style: TextStyle(color: context.cores.texto),
        ),
        content: Text(
          'Todas as compras de ${vm.compradorPorId(id)?.nome ?? ''} serão removidas.',
          style: TextStyle(color: context.cores.texto.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancelar',
              style: TextStyle(color: context.cores.textoSuave),
            ),
          ),
          TextButton(
            onPressed: () {
              vm.removerComprador(id);
              Navigator.of(ctx).pop();
              onVoltar();
            },
            child: Text(
              'Apagar',
              style: TextStyle(color: context.cores.perigoClaro),
            ),
          ),
        ],
      ),
    );
  }
}

class GrupoCard extends StatefulWidget {
  final Banco banco;
  final List<Compra> compras;
  final Mes mes;
  final void Function(Compra) onRemove;
  final void Function(Compra, bool) onPagaChanged;
  final void Function(Compra) onEdit;
  final bool initiallyExpanded;

  const GrupoCard({
    super.key,
    required this.banco,
    required this.compras,
    required this.mes,
    required this.onRemove,
    required this.onPagaChanged,
    required this.onEdit,
    this.initiallyExpanded = true,
  });

  @override
  State<GrupoCard> createState() => _GrupoCardState();
}

class _GrupoCardState extends State<GrupoCard> {
  late bool _expandido;

  @override
  void initState() {
    super.initState();
    _expandido = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final qtd = widget.compras.length;
    final subtotal = widget.compras.fold(0.0, (s, c) => s + c.valorIndividual);
    final todasPagas =
        widget.compras.isNotEmpty &&
        widget.compras.every((c) => c.pagaNoMes(widget.mes));
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Color(widget.banco.cor).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Color(widget.banco.cor).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expandido = !_expandido),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  BancoLogo(banco: widget.banco, tamanho: 22, raio: 6),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.banco.nome.toUpperCase(),
                      style: TextStyle(
                        color: context.cores.texto,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (todasPagas)
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.cores.sucesso,
                      ),
                      child: Icon(
                        Icons.check,
                        color: context.cores.texto,
                        size: 14,
                      ),
                    ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatarMoeda(subtotal),
                        style: TextStyle(
                          color: context.cores.texto,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (!_expandido)
                        Text(
                          '$qtd compra${qtd != 1 ? 's' : ''}',
                          style: TextStyle(
                            color: context.cores.textoSuave,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expandido
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: context.cores.textoSuave,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
          if (_expandido)
            ...widget.compras.map((compra) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 3),
                child: CompraItem(
                  compra: compra,
                  banco: widget.banco,
                  paga: compra.pagaNoMes(widget.mes),
                  valorExibido: compra.valorIndividual,
                  rotuloParcelaCustom: compra.quantidadeParcelas > 1
                      ? 'Parcela ${compra.parcelaNoMes(widget.mes)} de ${compra.quantidadeParcelas}'
                      : 'Mensal',
                  onPagaChanged: (paga) => widget.onPagaChanged(compra, paga),
                  onRemove: () => widget.onRemove(compra),
                  onEdit: () => widget.onEdit(compra),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _PreviewCompartilhar extends StatefulWidget {
  final String nome;
  final double fatura;
  final List<Grupo> grupos;
  final Mes mes;
  final VoidCallback? onCompartilhar;

  const _PreviewCompartilhar({
    required this.nome,
    required this.fatura,
    required this.grupos,
    required this.mes,
    this.onCompartilhar,
  });

  @override
  State<_PreviewCompartilhar> createState() => _PreviewCompartilharState();
}

class _PreviewCompartilharState extends State<_PreviewCompartilhar> {
  final Set<String> _expandidos = {};

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 6),
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview da Fatura',
            style: TextStyle(
              color: context.cores.texto,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.nome,
            style: TextStyle(color: context.cores.textoSuave, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1B2A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FATURA INDIVIDUAL',
                        style: TextStyle(
                          color: Color(0xFFA0B0C0),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatarMoeda(widget.fatura),
                        style: TextStyle(
                          color: context.cores.texto,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ...widget.grupos.map((grupo) {
                  final subtotal = grupo.compras.fold(
                    0.0,
                    (s, c) => s + c.valorIndividual,
                  );
                  final todasPagas =
                      grupo.compras.isNotEmpty &&
                      grupo.compras.every((c) => c.pagaNoMes(widget.mes));
                  final expandido = _expandidos.contains(grupo.banco.id);
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: Color(grupo.banco.cor).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Color(grupo.banco.cor).withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (expandido) {
                                _expandidos.remove(grupo.banco.id);
                              } else {
                                _expandidos.add(grupo.banco.id);
                              }
                            });
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    grupo.banco.nome.trim().isNotEmpty
                                        ? grupo.banco.nome
                                              .trim()
                                              .substring(0, 1)
                                              .toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      color: Color(grupo.banco.cor),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    grupo.banco.nome.toUpperCase(),
                                    style: TextStyle(
                                      color: context.cores.texto,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (todasPagas)
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF00C853),
                                    ),
                                    child: Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  formatarMoeda(subtotal),
                                  style: TextStyle(
                                    color: context.cores.texto,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  expandido
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: context.cores.textoSuave,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              formatarMoeda(subtotal),
                              style: TextStyle(
                                color: context.cores.texto,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (expandido) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                            child: Column(
                              children: [
                                ...grupo.compras.map((compra) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: compra.iconeArquivo != null
                                                ? Image.file(
                                                    File(compra.iconeArquivo!),
                                                    width: 28,
                                                    height: 28,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, _, _) => Icon(
                                                      compra.iconeChave != null
                                                          ? IconesCompra.iconePorChave(
                                                              compra.iconeChave,
                                                            )
                                                          : IconesCompra.iconePorDescricao(
                                                              compra.descricao,
                                                            ),
                                                      color: context
                                                          .cores
                                                          .textoSuave,
                                                      size: 14,
                                                    ),
                                                  )
                                                : Icon(
                                                    compra.iconeChave != null
                                                        ? IconesCompra.iconePorChave(
                                                            compra.iconeChave,
                                                          )
                                                        : IconesCompra.iconePorDescricao(
                                                            compra.descricao,
                                                          ),
                                                    color: context
                                                        .cores
                                                        .textoSuave,
                                                    size: 14,
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            compra.descricao,
                                            style: TextStyle(
                                              color: Color(0xFFE0E0E0),
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          formatarMoeda(compra.valorIndividual),
                                          style: TextStyle(
                                            color: context.cores.texto,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onCompartilhar?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: context.cores.primaria,
                foregroundColor: context.cores.texto,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Compartilhar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
