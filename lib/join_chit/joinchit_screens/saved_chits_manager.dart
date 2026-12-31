import 'package:flutter/material.dart';
import '../../services/add_chit_api.dart';

class SavedChitsManager {
  static final ValueNotifier<List<Map<String, dynamic>>> savedListNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static final ValueNotifier<bool> loadingNotifier = ValueNotifier<bool>(false);
  static final ValueNotifier<String?> errorNotifier =
      ValueNotifier<String?>(null);

  static bool isSaved(String id) {
    final target = id.trim();
    if (target.isEmpty) return false;
    return savedListNotifier.value.any((item) => '${item['id']}' == target);
  }

  /// Fetches saved wishlist items from `type: 1022`.
  static Future<void> loadWishlist({bool showLoader = true}) async {
    if (showLoader) {
      loadingNotifier.value = true;
    }
    errorNotifier.value = null;

    final result = await AddChitApi.fetchWishlist();
    loadingNotifier.value = false;

    if (!result.success) {
      errorNotifier.value = result.message;
      return;
    }

    savedListNotifier.value = result.items;
  }

  /// Toggles/inserts a chit scheme via `type: 1021` with optimistic UI update.
  static Future<({bool success, bool isSaved, String message})> toggleSave(
      Map<String, dynamic> item) async {
    final id = '${item['id'] ?? ''}'.trim();
    final previous = List<Map<String, dynamic>>.from(savedListNotifier.value);
    final index = previous.indexWhere((element) => '${element['id']}' == id);
    final optimisticSaved = index == -1;

    final nextList = List<Map<String, dynamic>>.from(previous);
    if (index != -1) {
      nextList.removeAt(index);
    } else {
      final copy = Map<String, dynamic>.from(item);
      copy['isSaved'] = true;
      nextList.add(copy);
    }
    savedListNotifier.value = nextList;

    if (id.isEmpty) {
      return (
        success: false,
        isSaved: !optimisticSaved,
        message: 'Invalid chit scheme ID',
      );
    }

    final res = await AddChitApi.toggleWishlist(id);
    if (!res.success) {
      savedListNotifier.value = previous;
      return (
        success: false,
        isSaved: index != -1,
        message: res.message,
      );
    }

    final finalSaved = res.isWishlisted ?? optimisticSaved;
    final synced = List<Map<String, dynamic>>.from(previous);
    final existingIdx =
        synced.indexWhere((element) => '${element['id']}' == id);
    if (finalSaved && existingIdx == -1) {
      final copy = Map<String, dynamic>.from(item);
      copy['isSaved'] = true;
      synced.add(copy);
    } else if (!finalSaved && existingIdx != -1) {
      synced.removeAt(existingIdx);
    }
    savedListNotifier.value = synced;

    if (finalSaved) {
      loadWishlist(showLoader: false);
    }

    return (
      success: true,
      isSaved: finalSaved,
      message: res.message,
    );
  }
}
