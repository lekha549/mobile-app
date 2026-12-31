import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/stock/domain/entities/stock_item.dart';

/// Service handling Firebase initialization, Authentication, and Firestore
/// inventory storage for Stocka.
class FirebaseService {
  FirebaseService._();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp();
      _initialized = true;
    } catch (_) {
      // Allows local offline fallback if FirebaseOptions are not yet configured.
      _initialized = false;
    }
  }

  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;

  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return auth.signInWithEmailAndPassword(email: email, password: password);
  }

  static Future<UserCredential> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cred = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    await firestore.collection('users').doc(cred.user?.uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return cred;
  }

  static Future<void> signOut() => auth.signOut();

  static CollectionReference<Map<String, dynamic>> get _inventoryRef =>
      firestore.collection('inventory');

  static Future<void> saveInventoryItem(StockItem item) {
    return _inventoryRef.doc(item.id).set({
      'id': item.id,
      'name': item.name,
      'sku': item.sku,
      'category': item.category,
      'quantity': item.quantity,
      'minThreshold': item.minThreshold,
      'unitPrice': item.unitPrice,
      'unit': item.unit,
      'updatedAt': item.updatedAt.toIso8601String(),
    });
  }

  static Future<void> deleteInventoryItem(String id) {
    return _inventoryRef.doc(id).delete();
  }
}
