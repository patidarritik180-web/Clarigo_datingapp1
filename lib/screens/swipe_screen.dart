import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/swipe_controller.dart';
import '../services/auth_service.dart';
import '../widgets/swipe_card.dart';
import 'accepted_screen.dart';
import 'rejected_screen.dart';
import 'login_screen.dart';

class SwipeScreen extends StatelessWidget {
  const SwipeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SwipeController>();
    final authService = AuthService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('Clarigo',
            style: TextStyle(
                color: Color(0xFFFF6B6B),
                fontWeight: FontWeight.bold,
                fontSize: 24)),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.green),
            onPressed: () => Get.to(() => const AcceptedScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () => Get.to(() => const RejectedScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.grey),
            onPressed: () async {
              await authService.clearSession();
              Get.offAll(() => const LoginScreen());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off,
                    size: 60, color: Colors.grey),
                const SizedBox(height: 16),
                Text(controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: controller.fetchUsers,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (controller.users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('😴',
                    style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                const Text("You've seen everyone!",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: controller.resetAll,
                  child: const Text('Start Over'),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  _StatChip(
                      icon: Icons.favorite,
                      color: Colors.green,
                      label:
                      '${controller.acceptedUsers.length}'),
                  Text('${controller.users.length} left',
                      style:
                      const TextStyle(color: Colors.grey)),
                  _StatChip(
                      icon: Icons.close,
                      color: Colors.red,
                      label:
                      '${controller.rejectedUsers.length}'),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (controller.users.length >= 3)
                      Transform.scale(
                        scale: 0.90,
                        child: Transform.translate(
                          offset: const Offset(0, 16),
                          child: _buildStaticCard(
                              context, controller.users[2]),
                        ),
                      ),
                    if (controller.users.length >= 2)
                      Transform.scale(
                        scale: 0.95,
                        child: Transform.translate(
                          offset: const Offset(0, 8),
                          child: _buildStaticCard(
                              context, controller.users[1]),
                        ),
                      ),
                    SwipeCard(
                      key: ValueKey(controller.users[0].id),
                      user: controller.users[0],
                      onLike: () => controller
                          .swipeRight(controller.users[0]),
                      onDislike: () => controller
                          .swipeLeft(controller.users[0]),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ActionButton(
                    icon: Icons.close,
                    color: Colors.red,
                    size: 56,
                    onTap: () => controller
                        .swipeLeft(controller.users[0]),
                  ),
                  const SizedBox(width: 20),
                  _ActionButton(
                    icon: Icons.star,
                    color: Colors.blue,
                    size: 44,
                    onTap: () => controller
                        .swipeRight(controller.users[0]),
                  ),
                  const SizedBox(width: 20),
                  _ActionButton(
                    icon: Icons.favorite,
                    color: const Color(0xFFFF6B6B),
                    size: 56,
                    onTap: () => controller
                        .swipeRight(controller.users[0]),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStaticCard(BuildContext context, user) {
    final size = MediaQuery.of(context).size;
    return SizedBox(
      width: size.width * 0.9,
      height: size.height * 0.65,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(user.image, fit: BoxFit.cover),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _StatChip(
      {required this.icon,
        required this.color,
        required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;
  const _ActionButton(
      {required this.icon,
        required this.color,
        required this.size,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Icon(icon, color: color, size: size * 0.48),
      ),
    );
  }
}