import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_local_database/controller/home_controller.dart';
import 'package:firebase_local_database/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_material_pickers/flutter_material_pickers.dart';
import 'package:firebase_local_database/common_widget/text_field.dart';
import 'package:get/get.dart';

class CreateUser extends StatefulWidget {
  final UserModel? user;
  final String? userId;

  const CreateUser({this.user, super.key, this.userId});

  @override
  State<CreateUser> createState() => _CreateUserState();
}

class _CreateUserState extends State<CreateUser> {
  final formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  HomeController homeController = HomeController();
  WidgetStatesController ageController = WidgetStatesController();

  int? selectedAge;

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      nameController.text = widget.user!.name ?? "";
      emailController.text = widget.user!.email ?? "";
      selectedAge = int.tryParse(widget.user!.age ?? "");
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: HomeController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text('Create User', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30)),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: formKey,
                child: Column(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomFormField(
                      label: 'Name',
                      hint: 'Enter Name',
                      controller: nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your name";
                        }
                        return null;
                      },
                    ),
                    CustomFormField(
                      label: 'Email',
                      hint: 'Ex : abc@gmail.com',
                      controller: emailController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Email required";
                        }

                        final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
                        if (!emailRegex.hasMatch(value)) {
                          return "not valid email";
                        }
                        return null;
                      },
                    ),

                    Row(
                      children: [
                        ElevatedButton(
                          statesController: ageController,
                          style: ButtonStyle(
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                          onPressed: () async {
                            final value = await showMaterialNumberPicker(
                              context: context,
                              title: 'Select Age',
                              minNumber: 18,
                              maxNumber: 100,
                              selectedNumber: selectedAge ?? 18,
                            );

                            if (value != null) {
                              setState(() {
                                selectedAge = value;
                              });
                            }
                          },
                          child: Text(widget.userId == null ? 'Pick Age' : 'Update Age'),
                        ),

                        const SizedBox(width: 20),

                        Text(selectedAge?.toString() ?? "Select age", style: const TextStyle(fontSize: 18)),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          if (widget.userId == null) {
                            controller.addUser(
                              name: nameController.text,
                              email: emailController.text,
                              age: selectedAge?.toString() ?? "",
                            );
                          } else {
                            FirebaseFirestore.instance.collection('users').doc(widget.userId).update({
                              'name': nameController.text,
                              'email': emailController.text,
                              'age': selectedAge.toString(),
                            });
                          }

                          Navigator.pop(context);
                        }
                      },

                      style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.black)),
                      child: Text(
                        (widget.userId) != null ? 'Update User' : 'Create user',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
