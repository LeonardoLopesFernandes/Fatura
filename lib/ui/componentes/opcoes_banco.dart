import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/fatura_view_model.dart';
import '../../models/banco.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/banco_logo.dart';
import '../../ui/componentes/campo.dart';
import '../../util/currency_input_formatter.dart';
import '../../util/formatadores.dart';
import '../../util/imagem_helper.dart';

Future<void> mostrarOpcoesBanco(
  BuildContext context,
  FaturaViewModel vm,
  Banco banco, {
  VoidCallback? onEditarBanco,
}) async {
  final acao = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.cores.superficie,
    builder: (sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(top: 8, bottom: 10),
                decoration: BoxDecoration(
                  color: context.cores.texto.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    BancoLogo(banco: banco, tamanho: 42, raio: 11),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            banco.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.cores.texto,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Fatura do mês: ${formatarMoeda(vm.faturaInformadaDoBancoNoMes(banco.id, vm.mesSelecionado))}',
                            style: TextStyle(
                              color: context.cores.textoSuave,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (onEditarBanco != null)
                ListTile(
                  leading: Icon(Icons.tune, color: context.cores.texto),
                  title: Text(
                    'Editar banco completo',
                    style: TextStyle(color: context.cores.texto),
                  ),
                  subtitle: Text(
                    'Cor, ícone, Pix e vencimento',
                    style: TextStyle(
                      color: context.cores.textoSuave,
                      fontSize: 12,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop('editar'),
                ),
              ListTile(
                leading: Icon(
                  Icons.drive_file_rename_outline,
                  color: context.cores.texto,
                ),
                title: Text(
                  'Mudar nome',
                  style: TextStyle(color: context.cores.texto),
                ),
                onTap: () => Navigator.of(sheetContext).pop('renomear'),
              ),
              ListTile(
                leading: Icon(Icons.receipt_long, color: context.cores.texto),
                title: Text(
                  'Mudar valor da fatura',
                  style: TextStyle(color: context.cores.texto),
                ),
                subtitle: Text(
                  rotuloMesLongo(vm.mesSelecionado),
                  style: TextStyle(
                    color: context.cores.textoSuave,
                    fontSize: 12,
                  ),
                ),
                onTap: () => Navigator.of(sheetContext).pop('fatura'),
              ),
              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: context.cores.texto,
                ),
                title: Text(
                  'Mudar logo',
                  style: TextStyle(color: context.cores.texto),
                ),
                subtitle: Text(
                  'Escolher uma imagem da galeria',
                  style: TextStyle(
                    color: context.cores.textoSuave,
                    fontSize: 12,
                  ),
                ),
                onTap: () => Navigator.of(sheetContext).pop('logo'),
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: context.cores.perigoClaro,
                ),
                title: Text(
                  'Excluir banco',
                  style: TextStyle(color: context.cores.perigoClaro),
                ),
                subtitle: Text(
                  'Remove também compras e faturas deste banco',
                  style: TextStyle(
                    color: context.cores.textoSuave,
                    fontSize: 12,
                  ),
                ),
                onTap: () => Navigator.of(sheetContext).pop('excluir'),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      );
    },
  );

  if (acao == null || !context.mounted) return;

  switch (acao) {
    case 'editar':
      onEditarBanco?.call();
      break;
    case 'renomear':
      await _renomear(context, vm, banco);
      break;
    case 'fatura':
      await _alterarFatura(context, vm, banco);
      break;
    case 'logo':
      await _alterarLogo(context, vm, banco);
      break;
    case 'excluir':
      await _confirmarExcluir(context, vm, banco);
      break;
  }
}

Future<void> _renomear(
  BuildContext context,
  FaturaViewModel vm,
  Banco banco,
) async {
  final controller = TextEditingController(text: banco.nome);
  final nome = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: context.cores.superficie,
      title: Text(
        'Mudar nome do banco',
        style: TextStyle(color: context.cores.texto),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: TextStyle(color: context.cores.texto, fontSize: 16),
        textCapitalization: TextCapitalization.words,
        decoration: campoCores('Nome do banco'),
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
          onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
          child: Text(
            'Salvar',
            style: TextStyle(color: context.cores.azulClaro),
          ),
        ),
      ],
    ),
  );
  controller.dispose();
  if (nome == null || nome.isEmpty || nome == banco.nome) return;
  _atualizarBanco(vm, banco, nome: nome);
}

Future<void> _alterarFatura(
  BuildContext context,
  FaturaViewModel vm,
  Banco banco,
) async {
  final atual = vm.faturaInformadaDoBancoNoMes(banco.id, vm.mesSelecionado);
  final controller = TextEditingController(
    text: atual > 0
        ? formatarMoeda(atual).replaceAll('R\$', '').replaceAll(' ', '')
        : '',
  );
  final valor = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: context.cores.superficie,
      title: Text(
        'Valor da fatura',
        style: TextStyle(color: context.cores.texto),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotuloMesLongo(vm.mesSelecionado),
            style: TextStyle(color: context.cores.textoSuave, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(color: context.cores.texto, fontSize: 18),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              BrazilianCurrencyInputFormatter(),
            ],
            decoration: campoCores('', hint: 'R\$ 0,00'),
          ),
        ],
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
          onPressed: () =>
              Navigator.of(ctx).pop(valorDeEntradaBr(controller.text)),
          child: Text(
            'Salvar',
            style: TextStyle(color: context.cores.azulClaro),
          ),
        ),
      ],
    ),
  );
  controller.dispose();
  if (valor == null) return;
  vm.definirFaturaDoBancoNoMes(banco.id, vm.mesSelecionado, valor);
}

Future<void> _alterarLogo(
  BuildContext context,
  FaturaViewModel vm,
  Banco banco,
) async {
  final caminho = await escolherImagemCortada(
    context,
    pasta: 'icones',
    prefixo: 'logo',
  );
  if (caminho == null || !context.mounted) return;
  try {
    vm.atualizarBanco(
      id: banco.id,
      nome: banco.nome,
      cor: banco.cor,
      iconeChave: banco.iconeChave,
      caminhoImagem: caminho,
      chavePix: banco.chavePix,
      diaVencimento: banco.diaVencimento,
      diaFechamento: banco.diaFechamento,
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível atualizar o logo.')),
      );
    }
  }
}

void _atualizarBanco(FaturaViewModel vm, Banco banco, {String? nome}) {
  vm.atualizarBanco(
    id: banco.id,
    nome: nome ?? banco.nome,
    cor: banco.cor,
    iconeChave: banco.iconeChave,
    chavePix: banco.chavePix,
    diaVencimento: banco.diaVencimento,
    diaFechamento: banco.diaFechamento,
  );
}

Future<void> _confirmarExcluir(
  BuildContext context,
  FaturaViewModel vm,
  Banco banco,
) async {
  final ok = await showDialog<bool>(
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
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            'Cancelar',
            style: TextStyle(color: context.cores.textoSuave),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            'Excluir',
            style: TextStyle(color: context.cores.perigoClaro),
          ),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  vm.removerBanco(banco.id);
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('${banco.nome} removido.')));
}
