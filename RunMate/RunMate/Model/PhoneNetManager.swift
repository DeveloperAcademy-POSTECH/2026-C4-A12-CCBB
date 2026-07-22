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

    // HomeView가 최신 누적 거리(나+친구)를 계속 채워주는 값. 워치가 연결될 때마다 이 값을 보내줌
    var currentTotalDistanceKM: Double = 0.0
    // HomeView가 채워주는 현재 로그인한 유저 ID. 워치 러닝 종료 시 CloudKit에 어느 유저로 저장할지 필요
    var currentUserID: String = ""

    static let shared = PhoneNetManager()

    private let cloudManager = CloudKitManager()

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
        // 워치에서 러닝을 끝냈다는 알림이면 CloudKit에 저장하고 리턴 (실시간 데이터 매핑과 분리)
        if message["runFinished"] as? Bool == true {
            let distance = message["finishedDistanceKM"] as? Double ?? 0.0
            let duration = message["finishedDurationSeconds"] as? Int ?? 0
            let pace = message["finishedPace"] as? String ?? "-'--"
            saveWatchFinishedRun(distance: distance, duration: duration, pace: pace)
            return
        }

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

    // 워치에서 종료된 러닝을 CloudKit에 반영 (누적거리 갱신 + 개별 기록 저장)
    private func saveWatchFinishedRun(distance: Double, duration: Int, pace: String) {
        guard !currentUserID.isEmpty else { return }
        let newTotal = currentTotalDistanceKM + distance

        Task {
            do {
                try await cloudManager.updateUserTotalDistance(userID: currentUserID, newTotalDistance: newTotal)
                try await cloudManager.saveRunRecord(userID: currentUserID, distance: distance, duration: duration, pace: pace)
                print("☁️ 워치 러닝 기록 CloudKit 저장 완료")
            } catch {
                print("☁️ 워치 러닝 기록 저장 실패: \(error)")
            }
        }
    }
    
    // 워치가 연결 가능해질 때마다(앱 재실행 포함) 최신 누적 거리를 보내줘서 체크포인트가 이어지게 함
    func sessionReachabilityDidChange(_ session: WCSession) {
        guard session.isReachable else { return }
        session.sendMessage(["totalDistanceKM": currentTotalDistanceKM], replyHandler: nil) { error in
            print("워치로 누적거리 전달 실패: \(error.localizedDescription)")
        }
    }

    // 필수 프로토콜 메서드들
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate() // 세션 재활성화
    }
}
