//
//  AppDelegate.swift
//  Fuwari
//
//  Created by Kengo Yokoyama on 2016/11/29.
//  Copyright © 2016年 AppKnop. All rights reserved.
//

import Cocoa
import Carbon
import Magnet
import LaunchAtLogin
import ServiceManagement

final class LoginItemHelper: NSObject {
    static let shared = LoginItemHelper()

    @objc dynamic var isEnabled: Bool {
        get {
            if #available(macOS 13.0, *) {
                return SMAppService.mainApp.status == .enabled
            }
            return LaunchAtLogin.isEnabled
        }
        set {
            willChangeValue(for: \.isEnabled)
            if #available(macOS 13.0, *) {
                do {
                    if newValue {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                } catch {
                    NSLog("Failed to update Launch at Login: \(error)")
                }
            } else {
                LaunchAtLogin.isEnabled = newValue
            }
            didChangeValue(for: \.isEnabled)
        }
    }
}

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {
    
    private let defaults = UserDefaults.standard
    private var screenshotManager: ScreenshotManager?
    
    override init() {
        // Initialize UserDefaults value
        defaults.register(defaults: [Constants.UserDefaults.movingOpacity: 0.7])
        defaults.register(defaults: [Constants.UserDefaults.uploadConfirmationItem: true])
        defaults.register(defaults: [Constants.UserDefaults.suppressAlertForLoginItem: false])
    }
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        if let bundleIdentifier = Bundle.main.bundleIdentifier {
            let runningInstances = NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier)
            if runningInstances.contains(where: { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }) {
                NSApp.terminate(nil)
                return
            }
        }

        // Show Login Item
        if !LoginItemHelper.shared.isEnabled && !defaults.bool(forKey: Constants.UserDefaults.suppressAlertForLoginItem) {
            promptToAddLoginItems()
        }
        
        let appleEventManager = NSAppleEventManager.shared()
        appleEventManager.setEventHandler(self, andSelector: #selector(handleAppleEvent), forEventClass: AEEventClass(kInternetEventClass), andEventID: AEEventID(kAEGetURL))
        
        HotKeyManager.shared.configure()
        MenuManager.shared.configure()
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        HotKeyCenter.shared.unregisterAll()
    }
    
    @objc func openPreferences() {
        NSApp.activate(ignoringOtherApps: true)
        PreferencesWindowController.shared.showWindow(self)
    }
    
    @objc func openAbout() {
        NSApp.activate(ignoringOtherApps: true)
        AboutWindowController.shared.showWindow(self)
    }
    
    @objc func capture() {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: Constants.Notification.capture), object: nil)
    }

    @objc func closeAll() {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: Constants.Notification.closeAll), object: nil)
    }
    
    @objc func quit() {
        NSApp.terminate(nil)
    }

    @objc private func handleAppleEvent(event: NSAppleEventDescriptor?, replyEvent: NSAppleEventDescriptor?) {
        guard let appleEventDescription = event?.paramDescriptor(forKeyword: AEKeyword(keyDirectObject)) else { return }
        guard let appleEventURLString = appleEventDescription.stringValue else { return }

        let appleEventURL = URL(string: appleEventURLString)
        guard let event = appleEventURL?.host else { return }
        switch event {
        case "gyazo_oauth":
            GyazoManager.shared.handleOauthCode(url: appleEventURL!)
        default:
            break
        }
    }
    
    
    private func promptToAddLoginItems() {
        let alert = NSAlert()
        alert.messageText = LocalizedString.LaunchFuwari.value
        alert.informativeText = LocalizedString.LaunchSettingInfo.value
        alert.addButton(withTitle: LocalizedString.LaunchOnStartup.value)
        alert.addButton(withTitle: LocalizedString.DontLaunch.value)
        alert.showsSuppressionButton = true
        NSApp.activate(ignoringOtherApps: true)
        
        //  Launch on system startup
        if alert.runModal() == NSApplication.ModalResponse.alertFirstButtonReturn {
            LoginItemHelper.shared.isEnabled = true
        }
        // Do not show this message again
        if alert.suppressionButton?.state == .on {
            defaults.set(true, forKey: Constants.UserDefaults.suppressAlertForLoginItem)
        }
    }
}
