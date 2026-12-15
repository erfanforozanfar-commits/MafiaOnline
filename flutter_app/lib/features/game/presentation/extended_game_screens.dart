import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('فروشگاه'), actions:[IconButton(onPressed:()=>context.push('/wallet'),icon:const Icon(Icons.account_balance_wallet))]), body:ListView(padding:const EdgeInsets.all(18),children:[
    const _Balance(), const SizedBox(height:22), const Text('آیتم‌های ویژه',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900)), const SizedBox(height:12),
    ...const [('بسته شروع','۱۰۰ سکه',Icons.card_giftcard),('قاب طلایی پروفایل','۲۵۰ سکه',Icons.workspace_premium),('نشان کارآگاه','۱۸۰ سکه',Icons.local_police),('تم شب مافیا','۳۲۰ سکه',Icons.nights_stay)].map((e)=>Card(child:ListTile(leading:CircleAvatar(backgroundColor:AppTheme.accent.withValues(alpha:.15),child:Icon(e.$3,color:AppTheme.accent)),title:Text(e.$1),subtitle:const Text('آیتم نمایشی'),trailing:Text(e.$2,style:const TextStyle(color:AppTheme.accent,fontWeight:FontWeight.bold))))),
    const SizedBox(height:12), const Text('پرداخت واقعی هنوز متصل نشده است؛ این بخش پیش‌نمایش رابط فروشگاه است.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.8))
  ]));
}
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('کیف پول')),body:ListView(padding:const EdgeInsets.all(18),children:[
    const _Balance(),const SizedBox(height:24),const Text('تراکنش‌های اخیر',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),const SizedBox(height:10),
    const Card(child:ListTile(leading:Icon(Icons.card_giftcard,color:AppTheme.accent),title:Text('جایزه خوش‌آمدگویی'),subtitle:Text('تراکنشی ثبت نشده'),trailing:Text('۰'))),
    const Card(child:ListTile(leading:Icon(Icons.shopping_bag_outlined,color:AppTheme.accent),title:Text('خرید فروشگاه'),subtitle:Text('تراکنشی ثبت نشده'),trailing:Text('۰'))),
    OutlinedButton.icon(onPressed:()=>context.push('/store'),icon:const Icon(Icons.storefront),label:const Text('رفتن به فروشگاه')),
    const Text('موجودی و سوابق آزمایشی‌اند و هنوز از سرور دریافت نمی‌شوند.',style:TextStyle(color:AppTheme.muted,fontSize:11))
  ]));
}
class _Balance extends StatelessWidget {
 const _Balance();
 @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF59462C),Color(0xFF29242A)]),border:Border.all(color:AppTheme.accent.withValues(alpha:.5))),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(Icons.account_balance_wallet,color:AppTheme.accent),SizedBox(width:8),Text('موجودی کیف پول')]),SizedBox(height:16),Text('۰ سکه',style:TextStyle(fontSize:32,fontWeight:FontWeight.w900)),Text('اعتبار نمایشی حساب',style:TextStyle(color:Colors.white60,fontSize:11))]));
}
class MessagesScreen extends StatefulWidget { const MessagesScreen({super.key}); @override State<MessagesScreen> createState()=>_MessagesScreenState(); }
class _MessagesScreenState extends State<MessagesScreen>{
 final input=TextEditingController(); final messages=<String>['به تالار گفت‌وگو خوش آمدی'];
 @override void dispose(){input.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('پیام‌ها')),body:Column(children:[
 Expanded(child:ListView.builder(padding:const EdgeInsets.all(16),itemCount:messages.length,itemBuilder:(c,i)=>Align(alignment:i.isEven?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(13),constraints:const BoxConstraints(maxWidth:290),decoration:BoxDecoration(color:i.isEven?AppTheme.surfaceAlt:const Color(0xFF403528),borderRadius:BorderRadius.circular(16)),child:Text(messages[i]))))),
 Padding(padding:const EdgeInsets.all(12),child:Row(children:[Expanded(child:TextField(controller:input,decoration:const InputDecoration(hintText:'پیام خود را بنویس...',filled:true))),IconButton.filled(onPressed:(){final s=input.text.trim();if(s.isNotEmpty){setState((){messages.add(s);input.clear();});}},icon:const Icon(Icons.send))])),
 const Text('پیام‌ها فعلاً فقط روی این دستگاه ذخیره می‌شوند.',style:TextStyle(color:AppTheme.muted,fontSize:10)),const SizedBox(height:8)
 ]));
}
class RoleSelectionScreen extends StatefulWidget { const RoleSelectionScreen({super.key}); @override State<RoleSelectionScreen> createState()=>_RoleSelectionScreenState(); }
class _RoleSelectionScreenState extends State<RoleSelectionScreen>{
 String role='شهروند';
 final roles=const [('شهروند','با گفت‌وگو به شهر کمک کن.',Icons.people),('کارآگاه','سرنخ‌ها را در روند بازی بررسی کن.',Icons.search),('پزشک','نقش حمایتی در سناریو.',Icons.medical_services),('مافیا','نقش تیمی مخفی در سناریو.',Icons.visibility_off)];
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('انتخاب نقش')),body:ListView(padding:const EdgeInsets.all(18),children:[
 const Text('نقش موردنظر برای پیش‌نمایش را انتخاب کن',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
 const Text('در مسابقه واقعی، نقش محرمانه توسط سرور تعیین می‌شود.',style:TextStyle(color:AppTheme.muted,fontSize:11,height:1.8)),const SizedBox(height:12),
 ...roles.map((r)=>Card(child:RadioListTile<String>(value:r.$1,groupValue:role,onChanged:(v)=>setState(()=>role=v!),secondary:Icon(r.$3,color:AppTheme.accent),title:Text(r.$1),subtitle:Text(r.$2)))),
 const SizedBox(height:12),FilledButton.icon(onPressed:()=>context.go('/match'),icon:const Icon(Icons.play_arrow),label:const Text('ورود به مسابقه آزمایشی'))
 ]));
}
class MatchScreen extends StatefulWidget { const MatchScreen({super.key}); @override State<MatchScreen> createState()=>_MatchScreenState(); }
class _MatchScreenState extends State<MatchScreen>{
 int phase=0,chosen=-1;
 final players=const ['آرمان','نیلوفر','پارسا','رها','کیان','شما'];
 final phases=const ['شب','گفت‌وگوی روز','رأی‌گیری','نتیجه'];
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('مسابقه آزمایشی'),actions:[IconButton(onPressed:()=>context.push('/messages'),icon:const Icon(Icons.chat_bubble_outline))]),body:Column(children:[
 Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF30252A),Color(0xFF171922)])),child:Column(children:[const Text('شهر خاموش',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900)),const SizedBox(height:8),Text('مرحله: ${phases[phase]}  •  دور آزمایشی',style:const TextStyle(color:AppTheme.accent)),const SizedBox(height:14),Row(children:List.generate(4,(i)=>Expanded(child:Container(height:4,margin:const EdgeInsets.symmetric(horizontal:3),decoration:BoxDecoration(color:i<=phase?AppTheme.accent:Colors.white12,borderRadius:BorderRadius.circular(8))))))])),
 const Padding(padding:EdgeInsets.all(14),child:Row(children:[Text('بازیکنان',style:TextStyle(fontWeight:FontWeight.bold,fontSize:16)),Spacer(),Text('۶ نفر',style:TextStyle(color:AppTheme.muted,fontSize:11))])),
 Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),itemCount:players.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,childAspectRatio:.88,crossAxisSpacing:10,mainAxisSpacing:10),itemBuilder:(c,i)=>InkWell(onTap:()=>setState(()=>chosen=i),child:Container(decoration:BoxDecoration(color:chosen==i?const Color(0xFF403528):AppTheme.surface,borderRadius:BorderRadius.circular(16),border:Border.all(color:chosen==i?AppTheme.accent:const Color(0xFF30333E))),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[CircleAvatar(backgroundColor:AppTheme.surfaceAlt,child:Icon(i==5?Icons.person:Icons.face,color:AppTheme.accent)),const SizedBox(height:8),Text(players[i],style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12)),const Text('در بازی',style:TextStyle(color:AppTheme.muted,fontSize:10))]))))),
 Container(padding:const EdgeInsets.all(14),decoration:const BoxDecoration(color:AppTheme.surface,border:Border(top:BorderSide(color:Color(0xFF30333E)))),child:Column(children:[Text(phase==2?'بازیکن موردنظر را انتخاب و رأی نمایشی ثبت کن':'مرحله ${phases[phase]}',style:const TextStyle(color:AppTheme.muted,fontSize:11)),const SizedBox(height:8),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>setState((){phase=(phase+1)%4;chosen=-1;}),child:Text(phase==2?'ثبت رأی آزمایشی':phase==3?'شروع دور بعد':'مرحله بعد')))]))
 ]));
}
