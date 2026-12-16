import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';

class MafiaGiftsScreen extends StatefulWidget {
 const MafiaGiftsScreen({super.key});
 @override
 State<MafiaGiftsScreen> createState()=>_MafiaGiftsScreenState();
}
class _MafiaGiftsScreenState extends State<MafiaGiftsScreen>{
 Future<List<Map<String,dynamic>>>? _gifts;
 @override
 void initState(){super.initState();_load();}
 void _load(){
  if(!AppConfig.hasSupabase){_gifts=Future.value([]);return;}
  final user=Supabase.instance.client.auth.currentUser;
  if(user==null){_gifts=Future.error(StateError('برای دیدن هدیه‌ها وارد حساب شو.'));return;}
  _gifts=Supabase.instance.client.from('store_gifts').select('id,item_id,status,created_at,expires_at,price_paid,sender_id').eq('recipient_id',user.id).eq('status','pending').order('created_at',ascending:false);
 }
 Future<void> _respond(String id,bool accept)async{
  try{
   final result=await Supabase.instance.client.rpc('respond_to_store_gift',params:{'p_gift_id':id,'p_accept':accept});
   if(mounted){
    final message=result=='expired_refunded'?'مهلت هدیه تمام شده و مبلغ به فرستنده بازگردانده شد.':result=='declined_refunded'?'گیرنده از قبل این آیتم را داشته؛ مبلغ به فرستنده برگشت.':accept?'هدیه پذیرفته شد و به دارایی‌ها اضافه شد.':'هدیه رد شد و مبلغ به فرستنده بازمی‌گردد.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
    setState(_load);
   }
  }catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('پاسخ به هدیه انجام نشد؛ ممکن است مهلت ۷ روزه تمام شده باشد.')));}
 }
 @override
 Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('هدیه‌های دریافتی'),actions:[IconButton(onPressed:()=>setState(_load),icon:const Icon(Icons.refresh))]),
  body:!AppConfig.hasSupabase?const Center(child:Text('برای مشاهده هدیه‌ها اتصال سرور لازم است.')):FutureBuilder<List<Map<String,dynamic>>>(
   future:_gifts,
   builder:(context,snapshot){
    if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
    if(snapshot.hasError)return const Center(child:Text('دریافت هدیه‌ها ناموفق بود.'));
    final gifts=snapshot.data??[];
    if(gifts.isEmpty)return const Center(child:Text('هدیه در انتظار پاسخی وجود ندارد.'));
    return ListView.builder(padding:const EdgeInsets.all(14),itemCount:gifts.length,itemBuilder:(context,index){
     final gift=gifts[index];
     final expires=DateTime.tryParse(gift['expires_at']?.toString()??'');
     final remaining=expires==null?'۷ روز':expires.difference(DateTime.now()).inDays.clamp(0,7).toString()+' روز';
     return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF343744))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('آیتم: ${gift['item_id']}',style:const TextStyle(fontWeight:FontWeight.w900)),
      const SizedBox(height:5),
      Text('مهلت پاسخ: $remaining',style:const TextStyle(color:AppTheme.muted,fontSize:11)),
      const SizedBox(height:10),
      Row(children:[Expanded(child:OutlinedButton(onPressed:()=>_respond(gift['id'].toString(),false),child:const Text('رد هدیه'))),const SizedBox(width:8),Expanded(child:FilledButton(onPressed:()=>_respond(gift['id'].toString(),true),child:const Text('قبول هدیه')))]),
     ]));
    });
   },
  ),
 );
}

class MafiaInventoryScreen extends StatefulWidget{
 const MafiaInventoryScreen({super.key});
 @override
 State<MafiaInventoryScreen> createState()=>_MafiaInventoryScreenState();
}
class _MafiaInventoryScreenState extends State<MafiaInventoryScreen>{
 Future<List<Map<String,dynamic>>>? _inventory;
 @override
 void initState(){super.initState();_load();}
 void _load(){
  if(!AppConfig.hasSupabase){_inventory=Future.value([]);return;}
  final user=Supabase.instance.client.auth.currentUser;
  if(user==null){_inventory=Future.error(StateError('برای دیدن دارایی‌ها وارد حساب شو.'));return;}
  _inventory=Supabase.instance.client.from('player_inventory').select('id,item_id,acquired_from,acquired_at,store_catalog(name,rarity,asset_type)').eq('user_id',user.id).order('acquired_at',ascending:false);
 }
 @override
 Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('دارایی‌های من'),actions:[IconButton(onPressed:()=>setState(_load),icon:const Icon(Icons.refresh))]),
  body:!AppConfig.hasSupabase?const Center(child:Text('دارایی‌ها پس از اتصال حساب نمایش داده می‌شوند.')):FutureBuilder<List<Map<String,dynamic>>>(
   future:_inventory,
   builder:(context,snapshot){
    if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
    if(snapshot.hasError)return const Center(child:Text('بارگذاری دارایی‌ها ناموفق بود.'));
    final items=snapshot.data??[];
    if(items.isEmpty)return const Center(child:Text('هنوز آیتمی در دارایی‌های شما نیست.'));
    return ListView.builder(padding:const EdgeInsets.all(14),itemCount:items.length,itemBuilder:(context,index){
     final item=items[index];final catalog=item['store_catalog'] as Map<String,dynamic>?;
     return Card(child:ListTile(leading:const Icon(Icons.workspace_premium,color:AppTheme.accent),title:Text(catalog?['name']?.toString()??item['item_id'].toString()),subtitle:Text('دریافت از: ${item['acquired_from']} • دائمی',style:const TextStyle(color:AppTheme.muted,fontSize:10))));
    });
   },
  ),
 );
}
