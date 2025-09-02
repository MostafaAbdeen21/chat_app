import 'package:chat_app/components/chat_style.dart';
import 'package:chat_app/constans/constans.dart';
import 'package:chat_app/cubits/chat_cubit/chat_cubit.dart';
import 'package:chat_app/cubits/chat_cubit/chat_states.dart';
import 'package:chat_app/features/authertications/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
class ChatScreen extends StatelessWidget {
   ChatScreen({super.key});
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();


  void logout()async{
     await FirebaseAuth.instance.signOut();
   }

  @override
  Widget build(BuildContext context) {
    final email = ModalRoute.of(context)?.settings.arguments as String?;

    if (email == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Error"),
        ),
        body: const Center(
          child: Text("No email provided!"),
        ),
      );
    }
    return BlocBuilder<ChatCubit, ChatState>(
        builder: (context, state){
          if (state is ChatLoading){
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator() ,
              ),
            );
          }else if (state is ChatFailure){
            return Scaffold(
              appBar: AppBar(
                title: const Text("error"),
              ),
              body: Center(
                child: Text("Error: ${state.error}"),
              ),
            );
          } else if (state is ChatSuccess){
            final messages = state.messages;
            return Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: Colors.blue,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Chat",style: TextStyle(color: Colors.white),)
                  ],
                ),
                actions: [
                  IconButton(
                      onPressed: (){
                        showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return  Center(
                                child: SizedBox(height: 215,
                                  child: AlertDialog(
                                      // title: Text("Sign Out"),
                                      content: Column(
                                        children: [
                                          Text("Are you sure you want to sign out ?"),
                                          Row(mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              TextButton(
                                                  onPressed: (){
                                                    logout();
                                                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
                                                  },
                                                  child: Text("Yes")),
                                              TextButton(
                                                  onPressed: (){
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: Text("No")),
                                            ],
                                          )
                                        ],
                                      )
                                  ),
                                ),
                              );
                            }
                            );
                      },
                      icon: Icon(Icons.exit_to_app,))
                ],
              ),
              body: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(image: AssetImage("assets/background.jpg"))
                ),
                child: Column(
                  children: [
                    Expanded(
                        child: ListView.builder(
                          reverse: true,
                            controller: scrollController,
                            itemCount: messages.length,
                            itemBuilder: (context, index){
                            final message = messages[index];
                            return message.id == email
                                ? ChatBubble(message: message):
                                ChatBubbleForFriend(message: message);
                            }
                        )
                    ),
                    Padding(
                        padding: EdgeInsets.all(16),
                      child: TextField(
                        controller: controller,
                        onSubmitted: (data){
                          if (data.trim().isNotEmpty){
                            context.read<ChatCubit>().sendMessage(data.trim(), email);
                            controller.clear();
                            scrollController.animateTo(0, duration: Duration(seconds: 1), curve: Curves.fastOutSlowIn);
                          }
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16)
                          ),
                          suffixIcon: IconButton(
                              onPressed: (){
                                final data = controller.text.trim();
                                if (data.isNotEmpty){
                                  context.read<ChatCubit>().sendMessage(data, email);
                                  controller.clear();
                                  scrollController.animateTo(0, duration: Duration(seconds: 1), curve: Curves.fastOutSlowIn);

                                }
                              },
                              icon: Icon(Icons.send,color: AppColors.darkBlueGreen)
                          ),
                          hintText: "Send Message"
                        ),
                      ),

                    )
                  ],
                ),
              ),
            );
          }else {
            return Scaffold(
              body: Center(
                child: Text("No message yet."),
              ),
            );
          }
        },
    );
  }
}
