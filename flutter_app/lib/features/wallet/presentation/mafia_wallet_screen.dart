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
  late Future<Map<String,dynamic>> _data;
  static const packages=<({String name,int coins,String description})>[
    (name:'بسته کوچک',coins:5000,description:'۵٬۰۰۰ سکه'),
    (name:'بسته متوسط',coins:12000,description:'۱۲٬۰۰۰ سکه'),
    (name:'بسته بزرگ',coins:30000,description:'۳۰٬۰۰۰ سکه'),
    (name:'بسته ویژه',coins:75000,description:'۷۵٬۰۰۰ سکه'),
  ];
  @override
  void initState(){super.initState();_data=_load();}
  Future<Map<String,dynamic>> _load()async{
    if(!AppConfig.hasSupabase)return {'balance':null,'transactions':<Map<String,dynamic>>[]};
    final user=Supabase.instance.client.auth.currentUser;
    if(user==null)return {'balance':null,'transactions':<Map<String,dynamic>>[]};
    final wallet=await Supabase.instance.client.from('coin_wallets').select('balance').eq('user_id',user.id).maybeSingle();
    final rows=await Supabase.instance.client.from('coin_transactions').select('id,amount,transaction_type,description,created_at').eq('user_id',user.id).order('created_at',ascending:false).limit(30);
    return {'balance':wallet?['balance'],'transactions':rows.map((e)=>Map<String,dynamic>.from(e)).toList()};
  }
  void _refresh()=>setState(()=>_data=_load());
  void _message(String text){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));}
  Future<void> _buyCoins(int coins)async{
    if(!AppConfig.hasSupabase){_message('درگاه پرداخت هنوز متصل نشده است. هیچ مبلغی دریافت نشده.');return;}
    if(Supabase.instance.client.auth.currentUser==null){context.push('/auth');return;}
    _message('بسته $coins سکه انتخاب شد. برای پرداخت باید درگاه رسمی و تأیید سرور راه‌اندازی شود؛ فعلاً مبلغی دریافت نمی‌شود.');
  }
  String _transactionName(String type)=>switch(type){
    'payment'=>'شارژ کیف پول',
    'store_purchase'=>'خرید فروشگاه',
    'gift_sent'=>'ارسال هدیه',
    'gift_received'=>'دریافت هدیه',
    'gift_refund'=>'بازگشت وجه هدیه',
    'random_reward'=>'جایزه بازی تصادفی',
    _=>'تراکنش حساب',
  };
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('کیف پول'),actions:[
      IconButton(onPressed:()=>context.push('/store'),icon:const Icon(Icons.storefront_outlined)),
      IconButton(onPressed:_refresh,icon:const Icon(Icons.refresh)),
    ]),
    body:FutureBuilder<Map<String,dynamic>>(
      future:_data,
      builder:(context,snapshot){
        final data=snapshot.data??const <String,dynamic>{};
        final balance=data['balance'];
        final transactions=(data['transactions'] as List<Map<String,dynamic>>?)??[];
        return ListView(padding:const EdgeInsets.all(16),children:[
          Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF735A35),Color(0xFF28232A)]),border:Border.all(color:AppTheme.accent.withValues(alpha:.5))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Icon(Icons.account_balance_wallet,color:AppTheme.accent,size:30),
            const SizedBox(height:12),
            const Text('موجودی سکه',style:TextStyle(color:Colors.white70,fontSize:12)),
            const SizedBox(height:4),
            Text(snapshot.connectionState==ConnectionState.waiting?'در حال دریافت...':balance==null?'حساب متصل نیست':'$balance سکه',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:21)),
          ])),
          const SizedBox(height:20),
          const Text('خرید بسته سکه',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
          const SizedBox(height:10),
          ...packages.map((p)=>Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF343744))),child:ListTile(
            leading:const Icon(Icons.monetization_on,color:AppTheme.accent),
            title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:13)),
            subtitle:Text(p.description,style:const TextStyle(color:AppTheme.muted,fontSize:10)),
            trailing:FilledButton(onPressed:_busy?null:()=>_buyCoins(p.coins),child:const Text('ادامه')),
          ))),
          const SizedBox(height:12),
          const Text('تاریخچه تراکنش‌ها',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
          const SizedBox(height:8),
          if(snapshot.connectionState==ConnectionState.waiting)
            const Center(child:Padding(padding:EdgeInsets.all(18),child:CircularProgressIndicator()))
          else if(snapshot.hasError)
            const Text('دریافت سوابق تراکنش ناموفق بود.',style:TextStyle(color:AppTheme.muted))
          else if(transactions.isEmpty)
            const _WalletEmpty()
          else
            ...transactions.map((tx){
              final amount=(tx['amount'] as num?)?.toInt()??0;
              return Container(margin:const EdgeInsets.only(bottom:8),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xFF343744))),child:ListTile(
                leading:Icon(amount<0?Icons.shopping_bag_outlined:Icons.account_balance_wallet_outlined,color:AppTheme.accent),
                title:Text(_transactionName(tx['transaction_type']?.toString()??''),style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800)),
                subtitle:Text(tx['description']?.toString()??'',style:const TextStyle(color:AppTheme.muted,fontSize:10)),
                trailing:Text('${amount>0?'+':''}$amount',style:TextStyle(color:amount<0?AppTheme.muted:AppTheme.accent,fontWeight:FontWeight.w900)),
              ));
            }),
          const SizedBox(height:12),
          const Text('سکه فقط پس از تأیید موفق پرداخت توسط درگاه و سرور به حساب اضافه می‌شود. هیچ کلید یا عملیاتی در برنامه نمی‌تواند پرداخت ناموفق را به سکه تبدیل کند.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.8)),
        ]);
      },
    ),
  );
}
class _WalletEmpty extends StatelessWidget{
 const _WalletEmpty();
 @override
 Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF343744))),child:const Column(children:[Icon(Icons.receipt_long_outlined,color:AppTheme.muted,size:30),SizedBox(height:7),Text('هنوز تراکنشی ثبت نشده است',style:TextStyle(color:AppTheme.muted,fontSize:11))]));
}
