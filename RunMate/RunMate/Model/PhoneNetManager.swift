//
//  PhoneNetManager.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import Combine
import Foundation
import WatchConnectivity

// 아이폰용 수신 매니저
class PhoneNetManager: NSObject, WCSessionDelegate, ObservableObject {
    @Published var liveData: RunningData = RunningData()
    
    static let shared = PhoneNetManager()
    
    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    // 워치로부터 메시지를 받았을 때 호출되는 대리자 메서드
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        DispatchQueue.main.async {
            // 워치에서 보낸 key값들로 데이터를 받아 구조체에 매핑합니다.
            var updatedData = RunningData()
            updatedData.durationString = message["duration"] as? String ?? "00:00"
            updatedData.distanceKM = message["distance"] as? Double ?? 0.0
            updatedData.heartRateBPM = message["heartRate"] as? Double ?? 0.0
            updatedData.paceString = message["pace"] as? String ?? "-'--"
            
            self.liveData = updatedData
        }
    }
    
    // 필수 프로토콜 메서드들
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate() // 세션 재활성화
    }
}
