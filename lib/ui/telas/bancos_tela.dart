import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/fatura_view_model.dart';
import '../../models/banco.dart';
import '../../models/modo_visualizacao.dart';
import '../../ui/tema.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/banco_logo.dart';
import '../../ui/componentes/opcoes_banco.dart';
import '../../util/formatadores.dart';

class BancosScreen extends StatelessWidget {
  final VoidCallback onNovoBanco;
  final void Function(String) onEditarBanco;
  final VoidCallback onConfiguracoes;

  const BancosScreen({
    super.key,
    required this.onNovoBanco,
    required this.onEditarBanco,
    required this.onConfiguracoes,
  });

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context);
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
                      'Bancos',
                      style: TextStyle(
                        color: context.cores.texto,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _menuVisualizacao(context, vm),
                  IconButton(
                    onPressed: onConfiguracoes,
                    icon: Icon(Icons.settings, color: context.cores.textoSuave),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Cada banco possui cor e ícone exclusivos, sem repetições.',
                style: TextStyle(
                  color: context.cores.texto.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: vm.bancos.isEmpty
              ? Center(
                  child: Text(
                    'Nenhum banco cadastrado.\nAdicione um novo banco.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.cores.texto.withValues(alpha: 0.54),
                      fontSize: 14,
                    ),
                  ),
                )
              : vm.modoBancos.ehGrade
              ? _grade(context, vm)
              : _lista(context, vm),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            height: 70,
            child: ElevatedButton(
              onPressed:
                  (vm.iconesDisponiveis.isNotEmpty &&
                      vm.coresDisponiveis.isNotEmpty)
                  ? onNovoBanco
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.cores.primaria,
                foregroundColor: context.cores.texto,
                disabledForegroundColor: context.cores.textoSuave,
                disabledBackgroundColor: context.cores.superficieElevada,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add),
                  SizedBox(width: 8),
                  Text(
                    'Novo Banco',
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
      icon: Icon(vm.modoBancos.icone, color: context.cores.textoSuave),
      onSelected: vm.definirModoBancos,
      itemBuilder: (_) => ModoVisualizacao.values.map((modo) {
        final ativo = modo == vm.modoBancos;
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

  Widget _lista(BuildContext context, FaturaViewModel vm) {
    return ListView.separated(
      padding: const EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 12),
      itemCount: vm.bancos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) =>
          _itemLista(context, vm, vm.bancos[index]),
    );
  }

  Widget _itemLista(BuildContext context, FaturaViewModel vm, Banco banco) {
    final status = vm.statusFatura(banco.id, vm.mesSelecionado);
    return Dismissible(
      key: Key(banco.id),
      direction: DismissDirection.startToEnd,
      background: Container(
        decoration: BoxDecoration(
          color: context.cores.perigoClaro.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.only(left: 18),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(Icons.delete_outline, color: context.cores.texto),
            const SizedBox(width: 6),
            Text('Remover', style: TextStyle(color: context.cores.texto)),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        _mostrarRemover(context, vm, banco);
        return false;
      },
      child: GestureDetector(
        onTap: () => onEditarBanco(banco.id),
        onLongPress: () => mostrarOpcoesBanco(
          context,
          vm,
          banco,
          onEditarBanco: () => onEditarBanco(banco.id),
        ),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Color(banco.cor),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(12),
          child: BancoListCard(
            banco: banco,
            fatura: formatarMoeda(vm.faturaDoBanco(banco.id)),
            status: status,
          ),
        ),
      ),
    );
  }

  Widget _grade(BuildContext context, FaturaViewModel vm) {
    final modo = vm.modoBancos;
    final proporcao = modo == ModoVisualizacao.gradeDetalhes
        ? 1.45
        : (modo == ModoVisualizacao.gradeImagem ? 0.9 : 0.95);
    return GridView.builder(
      padding: const EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: proporcao,
      ),
      itemCount: vm.bancos.length,
      itemBuilder: (context, index) =>
          _cardGrade(context, vm, vm.bancos[index]),
    );
  }

  Widget _statusChip(Color cor, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: cor,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _cardGrade(BuildContext context, FaturaViewModel vm, Banco banco) {
    final modo = vm.modoBancos;
    final corTexto = contrastePara(banco.cor);
    final fundo = Color.lerp(Color(banco.cor), Colors.black, 0.18)!;
    final status = vm.statusFatura(banco.id, vm.mesSelecionado);
    final fatura = formatarMoeda(vm.faturaDoBanco(banco.id));

    List<Widget> conteudo;
    if (!modo.mostrarDetalhes) {
      conteudo = [
        Expanded(
          child: Center(child: BancoLogo(banco: banco, tamanho: 64, raio: 16)),
        ),
        const SizedBox(height: 6),
        Text(
          banco.nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: corTexto,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        _statusChip(corTexto, status),
      ];
    } else if (!modo.mostrarImagem) {
      conteudo = [
        Text(
          banco.nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: corTexto,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        Text(
          fatura,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: corTexto,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        _statusChip(corTexto, status),
      ];
    } else {
      conteudo = [
        Row(
          children: [
            BancoLogo(banco: banco, tamanho: 40, raio: 11),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                banco.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: corTexto,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          fatura,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: corTexto,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        _statusChip(corTexto, status),
      ];
    }

    return GestureDetector(
      onTap: () => onEditarBanco(banco.id),
      onLongPress: () => mostrarOpcoesBanco(
        context,
        vm,
        banco,
        onEditarBanco: () => onEditarBanco(banco.id),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: conteudo,
        ),
      ),
    );
  }

  void _mostrarRemover(BuildContext context, FaturaViewModel vm, Banco banco) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cores.superficie,
        title: Text(
          'Excluir banco?',
          style: TextStyle(color: context.cores.texto),
        ),
        content: Text(
          'O banco ${banco.nome} será removido. As compras e faturas vinculadas a ele também serão apagadas. Os devedores serão mantidos.',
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
              vm.removerBanco(banco.id);
              Navigator.of(ctx).pop();
            },
            child: Text(
              'Excluir',
              style: TextStyle(color: context.cores.perigoClaro),
            ),
          ),
        ],
      ),
    );
  }
}

class BancoListCard extends StatelessWidget {
  final Banco banco;
  final String fatura;
  final String? status;

  const BancoListCard({
    super.key,
    required this.banco,
    required this.fatura,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final corTexto = contrastePara(banco.cor);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        BancoLogo(banco: banco, tamanho: 46, raio: 12),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                banco.nome,
                maxLines: 1,
                style: TextStyle(
                  color: corTexto,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (status != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: corTexto.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status!.toUpperCase(),
                    style: TextStyle(
                      color: corTexto,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Text(
          fatura,
          style: TextStyle(
            color: corTexto,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
