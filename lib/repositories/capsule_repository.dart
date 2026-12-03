import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/capsule_model.dart';

class CapsuleRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Usuário não autenticado.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _capsulesCollection {
    return _firestore.collection('users').doc(_uid).collection('capsules');
  }

  String get _storageKey => 'chronos_capsules_$_uid';

  Future<List<CapsuleModel>> getCapsules() async {
    try {
      final snapshot = await _capsulesCollection.get();

      final capsules = snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return CapsuleModel.fromJson(data);
      }).toList();

      capsules.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      await _saveCache(capsules);

      return capsules;
    } catch (error) {
      final cachedCapsules = await _getCache();

      // Se existe cache, permite consultar os dados offline.
      if (cachedCapsules != null) {
        return cachedCapsules;
      }

      rethrow;
    }
  }

  Future<List<CapsuleModel>?> _getCache() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);

    if (data == null) {
      return null;
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((item) => CapsuleModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _saveCache(List<CapsuleModel> capsules) async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode(
      capsules.map((capsule) => capsule.toJson()).toList(),
    );

    await prefs.setString(_storageKey, data);
  }

  Future<void> saveCapsules(List<CapsuleModel> capsules) async {
    await _saveCache(capsules);
  }

  Future<void> addCapsule(CapsuleModel capsule) async {
    await _capsulesCollection.doc(capsule.id).set(capsule.toJson());

    await getCapsules();
  }

  Future<void> updateCapsule(CapsuleModel updatedCapsule) async {
    final document = _capsulesCollection.doc(updatedCapsule.id);

    final snapshot = await document.get();

    if (!snapshot.exists) {
      throw Exception('Cápsula não encontrada.');
    }

    await document.update(updatedCapsule.toJson());

    await getCapsules();
  }

  Future<void> deleteCapsule(String id) async {
    final document = _capsulesCollection.doc(id);

    final snapshot = await document.get();

    if (!snapshot.exists) {
      throw Exception('Cápsula não encontrada.');
    }

    await document.delete();

    await getCapsules();
  }
}
