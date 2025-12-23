import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_local_database/common_widget/text_field.dart';
import 'package:firebase_local_database/controller/home_controller.dart';
import 'package:firebase_local_database/model/post_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CreatePost extends StatefulWidget {
  final String userId;
  final String? userName;
  final PostModel? post;

  const CreatePost({super.key, required this.userId, this.userName, this.post});

  @override
  State<CreatePost> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePost> {
  final HomeController controller = Get.put(HomeController());
  final ImagePicker picker = ImagePicker();
  File? image;
  TextEditingController titleController = TextEditingController();
  TextEditingController bodyController = TextEditingController();
  WidgetStatesController imageController = WidgetStatesController();

  @override
  void initState() {
    if (widget.post != null) {
      titleController.text = widget.post!.title ?? "";
      bodyController.text = widget.post!.body ?? "";
      controller.imageBase64 = widget.post!.photo ?? "";
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.clearImage();
      });
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text('Create Post', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30)),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                spacing: 20,
                children: [
                  CustomFormField(
                    controller: titleController,
                    label: 'Title',
                    hint: 'Title',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please Enter Title";
                      }
                      return null;
                    },
                  ),
                  CustomFormField(
                    controller: bodyController,
                    label: 'Body',
                    hint: 'Body',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please Enter Body";
                      }
                      return null;
                    },
                  ),
                  Row(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton(
                            statesController: imageController,
                            onPressed: controller.pickFromGallery,
                            child: Text("Pick from Gallery"),
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            statesController: imageController,
                            onPressed: controller.pickFromCamera,
                            child: Text("Pick from Camera"),
                          ),
                        ],
                      ),
                      SizedBox(width: 40),
                      controller.imageBase64 != null
                          ? Image.memory(base64Decode(controller.imageBase64!), height: 200)
                          : Text("Please select image", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      if (widget.post == null) {
                        FirebaseFirestore.instance.collection('posts').add({
                          'title': titleController.text,
                          'body': bodyController.text,
                          'userId': widget.userId,
                          'userName': widget.userName,
                          'photo': controller.imageBase64,
                          'createdAt': Timestamp.now(),
                        });
                      } else {
                        FirebaseFirestore.instance.collection('posts').doc(widget.userId).update({
                          'title': titleController.text,
                          'body': bodyController.text,
                          'photo': controller.imageBase64,
                        });
                      }
                      if (widget.post == null) {
                        controller.clearImage();
                      }
                      Navigator.pop(context);
                    },
                    child: Text(widget.post == null ? 'Create Post' : 'Update Post'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
