//
//  HotKeyManager.swift
//  Fuwari
//
//  Created by Kengo Yokoyama on 2016/12/18.
//  Copyright © 2016年 AppKnop. All rights reserved.
//

import Foundation
import Magnet
import Carbon

final class HotKeyManager: NSObject {
    
    static let shared = HotKeyManager()
    private let defaults = UserDefaults.standard
    
    private(set) lazy var captureKeyCombo: KeyCombo = {
        if let keyCombo = self.defaults.archiveDataForKey(KeyCombo.self, key: Constants.UserDefaults.captureKeyCombo) {
            return keyCombo
        } else {
            let defaultKeyCombo = KeyCombo(key: .seven, cocoaModifiers: [.command, .shift])!
            self.defaults.setArchiveData(defaultKeyCombo, forKey: Constants.UserDefaults.captureKeyCombo)
            return defaultKeyCombo
        }
    }()
    private(set) var captureHotKey: HotKey?
    private var closeAllHotKey: HotKey?
    
    func configure() {
        registerHotKey(keyCombo: captureKeyCombo)
    }

    func registerCloseAllHotKey() {
        guard closeAllHotKey == nil,
              let keyCombo = KeyCombo(key: .w, cocoaModifiers: [.command, .option]) else { return }
        let hotKey = HotKey(identifier: Constants.HotKey.closeAll, keyCombo: keyCombo, target: self, action: #selector(triggerCloseAll))
        hotKey.register()
        closeAllHotKey = hotKey
    }

    func unregisterCloseAllHotKey() {
        guard closeAllHotKey != nil else { return }
        HotKeyCenter.shared.unregisterHotKey(with: Constants.HotKey.closeAll)
        closeAllHotKey = nil
    }

    @objc private func triggerCloseAll() {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: Constants.Notification.closeAll), object: nil)
    }
}

extension HotKeyManager {
    func registerHotKey(keyCombo: KeyCombo?) {
        saveKeyCombo(keyCombo: keyCombo)
        
        HotKeyCenter.shared.unregisterHotKey(with: Constants.HotKey.capture)
        guard let keyCombo = keyCombo else { return }
        captureKeyCombo = keyCombo
        
        let hotKey = HotKey(identifier: Constants.HotKey.capture, keyCombo: keyCombo, target: AppDelegate(), action: #selector(AppDelegate.capture))
        hotKey.register()
        captureHotKey = hotKey
        
        MenuManager.shared.updateCaptureMenuItem()
    }
    
    private func saveKeyCombo(keyCombo: KeyCombo?) {
        if let keyCombo = keyCombo {
            defaults.setArchiveData(keyCombo, forKey: Constants.UserDefaults.captureKeyCombo)
        } else {
            defaults.removeObject(forKey: Constants.UserDefaults.captureKeyCombo)
        }
    }
}
