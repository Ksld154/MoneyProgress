//
//  MoneyProgressApp.swift
//  MoneyProgress
//
//  Created by Lakr Aream on 2022/3/14.
//

import SwiftUI

@AppStorage("wiki.qaq.lastActiveDate")
var lastActiveDate: Double = 0

@AppStorage("wiki.qaq.firstLoginTimeToday")
var firstLoginTimeToday: Double = 0

@AppStorage("wiki.qaq.autoStartOnLogin")
var autoStartOnLogin: Bool = false

@main
struct MoneyProgressApp: App {
    init() {
        _ = currencyModels
        checkDayChange()

        let timer = Timer(timeInterval: 1, repeats: true) { _ in
            checkWindow()
        }
        RunLoop.current.add(timer, forMode: .common)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(
                    minWidth: 800, idealWidth: 800, maxWidth: .infinity,
                    minHeight: 500, idealHeight: 500, maxHeight: .infinity
                )
                .onAppear {
                    let _ = Menubar.shared
                    if autoStartOnLogin {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            if !Menubar.shared.menubarRunning {
                                Menubar.shared.run()
                            }
                        }
                    }
                }
        }
        .windowStyle(HiddenTitleBarWindowStyle())
    }
}

private func checkDayChange() {
    let calendar = Calendar.current
    let now = Date()
    let todayStart = calendar.startOfDay(for: now)
    let lastActiveDateObj = Date(timeIntervalSince1970: lastActiveDate)
    let lastActiveDayStart = calendar.startOfDay(for: lastActiveDateObj)

    if todayStart != lastActiveDayStart {
        debugPrint("New day detected - resetting progress")
        firstLoginTimeToday = now.timeIntervalSince1970

        if autoStartOnLogin, Menubar.shared.menubarRunning == false {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                Menubar.shared.run()
            }
        }
    }
    lastActiveDate = now.timeIntervalSince1970
}

private func checkWindow() {
    let windows = NSApp.windows
        .filter { window in
            guard let readClass = NSClassFromString("NSStatusBarWindow") else {
                return true
            }
            return !window.isKind(of: readClass.self)
        }
        .filter(\.isVisible)
    if windows.isEmpty, Menubar.shared.menubarRunning {
        NSApp.setActivationPolicy(.accessory)
    } else {
        NSApp.setActivationPolicy(.regular)
    }
}
