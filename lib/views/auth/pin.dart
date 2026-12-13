import 'package:bKash_flutter/controllers/auth_controller.dart';
import 'package:bKash_flutter/controllers/home_controller.dart';
import 'package:bKash_flutter/global_widgets/custom_auth_app_bar.dart';
import 'package:bKash_flutter/global_widgets/custom_bottom_bar_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class PinCodeScreen extends StatefulWidget {
  const PinCodeScreen({super.key});
  @override
  State<PinCodeScreen> createState() => _PinCodeScreenState();
}

class _PinCodeScreenState extends State<PinCodeScreen> {
  bool buttonActive=false;
  final _formKey=GlobalKey<FormState>();
  static Map arguments=Get.arguments ?? {'state':'login'};
  final String state=arguments['state'] ?? 'login';

  @override
  Widget build(BuildContext context) {
    final controller=Get.put(AuthController());
    final homeController=Get.put(HomeController());
    final displayNumber=controller.number.value.isNotEmpty ? controller.number.value : (homeController.userData.value.phoneNumber ?? '');
    return Scaffold(
      appBar: const CustomAuthAppBar(),
      body: SingleChildScrollView(child:Padding(padding:const EdgeInsets.only(left:25,right:25),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const SizedBox(height:35),
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Image.asset('assets/images/bKash_logo.png',height:45),Lottie.network('https://assets10.lottiefiles.com/packages/lf20_hrczfk4y.json',height:60,width:60)]),
        const SizedBox(height:20),
        Text(state=='register'?'Set PIN Number':'Log In',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:20)),
        const Text('to your app account',style:TextStyle(fontWeight:FontWeight.w300,color:Colors.black,fontSize:20)),
        const SizedBox(height:40),
        Text('App Account Number',style:TextStyle(fontWeight:FontWeight.bold,color:Colors.black.withOpacity(0.6))),
        TextFormField(readOnly:true,decoration:InputDecoration(hintText:displayNumber,hintStyle:const TextStyle(color:Colors.black,fontWeight:FontWeight.w400))),
        const SizedBox(height:25),
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('App PIN',style:TextStyle(color:Colors.black,fontWeight:FontWeight.w400)),const Text('Contact administrator for PIN reset',style:TextStyle(color:Colors.pink,fontSize:11))]),
        Form(key:_formKey,child:TextFormField(onChanged:(value){controller.pin.value=value;setState(()=>buttonActive=value.length==6);},validator:(value){if(value==null||value.isEmpty)return 'Please enter your app PIN';if(value.length!=6)return 'PIN must be 6 digits';return null;},style:const TextStyle(color:Colors.black,fontSize:20),obscureText:true,obscuringCharacter:'•',keyboardType:TextInputType.number,decoration:InputDecoration(hintText:'Enter 6-digit app PIN',hintStyle:TextStyle(color:Colors.black.withOpacity(0.4),fontWeight:FontWeight.w300,fontSize:14))))
      ]))),
      bottomNavigationBar:CustomBottomBarButton(enable:buttonActive,onTap:(){if(!_formKey.currentState!.validate())return;controller.loginWithPin();}),
    );
  }
}
