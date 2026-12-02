import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vivahbharath_app/function.dart';
import 'package:vivahbharath_app/model/add_trust_badge_model.dart';
import 'package:vivahbharath_app/model/delete_trust_badge_model.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/model/view_trust_badge_model.dart';
import 'package:vivahbharath_app/services/provider_helper_class.dart';

class DrawerProvider extends ProviderHelperClass with ChangeNotifier {
  AddTrustBadgeModel? addTrustBadgeModel;
  String? addTrustBadgeError;

  ViewTrustBadgeModel? viewTrustBadgeModel;
  DeleteTrustBadgeModel? deleteTrustBadgeModel;


  Future<bool> addTrustBadge({
    required String badgetype,
    required File document,
  }) async {
    addTrustBadgeError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      addTrustBadgeError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.addTrustBadge(
          badgetype: badgetype, document: document);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is AddTrustBadgeModel) {
        addTrustBadgeModel = result;
      } else if (result is ErrorResponseModel) {
        addTrustBadgeError =
            result.errorMessage ?? 'Something went wrong. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in add trust badge :$e');
      addTrustBadgeError = 'Something went wrong. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }


  String? viewTrustBadgeError;
  String? deleteTrustBadgeError;

  /// Loads all trust badges into [viewTrustBadgeModel].
  /// On failure [viewTrustBadgeError] holds a message to show the user.
  Future<bool> viewTrustBadge() async {
    viewTrustBadgeError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      viewTrustBadgeError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.viewTrustBadge();
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is ViewTrustBadgeModel) {
        viewTrustBadgeModel = result;
      } else if (result is ErrorResponseModel) {
        viewTrustBadgeError = result.errorMessage ??
            'Could not load your trust badges. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in view trust badge: $e');
      viewTrustBadgeError =
          'Could not load your trust badges. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }

  /// Deletes the document of trust badge [badgeType]
  /// (`identity`, `qualification` or `professional`).
  /// On failure [deleteTrustBadgeError] holds a message to show the user.
  Future<bool> deleteTrustBadge(String badgeType) async {
    deleteTrustBadgeError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      deleteTrustBadgeError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.deleteTrustBadge(badgeType);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is DeleteTrustBadgeModel) {
        deleteTrustBadgeModel = result;
      } else if (result is ErrorResponseModel) {
        deleteTrustBadgeError = result.errorMessage ??
            'Could not delete the document. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in delete trust badge: $e');
      deleteTrustBadgeError =
          'Could not delete the document. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }

  @override
  void updateLoadState(LoaderState state) {
    loaderState = state;
    notifyListeners();
  }
}
