import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/swipe_controller.dart';

class AcceptedScreen extends StatelessWidget {
  const AcceptedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SwipeController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accepted',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.acceptedUsers.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('💚', style: TextStyle(fontSize: 60)),
                SizedBox(height: 16),
                Text('No accepted users yet',
                    style: TextStyle(
                        fontSize: 18, color: Colors.grey)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.acceptedUsers.length,
          itemBuilder: (context, index) {
            final user = controller.acceptedUsers[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(user.image,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[200],
                          child: const Icon(Icons.person))),
                ),
                title: Text(user.fullName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(user.email,
                        style: const TextStyle(fontSize: 12)),
                    Text('${user.city} • Age ${user.age}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey)),
                  ],
                ),
                trailing: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle),
                  child: const Icon(Icons.favorite,
                      color: Colors.green, size: 20),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}