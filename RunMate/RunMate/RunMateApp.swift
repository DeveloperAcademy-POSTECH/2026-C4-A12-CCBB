//
//  RunMateApp.swift
//  RunMate
//
//  Created by Jeongbin on 7/13/26.
//

import SwiftUI

@main
struct RunMateApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            AppEntryView()
        }
    }
}
