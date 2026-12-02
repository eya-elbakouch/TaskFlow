import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override State<AuthScreen> createState()=>_AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final name=TextEditingController(),email=TextEditingController(),password=TextEditingController();
  bool register=false,loading=false,showPassword=false;
  Future<void> submit() async {
    setState(()=>loading=true);
    try {
      final data=await ApiService.auth(register?'register':'login',{
        if(register)'name':name.text.trim(),'email':email.text.trim(),'password':password.text});
      final p=await SharedPreferences.getInstance();
      await p.setString('token',data['token']); await p.setString('name',data['name']??'');
      if(!mounted)return;
      Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomeScreen()));
    } catch(e){ if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Exception: ','')))); }
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(body:Center(child:SingleChildScrollView(
    padding:const EdgeInsets.all(26),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(
      crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Container(height:78,width:78,decoration:BoxDecoration(color:const Color(0xFFEDE8F7),borderRadius:BorderRadius.circular(25)),
          child:const Icon(Icons.check_circle_outline_rounded,color:Color(0xFF8B78B8),size:42)),
        const SizedBox(height:25),const Text('TaskFlow',style:TextStyle(fontSize:34,fontWeight:FontWeight.w800,color:Color(0xFF514568))),
        const SizedBox(height:7),Text(register?'Crée ton espace de productivité':'Heureux de te revoir !',style:const TextStyle(color:Colors.black54,fontSize:16)),
        const SizedBox(height:30),
        if(register) ...[TextField(controller:name,decoration:const InputDecoration(labelText:'Nom complet',prefixIcon:Icon(Icons.person_outline))),const SizedBox(height:14)],
        TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Adresse e-mail',prefixIcon:Icon(Icons.mail_outline))),
        const SizedBox(height:14),
        TextField(controller:password,obscureText:!showPassword,decoration:InputDecoration(labelText:'Mot de passe',prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(icon:Icon(showPassword?Icons.visibility_off:Icons.visibility),onPressed:()=>setState(()=>showPassword=!showPassword)))),
        const SizedBox(height:24),
        ElevatedButton(onPressed:loading?null:submit,child:loading?const CircularProgressIndicator(color:Colors.white):Text(register?'Créer mon compte':'Se connecter')),
        const SizedBox(height:12),TextButton(onPressed:()=>setState(()=>register=!register),child:Text(register?'J’ai déjà un compte · Connexion':'Pas encore de compte ? Créer un compte')),
        const SizedBox(height:24),const Text('Organise tes journées avec sérénité.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black45)),
      ])))));
}
