import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class HomeController extends GetxController {
  String? imageBase64;

  final ImagePicker picker = ImagePicker();

  void clearImage(){
    imageBase64 =  null;
    update();
  }

  Future<void> pickFromGallery() async {
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      Uint8List bytes = await pickedFile.readAsBytes();
      imageBase64 = base64Encode(bytes);

      update();
    }
  }

  Future<void> pickFromCamera() async {
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (pickedFile != null) {
      Uint8List bytes = await pickedFile.readAsBytes();
      imageBase64 = base64Encode(bytes);

      update();
    }
  }

  Future<void> addComment({required String body}) {
    return FirebaseFirestore.instance.collection('comments').add({'body': body});
  }

  Future<void> addPost({
    required String title,
    required String body,
    required String userId,
    required String userName,
    required String photo,
  }) {
    return FirebaseFirestore.instance.collection('posts').add({
      'title': title,
      'body': body,
      'userId': userId,
      'userName': userName,
      'photo': imageBase64,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> addUser({required String name, required String email, required String age}) {
    CollectionReference users = FirebaseFirestore.instance.collection('users');

    return users
        .add({'name': name, 'email': email, 'age': age})
        .then((value) => print("User added successfully!"))
        .catchError((error) => print("Failed to add user: $error"));
  }

  Future<void> getUserData() {
    CollectionReference users = FirebaseFirestore.instance.collection('users');

    return users
        .get()
        .then((QuerySnapshot snapshot) {
          snapshot.docs.forEach((doc) {
            print('${doc.id} => ${doc.data()}');
          });
        })
        .catchError((error) => print("Failed to fetch users: $error"));
  }
}
