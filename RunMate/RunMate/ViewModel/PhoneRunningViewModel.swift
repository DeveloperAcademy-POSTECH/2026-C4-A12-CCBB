//
//  PhoneRunningViewModel.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import SwiftUI
import Foundation
import HealthKit
import Combine
import WatchConnectivity

class PhoneRunningViewModel: NSObject, ObservableObject {
    @Published var workoutList: [RunningData] = []
    @Published var liveRunningData = RunningData()
    @Published var isWorkoutRunning = false
    @Published var runningStatus: RunningStatus = .ready
    @Published var countdownSeconds: Int = 3 // 실시간 카운트다운 숫자 (3, 2, 1)
    @Published var isCountingDown: Bool = false // 카운트다운 화면을 띄울지 여부
    @Published var summaryData: RunningData? // 종료 시점의 데이터 박제
    
    private let healthStore = HKHealthStore()
    private var cancellables = Set<AnyCancellable>()
    
    // HKWorkoutSession
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    
    private var timer: Timer?
    var secondsElapsed = 0
    private var totalDistanceKM: Double = 0.0
    
    private var lastSystemDistanceKM: Double = 0.0
    private var pausedDistanceOffsetKM: Double = 0.0
    
    private var initialTotalDistance: Double = 0.0
    
    private var achievedCheckpointIds: Set<String> = [] // 이번 러닝 세션 중에 이미 달성해서 팝업을 띄운 체크포인트 ID들을 저장 (중복 팝업 방지)
    @Published var activeCheckpoint: Checkpoint? // 현재 화면에 띄워줄 활성화된 체크포인트 데이터 정보
    
    // 러닝 시작 전 HomeView에서 세팅해주는 기존 누적 거리 (나 + 친구, 워치 동기화 전송용)
    var syncedTotalDistanceKM: Double = 0.0
    // 사용자의 기존 누적 거리 + 이번 러닝 실시간 거리 = '총 누적 거리'
    var totalAccumulatedDistanceKM: Double {
        //let previousUserDistance = self.totalDistanceKM // DB에서 가져온 기존 총 누적 거리 가정
        //return previousUserDistance + liveRunningData.distanceKM
        return initialTotalDistance + liveRunningData.distanceKM
    }
    
    override init() {
        super.init()
        
        // 워치 연동 활성화 싱크 코드
        PhoneNetManager.shared.$liveData
            .assign(to: \.liveRunningData, on: self)
            .store(in: &cancellables)
    }
    
    // 공유 권한 요청에 share(쓰기) 권한 명시 추가 (세션 시작을 위해 필수)
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        let typesToRead: Set = [
            HKQuantityType.workoutType(),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.heartRate)
        ]
        
        let typesToShare: Set = [
            HKQuantityType.workoutType()
        ]
        
        // 비동기 권한 요청
        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { success, error in
            DispatchQueue.main.async {
                if success {
                    self.fetchRunningHistory()
                    completion(true) // 성공 신호 전달
                } else {
                    print("HealthKit 권한 거부 또는 에러")
                    completion(false)
                }
            }
        }
    }
    
    func fetchRunningHistory() {
        let runningPredicate = HKQuery.predicateForWorkouts(with: .running) // 러닝 기록만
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
                    // 날짜
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy년 M월 d일 HH:mm"
                    let dateStr = formatter.string(from: workout.startDate)
                    
                    // 달린 시간
                    let totalSeconds = Int(workout.duration)
                    let mins = totalSeconds / 60
                    let secs = totalSeconds % 60
                    let durationStr = String(format: "%02d:%02d", mins, secs)
                    
                    // 달린 거리
                    let distanceMeter = workout.totalDistance?.doubleValue(for: .meter()) ?? 0
                    let distanceKM = distanceMeter / 1000.0
                    
                    // 평균 페이스 계산
                    var paceStr = "-'- \"" // 거리가 없거나 오류일 때의 기본 표시
                    if distanceKM > 0 {
                        let totalMinutes = Double(totalSeconds) / 60.0
                        let paceValue = totalMinutes / distanceKM
                        
                        let paceMins = Int(paceValue)
                        let paceSecs = Int((paceValue - Double(paceMins)) * 60.0)
                        
                        if paceMins < 60 {
                            paceStr = String(format: "%d'%02d\"", paceMins, paceSecs)
                        }
                    }
                    
                    return RunningData(
                        dateString: dateStr,
                        durationString: durationStr,
                        distanceKM: distanceKM,
                        paceString: paceStr
                    )
                }
            }
        }
        healthStore.execute(query)
    }
    
    // MARK: HKWorkoutSession 기반 러닝 제어 함수
    // 러닝 시작
    func startRunningOnPhone() {
        secondsElapsed = 0
        totalDistanceKM = 0.0
        
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .running      // 야외 러닝 모드 선언
        configuration.locationType = .outdoor
        
        do {
            workoutSession = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()
            
            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
            
            let startDate = Date()
            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate) { [weak self] success, error in
                guard let self = self else { return }
                
                if success {
                    print("아이폰 실시간 HKWorkoutSession 데이터 수집 개시 완료")
                    
                    DispatchQueue.main.async {
                        self.liveRunningData = RunningData()
                        self.isWorkoutRunning = true
                        self.runningStatus = .start
                        self.isCountingDown = false
                        
                        self.startTimer()
                        self.sendTotalDistanceToWatch()
                    }
                } else if let error = error {
                    print("빌더 개시 실패: \(error.localizedDescription)")
                }
            }
        } catch {
            print("HKWorkoutSession 생성 실패: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.isCountingDown = false
                self.runningStatus = .ready
            }
        }
    }
    
    // 러닝 일시정지
    func pauseRunningOnPhone() {
        guard let workoutSession = workoutSession else { return }
        
        timer?.invalidate()
        timer = nil
        
        // 일시정지하는 순간, 시스템이 들고 있는 최종 거리 백업
        if let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning),
           let statistics = workoutBuilder?.statistics(for: distanceType) {
            let meters = statistics.sumQuantity()?.doubleValue(for: .meter()) ?? 0.0
            self.lastSystemDistanceKM = meters / 1000.0
        }
        
        //workoutBuilder?.dataSource = nil
        workoutSession.pause()
        
        DispatchQueue.main.async {
            self.runningStatus = .pause
        }
    }
    
    // 러닝 재개
    func resumeRunningOnPhone() {
        guard let workoutSession = workoutSession else { return }
        
        // 재개하는 순간 시스템 거리가 얼마나 늘어났나 확인
        if let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning),
           let statistics = workoutBuilder?.statistics(for: distanceType) {
            let meters = statistics.sumQuantity()?.doubleValue(for: .meter()) ?? 0.0
            let currentSystemKM = meters / 1000.0
            
            // 일시정지 중에 몰래 쌓인 유령 거리를 계산해서 보정값 변수에 누적
            if currentSystemKM > self.lastSystemDistanceKM {
                let ghostDistance = currentSystemKM - self.lastSystemDistanceKM
                self.pausedDistanceOffsetKM += ghostDistance
            }
        }
        
        workoutSession.resume()
        startTimer()
        
        DispatchQueue.main.async {
            self.runningStatus = .start
        }
    }
    
    // 러닝 종료
    func stopRunningOnPhone(currentUser: Binding<UserData>, cloudManager: CloudKitManager) {
        // 1. 타이머 중단
        timer?.invalidate()
        timer = nil
        
        // 2. 뷰가 파괴되기 전에 현재까지 누적된 순수 최종 실시간 데이터 스냅샷 저장
        DispatchQueue.main.async {
            self.summaryData = self.liveRunningData
        }
        
        // 3. 이번 러닝에서 측정된 최종 거리 & 기록용 데이터 추출
        let runDistance = self.liveRunningData.distanceKM
        let runDuration = self.secondsElapsed
        let runPace = self.liveRunningData.paceString
        
        // 4. 앱 내 로컬 유저 상태 업데이트 (누적 거리 증가 & 실시간 데이터 초기화)
        DispatchQueue.main.async {
            currentUser.wrappedValue.totalDistanceKM = self.initialTotalDistance + runDistance
            currentUser.wrappedValue.liveDistanceKM = 0.0
            currentUser.wrappedValue.isRunning = false
        }
        
        // 5. HealthKit 세션 종료
        workoutSession?.end()
        workoutBuilder?.endCollection(withEnd: Date()) { [weak self] success, error in
            guard let self = self else { return }
            
            self.workoutBuilder?.finishWorkout { _, _ in
                DispatchQueue.main.async {
                    self.fetchRunningHistory()
                    
                    // ☁️ 6. CloudKit 데이터 저장 (누적 거리 업데이트 + 개별 러닝 기록 생성)
                    Task {
                        do {
                            // A. 유저 누적 거리 CloudKit 서버 저장
                            try await cloudManager.updateUserTotalDistance(
                                userID: currentUser.wrappedValue.id,
                                newTotalDistance: currentUser.wrappedValue.totalDistanceKM
                            )
                            
                            // B. RecordView에 띄울 개별 러닝 기록(RunRecord) 저장
                            try await cloudManager.saveRunRecord(
                                userID: currentUser.wrappedValue.id,
                                distance: runDistance,
                                duration: runDuration,
                                pace: runPace
                            )
                            
                            print(" CloudKit 러닝 기록 및 누적 거리 저장 완료!")
                        } catch {
                            print(" CloudKit 저장 실패: \(error)")
                        }
                    }
                }
            }
        }
        
        // 7. 워크아웃 상태 변경 및 Watch 종료 신호 전송
        DispatchQueue.main.async {
            self.isWorkoutRunning = false
            self.runningStatus = .stop
        }
        
        sendStopSignalToWatch()
    }
    
    // 거리가 바뀔 때마다 체크포인트 도달 여부 확인 함수
    func checkCheckpointAchievement() {
        // 달리는 중 상태일 때만 체크합니다.
        guard runningStatus == .start else { return }
        
        // 내 총 누적 거리를 기반으로, Checkpoint 파일에서 '현재 위치'를 계산해옵니다.
        let currentLoc = Checkpoint.currentLocation(totalDistanceKM: self.totalAccumulatedDistanceKM)
        
        let accumulated = self.totalAccumulatedDistanceKM
        print("DEBUG 🔍 기존 누적: \(initialTotalDistance)km | 이번 러닝: \(liveRunningData.distanceKM)km | 총합: \(accumulated)km")
        print("DEBUG 📍 판정된 위치: \(currentLoc.id)")
        
        // 출발지인 서울(0km)이 아니고, 이번 달리기 판에서 '처음으로 도달한' 도시라면?
        if currentLoc != .seoul && !achievedCheckpointIds.contains(currentLoc.id) {
            self.achievedCheckpointIds.insert(currentLoc.id)
            
            DispatchQueue.main.async {
                // 1단계: 달성 축하 팝업을 먼저 부드럽게 오픈!
                withAnimation(.easeInOut(duration: 0.3)) {
                    self.runningStatus = .checkpoint
                }
                
                // 2단계: 팝업이 뜬 0.2초 뒤 배경 및 명칭 변경 (팝업 뒤에서 스무스하게 사막으로 교체됨)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    self.activeCheckpoint = currentLoc
                }
            }
        }
    }
    
    private let cloudManager = CloudKitManager()
        var currentUserID: String = "" // 시작할 때 주입받을 변수
    
    private var saveCounter = 0
    
    // 타이머 시작
    func startTimer() {
            timer?.invalidate() // 중복 방지
            saveCounter = 0
             
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                 
                guard self.runningStatus == .start else { return }
                 
                self.secondsElapsed += 1
                self.saveCounter += 1
                 
                // 💡 5초마다 서버로 현재 실시간 거리 전송!
                if self.saveCounter >= 5 {
                    self.saveCounter = 0
                    
                    let currentLiveDist = self.liveRunningData.distanceKM
                    print("🔥 [뷰모델 타이머] 5초 주기 서버 동기화 시도: \(currentLiveDist)km")
                    
                    Task {
                        do {
                            // 1. 현재 서버에서 내 정보를 가져옴
                            var myUserData = try await self.cloudManager.fetchUser(userID: self.currentUserID)
                            
                            // 2. 실시간 거리만 최신값으로 바꿔서
                            myUserData.liveDistanceKM = currentLiveDist
                            
                            // 3. 서버에 저장 (이때 친구 폰으로 푸시가 날아감!)
                            try await self.cloudManager.saveUser(myUserData)
                            print("☁️ [5초 갱신 성공] 서버에 liveDistanceKM: \(currentLiveDist)km 업로드 완료!")
                        } catch {
                            print("❌ [5초 갱신 실패]: \(error)")
                        }
                    }
                }
                 
                let mins = self.secondsElapsed / 60
                let secs = self.secondsElapsed % 60
                 
                DispatchQueue.main.async {
                    self.liveRunningData.durationString = String(format: "%02d:%02d", mins, secs)
                }
            }
        }
    
    // 러닝 시작 시 워치에 기존 누적 거리를 동기화 (워치 체크포인트 판정용)
    private func sendTotalDistanceToWatch() {
        guard WCSession.default.activationState == .activated else { return }
        let message: [String: Any] = ["totalDistanceKM": syncedTotalDistanceKM]
        WCSession.default.sendMessage(message, replyHandler: nil) { error in
            print("워치로 누적거리 전달 실패: \(error.localizedDescription)")
        }
    }

    private func sendStopSignalToWatch() {
        guard WCSession.default.activationState == .activated else { return }
        let command = ["command": "STOP_WORKOUT"]
        WCSession.default.sendMessage(command, replyHandler: nil) { error in
            print("워치로 정지 신호 전달 실패: \(error.localizedDescription)")
        }
    }

    // 러닝 시작 버튼 클릭 시 실행되는 함수
    func startCountdownPhase(currentUser: UserData) {
        self.currentUserID = currentUser.id // ID 저장
        self.initialTotalDistance = currentUser.totalDistanceKM
        self.syncedTotalDistanceKM = currentUser.totalDistanceKM // 워치 전송용 저장
        
        DispatchQueue.main.async {
            self.countdownSeconds = 3
            self.isCountingDown = true
            
            self.requestAuthorization { [weak self] isAuthorized in
                guard let self = self, isAuthorized else { return }
                
                DispatchQueue.main.async {
                    self.runningStatus = .start
                }
            }
        }
    }
    
    // 화면이 완전히 뜬 후 실행될 타이머 로직
    func startCountdownTimer() {
        guard isCountingDown else { return }
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { countdownTimer in
            DispatchQueue.main.async {
                if self.countdownSeconds > 1 {
                    self.countdownSeconds -= 1
                } else {
                    countdownTimer.invalidate()
                    self.isCountingDown = false
                    self.startRunningOnPhone()
                }
            }
        }
    }
}

// MARK: HKWorkoutSession & LiveWorkoutBuilder 델리게이트 스펙 확장
extension PhoneRunningViewModel: HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        
        guard let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) else { return }
        
        if collectedTypes.contains(distanceType) {
            if let statistics = workoutBuilder.statistics(for: distanceType) {
                let currentSystemMeters = statistics.sumQuantity()?.doubleValue(for: .meter()) ?? 0.0
                let currentSystemKM = currentSystemMeters / 1000.0
                
                DispatchQueue.main.async {
                    // 오직 달리는 중(.start)일 때만 화면 데이터를 갱신합니다.
                    if self.runningStatus == .start {
                        // [마법의 수식] 시스템 전체 누적 거리에서 '일시정지 중 쌓인 유령 거리'를 빼서 순수 달린 거리만 남깁니다!
                        let pureDistance = currentSystemKM - self.pausedDistanceOffsetKM
                        
                        // 음수 방어벽을 쳐주고 데이터를 대입합니다.
                        self.liveRunningData.distanceKM = max(0.0, pureDistance)
                        
                        self.checkCheckpointAchievement()
                    }
                    
                    // 페이스 계산 (보정된 순수 거리를 기반으로 계산하므로 정확해집니다)
                    if self.secondsElapsed > 0 && self.liveRunningData.distanceKM > 0 {
                        let totalMins = Double(self.secondsElapsed) / 60.0
                        let paceValue = totalMins / self.liveRunningData.distanceKM
                        let paceMins = Int(paceValue)
                        let paceSecs = Int((paceValue - Double(paceMins)) * 60.0)
                        
                        if paceMins < 60 {
                            self.liveRunningData.paceString = String(format: "%d'%02d\"", paceMins, paceSecs)
                        }
                    }
                }
            }
        }
        
        // 심박수 로직 (기존 유지)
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
    
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) { }
    
    // HKWorkoutSessionDelegate - 운동 세션 상태가 변할 때 호출되는 함수
    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        DispatchQueue.main.async {
            switch toState {
            case .running:
                // 💡 5. 핵심 버그 차단: 우리가 수동으로 일시정지(.pause)했거나 완전히 종료(.stop) 중인 상태라면
                // 비동기 헬스킷 세션 복구 이벤트가 오더라도 데이터를 억지로 .start로 뒤집지 못하게 차단합니다.
                if self.runningStatus != .stop && self.runningStatus != .pause {
                    self.runningStatus = .start
                    self.isWorkoutRunning = true
                }
            case .paused:
                if self.runningStatus != .stop {
                    self.runningStatus = .pause
                }
            case .ended:
                self.isWorkoutRunning = false
            default :
                break
            }
        }
    }
    
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print(" 런타임 운동 세션 에러 발생: \(error.localizedDescription)")
    }
}
