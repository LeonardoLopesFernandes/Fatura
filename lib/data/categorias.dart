import 'package:flutter/material.dart';

class CategoriaCompra {
  final String chave;
  final String nome;
  final IconData icone;
  final int cor;

  const CategoriaCompra(this.chave, this.nome, this.icone, this.cor);
}

class Categorias {
  static const List<CategoriaCompra> DISPONIVEIS = [
    CategoriaCompra('alimentacao', 'Alimentação', Icons.restaurant, 0xFFF97316),
    CategoriaCompra(
      'supermercado',
      'Supermercado',
      Icons.shopping_cart,
      0xFFF59E0B,
    ),
    CategoriaCompra(
      'transporte',
      'Transporte',
      Icons.directions_car,
      0xFF3B82F6,
    ),
    CategoriaCompra(
      'combustivel',
      'Combustível',
      Icons.local_gas_station,
      0xFFD97706,
    ),
    CategoriaCompra('moradia', 'Moradia', Icons.home, 0xFF8B5CF6),
    CategoriaCompra('saude', 'Saúde', Icons.favorite, 0xFFEF4444),
    CategoriaCompra('farmacia', 'Farmácia', Icons.medication, 0xFFE11D48),
    CategoriaCompra('educacao', 'Educação', Icons.school, 0xFF06B6D4),
    CategoriaCompra('lazer', 'Lazer', Icons.sports_esports, 0xFFEC4899),
    CategoriaCompra('viagem', 'Viagem', Icons.flight, 0xFF0EA5E9),
    CategoriaCompra('compras', 'Compras', Icons.shopping_bag, 0xFFEAB308),
    CategoriaCompra('vestuario', 'Vestuário', Icons.checkroom, 0xFFD946EF),
    CategoriaCompra('eletronicos', 'Eletrônicos', Icons.devices, 0xFF64748B),
    CategoriaCompra('presentes', 'Presentes', Icons.card_giftcard, 0xFFF43F5E),
    CategoriaCompra(
      'assinaturas',
      'Assinaturas',
      Icons.subscriptions,
      0xFF7C3AED,
    ),
    CategoriaCompra('servicos', 'Serviços', Icons.build, 0xFF14B8A6),
    CategoriaCompra('pet', 'Pet', Icons.pets, 0xFFA16207),
    CategoriaCompra('seguros', 'Seguros', Icons.shield, 0xFF0D9488),
    CategoriaCompra('impostos', 'Impostos', Icons.receipt_long, 0xFF6B7280),
    CategoriaCompra('academia', 'Academia', Icons.fitness_center, 0xFF84CC16),
    CategoriaCompra('beleza', 'Beleza', Icons.spa, 0xFFF472B6),
    CategoriaCompra('outros', 'Outros', Icons.category, 0xFF94A3B8),
  ];

  static CategoriaCompra? porChave(String? chave) {
    if (chave == null) return null;
    for (final categoria in DISPONIVEIS) {
      if (categoria.chave == chave) return categoria;
    }
    return null;
  }

  static String nomeDe(String? chave) =>
      porChave(chave)?.nome ?? 'Sem categoria';
}
