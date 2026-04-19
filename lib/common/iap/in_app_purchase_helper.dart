import 'dart:async';
import 'dart:io';

import 'package:dhbwstudentapp/common/data/preferences/preferences_provider.dart';
import 'package:dhbwstudentapp/common/logging/analytics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inapp_purchase/flutter_inapp_purchase.dart';

enum PurchaseStateEnum {
  Purchased,
  NotPurchased,
  Unknown,
}

enum PurchaseResultEnum {
  Success,
  UserCancelled,
  Error,
  Pending,
}

typedef PurchaseCompletedCallback = Function(
  String? productId,
  PurchaseResultEnum result,
);

///
/// InAppPurchaseHelper class abstracts the native purchase functionality.
/// It provides methods to purchase products and consumables
///
class InAppPurchaseHelper {
  static const String WidgetProductId = "app_widget";

  final PreferencesProvider _preferencesProvider;

  StreamSubscription? _purchaseUpdatedSubscription;
  StreamSubscription? _purchaseErrorSubscription;

  PurchaseCompletedCallback? _purchaseCallback;

  InAppPurchaseHelper(this._preferencesProvider);

  ///
  /// Initializes the in app purchase library. This function has to be called
  /// at the start of the app.
  ///
  Future<void> initialize() async {
    print("Initializing in app purchases...");

    await FlutterInappPurchase.instance.initConnection();

    _purchaseUpdatedSubscription =
        FlutterInappPurchase.instance.purchaseUpdated.listen(_completePurchase);

    _purchaseErrorSubscription =
        FlutterInappPurchase.instance.purchaseError.listen((PurchaseResult? event) => _onPurchaseError(event));

    print("In app purchases initialized");

    await _completePendingPurchases();
  }

  ///
  /// Tries to buy a product by its id
  ///
  Future<PurchaseResultEnum> buyById(String id) async {
    print("Attempting to buy $id");

    await analytics.logEvent(name: "purchase_$id");

    await _preferencesProvider.setHasPurchasedSomething(true);

    try {
      if (Platform.isIOS) {
        await FlutterInappPurchase.instance.requestPurchase(
          RequestPurchaseProps.inApp((
            apple: RequestPurchaseIosProps(sku: id),
            google: null,
            useAlternativeBilling: null,
          )),
        );
      } else {
        await FlutterInappPurchase.instance.requestPurchase(
          RequestPurchaseProps.inApp((
            apple: null,
            google: RequestPurchaseAndroidProps(skus: [id]),
            useAlternativeBilling: null,
          )),
        );
      }

      return PurchaseResultEnum.Success;
    } on PlatformException catch (_) {
      _purchaseCallback?.call(id, PurchaseResultEnum.Error);

      return PurchaseResultEnum.Error;
    }
  }

  ///
  /// Checks if the user bought a product already.
  /// When the app is reinstalled this method returns false even if a product
  /// was bought previousley. After the [buyById] method is called it returns
  /// true if a product was bought previousley.
  ///
  Future<PurchaseStateEnum> didBuyId(String id) async {
    if (!await _preferencesProvider.getHasPurchasedSomething()) {
      return PurchaseStateEnum.NotPurchased;
    }

    List<Purchase> allPurchases = [];

    try {
      allPurchases =
          await FlutterInappPurchase.instance.getAvailablePurchases();
    } on Exception catch (_) {
      return PurchaseStateEnum.Unknown;
    }

    var productIdPurchases =
        allPurchases.where((element) => element.productId == id);

    if (productIdPurchases.isEmpty) {
      return PurchaseStateEnum.NotPurchased;
    }

    return productIdPurchases.any((element) => _isPurchased(element))
        ? PurchaseStateEnum.Purchased
        : PurchaseStateEnum.NotPurchased;
  }

  ///
  /// Sets the callback function that gets executed when a purchase succeeded
  /// or failed
  ///
  void setPurchaseCompleteCallback(PurchaseCompletedCallback callback) {
    _purchaseCallback = callback;
  }

  Future<void> _completePurchase(Purchase? item) async {
    if (item == null) return;
    var purchaseResult = _purchaseResultFromItem(item);

    _purchaseCallback?.call(item.productId, purchaseResult);

    if (purchaseResult == PurchaseResultEnum.Pending) return;
    if (await _hasFinishedTransaction(item)) return;

    print("Completing purchase: ${item.id} (${item.productId})");

    try {
      await FlutterInappPurchase.instance.finishTransaction(
        purchase: item,
        isConsumable: _isConsumable(item.productId),
      );

      await _preferencesProvider.set(
        "purchase_${item.productId}_finished",
        true,
      );

      await analytics.logEvent(name: "purchaseCompleted_${item.productId}");
    } catch (_) {
      print(_);
    }
  }

  PurchaseResultEnum _purchaseResultFromItem(Purchase item) {
    var purchaseResult = PurchaseResultEnum.Error;

    if (item is PurchaseAndroid) {
      switch (item.purchaseState) {
        case PurchaseState.Pending:
          purchaseResult = PurchaseResultEnum.Pending;
          break;
        case PurchaseState.Purchased:
          purchaseResult = PurchaseResultEnum.Success;
          break;
        case PurchaseState.Unknown:
          purchaseResult = PurchaseResultEnum.Error;
          break;
      }
    } else if (item is PurchaseIOS) {
      switch (item.purchaseState) {
        case PurchaseState.Purchased:
          purchaseResult = PurchaseResultEnum.Success;
          break;
        case PurchaseState.Pending:
          purchaseResult = PurchaseResultEnum.Pending;
          break;
        default:
          purchaseResult = PurchaseResultEnum.Error;
          break;
      }
    }

    return purchaseResult;
  }

  Future<bool> _hasFinishedTransaction(Purchase item) async {
    if (item is PurchaseAndroid && (item.isAcknowledgedAndroid == true)) {
      return true;
    }

    return await _preferencesProvider
            .get("purchase_${item.productId}_finished") ??
        false;
  }

  Future<void> _completePendingPurchases() async {
    print("Completing pending purchases");

    if (!await _preferencesProvider.getHasPurchasedSomething()) {
      print(
          "Abort complete pending purchases, the user did not buy something in the past");
      return;
    }

    List<Purchase> purchasedItems = [];

    if (Platform.isAndroid) {
      purchasedItems =
          await FlutterInappPurchase.instance.getAvailablePurchases();
    } else if (Platform.isIOS) {
      purchasedItems =
          await FlutterInappPurchase.instance.getPendingTransactionsIOS();
    }

    print("Found ${purchasedItems.length} pending purchases");

    purchasedItems.forEach(_completePurchase);
  }

  void _onPurchaseError(PurchaseResult? event) {
    if (event == null) return;
    print("Failed to purchase:");
    print(event.message);
    print(event.debugMessage);

    _purchaseCallback?.call(null, PurchaseResultEnum.Error);
  }

  bool _isConsumable(String id) {
    return false;
  }

  bool _isPurchased(Purchase item) {
    if (item is PurchaseAndroid) {
      return item.purchaseState == PurchaseState.Purchased;
    } else if (item is PurchaseIOS) {
      return item.purchaseState == PurchaseState.Purchased;
    }

    return false;
  }

  ///
  /// Disposes the subscriptions. Call this at the end of the object lifetime.
  ///
  void dispose() {
    _purchaseUpdatedSubscription?.cancel();
    _purchaseUpdatedSubscription = null;

    _purchaseErrorSubscription?.cancel();
    _purchaseErrorSubscription = null;
  }
}
