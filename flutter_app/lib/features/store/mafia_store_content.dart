import '../demo/demo_player_state.dart';
import 'package:flutter/material.dart';

const _storePurple = Color(0xFF9B5CFF);
const _storeGold = Color(0xFFFFD166);
const _storePanel = Color(0xFF171220);

enum _StoreCategory { all, avatars, frames, badges, stickers, gifts }

class _StoreProduct {
  const _StoreProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.icon,
    required this.colors,
    this.featured = false,
  });
  final String id;
  final String name;
  final String description;
  final int price;
  final _StoreCategory category;
  final IconData icon;
  final List<Color> colors;
  final bool featured;
}

class MafiaStoreContent extends StatefulWidget {
  const MafiaStoreContent({super.key});
  @override
  State<MafiaStoreContent> createState() => _MafiaStoreContentState();
}

class _MafiaStoreContentState extends State<MafiaStoreContent> {
  _StoreCategory _category = _StoreCategory.all;
  bool _showOwnedOnly = false;

  static const List<_StoreProduct> _products = [
    _StoreProduct(id: 'avatar_detective', name: 'کارآگاه شب', description: 'آواتار ویژه با حال‌وهوای معمایی', price: 180, category: _StoreCategory.avatars, icon: Icons.manage_search_rounded, colors: [Color(0xFF60428B), Color(0xFF21152E)], featured: true),
    _StoreProduct(id: 'avatar_vip', name: 'بازیکن VIP', description: 'نمایه رسمی و خاص بازیکن', price: 250, category: _StoreCategory.avatars, icon: Icons.workspace_premium_rounded, colors: [Color(0xFF8A642D), Color(0xFF382515)]),
    _StoreProduct(id: 'frame_gold', name: 'قاب طلایی', description: 'قاب درخشان برای پروفایل', price: 140, category: _StoreCategory.frames, icon: Icons.crop_square_rounded, colors: [Color(0xFF8D692E), Color(0xFF30200F)]),
    _StoreProduct(id: 'frame_purple', name: 'قاب سلطنتی', description: 'قاب بنفش با جلوه ویژه', price: 160, category: _StoreCategory.frames, icon: Icons.auto_awesome_rounded, colors: [Color(0xFF7042A4), Color(0xFF251331)]),
    _StoreProduct(id: 'badge_veteran', name: 'نشان کهنه‌کار', description: 'نشان ویژه کنار نام بازیکن', price: 130, category: _StoreCategory.badges, icon: Icons.military_tech_rounded, colors: [Color(0xFF8D692E), Color(0xFF30200F)]),
    _StoreProduct(id: 'badge_detective', name: 'نشان کارآگاه', description: 'نشان ویژه علاقه‌مندان نقش کارآگاه', price: 150, category: _StoreCategory.badges, icon: Icons.search_rounded, colors: [Color(0xFF3D6685), Color(0xFF172A3B)]),
    _StoreProduct(id: 'sticker_mafia', name: 'استیکر مافیا', description: 'مجموعه استیکرهای گفت‌وگو', price: 90, category: _StoreCategory.stickers, icon: Icons.emoji_emotions_rounded, colors: [Color(0xFF3D6685), Color(0xFF172A3B)]),
    _StoreProduct(id: 'sticker_reaction', name: 'واکنش‌های ویژه', description: 'مجموعه واکنش برای اتاق بازی', price: 110, category: _StoreCategory.stickers, icon: Icons.mood_rounded, colors: [Color(0xFF87507C), Color(0xFF321B32)]),
    _StoreProduct(id: 'gift_rose', name: 'هدیه گل', description: 'هدیه‌ای برای دوستان', price: 70, category: _StoreCategory.gifts, icon: Icons.local_florist_rounded, colors: [Color(0xFF9B476E), Color(0xFF3A182D)]),
    _StoreProduct(id: 'gift_crown', name: 'تاج افتخار', description: 'هدیه ویژه برای برنده بازی', price: 220, category: _StoreCategory.gifts, icon: Icons.emoji_events_rounded, colors: [Color(0xFF98702C), Color(0xFF39250F)], featured: true),
  ];

  DemoPlayerState get _player => DemoPlayerState.instance;

  List<_StoreProduct> get _visibleProducts => _products.where((product) {
    final matchesCategory = _category == _StoreCategory.all || product.category == _category;
    return matchesCategory && (!_showOwnedOnly || _player.ownedItems.contains(product.id));
  }).toList();

  void _buy(_StoreProduct product) {
    if (_player.ownedItems.contains(product.id)) return;
    if (_player.coins < product.price) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سکه کافی برای این خرید نداری.')));
      return;
    }
    final purchased = _player.purchase(itemId: product.id, price: product.price);
    if (!purchased) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('«${product.name}» به آیتم‌های تو اضافه شد.')));
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedBuilder(
        animation: _player,
        builder: (context, _) => _wallet(),
      ),
        const SizedBox(height: 15),
        Row(children: [
          const Expanded(child: Text('ویترین فروشگاه', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
          TextButton.icon(
            onPressed: () => setState(() => _showOwnedOnly = !_showOwnedOnly),
            icon: Icon(_showOwnedOnly ? Icons.storefront_rounded : Icons.inventory_2_outlined),
            label: Text(_showOwnedOnly ? 'همه آیتم‌ها' : 'آیتم‌های من'),
          ),
        ]),
        const SizedBox(height: 8),
        _categorySelector(),
        const SizedBox(height: 14),
        if (products.isEmpty)
          _emptyInventory()
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 11, crossAxisSpacing: 11, childAspectRatio: .78),
            itemBuilder: (context, index) => _productCard(products[index]),
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF21182D), borderRadius: BorderRadius.circular(14), border: Border.all(color: _storePurple.withValues(alpha: .25))),
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline_rounded, color: _storeGold, size: 18),
            SizedBox(width: 8),
            Expanded(child: Text('فروشگاه در این مرحله آزمایشی است؛ خریدها فقط با سکه نمایشی انجام می‌شوند و هنوز به حساب یا سرور متصل نیستند.', style: TextStyle(color: Colors.white60, fontSize: 10, height: 1.6))),
          ]),
        ),
      ],
    );
  }

  Widget _wallet() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF49305F), Color(0xFF21162D)]), border: Border.all(color: _storeGold.withValues(alpha: .4)), boxShadow: [BoxShadow(color: _storePurple.withValues(alpha: .10), blurRadius: 18, offset: const Offset(0, 7))]),
    child: Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(color: _storeGold.withValues(alpha: .15), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.monetization_on_rounded, color: _storeGold, size: 29)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('موجودی کیف پول', style: TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 4),
        Text('${_player.coins} سکه', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      ])),
      const Text('آزمایشی', style: TextStyle(color: _storeGold, fontWeight: FontWeight.w800)),
    ]),
  );

  Widget _categorySelector() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(children: [
      _categoryChip('همه', _StoreCategory.all),
      _categoryChip('آواتار', _StoreCategory.avatars),
      _categoryChip('قاب', _StoreCategory.frames),
      _categoryChip('نشان', _StoreCategory.badges),
      _categoryChip('استیکر', _StoreCategory.stickers),
      _categoryChip('هدیه', _StoreCategory.gifts),
    ]),
  );

  Widget _categoryChip(String label, _StoreCategory value) {
    final selected = _category == value;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 7),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() { _category = value; _showOwnedOnly = false; }),
        selectedColor: _storePurple.withValues(alpha: .3),
        backgroundColor: _storePanel,
        side: BorderSide(color: selected ? _storePurple : const Color(0xFF49345C)),
        labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _productCard(_StoreProduct product) {
    final owned = _player.ownedItems.contains(product.id);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: _storePanel, borderRadius: BorderRadius.circular(18), border: Border.all(color: product.featured ? _storeGold.withValues(alpha: .45) : const Color(0xFF49345C))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: product.colors)),
            child: Stack(children: [
              const Positioned(top: 9, left: 9, child: Icon(Icons.auto_awesome, color: Colors.white24, size: 20)),
              Center(child: Container(width: 70, height: 70, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .10), shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .28), width: 1.5)), child: Icon(product.icon, color: _storeGold, size: 37))),
              if (product.featured) const Positioned(right: 8, top: 8, child: _FeaturedTag()),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
            const SizedBox(height: 4),
            Text(product.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 9, height: 1.35)),
            const SizedBox(height: 9),
            Row(children: [
              const Icon(Icons.monetization_on_rounded, color: _storeGold, size: 15),
              const SizedBox(width: 4),
              Expanded(child: Text('${product.price}', style: const TextStyle(color: _storeGold, fontWeight: FontWeight.w900, fontSize: 12))),
              SizedBox(height: 31, child: FilledButton(
                onPressed: owned ? null : () => _buy(product),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10), backgroundColor: _storePurple, disabledBackgroundColor: const Color(0xFF344238), visualDensity: VisualDensity.compact),
                child: Text(owned ? 'خریداری شد' : 'خرید', style: const TextStyle(fontSize: 9)),
              )),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _emptyInventory() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
    decoration: BoxDecoration(color: _storePanel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF49345C))),
    child: const Column(children: [
      Icon(Icons.inventory_2_outlined, color: _storeGold, size: 34),
      SizedBox(height: 10),
      Text('هنوز آیتمی در این بخش نداری', style: TextStyle(fontWeight: FontWeight.w800)),
      SizedBox(height: 5),
      Text('با خرید یک آیتم، آن را اینجا می‌بینی.', style: TextStyle(color: Colors.white54, fontSize: 11)),
    ]),
  );
}

class _FeaturedTag extends StatelessWidget {
  const _FeaturedTag();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(color: _storeGold, borderRadius: BorderRadius.circular(9)),
    child: const Text('ویژه', style: TextStyle(color: Color(0xFF241632), fontSize: 9, fontWeight: FontWeight.w900)),
  );
}
