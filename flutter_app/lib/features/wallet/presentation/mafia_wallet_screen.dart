import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';

class MafiaWalletScreen extends StatefulWidget {
  const MafiaWalletScreen({super.key});
  @override
  State<MafiaWalletScreen> createState()=>_MafiaWalletScreenState();
}

class _MafiaWalletScreenState extends State<MafiaWalletScreen>{
  bool _busy=false;
  static const packages=<({String name,int coins,String description})>[
    (name:'بسته کوچک',coins:5000,description:'۵٬۰۰۰ سکه'),
    (name:'بسته متوسط',coins:12000,description:'۱۲٬۰۰۰ سکه'),
    (name:'بسته بزرگ',coins:30000,description:'۳۰٬۰۰۰ سکه'),
    (name:'بسته ویژه',coins:75000,description:'۷۵٬۰۰۰ سکه'),
  ];
  void _message(String text){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));}
  Future<void> _buyCoins(int coins)async{
    if(!AppConfig.hasSupabase || !Supabase.instance.isInitialized){_message('درگاه پرداخت هنوز متصل نشده است. هیچ مبلغی دریافت نشده.');return;}
    if(Supabase.instance.client.auth.currentUser==null){context.push('/auth');return;}
    _message('برای شارژ سکه باید پرداخت از درگاه تأیید شود؛ افزایش موجودی مستقیم از داخل برنامه مجاز نیست.');
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('کیف پول'),actions:[IconButton(onPressed:()=>context.push('/store'),icon:const Icon(Icons.storefront_outlined))]),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF735A35),Color(0xFF28232A)]),border:Border.all(color:AppTheme.accent.withValues(alpha:.5))),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.account_balance_wallet,color:AppTheme.accent,size:30),SizedBox(height:12),Text('موجودی سکه',style:TextStyle(color:Colors.white70,fontSize:12)),SizedBox(height:4),Text('پس از اتصال حساب نمایش داده می‌شود',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:15))])),
      const SizedBox(height:20),
      const Text('خرید بسته سکه',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      ...packages.map((p)=>Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF343744))),child:ListTile(leading:const Icon(Icons.monetization_on,color:AppTheme.accent),title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:13)),subtitle:Text(p.description,style:const TextStyle(color:AppTheme.muted,fontSize:10)),trailing:FilledButton(onPressed:_busy?null:()=>_buyCoins(p.coins),child:const Text('خرید'))))),
      const SizedBox(height:12),
      const Text('تاریخچه تراکنش‌ها',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
      const SizedBox(height:8),
      const _WalletEmpty(),
      const SizedBox(height:12),
      const Text('سکه فقط پس از تأیید موفق پرداخت توسط درگاه و سرور به حساب اضافه می‌شود. تاریخچه باید شامل خرید، جایزه، خرید فروشگاه، ارسال هدیه و بازگشت وجه باشد.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.8)),
    ]),
  );
}
class _WalletEmpty extends StatelessWidget{
 const _WalletEmpty();
 @override
 Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF343744))),child:const Column(children:[Icon(Icons.receipt_long_outlined,color:AppTheme.muted,size:30),SizedBox(height:7),Text('هنوز تراکنشی ثبت نشده است',style:TextStyle(color:AppTheme.muted,fontSize:11))]));
}
