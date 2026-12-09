import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/avatares.dart';
import '../../data/fatura_view_model.dart';
import '../../models/comprador.dart';
import '../../models/modo_visualizacao.dart';
import '../../ui/tema.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/avatar_devedor.dart';
import '../../ui/componentes/campo.dart';
import '../../ui/componentes/cobranca_individual.dart';
import '../../util/formatadores.dart';
import '../../util/imagem_helper.dart';

class NovoDevedorSheet extends StatefulWidget {
  const NovoDevedorSheet({super.key});

  @override
  State<NovoDevedorSheet> createState() => _NovoDevedorSheetState();
}

class _NovoDevedorSheetState extends State<NovoDevedorSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context, listen: false);
    return Container(
      color: context.cores.superficie,
      padding: EdgeInsets.only(
        left: 14,
        right: 14,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 14,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Novo Devedor',
            style: TextStyle(
              color: context.cores.texto,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            style: TextStyle(color: context.cores.texto, fontSize: 16),
            decoration: campoCores(
              'Nome do devedor',
              hint: 'Ex.: Carlos, Ana…',
            ),
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) => _confirmar(vm, context),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => _confirmar(vm, context),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.cores.primaria,
                foregroundColor: context.cores.texto,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Adicionar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmar(FaturaViewModel vm, BuildContext context) {
    final nome = _controller.text.trim();
    if (nome.isEmpty) return;
    vm.adicionarComprador(nome);
    Navigator.of(context).pop();
  }
}

class DevedoresScreen extends StatefulWidget {
  final void Function(String) onAdicionarCompra;
  final void Function(String) onDetalharComprador;
  final VoidCallback onConfiguracoes;

  const DevedoresScreen({
    super.key,
    required this.onAdicionarCompra,
    required this.onDetalharComprador,
    required this.onConfiguracoes,
  });

  @override
  State<DevedoresScreen> createState() => _DevedoresScreenState();
}

class _DevedoresScreenState extends State<DevedoresScreen> {
  final _filtro = TextEditingController();

  @override
  void dispose() {
    _filtro.dispose();
    super.dispose();
  }

  Future<void> _escolherFoto(FaturaViewModel vm, Comprador comprador) async {
    final destino = await escolherImagemCortada(
      context,
      pasta: 'avatares',
      prefixo: 'avatar',
    );
    if (destino == null) return;
    vm.atualizarComprador(comprador.id, avatarArquivo: destino);
  }

  void _mostrarAvatar(
    BuildContext context,
    FaturaViewModel vm,
    Comprador comprador,
  ) {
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
              'Avatar de ${comprador.nome}',
              style: TextStyle(
                color: context.cores.texto,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _escolherFoto(vm, comprador);
                    },
                    icon: Icon(
                      Icons.photo_library,
                      color: context.cores.texto,
                      size: 18,
                    ),
                    label: Text(
                      'Galeria',
                      style: TextStyle(color: context.cores.texto),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: context.cores.texto.withValues(alpha: 0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      vm.atualizarComprador(comprador.id, limparAvatar: true);
                    },
                    icon: Icon(
                      Icons.delete_outline,
                      color: context.cores.perigoClaro,
                      size: 18,
                    ),
                    label: Text(
                      'Remover',
                      style: TextStyle(color: context.cores.perigoClaro),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: context.cores.texto.withValues(alpha: 0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.8,
              ),
              itemCount: Avatares.DISPONIVEIS.length,
              itemBuilder: (_, i) {
                final item = Avatares.DISPONIVEIS[i];
                final selecionado = item['chave'] == comprador.avatarChave;
                return GestureDetector(
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    vm.atualizarComprador(
                      comprador.id,
                      avatarChave: item['chave'] as String,
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: selecionado
                              ? context.cores.primaria
                              : context.cores.superficieElevada,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selecionado
                                ? context.cores.texto
                                : context.cores.texto.withValues(alpha: 0.12),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          item['icone'] as IconData,
                          color: context.cores.texto,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item['label'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selecionado
                              ? context.cores.texto
                              : context.cores.textoSuave,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context);
    final termo = _filtro.text.trim().toLowerCase();
    final compradores = termo.isEmpty
        ? vm.compradores
        : vm.compradores
              .where((c) => c.nome.toLowerCase().contains(termo))
              .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 12,
            right: 12,
            top: 4,
            bottom: 6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Devedores',
                      style: TextStyle(
                        color: context.cores.texto,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _menuVisualizacao(context, vm),
                  IconButton(
                    onPressed: widget.onConfiguracoes,
                    icon: Icon(Icons.settings, color: context.cores.textoSuave),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Cadastre quem usa o cartão e consulte as faturas individuais.',
                style: TextStyle(
                  color: context.cores.texto.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _filtro,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: context.cores.texto, fontSize: 16),
                decoration: campoCores('', hint: 'Buscar devedor').copyWith(
                  prefixIcon: Icon(Icons.search, color: context.cores.cinza),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: compradores.isEmpty
              ? Center(
                  child: Text(
                    vm.compradores.isEmpty
                        ? 'Nenhum devedor cadastrado.\nToque no botão abaixo.'
                        : 'Nenhum devedor encontrado.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.cores.texto.withValues(alpha: 0.54),
                      fontSize: 14,
                    ),
                  ),
                )
              : vm.modoDevedores.ehGrade
              ? _grade(context, vm, compradores)
              : _lista(context, vm, compradores),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => showModalBottomSheet(
                context: context,
                backgroundColor: context.cores.superficie,
                builder: (_) => const NovoDevedorSheet(),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.cores.primaria,
                foregroundColor: context.cores.texto,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add),
                  SizedBox(width: 8),
                  Text(
                    'Novo Devedor',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _menuVisualizacao(BuildContext context, FaturaViewModel vm) {
    return PopupMenuButton<ModoVisualizacao>(
      tooltip: 'Visualização',
      color: context.cores.superficieElevada,
      icon: Icon(vm.modoDevedores.icone, color: context.cores.textoSuave),
      onSelected: vm.definirModoDevedores,
      itemBuilder: (_) => ModoVisualizacao.values.map((modo) {
        final ativo = modo == vm.modoDevedores;
        return PopupMenuItem<ModoVisualizacao>(
          value: modo,
          child: Row(
            children: [
              Icon(
                modo.icone,
                size: 18,
                color: ativo
                    ? context.cores.primaria
                    : context.cores.textoSuave,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  modo.rotulo,
                  style: TextStyle(color: context.cores.texto, fontSize: 13),
                ),
              ),
              if (ativo)
                Icon(Icons.check, size: 16, color: context.cores.primaria),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _lista(
    BuildContext context,
    FaturaViewModel vm,
    List<Comprador> compradores,
  ) {
    return ListView.separated(
      padding: const EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 12),
      itemCount: compradores.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) =>
          _cardLista(context, vm, compradores[index]),
    );
  }

  Widget _cardLista(
    BuildContext context,
    FaturaViewModel vm,
    Comprador comprador,
  ) {
    final banco = vm.bancoPrincipalDoComprador(comprador.id);
    final corBanco = banco != null ? Color(banco.cor) : context.cores.primaria;
    final fundo = Color.alphaBlend(
      corBanco.withValues(alpha: 0.28),
      context.cores.superficie,
    );
    final totalCompras = vm.comprasDoComprador(comprador.id).length;
    final fatura = vm.faturaDoComprador(comprador.id);
    return GestureDetector(
      onTap: () => widget.onAdicionarCompra(comprador.nome),
      onLongPress: () => widget.onDetalharComprador(comprador.id),
      child: Container(
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _mostrarAvatar(context, vm, comprador),
              child: AvatarDevedor(
                comprador: comprador,
                tamanho: 48,
                raio: 14,
                corFundo: banco != null ? Color(banco.cor) : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    comprador.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.cores.texto,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$totalCompras compra(s)${banco != null ? ' · ${banco.nome}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.cores.textoFraco,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: corBanco,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                formatarMoeda(fatura),
                style: TextStyle(
                  color: contrastePara(banco?.cor ?? 0xFF2563EB),
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 2),
            IconButton(
              onPressed: () => _cobrar(context, vm, comprador),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'Cobrança individual',
              icon: const Icon(Icons.pix, color: Color(0xFF4DB6AC), size: 18),
            ),
            Icon(
              Icons.chevron_right,
              color: context.cores.texto.withValues(alpha: 0.38),
            ),
          ],
        ),
      ),
    );
  }

  Widget _grade(
    BuildContext context,
    FaturaViewModel vm,
    List<Comprador> compradores,
  ) {
    final modo = vm.modoDevedores;
    final proporcao = modo == ModoVisualizacao.gradeDetalhes
        ? 1.5
        : (modo == ModoVisualizacao.gradeImagem ? 0.85 : 0.95);
    return GridView.builder(
      padding: const EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: proporcao,
      ),
      itemCount: compradores.length,
      itemBuilder: (context, index) =>
          _cardGrade(context, vm, compradores[index]),
    );
  }

  Widget _cardGrade(
    BuildContext context,
    FaturaViewModel vm,
    Comprador comprador,
  ) {
    final modo = vm.modoDevedores;
    final banco = vm.bancoPrincipalDoComprador(comprador.id);
    final corBanco = banco != null ? Color(banco.cor) : context.cores.primaria;
    final fundo = Color.alphaBlend(
      corBanco.withValues(alpha: 0.22),
      context.cores.superficie,
    );
    final fatura = vm.faturaDoComprador(comprador.id);
    final totalCompras = vm.comprasDoComprador(comprador.id).length;
    return GestureDetector(
      onTap: () => widget.onAdicionarCompra(comprador.nome),
      onLongPress: () => widget.onDetalharComprador(comprador.id),
      child: Container(
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: context.cores.texto.withValues(alpha: 0.06),
          ),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (modo.mostrarImagem) ...[
              Center(
                child: AvatarDevedor(
                  comprador: comprador,
                  tamanho: modo.mostrarDetalhes ? 52 : 72,
                  raio: 16,
                  corFundo: banco != null ? Color(banco.cor) : null,
                ),
              ),
              const SizedBox(height: 6),
            ],
            if (modo.mostrarDetalhes) ...[
              Text(
                comprador.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.cores.texto,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$totalCompras compra(s)${banco != null ? ' · ${banco.nome}' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.cores.textoFraco, fontSize: 10),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      formatarMoeda(fatura),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.cores.texto,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _cobrar(context, vm, comprador),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.pix,
                        color: Color(0xFF4DB6AC),
                        size: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const Spacer(),
              Text(
                comprador.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.cores.texto,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatarMoeda(fatura),
                style: TextStyle(color: context.cores.textoSuave, fontSize: 10),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _cobrar(BuildContext context, FaturaViewModel vm, Comprador comprador) {
    final mes = vm.mesSelecionado;
    final grupos = vm.agruparPorBanco(
      vm.comprasDoCompradorNoMes(comprador.id, mes),
    );
    final valor = vm.faturaDoCompradorNoMes(comprador.id, mes);
    mostrarCobrancaIndividual(
      context,
      nome: comprador.nome,
      grupos: grupos,
      valorTotal: valor,
      mes: mes,
    );
  }
}
