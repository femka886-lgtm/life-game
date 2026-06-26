import 'package:flutter/material.dart';

import '../models/shop_item.dart';

class ShopItemCard extends StatelessWidget {
  const ShopItemCard({
    super.key,
    required this.item,
    required this.purchaseCount,
    required this.canBuy,
    required this.onBuy,
  });

  final ShopItem item;
  final int purchaseCount;
  final bool canBuy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: canBuy
              ? const Color(0xFF4F46E5).withOpacity(0.15)
              : const Color(0xFFE6EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: canBuy
                ? const Color(0xFF4F46E5).withOpacity(0.06)
                : Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: canBuy
                      ? const Color(0xFFEEF2FF)
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: canBuy
                      ? const Color(0xFF4F46E5)
                      : const Color(0xFF111827),
                ),
              ),
              const Spacer(),
              Text(
                'Куплено: $purchaseCount',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Color(0xFF6B7280),
            ),
          ),
          const Spacer(),
          Text(
            '${item.price} мин. отдыха',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: canBuy ? onBuy : null,
              style: FilledButton.styleFrom(
                backgroundColor: canBuy
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFFE5E7EB),
                foregroundColor: canBuy
                    ? Colors.white
                    : const Color(0xFF9CA3AF),
                elevation: 0,
              ),
              child: Text(canBuy ? 'Купить' : 'Не хватает'),
            ),
          ),
        ],
      ),
    );
  }
}
