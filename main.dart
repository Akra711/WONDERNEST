import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MagicoraApp());

class Story {
  final int id; final String title, category, topic, story, moral, image;
  final List<String> questions;
  Story.fromJson(Map<String,dynamic> j): id=j['id'], title=j['title'],
    category=j['category'], topic=j['topic'], story=j['story'],
    moral=j['moral'], image=j['image'], questions=List<String>.from(j['questions']);
}

class MagicoraApp extends StatelessWidget {
  const MagicoraApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:'WONDERNEST – 2027',
    theme:ThemeData(useMaterial3:true, colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF9B72CF)),
      scaffoldBackgroundColor:const Color(0xFFFFF9F1), fontFamily:'Roboto'),
    home:const HomePage());
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<Story> stories=[]; Set<int> favorites={}; String query='', category='الكل'; bool loading=true;
  final search=TextEditingController();
  @override void initState(){super.initState(); load();}
  Future<void> load() async {
    final raw=await rootBundle.loadString('assets/data/stories.json');
    final prefs=await SharedPreferences.getInstance();
    setState((){stories=(jsonDecode(raw) as List).map((e)=>Story.fromJson(e)).toList();
      favorites=(prefs.getStringList('favorites')??[]).map(int.parse).toSet(); loading=false;});
  }
  Future<void> toggle(int id) async {
    setState((){favorites.contains(id)?favorites.remove(id):favorites.add(id);});
    final p=await SharedPreferences.getInstance(); await p.setStringList('favorites',favorites.map((e)=>'$e').toList());
  }
  List<String> get categories=>['الكل',...{...stories.map((e)=>e.category)}];
  @override Widget build(BuildContext context){
    final shown=stories.where((s)=>(category=='الكل'||s.category==category)&&
      ('${s.title} ${s.topic} ${s.story}'.contains(query))).toList();
    return Directionality(textDirection:TextDirection.rtl,child:Scaffold(
      appBar:AppBar(title:const Text('WONDERNEST ✨',style:TextStyle(fontWeight:FontWeight.w900)),
        centerTitle:true,backgroundColor:const Color(0xFFE8D9FF)),
      body:loading?const Center(child:CircularProgressIndicator()):Column(children:[
        Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:const BoxDecoration(
          gradient:LinearGradient(colors:[Color(0xFFE8D9FF),Color(0xFFFFDCEB)]),
          borderRadius:BorderRadius.vertical(bottom:Radius.circular(28))),
          child:Column(children:[
            Image.asset('assets/branding/wondernest_logo.png',height:145,fit:BoxFit.contain),
            const Text('مرحباً بك في WONDERNEST',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
            const SizedBox(height:5),const Text('300 حكاية • قيم جميلة • مغامرات لا تنتهي'),
            const SizedBox(height:12),TextField(controller:search,onChanged:(v)=>setState(()=>query=v),
              decoration:InputDecoration(hintText:'ابحث عن قصة أو قيمة...',prefixIcon:const Icon(Icons.search),
                filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none))),
            const SizedBox(height:8),Text('قصص متاحة دون إنترنت  |  ${stories.length} قصة',style:const TextStyle(fontWeight:FontWeight.w600))
          ])),
        SizedBox(height:54,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
          children:categories.map((c)=>Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:ChoiceChip(label:Text(c),
            selected:category==c,onSelected:(_)=>setState(()=>category=c)))).toList())),
        Expanded(child:shown.isEmpty?const Center(child:Text('لا توجد قصص مطابقة')):GridView.builder(
          padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:2,childAspectRatio:.76,crossAxisSpacing:12,mainAxisSpacing:12),
          itemCount:shown.length,itemBuilder:(context,i){final s=shown[i];return InkWell(
            borderRadius:BorderRadius.circular(20),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>StoryPage(story:s,
              favorite:favorites.contains(s.id),onFavorite:()=>toggle(s.id)))),
            child:Card(clipBehavior:Clip.antiAlias,elevation:2,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),
              child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                Expanded(child:SvgPicture.asset(s.image,fit:BoxFit.cover)),
                Padding(padding:const EdgeInsets.fromLTRB(10,8,10,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text(s.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold)),
                  const SizedBox(height:4),Row(children:[Expanded(child:Text(s.category,style:const TextStyle(color:Colors.deepPurple))),
                    Icon(favorites.contains(s.id)?Icons.favorite:Icons.auto_stories,color:Colors.pink,size:19)])
                ]))
              ])));
          }))
      ]),
      bottomNavigationBar:BottomAppBar(child:Padding(padding:const EdgeInsets.all(8),child:Text(
        'WONDERNEST 2027  •  حكايات صغيرة.. قيم عظيمة',textAlign:TextAlign.center,style:TextStyle(color:Colors.deepPurple.shade700,fontWeight:FontWeight.bold)))),
    ));
  }
}

class StoryPage extends StatefulWidget {
  final Story story; final bool favorite; final VoidCallback onFavorite;
  const StoryPage({super.key,required this.story,required this.favorite,required this.onFavorite});
  @override State<StoryPage> createState()=>_StoryPageState();
}
class _StoryPageState extends State<StoryPage>{
  late bool fav; bool showAnswers=false;
  @override void initState(){super.initState();fav=widget.favorite;}
  @override Widget build(BuildContext context){final s=widget.story;return Directionality(textDirection:TextDirection.rtl,
    child:Scaffold(appBar:AppBar(title:Text('الحكاية ${s.id}'),actions:[IconButton(
      icon:Icon(fav?Icons.favorite:Icons.favorite_border,color:Colors.pink),onPressed:(){setState(()=>fav=!fav);widget.onFavorite();})]),
      body:ListView(padding:const EdgeInsets.all(18),children:[
        ClipRRect(borderRadius:BorderRadius.circular(22),child:AspectRatio(aspectRatio:1.5,child:SvgPicture.asset(s.image,fit:BoxFit.cover))),
        const SizedBox(height:16),Text(s.title,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold,color:Color(0xFF7045A5))),
        const SizedBox(height:8),Wrap(spacing:8,children:[Chip(label:Text(s.category)),Chip(label:Text('العمر 4–8 سنوات')),Chip(label:Text('3 دقائق'))]),
        const SizedBox(height:12),Text(s.story,style:const TextStyle(fontSize:19,height:1.9)),
        const SizedBox(height:18),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFFFFE8A8),borderRadius:BorderRadius.circular(18)),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('🌟 العبرة والدرس المستفاد',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
            const SizedBox(height:8),Text(s.moral,style:const TextStyle(fontSize:18,height:1.6))])),
        const SizedBox(height:18),const Text('🧠 هيا نفكر معاً!',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        ...s.questions.asMap().entries.map((e)=>Card(child:ListTile(leading:CircleAvatar(child:Text('${e.key+1}')),title:Text(e.value),
          subtitle:const Text('ناقش الإجابة مع طفلك أو دعه يجيب بطريقته.')))),
        const SizedBox(height:20),FilledButton.icon(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back),label:const Text('العودة إلى القصص'))
      ])));
  }
}
