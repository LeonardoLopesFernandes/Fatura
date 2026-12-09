import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/categorias.dart';
import '../../data/fatura_view_model.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/elementos.dart';
import '../../util/formatadores.dart';

class EstatisticasScreen extends StatelessWidget {
  final VoidCallback onVoltar;

  const EstatisticasScreen({super.key, required this.onVoltar});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context);
    final mes = vm.mesSelecionado;
    final meses = List.generate(6, (i) => mes.maisMeses(i - 5));
    final totais = [for (final m in meses) vm.totalFaturasBrutoNoMes(m)];
    final maximo = totais.fold(0.0, (a, b) => a > b ? a : b);

    final brutoMes = vm.totalFaturasBrutoNoMes(mes);
    final pendenteMes = vm.totalCartaoNoMes(mes);
    final pagoMes = brutoMes - pendenteMes;
    final anteriorMes = mes.maisMeses(-1);
    final brutoAnterior = vm.totalFaturasBrutoNoMes(anteriorMes);
    final variacao = brutoAnterior > 0
        ? (brutoMes - brutoAnterior) / brutoAnterior * 100
        : null;
    final porCategoria = vm.totaisPorCategoriaNoMes(mes);
    final anteriorPorCategoria = vm.totaisPorCategoriaNoMes(anteriorMes);
    final categorias = porCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
          'Estatísticas',
          style: TextStyle(
            color: context.cores.texto,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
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
            const SizedBox(height: 10),
            const TituloSecao('Últimos 6 meses'),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: context.cores.texto.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.cores.texto.withValues(alpha: 0.1),
                ),
              ),
              padding: const EdgeInsets.all(10),
              child: SizedBox(
                height: 150,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < meses.length; i++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              formatarMoedaAbrev(totais[i]),
                              maxLines: 1,
                              style: TextStyle(
                                color: context.cores.textoSuave,
                                fontSize: 9,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              height: maximo <= 0
                                  ? 4
                                  : 4 + 90 * (totais[i] / maximo),
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              decoration: BoxDecoration(
                                color: meses[i] == mes
                                    ? context.cores.primaria
                                    : context.cores.texto.withValues(
                                        alpha: 0.25,
                                      ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              nomeMesCurto(meses[i].mes),
                              style: TextStyle(
                                color: meses[i] == mes
                                    ? context.cores.texto
                                    : context.cores.textoSuave,
                                fontSize: 10,
                                fontWeight: meses[i] == mes
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const TituloSecao('Situação do mês'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _CartaoNumero(
                    'Total',
                    formatarMoeda(brutoMes),
                    context.cores.primaria,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CartaoNumero(
                    'Pago',
                    formatarMoeda(pagoMes),
                    context.cores.sucesso,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CartaoNumero(
                    'A receber',
                    formatarMoeda(pendenteMes),
                    context.cores.perigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              variacao == null
                  ? (brutoMes > 0
                        ? 'Sem base no mês anterior para comparar.'
                        : 'Nenhuma compra neste mês.')
                  : '${variacao >= 0 ? '+' : ''}${variacao.toStringAsFixed(0)}% em relação a ${rotuloMesLongo(anteriorMes)}',
              style: TextStyle(
                color: variacao == null
                    ? context.cores.textoSuave
                    : (variacao > 0
                          ? context.cores.perigoClaro
                          : context.cores.sucesso),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            const TituloSecao('Por banco no mês'),
            const SizedBox(height: 8),
            if (vm.bancos.isEmpty)
              const MensagemVazia('Nenhum banco cadastrado.')
            else
              ...vm.bancos.map((banco) {
                final total = vm.faturaDoBancoBrutoNoMes(banco.id, mes);
                final fracao = brutoMes <= 0
                    ? 0.0
                    : (total / brutoMes).clamp(0.0, 1.0);
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: Color(banco.cor).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Color(banco.cor).withValues(alpha: 0.3),
                    ),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              banco.nome.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.cores.texto,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            formatarMoeda(total),
                            style: TextStyle(
                              color: context.cores.texto,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: fracao,
                          minHeight: 7,
                          backgroundColor: context.cores.texto.withValues(
                            alpha: 0.1,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(banco.cor),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 10),
            const TituloSecao('Por categoria no mês'),
            const SizedBox(height: 8),
            if (categorias.isEmpty)
              const MensagemVazia('Nenhuma compra neste mês.')
            else
              ...categorias.map((entrada) {
                final categoria = Categorias.porChave(entrada.key);
                final nome = categoria?.nome ?? 'Sem categoria';
                final cor = categoria != null
                    ? Color(categoria.cor)
                    : context.cores.textoSuave;
                final icone = categoria?.icone ?? Icons.category_outlined;
                final anteriorCat = anteriorPorCategoria[entrada.key] ?? 0.0;
                final variacaoCat = anteriorCat > 0
                    ? (entrada.value - anteriorCat) / anteriorCat * 100
                    : null;
                final fracao = brutoMes <= 0
                    ? 0.0
                    : (entrada.value / brutoMes).clamp(0.0, 1.0);
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: cor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cor.withValues(alpha: 0.28)),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: cor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(icone, size: 15, color: cor),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              nome.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: context.cores.texto,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            formatarMoeda(entrada.value),
                            style: TextStyle(
                              color: context.cores.texto,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${(fracao * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: context.cores.textoSuave,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: fracao,
                          minHeight: 6,
                          backgroundColor: context.cores.texto.withValues(
                            alpha: 0.1,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(cor),
                        ),
                      ),
                      if (variacaoCat != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${variacaoCat >= 0 ? '+' : ''}${variacaoCat.toStringAsFixed(0)}% vs ${nomeMesCurto(anteriorMes.mes)}',
                          style: TextStyle(
                            color: variacaoCat > 0
                                ? context.cores.perigoClaro
                                : context.cores.sucesso,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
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
    );
  }
}

class _CartaoNumero extends StatelessWidget {
  final String rotulo;
  final String valor;
  final Color cor;

  const _CartaoNumero(this.rotulo, this.valor, this.cor);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cores.texto,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: TextStyle(color: context.cores.cinza, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: cor,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
