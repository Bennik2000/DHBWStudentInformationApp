//
//  WidgetPlatformChannel.swift
//  Runner
//
//  Created by xamarin build on 10.12.20.
//  Copyright © 2020 The Chromium Authors. All rights reserved.
//

import Foundation
import Flutter
import WidgetKit

class WidgetPlatformChannel {
    func register(controller: FlutterViewController) {
        let widgetPlatformChannel = FlutterMethodChannel(
            name:"de.bennik2000.dhbwstudentapp/widget",
            binaryMessenger: controller.binaryMessenger)

        widgetPlatformChannel.setMethodCallHandler({
            (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
            if(call.method == "enableWidget") {
                WidgetUserDefaults().enableWidget()
                result(nil)
            }
            else if(call.method == "disableWidget") {
                WidgetUserDefaults().disableWidget()
                result(nil)
            }
            else if (call.method == "areWidgetsSupported") {
                if #available(iOS 14.0, *) {
                    result(true)
                }
                else {
                    result(false)
                }
            }
            else if (call.method == "reloadAllTimelines") {
                if #available(iOS 14.0, *) {
                    WidgetCenter.shared.reloadAllTimelines()
                }
                result(nil)
            }
            else if (call.method == "getAppGroupDirectory") {
                guard let groupId = call.arguments as? String,
                      let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupId) else {
                    result(FlutterError(code: "UNAVAILABLE", message: "App group directory not found", details: nil))
                    return
                }
                result(url.path)
            }
        })
    }
}
