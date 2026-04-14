import 'package:get/get.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

// Interview: GetX controller is like the "brain" of the app
// It holds all data and business logic
// UI widgets just OBSERVE this controller and rebuild when data changes
// This is much cleaner than setState() everywhere

class SwipeController extends GetxController {
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService.instance;

  // RxList = Observable List (Rx means Reactive)
  // When this list changes, any widget watching it automatically rebuilds
  // Interview: this is the core of GetX — reactive variables
  RxList<UserModel> users = <UserModel>[].obs;
  RxList<UserModel> acceptedUsers = <UserModel>[].obs;
  RxList<UserModel> rejectedUsers = <UserModel>[].obs;

  // RxBool for loading state — shows spinner while fetching
  RxBool isLoading = false.obs;

  // RxString for error message
  RxString errorMessage = ''.obs;

  // onInit is called automatically when controller is created
  // Interview: GetX lifecycle — onInit, onReady, onClose
  @override
  void onInit() {
    super.onInit();
    fetchUsers();        // fetch from API
    loadSwipedUsers();   // load from database
  }

  // Fetch users from API
  Future<void> fetchUsers() async {
    isLoading.value = true;  // show loading spinner
    errorMessage.value = '';

    try {
      final fetchedUsers = await _apiService.fetchUsers();
      users.assignAll(fetchedUsers); // assignAll replaces entire list
    } catch (e) {
      errorMessage.value = 'Failed to load users. Check internet connection.';
    } finally {
      isLoading.value = false; // hide spinner whether success or fail
    }
  }

  // Load previously swiped users from SQLite database
  Future<void> loadSwipedUsers() async {
    final accepted = await _dbService.getAcceptedUsers();
    final rejected = await _dbService.getRejectedUsers();
    acceptedUsers.assignAll(accepted);
    rejectedUsers.assignAll(rejected);
  }

  // Called when user swipes RIGHT (like)
  // Interview: notice we remove from users list AND save to database
  Future<void> swipeRight(UserModel user) async {
    users.remove(user);               // remove card from stack
    acceptedUsers.add(user);          // add to accepted list
    await _dbService.saveAcceptedUser(user); // save to SQLite
  }

  // Called when user swipes LEFT (dislike)
  Future<void> swipeLeft(UserModel user) async {
    users.remove(user);               // remove card from stack
    rejectedUsers.add(user);          // add to rejected list
    await _dbService.saveRejectedUser(user); // save to SQLite
  }

  // Reset — clear all swipes (useful for testing)
  void resetAll() {
    acceptedUsers.clear();
    rejectedUsers.clear();
    fetchUsers();
  }
}