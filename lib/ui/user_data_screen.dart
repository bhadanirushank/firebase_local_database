import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_local_database/common_widget/delete_dialog_box.dart';
import 'package:firebase_local_database/ui/create_user.dart';
import 'package:firebase_local_database/ui/post_data_screen.dart';
import 'package:flutter/material.dart';

import '../model/user_model.dart';

class UserDataScreen extends StatefulWidget {
  const UserDataScreen({super.key,});

  @override
  State<UserDataScreen> createState() => _UserDataScreenState();
}

class _UserDataScreenState extends State<UserDataScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Users",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 24))),

      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text('No Data Found', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              );
            }

            final docs = snapshot.data!.docs;

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostDataScreen(userId: docs[index].id, userName: data['name'], ),
                      ),
                    );
                  },
                  child: Card(
                    child: ListTile(
                      title: Text(data['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${data['email']} | Age: ${data['age']}"),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CreateUser(userId: docs[index].id, user: UserModel.fromMap(data)),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog(
                                context: context,
                                builder: (context) => const DeleteDialog(
                                  title: 'Delete user',
                                  message: 'Are you sure delete user',
                                ),
                              );

                              if (confirm != true) return;

                              final userId = docs[index].id;

                              final postsSnapshot = await FirebaseFirestore.instance
                                  .collection('posts')
                                  .where('userId', isEqualTo: userId)
                                  .get();

                              for (var post in postsSnapshot.docs) {
                                final commentsSnapshot = await FirebaseFirestore.instance
                                    .collection('comments')
                                    .where('postId', isEqualTo: post.id)
                                    .get();

                                for (var comment in commentsSnapshot.docs) {
                                  await FirebaseFirestore.instance
                                      .collection('comments')
                                      .doc(comment.id)
                                      .delete();
                                }

                                await FirebaseFirestore.instance
                                    .collection('posts')
                                    .doc(post.id)
                                    .delete();
                              }

                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(userId)
                                  .delete();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateUser()));
        },
        label: const Text('Create User'),
      ),
    );
  }
}
