//
//  AppDelegate.swift
//  RunMate
//
//  Created by Jeongbin on 7/22/26.
//

import SwiftUI
import CloudKit

// 💡 1. 뷰들이 들을 수 있는 방송국 주파수(이름) 설정
extension Notification.Name {
    static let userDataUpdated = Notification.Name("userDataUpdated")
}

// 💡 2. 알림을 수신하는 델리게이트
class AppDelegate: NSObject, UIApplicationDelegate {
    
    // 앱 켜질 때 푸시 권한 셋업
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        application.registerForRemoteNotifications()
        return true
    }
    
    // 💡 3. 클라우드킷에서 조용한 푸시(Silent Push)가 오면 실행되는 핵심 부분!
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        
        if let notification = CKNotification(fromRemoteNotificationDictionary: userInfo),
           notification.notificationType == .query {
            
            print("친구의 데이터 변경 푸시 수신")
            
            // 앱 전체에 "데이터 새로고침해!" 방송 송출
            NotificationCenter.default.post(name: .userDataUpdated, object: nil)
            
            completionHandler(.newData)
            return
        }
        completionHandler(.noData)
    }
}
