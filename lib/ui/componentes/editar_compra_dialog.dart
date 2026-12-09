import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/fatura_view_model.dart';
import '../../data/icones_compra.dart';
import '../../models/compra.dart';
import '../../models/mes.dart';
import '../../ui/tema.dart';
import '../../ui/temas.dart';
import '../../ui/componentes/banco_logo.dart';
import '../../ui/componentes/campo.dart';
import '../../ui/componentes/seletor_banco_dialog.dart';
import '../../ui/componentes/seletor_categoria.dart';
import '../../ui/componentes/seletor_icone_dialog.dart';
import '../../ui/componentes/seletor_mes.dart';
import '../../util/formatadores.dart';
import '../../util/currency_input_formatter.dart';
import '../../util/imagem_helper.dart';

class EditarCompraDialog extends StatefulWidget {
  final Compra compra;
  const EditarCompraDialog({super.key, required this.compra});

  @override
  State<EditarCompraDialog> createState() => _EditarCompraDialogState();
}

class _EditarCompraDialogState extends State<EditarCompraDialog> {
  late final TextEditingController _descricao;
  late final TextEditingController _valor;
  late final TextEditingController _parcelas;
  late final FocusNode _focoDescricao;
  late final FocusNode _focoValor;
  late final FocusNode _focoParcelas;
  late String? _bancoId;
  late String? _iconeChave;
  late String? _iconeArquivo;
  late String? _categoria;
  late bool _iconeManual;
  late bool _tinhaIcone;
  late Mes _mes;

  Future<void> _escolherImagemIcone() async {
    final caminho = await escolherImagemCortada(
      context,
      pasta: 'icones_compra',
      prefixo: 'compra',
    );
    if (caminho != null && mounted) {
      setState(() {
        _iconeArquivo = caminho;
        _iconeManual = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final c = widget.compra;
    _descricao = TextEditingController(text: c.descricao);
    _valor = TextEditingController(
      text: formatarMoeda(
        c.valorTotal,
      ).replaceAll('R\$', '').replaceAll(' ', ''),
    );
    _parcelas = TextEditingController(text: c.quantidadeParcelas.toString());
    _bancoId = c.bancoId;
    _iconeChave = c.iconeChave;
    _iconeArquivo = c.iconeArquivo;
    _categoria = c.categoria;
    _iconeManual = c.iconeChave != null || c.iconeArquivo != null;
    _tinhaIcone = c.iconeChave != null || c.iconeArquivo != null;
    _mes = c.data;
    _focoDescricao = FocusNode();
    _focoValor = FocusNode();
    _focoParcelas = FocusNode();
  }

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    _parcelas.dispose();
    _focoDescricao.dispose();
    _focoValor.dispose();
    _focoParcelas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<FaturaViewModel>(context);
    final bancoValido = vm.bancos.any((b) => b.id == _bancoId);
    if (_bancoId == null && vm.bancos.isNotEmpty) {
      _bancoId = vm.bancos.last.id;
    }

    return AlertDialog(
      backgroundColor: context.cores.superficie,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
      title: Text(
        'Editar compra',
        style: TextStyle(color: context.cores.texto),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Campo(
                'Descrição',
                TextField(
                  controller: _descricao,
                  focusNode: _focoDescricao,
                  style: TextStyle(color: context.cores.texto, fontSize: 16),
                  textCapitalization: TextCapitalization.sentences,
                  decoration: campoCores(''),
                  onChanged: (v) {
                    if (_iconeManual) return;
                    final auto = IconesCompra.chavePorDescricao(v);
                    if (auto != _iconeChave) {
                      setState(() => _iconeChave = auto);
                    }
                  },
                ),
                hint: 'Nome da compra',
                focusNode: _focoDescricao,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Campo(
                      'Valor (R\$)',
                      TextField(
                        controller: _valor,
                        focusNode: _focoValor,
                        style: TextStyle(
                          color: context.cores.texto,
                          fontSize: 16,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          BrazilianCurrencyInputFormatter(),
                        ],
                        decoration: campoCores(''),
                      ),
                      hint: 'Valor',
                      focusNode: _focoValor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Campo(
                      'Parcelas',
                      TextField(
                        controller: _parcelas,
                        focusNode: _focoParcelas,
                        style: TextStyle(
                          color: context.cores.texto,
                          fontSize: 16,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: campoCores(''),
                      ),
                      hint: 'Parcela',
                      focusNode: _focoParcelas,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Campo(
                'Cartão do lançamento',
                vm.bancos.isEmpty
                    ? Text(
                        'Cadastre um banco primeiro.',
                        style: TextStyle(
                          color: context.cores.textoSuave,
                          fontSize: 13,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              spacing: 8,
                              children: vm.bancos.map((banco) {
                                final selecionado = banco.id == _bancoId;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _bancoId = banco.id),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: selecionado
                                          ? Color(banco.cor)
                                          : context.cores.superficieElevada,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selecionado
                                            ? context.cores.texto
                                            : context.cores.texto.withValues(
                                                alpha: 0.12,
                                              ),
                                        width: 1.5,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        BancoLogo(
                                          banco: banco,
                                          tamanho: 30,
                                          raio: 8,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          banco.nome,
                                          style: TextStyle(
                                            color: selecionado
                                                ? contrastePara(banco.cor)
                                                : context.cores.texto,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              final id = await mostrarSeletorBanco(
                                context,
                                bancos: vm.bancos,
                                atual: _bancoId,
                              );
                              if (id != null) {
                                setState(() => _bancoId = id);
                              }
                            },
                            icon: Icon(
                              Icons.grid_view,
                              color: context.cores.azulClaro,
                              size: 16,
                            ),
                            label: Text(
                              'Ver todos em grade',
                              style: TextStyle(
                                color: context.cores.azulClaro,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 10),
              Campo(
                'Categoria',
                SeletorCategoria(
                  selecionada: _categoria,
                  onChanged: (categoria) =>
                      setState(() => _categoria = categoria),
                ),
              ),
              const SizedBox(height: 10),
              Campo(
                'Ícone da compra',
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 6,
                    children: [
                      ...IconesCompra.DISPONIVEIS.map((item) {
                        final selecionado = item['chave'] == _iconeChave;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _iconeChave = item['chave'] as String;
                            _iconeManual = true;
                          }),
                          child: SizedBox(
                            width: 60,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: selecionado
                                        ? context.cores.primaria
                                        : context.cores.superficieElevada,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: selecionado
                                          ? context.cores.texto
                                          : context.cores.texto.withValues(
                                              alpha: 0.12,
                                            ),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    item['icone'] as IconData,
                                    color: context.cores.texto,
                                    size: 20,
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
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  if (_iconeArquivo != null) ...[
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(_iconeArquivo!),
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _iconeArquivo = null;
                              if (!_tinhaIcone) {
                                _iconeManual = false;
                                _iconeChave = IconesCompra.chavePorDescricao(
                                  _descricao.text,
                                );
                              }
                            }),
                            child: Container(
                              decoration: BoxDecoration(
                                color: context.cores.perigo,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                color: context.cores.texto,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _escolherImagemIcone,
                    icon: Icon(
                      Icons.photo_library,
                      color: context.cores.azulClaro,
                      size: 16,
                    ),
                    label: Text(
                      'Galeria',
                      style: TextStyle(
                        color: context.cores.azulClaro,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final chave = await mostrarSeletorIcone(
                        context,
                        _iconeChave,
                      );
                      if (chave != null) {
                        setState(() {
                          _iconeChave = chave;
                          _iconeManual = true;
                        });
                      }
                    },
                    icon: Icon(
                      Icons.grid_view,
                      color: context.cores.azulClaro,
                      size: 16,
                    ),
                    label: Text(
                      'Ver todos',
                      style: TextStyle(
                        color: context.cores.azulClaro,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CampoMes(valor: _mes, onChanged: (m) => setState(() => _mes = m)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancelar',
            style: TextStyle(color: context.cores.textoSuave),
          ),
        ),
        TextButton(
          onPressed: vm.bancos.isEmpty || !bancoValido
              ? null
              : () {
                  final v = valorDeEntradaBr(_valor.text);
                  final p = int.tryParse(_parcelas.text) ?? 0;
                  if (_descricao.text.trim().isEmpty ||
                      v <= 0 ||
                      p < 1 ||
                      _bancoId == null) {
                    return;
                  }
                  if (_iconeArquivo != null) {
                    vm.editarCompra(
                      widget.compra.id,
                      descricao: _descricao.text.trim(),
                      valorIndividual: v / p,
                      quantidadeParcelas: p,
                      bancoId: _bancoId!,
                      data: _mes,
                      iconeArquivo: _iconeArquivo,
                      categoria: _categoria,
                      limparCategoria: _categoria == null,
                    );
                  } else if (_iconeChave != null) {
                    vm.editarCompra(
                      widget.compra.id,
                      descricao: _descricao.text.trim(),
                      valorIndividual: v / p,
                      quantidadeParcelas: p,
                      bancoId: _bancoId!,
                      data: _mes,
                      iconeChave: _iconeChave,
                      categoria: _categoria,
                      limparCategoria: _categoria == null,
                    );
                  } else {
                    vm.editarCompra(
                      widget.compra.id,
                      descricao: _descricao.text.trim(),
                      valorIndividual: v / p,
                      quantidadeParcelas: p,
                      bancoId: _bancoId!,
                      data: _mes,
                      limparIcone: _tinhaIcone,
                      categoria: _categoria,
                      limparCategoria: _categoria == null,
                    );
                  }
                  Navigator.of(context).pop();
                },
          child: Text(
            'Salvar',
            style: TextStyle(color: context.cores.azulClaro),
          ),
        ),
      ],
    );
  }
}
