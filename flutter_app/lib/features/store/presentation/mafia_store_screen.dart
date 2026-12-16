import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';

enum StoreRarity { rare, epic, legendary }
enum StoreCategory { popular, newest, rare, epic, legendary }

class StoreItem {
  const StoreItem({required this.id, required this.name, required this.description, required this.rarity, required this.icon, required this.color, this.popular = false, this.newest = false});
  final String id, name, description;
  final StoreRarity rarity;
  final IconData icon;
  final Color color;
  final bool popular, newest;
  int get price => switch (rarity) {
    StoreRarity.rare => 5500,
    StoreRarity.epic => 10800,
    StoreRarity.legendary => 289000,
  };
}

class MafiaStoreScreen extends StatefulWidget {
  const MafiaStoreScreen({super.key});
  @override
  State<MafiaStoreScreen> createState() => _MafiaStoreScreenState();
}

class _MafiaStoreScreenState extends State<MafiaStoreScreen> {
  StoreCategory _category = StoreCategory.popular;
  bool _busy = false;

  static const _items = <StoreItem>[
    StoreItem(id:'avatar_rare_01',name:'آواتار سایه',description:'آواتار کمیاب ویژه پروفایل',rarity:StoreRarity.rare,icon:Icons.face_retouching_natural,color:Color(0xFF9AA0A8),popular:true),
    StoreItem(id:'frame_rare_01',name:'قاب نقره‌ای',description:'قاب کمیاب بازیکن',rarity:StoreRarity.rare,icon:Icons.crop_square,color:Color(0xFF9AA0A8),popular:true),
    StoreItem(id:'badge_rare_01',name:'نشان کارآگاه',description:'نشان افتخاری کمیاب',rarity:StoreRarity.rare,icon:Icons.local_police,color:Color(0xFF9AA0A8)),
    StoreItem(id:'avatar_epic_01',name:'آواتار شب',description:'آواتار حماسی',rarity:StoreRarity.epic,icon:Icons.nightlight_round,color:Color(0xFFAB83D6),newest:true),
    StoreItem(id:'frame_epic_01',name:'قاب بنفش',description:'قاب حماسی پروفایل',rarity:StoreRarity.epic,icon:Icons.filter_frames,color:Color(0xFFAB83D6)),
    StoreItem(id:'theme_epic_01',name:'تم شهر خاموش',description:'تم حماسی برنامه',rarity:StoreRarity.epic,icon:Icons.dark_mode,color:Color(0xFFAB83D6),popular:true),
    StoreItem(id:'avatar_legendary_01',name:'فرمانروای شب',description:'آواتار افسانه‌ای',rarity:StoreRarity.legendary,icon:Icons.workspace_premium,color:Color(0xFFE2B84F),newest:true),
    StoreItem(id:'frame_legendary_01',name:'قاب افسانه‌ای',description:'قاب طلایی ویژه',rarity:StoreRarity.legendary,icon:Icons.military_tech,color:Color(0xFFE2B84F)),
  ];

  List<StoreItem> get _filtered => _items.where((item) => switch (_category) {
    StoreCategory.popular => item.popular,
    StoreCategory.newest => item.newest,
    StoreCategory.rare => item.rarity == StoreRarity.rare,
    StoreCategory.epic => item.rarity == StoreRarity.epic,
    StoreCategory.legendary => item.rarity == StoreRarity.legendary,
  }).toList();

  String get _categoryLabel => switch (_category) {
    StoreCategory.popular => 'محبوب‌ترین',
    StoreCategory.newest => 'تازه‌رسیده',
    StoreCategory.rare => 'کمیاب',
    StoreCategory.epic => 'حماسی',
    StoreCategory.legendary => 'افسانه‌ای',
  };

  Future<void> _buy(StoreItem item) async {
    if (!AppConfig.hasSupabase || !Supabase.instance.isInitialized) {
      _message('خرید واقعی هنوز فعال نیست؛ ابتدا اتصال سرور و موجودی حساب باید آماده شود.');
      return;
    }
    if (Supabase.instance.client.auth.currentUser == null) {
      if (mounted) context.push('/auth');
      return;
    }
    final usernameController = TextEditingController();
    var sendAsGift = false;
    final choice = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('خرید ${item.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('آیتم پس از خرید دائمی است و قابل انتقال یا فروش مجدد نیست.'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: sendAsGift,
                onChanged: (value) => setDialogState(() => sendAsGift = value),
                title: const Text('خرید به‌عنوان هدیه'),
              ),
              if (sendAsGift)
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(labelText: 'نام کاربری گیرنده'),
                ),
              if (sendAsGift)
                const Text('گیرنده ۷ روز برای قبول یا رد هدیه فرصت دارد.', style: TextStyle(fontSize: 10, color: AppTheme.muted)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف')),
            FilledButton(onPressed: () {
              if (sendAsGift && usernameController.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, true);
            }, child: const Text('تأیید')),
          ],
        ),
      ),
    );
    final recipient = usernameController.text.trim();
    usernameController.dispose();
    if (choice != true) return;
    setState(() => _busy = true);
    try {
      if (sendAsGift) {
        await Supabase.instance.client.rpc('send_store_gift', params: {
          'p_item_id': item.id,
          'p_recipient_username': recipient,
        });
        _message('هدیه ارسال شد؛ گیرنده ۷ روز برای پاسخ فرصت دارد.');
      } else {
        await Supabase.instance.client.rpc('purchase_store_item', params: {'p_item_id': item.id});
        _message('خرید با موفقیت ثبت شد.');
      }
    } catch (_) {
      _message('عملیات انجام نشد. موجودی، نام کاربری گیرنده و مالکیت آیتم را بررسی کن.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String value) {
    if(!mounted)return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title:const Text('فروشگاه'),actions:[
      IconButton(onPressed:()=>context.push('/wallet'),icon:const Icon(Icons.account_balance_wallet_outlined)),
    ]),
    body: ListView(padding:const EdgeInsets.all(16),children:[
      _balanceCard(context),
      const SizedBox(height:18),
      const Text('دسته‌بندی فروشگاه',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:StoreCategory.values.map((c)=>Padding(
        padding:const EdgeInsets.only(left:7),
        child:ChoiceChip(label:Text(switch(c){StoreCategory.popular=>'محبوب‌ترین',StoreCategory.newest=>'تازه‌رسیده',StoreCategory.rare=>'کمیاب',StoreCategory.epic=>'حماسی',StoreCategory.legendary=>'افسانه‌ای'}),selected:_category==c,onSelected:(_)=>setState(()=>_category=c)),
      )).toList())),
      const SizedBox(height:12),
      Text(_categoryLabel,style:const TextStyle(fontWeight:FontWeight.w800,color:AppTheme.accent)),
      const SizedBox(height:10),
      GridView.builder(
        shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:_filtered.length,
        gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:.72),
        itemBuilder:(context,index){
          final item=_filtered[index];
          return Container(
            padding:const EdgeInsets.all(11),
            decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(17),border:Border.all(color:item.color.withValues(alpha:.55))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Expanded(child:Container(width:double.infinity,decoration:BoxDecoration(borderRadius:BorderRadius.circular(13),gradient:LinearGradient(colors:[item.color.withValues(alpha:.25),AppTheme.surfaceAlt])),child:Icon(item.icon,size:43,color:item.color))),
              const SizedBox(height:8),
              Text(item.name,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),
              Text(item.description,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:AppTheme.muted,fontSize:9)),
              const SizedBox(height:7),
              Row(children:[const Icon(Icons.monetization_on,color:AppTheme.accent,size:15),const SizedBox(width:4),Expanded(child:Text(item.price.toString(),style:const TextStyle(color:AppTheme.accent,fontWeight:FontWeight.w900,fontSize:11))),]),
              const SizedBox(height:5),
              SizedBox(width:double.infinity,height:34,child:FilledButton(onPressed:_busy?null:()=>_buy(item),child:const Text('خرید',style:TextStyle(fontSize:11)))),
            ]),
          );
        },
      ),
      const SizedBox(height:14),
      const _StoreInfo(),
    ]),
  );

  Widget _balanceCard(BuildContext context)=>Container(
    padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[Color(0xFF735A35),Color(0xFF28232A)]),border:Border.all(color:AppTheme.accent.withValues(alpha:.5))),
    child:Row(children:[
      const Icon(Icons.monetization_on_rounded,color:AppTheme.accent,size:31),
      const SizedBox(width:10),
      const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('موجودی سکه',style:TextStyle(color:Colors.white70,fontSize:11)),Text('موجودی حساب پس از اتصال سرور',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w800))])),
      TextButton(onPressed:()=>context.push('/wallet'),child:const Text('کیف پول')),
    ]),
  );
}

class _StoreInfo extends StatelessWidget {
  const _StoreInfo();
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF343744))),
    child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('قوانین خرید',style:TextStyle(fontWeight:FontWeight.w900)),
      SizedBox(height:7),
      Text('• آیتم خریداری‌شده دائمی است و امکان فروش مجدد یا انتقال آن وجود ندارد.\n• هدیه با خرید جدید ارسال می‌شود.\n• گیرنده ۷ روز برای قبول یا رد هدیه فرصت دارد.\n• در صورت رد یا پایان مهلت، مبلغ به خریدار بازگردانده می‌شود.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.9)),
    ]),
  );
}
