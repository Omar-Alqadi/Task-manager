import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../data/sync/sync_service.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Rx<User?> firebaseUser = Rx<User?>(null);
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? user) {
    if (user != null) {
      // User logged in, trigger migration and start sync
      if (Get.isRegistered<SyncService>()) {
         final SyncService syncService = Get.find<SyncService>();
         syncService.startSync(user.uid);
      }
    } else {
      // User logged out
      if (Get.isRegistered<SyncService>()) {
        final SyncService syncService = Get.find<SyncService>();
        syncService.stopSync();
      }
    }
  }

  Future<bool> signInWithEmailPassword(String email, String password) async {
    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      Get.snackbar('Sign In Failed', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signUpWithEmailPassword(String email, String password) async {
    try {
      isLoading.value = true;
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      Get.snackbar('Sign Up Failed', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
