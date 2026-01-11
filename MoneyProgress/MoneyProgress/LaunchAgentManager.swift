//
//  LaunchAgentManager.swift
//  MoneyProgress
//
//  Created on 2025/1/11.
//

import Cocoa

class LaunchAgentManager {
    static let shared = LaunchAgentManager()
    private let bundleIdentifier = "wiki.qaq.MoneyProgress"

    private init() {}

    func setEnabled(_ enabled: Bool) {
        let appURL = Bundle.main.bundleURL as CFURL
        let loginItems = LSSharedFileListCreate(
            nil,
            kLSSharedFileListSessionLoginItems.takeUnretainedValue(),
            nil
        ).takeRetainedValue() as LSSharedFileList

        if enabled {
            LSSharedFileListInsertItemURL(loginItems, nil, nil, nil, appURL, nil, nil)
        } else {
            let loginItemsRef = LSSharedFileListCopySnapshot(loginItems, nil).takeRetainedValue() as! [LSSharedFileListItemRef]
            for itemRef in loginItemsRef {
                if let itemURL = LSSharedFileListItemCopyResolvedURL(itemRef, 0, nil) {
                    if (itemURL.takeUnretainedValue() as URL).path.contains(bundleIdentifier) {
                        LSSharedFileListItemRemove(loginItems, itemRef)
                    }
                }
            }
        }
    }
}
