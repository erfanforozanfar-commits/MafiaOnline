import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';

class RandomGameScreen extends StatefulWidget{
 const RandomGameScreen({super.key});
 @override
 State<RandomGameScreen> createState()=>_RandomGameScreenState();
}
class _RandomGameScreenState extends State<RandomGameScreen>{
 String _scenario='جوکر';
 bool _voice=true;
 bool _busy=false;
 bool _isQueued=false;
 int _dailyBoxes=0;
 Timer? _queueTimer;
 @override
 void initState(){super.initState();_refreshDailyBoxes();_pollQueue();}
 @override
 void dispose(){_queueTimer?.cancel();super.dispose();}
 Future<void> _refreshDailyBoxes()async{
  if(!AppConfig.hasSupabase)return;
  final user=Supabase.instance.client.auth.currentUser;
  if(user==null)return;
  try{
   final today=DateTime.now().toUtc().toIso8601String().substring(0,10);
   final rows=await Supabase.instance.client.from('random_reward_claims').select('id').eq('user_id',user.id).eq('reward_date',today);
   if(mounted)setState(()=>_dailyBoxes=rows.length);
  }catch(_){}
 }
 Future<void> _pollQueue()async{
  if(!AppConfig.hasSupabase)return;
  final user=Supabase.instance.client.auth.currentUser;
  if(user==null)return;
  try{
   final row=await Supabase.instance.client.from('random_match_queue').select('status,match_id').eq('user_id',user.id).maybeSingle();
   if(!mounted||row==null)return;
   final status=row['status']?.toString();
   if(status=='waiting'){
    if(!_isQueued)setState(()=>_isQueued=true);
    _queueTimer??=Timer.periodic(const Duration(seconds:5),(_)=>_pollQueue());
   }else if(status=='matched'&&row['match_id']!=null){
    _queueTimer?.cancel();_queueTimer=null;
    if(mounted)context.go('/random-game/session/${row['match_id']}');
   }else{
    _queueTimer?.cancel();_queueTimer=null;
    if(_isQueued&&mounted)setState(()=>_isQueued=false);
   }
  }catch(_){}
 }
 void _message(String text){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));}
 Future<void> _joinQueue()async{
  if(!AppConfig.hasSupabase){_message('بازی تصادفی پس از اتصال سرویس مسابقه فعال می‌شود.');return;}
  if(Supabase.instance.client.auth.currentUser==null){context.push('/auth');return;}
  setState(()=>_busy=true);
  try{
   await Supabase.instance.client.rpc('join_random_matchmaking',params:{'p_scenario':_scenario,'p_voice_enabled':_voice});
   if(mounted)setState(()=>_isQueued=true);
   _queueTimer?.cancel();_queueTimer=Timer.periodic(const Duration(seconds:5),(_)=>_pollQueue());
   _message('درخواست ورود به صف بازی تصادفی ثبت شد؛ پس از یافتن بازیکنان، مسابقه در دسترس قرار می‌گیرد.');
  }catch(_){_message('صف بازی تصادفی هنوز روی سرور راه‌اندازی نشده است.');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Future<void> _cancelQueue()async{
  if(!AppConfig.hasSupabase)return;
  try{await Supabase.instance.client.rpc('cancel_random_matchmaking');_queueTimer?.cancel();_queueTimer=null;if(mounted)setState(()=>_isQueued=false);_message('جست‌وجوی بازی لغو شد.');}
  catch(_){_message('لغو صف انجام نشد.');}
 }
 Future<void> _claimBox()async{
  if(_dailyBoxes>=3){_message('سهمیه روزانه ۳ جعبه جایزه تکمیل شده است.');return;}
  if(!AppConfig.hasSupabase){_message('دریافت جایزه بعد از اتصال سرور و تأیید نتیجه مسابقه فعال می‌شود.');return;}
  try{
   final reward=await Supabase.instance.client.rpc('claim_random_game_reward');
   await _refreshDailyBoxes();
   final data=Map<String,dynamic>.from(reward as Map);
   final kind=data['reward_type']=='coins'?'سکه':data['reward_type']=='avatar'?'آواتار':'قاب';
   _message('جایزه دریافت شد: $kind');
  }catch(_){_message('فقط برنده مسابقه واجد شرایط می‌تواند جعبه جایزه دریافت کند.');}
 }
 @override
 Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('بازی تصادفی')),
  body:ListView(padding:const EdgeInsets.all(16),children:[
   Container(padding:const EdgeInsets.all(19),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(begin:Alignment.topRight,end:Alignment.bottomLeft,colors:[Color(0xFF49382A),Color(0xFF24212A)]),border:Border.all(color:AppTheme.accent.withValues(alpha:.4))),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.shuffle_rounded,color:AppTheme.accent,size:34),SizedBox(height:10),Text('ورود به مسابقه تصادفی',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900)),SizedBox(height:6),Text('بر اساس سناریو وارد صف شو و با بازیکنان دیگر مسابقه بده.',style:TextStyle(color:Color(0xFFD8C9B0),fontSize:11,height:1.8))])),
   const SizedBox(height:18),
   const Text('تنظیمات جست‌وجوی بازی',style:TextStyle(fontWeight:FontWeight.w900,fontSize:16)),
   const SizedBox(height:9),
   Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFF343744))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('سناریوی موردنظر',style:TextStyle(fontSize:12,fontWeight:FontWeight.w800)),
    const SizedBox(height:8),
    DropdownButtonFormField<String>(value:_scenario,decoration:const InputDecoration(isDense:true),items:const [DropdownMenuItem(value:'جوکر',child:Text('جوکر')),DropdownMenuItem(value:'کلاسیک',child:Text('کلاسیک'))],onChanged:(v){if(v!=null)setState(()=>_scenario=v);}),
    SwitchListTile(contentPadding:EdgeInsets.zero,value:_voice,onChanged:(v)=>setState(()=>_voice=v),title:const Text('ترجیح اتاق دارای گفت‌وگوی صوتی',style:TextStyle(fontSize:12)),activeColor:AppTheme.accent),
   ])),
   const SizedBox(height:12),
   SizedBox(height:50,child:FilledButton.icon(onPressed:_busy?null:(_isQueued?_cancelQueue:_joinQueue),icon:_busy?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):Icon(_isQueued?Icons.close:Icons.search_rounded),label:Text(_busy?'در حال ثبت درخواست':(_isQueued?'لغو جست‌وجو':'پیداکردن بازی')))),
   const SizedBox(height:22),
   const Text('جعبه‌های جایزه روزانه',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),
   const SizedBox(height:8),
   Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFF343744))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('ویژه برندگان مسابقه تصادفی',style:TextStyle(fontWeight:FontWeight.w800,fontSize:12)),
    const SizedBox(height:5),
    const Text('حداکثر ۳ جعبه در هر روز؛ جوایز می‌توانند سکه، آواتار یا قاب باشند.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.7)),
    const SizedBox(height:10),
    Row(children:[Expanded(child:Text('استفاده‌شده در این صفحه: $_dailyBoxes از ۳',style:const TextStyle(fontSize:11))),FilledButton.tonal(onPressed:_claimBox,child:const Text('دریافت جعبه'))]),
   ])),
   const SizedBox(height:12),
   const Text('نتیجه مسابقه و برنده‌بودن باید توسط سرور تأیید شود. سهمیه واقعی روزانه نیز روی سرور کنترل می‌شود؛ این صفحه به‌تنهایی جایزه یا سکه ایجاد نمی‌کند.',style:TextStyle(color:AppTheme.muted,fontSize:10,height:1.8)),
  ]),
 );
}


class RandomMatchSessionScreen extends StatelessWidget{
 const RandomMatchSessionScreen({super.key,required this.sessionId});
 final String sessionId;
 Future<Map<String,dynamic>> _load()async{
  final client=Supabase.instance.client;
  final session=await client.from('random_match_sessions').select('id,scenario,status,created_at').eq('id',sessionId).single();
  final players=await client.from('random_match_session_players').select('user_id,voice_enabled').eq('session_id',sessionId);
  return {'session':Map<String,dynamic>.from(session),'players':players.map((e)=>Map<String,dynamic>.from(e)).toList()};
 }
 @override
 Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('مسابقه تصادفی پیدا شد')),
  body:FutureBuilder<Map<String,dynamic>>(
   future:_load(),
   builder:(context,snapshot){
    if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
    if(snapshot.hasError)return const Center(child:Text('اطلاعات مسابقه دریافت نشد؛ ممکن است اتصال یا عضویت آماده نباشد.'));
    final data=snapshot.data!;
    final session=data['session'] as Map<String,dynamic>;
    final players=data['players'] as List<Map<String,dynamic>>;
    return ListView(padding:const EdgeInsets.all(16),children:[
     Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:AppTheme.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppTheme.accent.withValues(alpha:.5))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Icon(Icons.check_circle_outline,color:AppTheme.accent,size:32),
      const SizedBox(height:8),
      const Text('بازیکنان پیدا شدند',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900)),
      const SizedBox(height:6),
      Text('سناریو: ${session['scenario']}',style:const TextStyle(color:AppTheme.muted,fontSize:12)),
      Text('وضعیت: ${session['status']}',style:const TextStyle(color:AppTheme.muted,fontSize:12)),
     ])),
     const SizedBox(height:16),
     Text('بازیکنان (${players.length})',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:16)),
     const SizedBox(height:8),
     ...players.map((p)=>Card(child:ListTile(leading:const Icon(Icons.person_outline,color:AppTheme.accent),title:Text('بازیکن ${p['user_id'].toString().substring(0,8)}'),subtitle:Text(p['voice_enabled']==true?'ترجیح صوتی روشن':'ترجیح صوتی خاموش')))),
     const SizedBox(height:12),
     const Text('اتاق مسابقه و شروع بازی به مرحله بعدی اتصال موتور بازی آنلاین نیاز دارد.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.8)),
    ]);
   },
  ),
 );
}
