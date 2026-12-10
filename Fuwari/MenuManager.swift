//
//  MenuManager.swift
//  Fuwari
//
//  Created by Kengo Yokoyama on 2016/12/25.
//  Copyright © 2016年 AppKnop. All rights reserved.
//

import Cocoa
import Magnet
import Sauce

class MenuManager: NSObject, NSMenuDelegate {

    static let shared = MenuManager()
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    
    private var captureItem = NSMenuItem()
    private var launchAtLoginItem = NSMenuItem()

    func configure() {
        if let button = statusItem.button {
            button.image = NSImage(named: "MenuIcon")
        }
        
        captureItem = NSMenuItem(title: LocalizedString.Capture.value, action: #selector(AppDelegate.capture), keyEquivalent: HotKeyManager.shared.captureKeyCombo.characters.lowercased())
        captureItem.keyEquivalentModifierMask = HotKeyManager.shared.captureKeyCombo.modifiers.convertSupportCocoaModifiers()
        
        let closeAllItem = NSMenuItem(title: LocalizedString.CloseAll.value, action: #selector(AppDelegate.closeAll), keyEquivalent: "w")
        closeAllItem.keyEquivalentModifierMask = [.command, .option]

        launchAtLoginItem = NSMenuItem(title: LocalizedString.LaunchAtLogin.value, action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        launchAtLoginItem.target = self
        launchAtLoginItem.state = LoginItemHelper.shared.isEnabled ? .on : .off

        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(NSMenuItem(title: LocalizedString.About.value, action: #selector(AppDelegate.openAbout), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: LocalizedString.Preference.value, action: #selector(AppDelegate.openPreferences), keyEquivalent: ","))
        menu.addItem(launchAtLoginItem)
        menu.addItem(NSMenuItem.separator())
        menu.addItem(captureItem)
        menu.addItem(closeAllItem)
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: LocalizedString.QuitFuwari.value, action: #selector(AppDelegate.quit), keyEquivalent: "q"))
        
        statusItem.menu = menu
    }
    
    func updateCaptureMenuItem() {
        captureItem.keyEquivalent = HotKeyManager.shared.captureKeyCombo.characters.lowercased()
        captureItem.keyEquivalentModifierMask = HotKeyManager.shared.captureKeyCombo.modifiers.convertSupportCocoaModifiers()
    }

    func menuWillOpen(_ menu: NSMenu) {
        launchAtLoginItem.state = LoginItemHelper.shared.isEnabled ? .on : .off
    }

    @objc private func toggleLaunchAtLogin() {
        LoginItemHelper.shared.isEnabled.toggle()
    }
}
