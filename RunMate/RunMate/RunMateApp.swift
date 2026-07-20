//
//  RunMateApp.swift
//  RunMate
//
//  Created by Jeongbin on 7/13/26.
//

import SwiftUI

@main
struct RunMateApp: App {
    var body: some Scene {
        WindowGroup {
            //AppEntryView()
            HomeView(viewModel: PhoneRunningViewModel(), myTotalDistanceKM: 12.93, friendTotalDistanceKM: 13.27)
        }
    }
}
