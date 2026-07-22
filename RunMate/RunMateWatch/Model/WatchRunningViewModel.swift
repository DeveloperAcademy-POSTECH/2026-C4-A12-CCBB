//
//  WatchRunningViewModel.swift
//  RunMateWatch
//

import Combine
import Foundation
import HealthKit
import WatchConnectivity

class WatchRunningViewModel: NSObject, ObservableObject {
    @Published var liveRunningData = RunningData()
    @Published var isPaused = false
    @Published var didReceiveStopFromPhone = false // 폰에서 종료 신호를 받으면 true (화면 전환 트리거용)
    let milestone = CheckpointMilestoneModel() // 체크포인트(마일스톤) 도달 판정 전담 모델

    private var syncedTotalDistanceKM: Double = 0.0 // 폰에서 동기화받은 기존 누적 거리 (나 + 친구)

    // 체크포인트 판정/배경전환에 쓸 총 거리 = 동기화된 누적거리 + 이번 세션 라이브 거리
    var totalDistanceKMForCheckpoint: Double {
        syncedTotalDistanceKM + liveRunningData.distanceKM
    }

    private let healthStore = HKHealthStore()
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    private var timer: Timer?
    private var secondsElapsed = 0
    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        // milestone 내부 변경도 이 뷰모델을 관찰하는 화면에 그대로 전파되도록 연결
        milestone.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }
// 거리 재도 될까요? 를 물어보는
    func requestAuthorization() {
        let typesToShare: Set = [HKQuantityType.workoutType()]
        let typesToRead: Set = [
            HKQuantityType.workoutType(), //운동기록
            HKQuantityType(.distanceWalkingRunning), // 거리
            HKQuantityType(.heartRate) // 심박수
        ]

        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { [weak self] success, _ in
            guard success else { return }
            DispatchQueue.main.async { // 권한 콜백은 백그라운드 스레드일 수 있어서, 타이머 등록을 위해 메인 스레드로 전환
                self?.startRunning()
            }
        }
    }
// 측정 시작
    private func startRunning() {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .running
        configuration.locationType = .outdoor // 실외러닝임을 알려줌

        do {
            workoutSession = try HKWorkoutSession(healthStore: healthStore, configuration: configuration) // 운동상태 관리
            workoutBuilder = workoutSession?.associatedWorkoutBuilder() //운동 값 모음

            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)

            let startDate = Date() // 시작버튼 누름
            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate) { _, _ in }

            secondsElapsed = 0 // 숫자 초기화 후 타이머 시작
            milestone.reset()
            DispatchQueue.main.async {
                self.liveRunningData = RunningData()
            }
            startTimer()
        } catch {
            print("워치 HKWorkoutSession 생성 실패: \(error.localizedDescription)")
        }
    }

    func stopRunning() { //종료버튼 누름
        timer?.invalidate() //타이머 끝
        workoutSession?.end() // 운동 끝
        workoutBuilder?.endCollection(withEnd: Date()) { [weak self] _, _ in
            self?.workoutBuilder?.finishWorkout { _, _ in } // 운동기록 건강앱 저장
        }
        sendFinishedRunToPhone() // 워치 단독 러닝 기록도 폰의 CloudKit에 반영되도록 최종 결과 전달
    }

    func pauseRunning() { // 일시정지 버튼 누름
        workoutSession?.pause() // HealthKit한테 측정 중단 알림 (거리/심박수 누적 멈춤)
        timer?.invalidate()
        isPaused = true
    }

    func resumeRunning() { // 러닝 재개 버튼 누름
        workoutSession?.resume() // HealthKit한테 측정 재개 알림
        startTimer()
        isPaused = false
    }

    private func startTimer() { // 타이머
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.secondsElapsed += 1
            let mins = self.secondsElapsed / 60 // 몇분인지
            let secs = self.secondsElapsed % 60 // 몇초인지
            DispatchQueue.main.async {
                self.liveRunningData.durationString = String(format: "%02d:%02d", mins, secs) //문자열 화면 관련
            }
            self.sendToPhone() // 휴대폰으로 전달
        }
    }

    private func updatePace(distanceKM: Double) { // 평균 페이스 계산 (분/km)
        guard secondsElapsed > 0, distanceKM > 0 else { return }

        let totalMinutes = Double(secondsElapsed) / 60.0
        let paceValue = totalMinutes / distanceKM
        let paceMins = Int(paceValue)
        let paceSecs = Int((paceValue - Double(paceMins)) * 60.0)

        guard paceMins < 60 else { return } // 멈춰있었을 때 등 비현실적인 페이스 방지

        DispatchQueue.main.async {
            self.liveRunningData.paceString = String(format: "%d'%02d\"", paceMins, paceSecs)
        }
    }

    // 러닝 종료 시 최종 기록을 폰에 전달 (폰이 CloudKit에 누적거리/기록으로 저장)
    private func sendFinishedRunToPhone() {
        guard WCSession.default.activationState == .activated else { return }
        let message: [String: Any] = [
            "runFinished": true,
            "finishedDistanceKM": liveRunningData.distanceKM,
            "finishedDurationSeconds": secondsElapsed,
            "finishedPace": liveRunningData.paceString
        ]
        WCSession.default.sendMessage(message, replyHandler: nil, errorHandler: nil)
    }

    private func sendToPhone() { // 휴대폰으로 전달
        guard WCSession.default.activationState == .activated else { return }
        let message: [String: Any] = [
            "duration": liveRunningData.durationString, // 시간
            "distance": liveRunningData.distanceKM, // 거리
            "heartRate": liveRunningData.heartRateBPM, //심박수
            "pace": liveRunningData.paceString // 페이스
        ]
        WCSession.default.sendMessage(message, replyHandler: nil, errorHandler: nil) //아이폰으로 발송
    }
}

extension WatchRunningViewModel: HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) { // 새데이터 감지 후 함수 호출
        if let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning), //거리 데이터 생성
           collectedTypes.contains(distanceType),// 들어온 데이터에 거리 포함 확인
           let statistics = workoutBuilder.statistics(for: distanceType) { //거리 누적값 가져옴
            let meters = statistics.sumQuantity()?.doubleValue(for: .meter()) ?? 0.0 // 운동 누적치
            let distanceKM = meters / 1000.0
            DispatchQueue.main.async {
                self.liveRunningData.distanceKM = distanceKM
            }
            self.updatePace(distanceKM: distanceKM) // 거리 갱신될 때마다 평균 페이스도 다시 계산
            self.milestone.checkAchievement(distanceKM: self.syncedTotalDistanceKM + distanceKM) // 체크포인트 도달 여부도 함께 확인
        }

        if let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate), //심박수
           collectedTypes.contains(heartRateType),
           let statistics = workoutBuilder.statistics(for: heartRateType) {
            let bpm = statistics.mostRecentQuantity()?.doubleValue(for: HKUnit(from: "count/min")) ?? 0.0
            DispatchQueue.main.async {
                self.liveRunningData.heartRateBPM = bpm
            }
        }
    }

    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {}

    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("워치 운동 세션 에러: \(error.localizedDescription)")
    }
}

extension WatchRunningViewModel: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}

    // 폰에서 러닝 시작 시 보내주는 기존 누적 거리 수신
    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let totalDistanceKM = message["totalDistanceKM"] as? Double {
            DispatchQueue.main.async {
                self.syncedTotalDistanceKM = totalDistanceKM
            }
        }

        // 폰에서 러닝 종료 시 보내주는 정지 신호 수신
        if let command = message["command"] as? String, command == "STOP_WORKOUT" {
            stopRunning()
            DispatchQueue.main.async {
                self.didReceiveStopFromPhone = true
            }
        }
    }
}
