//
//  HapticManager.swift
//  RunMate
//
//  Created by 최정원 on 7/20/26.
//

import SwiftUI

class HapticManager {
    static let shared = HapticManager()
    
    func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}
