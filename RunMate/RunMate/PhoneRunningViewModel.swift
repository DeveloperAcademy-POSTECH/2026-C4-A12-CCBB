//
//  PhoneRunningViewModel.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import Foundation
import HealthKit
import Combine
import WatchConnectivity

// ⭐️ 변경: HKWorkoutSessionDelegate 및 HKLiveWorkoutBuilderDelegate 프로토콜 채택을 위해 NSObject 상속 필수
class PhoneRunningViewModel: NSObject, ObservableObject {
    @Published var workoutList: [RunningData] = []
    @Published var liveRunningData: RunningData = RunningData()
    @Published var isWorkoutRunning = false
    
    private let healthStore = HKHealthStore()
    private var cancellables = Set<AnyCancellable>()
    
    // ⭐️ 추가: HKWorkoutSession 관련 핵심 핵심 객체들
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    
    private var timer: Timer?
    private var secondsElapsed = 0
    private var totalDistanceKM: Double = 0.0
    
    override init() {
        super.init()
        
        // 워치 연동 활성화 싱크 코드
        PhoneNetManager.shared.$liveData
            .assign(to: \.liveRunningData, on: self)
            .store(in: &cancellables)
    }
    
    // ⭐️ 공유 권한 요청에 share(쓰기) 권한 명시 추가 (세션 시작을 위해 필수)
    func requestAuthorization() {
        let typesToRead: Set = [
            HKQuantityType.workoutType(),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.heartRate)
        ]
        
        let typesToShare: Set = [
            HKQuantityType.workoutType() // 👈 세션을 생성하려면 런타임에 운동 쓰기 권한이 동반되어야 합니다.
        ]
        
        DispatchQueue.main.async {
            self.healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { success, _ in
                if success {
                    self.fetchRunningHistory()
                }
            }
        }
    }
    
    func fetchRunningHistory() {
        let runningPredicate = HKQuery.predicateForWorkouts(with: .running)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(
            sampleType: HKQuantityType.workoutType(),
            predicate: runningPredicate,
            limit: 50,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] _, results, error in
            guard let self = self, let workouts = results as? [HKWorkout], error == nil else { return }
            
            DispatchQueue.main.async {
                self.workoutList = workouts.map { workout in
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy년 M월 d일 HH:mm"
                    let dateStr = formatter.string(from: workout.startDate)
                    
                    let totalSeconds = Int(workout.duration)
                    let mins = totalSeconds / 60
                    let secs = totalSeconds % 60
                    let durationStr = String(format: "%02d:%02d", mins, secs)
                    
                    let distanceMeter = workout.totalDistance?.doubleValue(for: .meter()) ?? 0
                    let distanceKM = distanceMeter / 1000.0
                    
                    return RunningData(
                        dateString: dateStr,
                        durationString: durationStr,
                        distanceKM: distanceKM
                    )
                }
            }
        }
        healthStore.execute(query)
    }
    
    // MARK: - 🏃‍♂️ HKWorkoutSession 기반 러닝 제어 함수
    
    func startRunningOnPhone() {
        // 기존 상태 세팅 초기화
        secondsElapsed = 0
        totalDistanceKM = 0.0
        
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .running      // 야외 러닝 모드 선언
        configuration.locationType = .outdoor
        
        do {
            // 1. 헬스스토어 정보 기반 세션 및 런타임 빌더 생성
            workoutSession = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()
            
            // 2. 데이터 위임용 델리게이트 지정
            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            
            // 3. 빌더에게 실시간으로 폰 센서 소스 연결 지시
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
            
            // 4. 세션 타임라인 스타트 타임 뵤도
            let startDate = Date()
            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate) { success, error in
                if success {
                    print("✅ 아이폰 실시간 HKWorkoutSession 데이터 수집 개시 완료")
                }
            }
            
            DispatchQueue.main.async {
                self.liveRunningData = RunningData()
                self.isWorkoutRunning = true
            }
            
            startTimer()
            
        } catch {
            print("❌ HKWorkoutSession 생성 실패: \(error.localizedDescription)")
        }
    }
    
    func stopRunningOnPhone() {
        timer?.invalidate()
        
        // 1. 세션 안전 종료 및 빌더 데이터 취합 마무리
        workoutSession?.end()
        workoutBuilder?.endCollection(withEnd: Date()) { [weak self] success, error in
            guard let self = self else { return }
            
            // 2. 수집된 런타임 러닝 데이터를 HealthKit 데이터베이스에 정식 저장 처리
            self.workoutBuilder?.finishWorkout { _, _ in
                DispatchQueue.main.async {
                    self.fetchRunningHistory()
                }
            }
        }
        
        DispatchQueue.main.async {
            self.isWorkoutRunning = false
        }
        
        sendStopSignalToWatch()
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.secondsElapsed += 1
            
            let mins = self.secondsElapsed / 60
            let secs = self.secondsElapsed % 60
            
            DispatchQueue.main.async {
                self.liveRunningData.durationString = String(format: "%02d:%02d", mins, secs)
            }
        }
    }
    
    private func sendStopSignalToWatch() {
        guard WCSession.default.activationState == .activated else { return }
        let command = ["command": "STOP_WORKOUT"]
        WCSession.default.sendMessage(command, replyHandler: nil) { error in
            print("❌ 워치로 정지 신호 전달 실패: \(error.localizedDescription)")
        }
    }
}

// MARK: - 🎛️ HKWorkoutSession & LiveWorkoutBuilder 델리게이트 스펙 확장
extension PhoneRunningViewModel: HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    
    // 1️⃣ [필수] 실시간으로 새로운 건강 데이터(거리, 심박수 등)가 들어올 때 호출되는 함수
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        guard let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) else { return }
        
        // 거리가 포함되어 있다면 실시간 업데이트
        if collectedTypes.contains(distanceType) {
            if let statistics = workoutBuilder.statistics(for: distanceType) {
                let meters = statistics.sumQuantity()?.doubleValue(for: .meter()) ?? 0.0
                
                DispatchQueue.main.async {
                    self.totalDistanceKM = meters / 1000.0
                    self.liveRunningData.distanceKM = self.totalDistanceKM
                    
                    // 페이스 역산 처리
                    if self.secondsElapsed > 0 && self.totalDistanceKM > 0 {
                        let totalMins = Double(self.secondsElapsed) / 60.0
                        let paceValue = totalMins / self.totalDistanceKM
                        let paceMins = Int(paceValue)
                        let paceSecs = Int((paceValue - Double(paceMins)) * 60.0)
                        
                        if paceMins < 60 {
                            self.liveRunningData.paceString = String(format: "%d'%02d\"", paceMins, paceSecs)
                        }
                    }
                }
            }
        }
        
        // 심박수가 포함되어 있다면 실시간 업데이트
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return }
        if collectedTypes.contains(heartRateType) {
            if let statistics = workoutBuilder.statistics(for: heartRateType) {
                let bpm = statistics.mostRecentQuantity()?.doubleValue(for: HKUnit(from: "count/min")) ?? 0.0
                DispatchQueue.main.async {
                    self.liveRunningData.heartRateBPM = bpm
                }
            }
        }
    }
    
    // 2️⃣ [필수] 운동 중 이벤트(일시정지, 재개 등)가 발생했을 때 호출되는 함수 (이름/구조 정확히 일치 필요)
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // 이벤트 런타임 핸들링이 필요 없을 경우 비워두어도 프로토콜은 만족합니다.
    }
    
    // 3️⃣ [필수] HKWorkoutSessionDelegate - 운동 세션 상태가 변할 때 호출되는 함수
    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        // 세션 상태 추적용
    }
    
    // 4️⃣ [필수] HKWorkoutSessionDelegate - 운동 세션 중 에러가 났을 때 호출되는 함수
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("❌ 런타임 운동 세션 에러 발생: \(error.localizedDescription)")
    }
}
