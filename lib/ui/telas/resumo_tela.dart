import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/fatura_view_model.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/elementos.dart';
import '../../ui/componentes/campo.dart';
import '../../ui/componentes/compra_item.dart';
import '../../ui/componentes/avatar_devedor.dart';
import '../../ui/componentes/banco_logo.dart';
import '../../ui/componentes/menu_compra.dart';
import '../../ui/componentes/cobranca_individual.dart';
import '../../ui/componentes/opcoes_banco.dart';
import '../../ui/componentes/carousel_bank_card.dart';
import '../../util/formatadores.dart';

class ResumoScreen extends StatefulWidget {
  final void Function(String?) onAdicionarCompra;
  final void Function(String) onDetalharComprador;
  final void Function(String) onEditarFaturaBanco;
  final void Function(String) onEditarBanco;

  const ResumoScreen({
    super.key,
    required this.onAdicionarCompra,
    required this.onDetalharComprador,
    required this.onEditarFaturaBanco,
    required this.onEditarBanco,
  });

  @override
  State<ResumoScreen> createState() => _ResumoScreenState();
}

class _ResumoScreenState extends State<ResumoScreen> {
  final Set<String> _expandidos = {};
  final Map<String, Set<String>> _selecao = {};
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context);
    final mes = vm.mesSelecionado;
    final totalFaturas = vm.totalRestanteBancosNoMes(mes);
    final totalRestante = vm.totalCartaoNoMes(mes);
    final termo = _busca.trim().toLowerCase();
    final comMovimento = vm.compradores
        .where((c) => vm.comprasDoCompradorNoMes(c.id, mes).isNotEmpty)
        .toList();
    final listaFiltrada = termo.isEmpty
        ? comMovimento
        : comMovimento.where((c) {
            if (c.nome.toLowerCase().contains(termo)) return true;
            return vm.comprasDoCompradorNoMes(c.id, mes).any((cp) {
              final b = vm.bancoPorId(cp.bancoId);
              return cp.descricao.toLowerCase().contains(termo) ||
                  (b?.nome.toLowerCase().contains(termo) ?? false);
            });
          }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 10, right: 10, top: 6, bottom: 80),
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
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.cores.primaria,
                  Color.lerp(
                      context.cores.primaria, Colors.black, 0.55)!,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: context.cores.primaria.withOpacity(0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text(
                      'FATURAS NO CARTÃO',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.credit_card,
                        color: Colors.white70, size: 18),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  formatarMoeda(totalFaturas),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.savings_outlined,
                          color: Colors.white70, size: 15),
                      const SizedBox(width: 6),
                      const Text(
                        'Restante a receber',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        formatarMoeda(totalRestante),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            onChanged: (v) => setState(() => _busca = v),
            style: TextStyle(color: context.cores.texto, fontSize: 15),
            decoration: campoCores('', hint: 'Buscar devedor ou compra')
                .copyWith(
              prefixIcon: Icon(Icons.search, color: context.cores.cinza),
            ),
          ),
          const SizedBox(height: 6),
          if (vm.bancos.isEmpty)
            const MensagemVazia('Nenhum banco cadastrado.')
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: vm.bancos.map((banco) {
                  final informada =
                      vm.faturaInformadaDoBancoNoMes(banco.id, mes);
                  final devedores =
                      vm.faturaDoBancoBrutoNoMes(banco.id, mes);
                  final devedoresPendentes =
                      vm.faturaDoBancoNoMes(banco.id, mes);
                  final diferenca = informada - devedores;
                  final saldo = informada > 0
                      ? (diferenca > 0 ? diferenca : 0.0)
                      : devedores;
                  final restante = informada > 0
                      ? (diferenca > 0 ? diferenca : 0.0)
                      : devedoresPendentes;
                  return CarouselBankCard(
                    banco: banco,
                    saldo: saldo,
                    restante: restante,
                    faturaInformada: informada,
                    status: vm.statusFatura(banco.id, mes),
                    onTap: () => widget.onEditarFaturaBanco(banco.id),
                    onLongPress: () => mostrarOpcoesBanco(
                      context,
                      vm,
                      banco,
                      onEditarBanco: () =>
                          widget.onEditarBanco(banco.id),
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 10),
          if (vm.compradores.isEmpty)
            const MensagemVazia(
                'Nenhum devedor cadastrado.\nAdicione na aba Devedores.')
          else if (listaFiltrada.isEmpty)
            MensagemVazia(termo.isEmpty
                ? 'Sem compras em ${rotuloMesLongo(mes)}.'
                : 'Nada encontrado para "$_busca".')
          else
            ...listaFiltrada.map((comprador) {
              final faturaDoMes =
                  vm.faturaDoCompradorNoMes(comprador.id, mes);
              final comprasMes =
                  vm.comprasDoCompradorNoMes(comprador.id, mes);
              final grupos = vm.agruparPorBanco(comprasMes);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.cores.texto.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: context.cores.texto.withOpacity(0.1)),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            widget.onDetalharComprador(comprador.id),
                        onLongPress: () =>
                            widget.onAdicionarCompra(comprador.nome),
                        child: Row(
                          children: [
                            AvatarDevedor(
                              comprador: comprador,
                              tamanho: 34,
                              raio: 10,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                comprador.nome.toUpperCase(),
                                style: TextStyle(
                                  color: context.cores.texto,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => mostrarCobrancaIndividual(
                                context,
                                nome: comprador.nome,
                                grupos: grupos,
                                valorTotal: faturaDoMes,
                                mes: mes,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(
                                Icons.pix,
                                color: Color(0xFF4DB6AC),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              decoration: BoxDecoration(
                                color: context.cores.sucesso,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              child: Text(
                                formatarMoeda(faturaDoMes),
                                style: TextStyle(
                                  color: context.cores.texto,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
          const SizedBox(height: 6),
                      if (grupos.isNotEmpty)
                        ...grupos.map((grupo) {
                          final qtd = grupo.compras.length;
                          final subtotal = grupo.compras.fold(
                              0.0, (s, c) => s + c.valorIndividual);
                          final todasPagas = grupo.compras.isNotEmpty &&
                              grupo.compras
                                  .every((c) => c.pagaNoMes(mes));
                          final grupoExpandido = termo.isNotEmpty
                              ? true
                              : _expandidos.contains(
                                  '${comprador.id}_${grupo.banco.id}');
                          final chaveGrupo =
                              '${comprador.id}_${grupo.banco.id}';
                          final selecionando =
                              _selecao.containsKey(chaveGrupo);
                          final marcados =
                              _selecao[chaveGrupo] ?? <String>{};
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 4),
                            decoration: BoxDecoration(
                              color: Color(grupo.banco.cor).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: Color(grupo.banco.cor).withOpacity(0.3),
                                  width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      final chave = '${comprador.id}_${grupo.banco.id}';
                                      if (grupoExpandido) {
                                        _expandidos.remove(chave);
                                      } else {
                                        _expandidos.add(chave);
                                      }
                                    });
                                  },
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    child: Row(
                                      children: [
                                        BancoLogo(
                                            banco: grupo.banco,
                                            tamanho: 22,
                                            raio: 6),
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
                                              color: context.cores.sucesso,
                                            ),
                                            child: Icon(
                                              Icons.check,
                                              color: context.cores.texto,
                                              size: 14,
                                            ),
                                          ),
                                        const SizedBox(width: 6),
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              if (selecionando) {
                                                _selecao.remove(chaveGrupo);
                                              } else {
                                                _selecao[chaveGrupo] =
                                                    <String>{};
                                                _expandidos.add(chaveGrupo);
                                              }
                                            });
                                          },
                                          padding: EdgeInsets.zero,
                                          constraints:
                                              const BoxConstraints(),
                                          icon: Icon(
                                            selecionando
                                                ? Icons.check_box
                                                : Icons
                                                    .check_box_outline_blank,
                                            color: selecionando
                                                ? context.cores.sucesso
                                                : context.cores.textoSuave,
                                            size: 18,
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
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
                                            if (!grupoExpandido)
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
                                          grupoExpandido
                                              ? Icons.keyboard_arrow_up
                                              : Icons.keyboard_arrow_down,
                                          color: context.cores.textoSuave,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (grupoExpandido)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        8, 0, 8, 4),
                                    child: Column(
                                      children: [
                                        ...grupo.compras.map((compra) {
                                          final item = CompraItem(
                                            compra: compra,
                                            banco: grupo.banco,
                                            paga: compra.pagaNoMes(mes),
                                            valorExibido:
                                                compra.valorIndividual,
                                            rotuloParcelaCustom:
                                                compra.quantidadeParcelas > 1
                                                    ? 'Parcela ${compra.parcelaNoMes(mes)} de ${compra.quantidadeParcelas}'
                                                    : 'Mensal',
                                            onPagaChanged: (paga) => vm
                                                .marcarPaga(
                                                    compra.id, mes, paga),
                                            onRemove: () =>
                                                vm.removerCompra(compra.id),
                                            onEdit: () =>
                                                editarCompraAcesso(
                                                    context, compra),
                                          );
                                          if (!selecionando) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.only(
                                                      bottom: 6),
                                              child: item,
                                            );
                                          }
                                          final marcado =
                                              marcados.contains(compra.id);
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 6),
                                            child: Row(
                                              children: [
                                                Checkbox(
                                                  value: marcado,
                                                  activeColor: context.cores.sucesso,
                                                  checkColor: Colors.white,
                                                  materialTapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  onChanged: (v) {
                                                    setState(() {
                                                      if (v == true) {
                                                        _selecao[chaveGrupo]!
                                                            .add(compra.id);
                                                      } else {
                                                        _selecao[chaveGrupo]!
                                                            .remove(compra.id);
                                                      }
                                                    });
                                                  },
                                                ),
                                                Expanded(child: item),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                        if (selecionando &&
                                            marcados.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 2),
                                            child: Row(
                                              children: [
                                                Text(
                                                  '${marcados.length} selecionada(s)',
                                                  style: TextStyle(
                                                    color: context.cores.textoSuave,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                                const Spacer(),
                                                TextButton(
                                                  onPressed: () {
                                                    vm.marcarPagas(
                                                        marcados, mes, true);
                                                    setState(() => _selecao
                                                        .remove(chaveGrupo));
                                                  },
                                                  child: Text(
                                                      'Marcar pagas',
                                                      style: TextStyle(
                                                          color:
                                                              context.cores.azulClaro)),
                                                ),
                                                TextButton(
                                                  onPressed: () => setState(
                                                      () => _selecao.remove(
                                                          chaveGrupo)),
                                                  child: Text('Limpar',
                                                      style: TextStyle(
                                                          color: context.cores.textoSuave)),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                      if (grupos.isEmpty)
                        Text(
                          'Sem compras em ${rotuloMesLongo(mes)}.',
                          style: TextStyle(
                            color: context.cores.textoSuave,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}
