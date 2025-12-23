import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_local_database/controller/home_controller.dart';
import 'package:firebase_local_database/model/comment_model.dart';
import 'package:firebase_local_database/model/post_model.dart';
import 'package:firebase_local_database/model/user_model.dart';
import 'package:firebase_local_database/ui/create_post.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../common_widget/delete_dialog_box.dart';

class PostDataScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final UserModel? userModel;
  final CommentModel? commentModel;
  final PostModel? postModel;

  const PostDataScreen({
    super.key,
    required this.userId,
    required this.userName,
    this.userModel,
    this.commentModel,
    this.postModel,
  });

  @override
  State<PostDataScreen> createState() => _PostDataScreenState();
}

class _PostDataScreenState extends State<PostDataScreen> {
  final TextEditingController commentController = TextEditingController();
  String? editingCommentId;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(title: Text("${widget.userName}'s Posts")),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('posts').where('userId', isEqualTo: widget.userId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No Posts Found"));
          }

          var posts = snapshot.data!.docs;

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final postId = posts[index].id;

              var data = posts[index].data();

              return GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    backgroundColor: Colors.grey,
                    builder: (context) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                        child: SizedBox(
                          height: height * 0.8,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                StreamBuilder<QuerySnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection('comments')
                                      .where('postId', isEqualTo: postId)
                                      .snapshots(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState == ConnectionState.waiting) {
                                      return const Center(child: CircularProgressIndicator());
                                    }

                                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                                      return const Center(
                                        child: Text(
                                          'No Comment Found',
                                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                        ),
                                      );
                                    }
                                    final comment = snapshot.data!.docs;
                                    return Expanded(
                                      child: ListView.builder(
                                        itemCount: comment.length,
                                        itemBuilder: (context, index) {
                                          final commentDoc = comment[index];
                                          final data = commentDoc.data() as Map<String, dynamic>;
                                          return ListTile(
                                            title: Text(
                                              data['body'],
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                                  onPressed: () {
                                                    setState(() {
                                                      editingCommentId = commentDoc.id;
                                                      commentController.text = data['body'];
                                                    });
                                                  },
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.delete, color: Colors.red),
                                                  onPressed: () async {
                                                    final confirm = await showDialog(
                                                      context: context,
                                                      builder: (context) => const DeleteDialog(
                                                        title: 'Delete comment',
                                                        message: 'Are you sure delete comment',
                                                      ),
                                                    );

                                                    if (confirm == true) {
                                                      await FirebaseFirestore.instance
                                                          .collection('comments')
                                                          .doc(commentDoc.id)
                                                          .delete();
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),

                                SizedBox(height: 12),
                                Positioned(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 15),
                                    child: TextField(
                                      controller: commentController,
                                      decoration: InputDecoration(
                                        labelText: 'Enter Comment',
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                        suffixIcon: IconButton(
                                          icon: Icon(Icons.arrow_forward_ios_sharp),
                                          onPressed: () async {
                                            if (commentController.text.trim().isEmpty) return;

                                            if (editingCommentId == null) {
                                              await FirebaseFirestore.instance.collection('comments').add({
                                                'body': commentController.text.trim(),
                                                'userId': widget.userId,
                                                'postId': postId,
                                                'createdAt': FieldValue.serverTimestamp(),
                                              });
                                            } else {
                                              await FirebaseFirestore.instance
                                                  .collection('comments')
                                                  .doc(editingCommentId)
                                                  .update({
                                                    'body': commentController.text.trim(),
                                                    'updatedAt': FieldValue.serverTimestamp(),
                                                  });
                                            }

                                            commentController.clear();
                                            setState(() {
                                              editingCommentId = null;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (data['photo'] != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              base64Decode(data['photo']),
                              height: 300,
                              width: double.infinity,
                              fit: BoxFit.fitHeight,
                            ),
                          ),

                        SizedBox(height: 8),
                        Text(data['title'], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                        SizedBox(height: 4),

                        Text(data['body'], style: TextStyle(fontSize: 14)),

                        SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CreatePost(userId: posts[index].id, post: PostModel.fromMap(data)),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final confirm = await showDialog(
                                  context: context,
                                  builder: (context) =>
                                      DeleteDialog(title: 'Delete Post', message: 'Are you sure delete post'),
                                );

                                if (confirm != true) return;

                                final postId = posts[index].id;

                                final commentsSnapshot = await FirebaseFirestore.instance
                                    .collection('comments')
                                    .where('postId', isEqualTo: postId)
                                    .get();

                                for (var comment in commentsSnapshot.docs) {
                                  await FirebaseFirestore.instance.collection('comments').doc(comment.id).delete();
                                }

                                await FirebaseFirestore.instance.collection('posts').doc(postId).delete();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // child: Card(
                //   child: ListTile(
                //     title: Text(data['title']),
                //     subtitle: Text(data['body']),
                //     trailing: Row(
                //       mainAxisSize: MainAxisSize.min,
                //       children: [
                //         IconButton(
                //           icon:  Icon(Icons.edit, color: Colors.blue),
                //           onPressed: () {
                //             Navigator.push(
                //               context,
                //               MaterialPageRoute(
                //                 builder: (context) =>
                //                     CreatePost(userId: posts[index].id, post: PostModel.fromMap(data)),
                //               ),
                //             );
                //           },
                //         ),
                //         IconButton(
                //           icon:  Icon(Icons.delete, color: Colors.red),
                //           onPressed: () async {
                //             final confirm = await showDialog(
                //               context: context,
                //               builder: (context) =>
                //                    DeleteDialog(title: 'Delete Post', message: 'Are you sure delete post'),
                //             );
                //
                //             if (confirm != true) return;
                //
                //             final postId = posts[index].id;
                //
                //             final commentsSnapshot = await FirebaseFirestore.instance
                //                 .collection('comments')
                //                 .where('postId', isEqualTo: postId)
                //                 .get();
                //
                //             for (var comment in commentsSnapshot.docs) {
                //               await FirebaseFirestore.instance.collection('comments').doc(comment.id).delete();
                //             }
                //
                //             await FirebaseFirestore.instance.collection('posts').doc(postId).delete();
                //           },
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        label: Text("Create Post"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CreatePost(userId: widget.userId, userName: widget.userName),
            ),
          );
        },
      ),
    );
  }
}
