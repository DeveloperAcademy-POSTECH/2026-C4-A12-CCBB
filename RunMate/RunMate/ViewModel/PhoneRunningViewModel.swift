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

class PhoneRunningViewModel: NSObject, ObservableObject {
    @Published var workoutList: [RunningData] = []
    @Published var liveRunningData: RunningData = RunningData()
    @Published var isWorkoutRunning = false
    @Published var runningStatus: RunningStatus = .ready
    @Published var countdownSeconds: Int = 3 // 실시간 카운트다운 숫자 (3, 2, 1)
    @Published var isCountingDown: Bool = false // 카운트다운 화면을 띄울지 여부
    
    private let healthStore = HKHealthStore()
    private var cancellables = Set<AnyCancellable>()
    
    // HKWorkoutSession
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
    
    //  공유 권한 요청에 share(쓰기) 권한 명시 추가 (세션 시작을 위해 필수)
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
                        // 총 시간(분 단위 소수점) / 총 거리(km)
                        let totalMinutes = Double(totalSeconds) / 60.0
                        let paceValue = totalMinutes / distanceKM
                        
                        let paceMins = Int(paceValue)
                        let paceSecs = Int((paceValue - Double(paceMins)) * 60.0)
                        
                        // 페이스가 너무 비현실적으로 늘어나는 것 방지 (예: 멈춰있었을 때)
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
            // 1. 헬스스토어 정보 기반 세션 및 런타임 빌더 생성
            workoutSession = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()
            
            // 2. 데이터 위임용 델리게이트 지정
            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            
            // 3. 빌더에게 실시간으로 폰 센서 소스 연결 지시
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
            
            // 4. 세션 타임라인 스타트 타임 부여
            let startDate = Date()
            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate) { [weak self] success, error in
                guard let self = self else { return }
                
                if success {
                    print("아이폰 실시간 HKWorkoutSession 데이터 수집 개시 완료")
                    
                    // 💡 중요: UI를 바꾸고 타이머를 켜는 모든 행위는 메인 스레드 강제 지정!
                    DispatchQueue.main.async {
                        self.liveRunningData = RunningData()
                        self.isWorkoutRunning = true
                        
                        // 💡 델리게이트가 늦게 반응할 것을 대비해, 개시 완료 시점에 상태를 확실하게 .start로 변경!
                        self.runningStatus = .start
                        self.isCountingDown = false
                        
                        self.startTimer()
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
    
    // 러닝 종료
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
    
    // 타이머 시작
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
            print("워치로 정지 신호 전달 실패: \(error.localizedDescription)")
        }
    }
    
    // 사용자가 메인 뷰에서 '러닝 시작'을 누르면 호출되는 함수
    // PhoneRunningViewModel.swift
//    func prepareAndStartCountdown() {
//        self.requestAuthorization { [weak self] isAuthorized in
//            guard let self = self, isAuthorized else { return }
//            
//            DispatchQueue.main.async {
//                self.countdownSeconds = 3
//                self.isCountingDown = true
//                // 💡 버튼 누르자마자 화면 전환 트리거 작동!
//                self.runningStatus = .start
//                
//                Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { countdownTimer in
//                    DispatchQueue.main.async {
//                        if self.countdownSeconds > 1 {
//                            self.countdownSeconds -= 1
//                        } else {
//                            countdownTimer.invalidate()
//                            self.isCountingDown = false // 카운트다운 종료
//                            
//                            // 💡 카운트다운이 끝난 이 타이밍에 진짜 헬스킷 데이터 수집 시작!
//                            self.startRunningOnPhone()
//                        }
//                    }
//                }
//            }
//        }
//    }
    
    // 1. 홈화면 버튼을 누를 때 호출되는 함수
    // PhoneRunningViewModel.swift
    func startCountdownPhase() {
        // 1️⃣ 묻지도 따지지도 않고 메인 스레드에서 카운트다운 신호부터 확실하게 켭니다!
        DispatchQueue.main.async {
            self.countdownSeconds = 3
            self.isCountingDown = true
            
            // 2️⃣ 상태가 바뀐 걸 확인한 뒤, 헬스킷 권한 확인 및 화면 전환을 실행합니다.
            self.requestAuthorization { [weak self] isAuthorized in
                guard let self = self, isAuthorized else { return }
                
                DispatchQueue.main.async {
                    self.runningStatus = .start // 화면 띄우기
                }
            }
        }
    }
    
    // 2. 💡 화면이 완전히 뜬 후 실행될 타이머 로직 (전체 복원)
    func startCountdownTimer() {
        // 중복 방지 체크
        guard isCountingDown else { return }
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { countdownTimer in
            DispatchQueue.main.async {
                if self.countdownSeconds > 1 {
                    self.countdownSeconds -= 1
                } else {
                    // 0초가 되기 전에 타이머를 끄고 오버레이를 걷어냅니다.
                    countdownTimer.invalidate()
                    self.isCountingDown = false
                    
                    // 카운트다운이 완벽히 종료된 시점에 헬스킷 세션을 시작합니다.
                    self.startRunningOnPhone()
                }
            }
        }
    }
}

// MARK: HKWorkoutSession & LiveWorkoutBuilder 델리게이트 스펙 확장
extension PhoneRunningViewModel: HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    // 실시간으로 새로운 건강 데이터가 들어올 때 호출되는 함수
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
    
    // 운동 중 이벤트가 발생했을 때 호출되는 함수
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // 이벤트 런타임 핸들링이 필요 없을 경우 비워두어도 프로토콜은 만족합니다.
    }
    
    // HKWorkoutSessionDelegate - 운동 세션 상태가 변할 때 호출되는 함수
    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        DispatchQueue.main.async {
            switch toState {
            case .running:
                self.runningStatus = .start
                self.isWorkoutRunning = true
            case .paused:
                self.runningStatus = .pause
            case .ended:
                self.runningStatus = .stop
                self.isWorkoutRunning = false
            default :
                break
            }
        }
    }
    
    // HKWorkoutSessionDelegate - 운동 세션 중 에러가 났을 때 호출되는 함수
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print(" 런타임 운동 세션 에러 발생: \(error.localizedDescription)")
    }
}
