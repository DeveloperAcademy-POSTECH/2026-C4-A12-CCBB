//
//  PhoneRunningViewModel.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import Foundation
import HealthKit
import Combine
import WatchConnectivity // ⭐️ 추가: 워치와의 통신 및 제어를 위해 임포트

// ⭐️ 변경: HealthKit 실시간 쿼리(Delegate 내부 핸들링 가능성) 및 WCSession 연동을 위해 NSObject 상속 추가
class PhoneRunningViewModel: NSObject, ObservableObject {
    @Published var workoutList: [RunningData] = []
    
    // ⭐️ 실시간으로 워치한테 받아오거나, 폰에서 직접 측정한 데이터를 담는 관찰 변수
    @Published var liveRunningData: RunningData = RunningData()
    
    // ⭐️ 추가: 현재 아이폰에서 러닝이 시작되었는지 판별하는 상태 변수
    @Published var isWorkoutRunning = false
    
    private let healthStore = HKHealthStore()
    private var cancellables = Set<AnyCancellable>()
    
    // ⭐️ 추가: HealthKit 실시간 측정용 변수들
    private var activeQuery: HKAnchoredObjectQuery?
    private var timer: Timer?
    private var secondsElapsed = 0
    private var startAnchorDate: Date?
    private var totalDistanceKM: Double = 0.0
    
    override init() {
        super.init()
        
        // ⭐️ 기존 주석 해제: PhoneNetManager의 liveData가 바뀔 때마다 뷰모델의 liveRunningData도 같이 바뀌도록 싱크
        PhoneNetManager.shared.$liveData
            .assign(to: \.liveRunningData, on: self)
            .store(in: &cancellables)
    }
    
    func requestAuthorization() {
        let typesToRead: Set = [
            HKQuantityType.workoutType(),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.activeEnergyBurned)
        ]
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { success, _ in
            if success {
                self.fetchRunningHistory()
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
            guard let self = self, let workouts = results as? [HKWorkout], error == nil else {
                print("러닝 기록을 불러오는 데 실패했습니다.")
                return
            }
            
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
    
    // MARK: - 🏃‍♂️ 아이폰 단독 HealthKit 실시간 러닝 제어 기능
    
    /// 아이폰 단독 러닝 시작
    func startRunningOnPhone() {
        secondsElapsed = 0
        totalDistanceKM = 0.0
        startAnchorDate = Date()
        
        DispatchQueue.main.async {
            self.liveRunningData = RunningData()
            self.isWorkoutRunning = true
        }
        
        startLiveHealthKitQuery()
        startTimer()
    }
    
    /// 아이폰 단독 러닝 종료
    func stopRunningOnPhone() {
        timer?.invalidate()
        if let query = activeQuery {
            healthStore.stop(query)
        }
        
        DispatchQueue.main.async {
            self.isWorkoutRunning = false
        }
        
        // 폰에서 정지할 때 워치도 함께 정지하도록 신호 송신
        sendStopSignalToWatch()
        
        // 운동이 끝났으므로 내 러닝 대시보드 리스트 새로고침
        fetchRunningHistory()
    }
    
    /// HealthKit 실시간 데이터 감시 쿼리 가동
    private func startLiveHealthKitQuery() {
        guard let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning),
              let startDate = startAnchorDate else { return }
        
        // 러닝을 시작한 시점 이후의 데이터만 수집
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: nil, options: .strictStartDate)
        
        activeQuery = HKAnchoredObjectQuery(
            type: distanceType,
            predicate: predicate,
            anchor: nil,
            limit: HKObjectQueryNoLimit
        ) { [weak self] _, samples, _, _, _ in
            self?.processHealthKitSamples(samples)
        }
        
        // 실시간으로 갱신 데이터가 들어올 때마다 핸들러 호출
        activeQuery?.updateHandler = { [weak self] _, samples, _, _, _ in
            self?.processHealthKitSamples(samples)
        }
        
        healthStore.execute(activeQuery!)
    }
    
    /// 수집된 HealthKit 실시간 샘플 데이터를 계산하여 liveRunningData에 반영
    private func processHealthKitSamples(_ samples: [HKSample]?) {
        guard let quantitySamples = samples as? [HKQuantitySample] else { return }
        
        for sample in quantitySamples {
            let meters = sample.quantity.doubleValue(for: .meter())
            let km = meters / 1000.0
            
            DispatchQueue.main.async {
                self.totalDistanceKM += km
                self.liveRunningData.distanceKM = self.totalDistanceKM
                
                // ⏱️ 실시간 시간과 거리를 기반으로 페이스(1km당 몇 분 몇 초) 계산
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
    
    /// 1초마다 시간을 더해주는 화면 갱신용 타이머
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.secondsElapsed += 1
            
            let mins = self.secondsElapsed / 60
            let secs = self.secondsElapsed % 60
            
            DispatchQueue.main.async {
                self.liveRunningData.durationString = String(format: "%02d:%02d", mins, secs)
            }
            
            // ☁️ 10초 주기 CloudKit 서버 연동 타이밍 기준선
            if self.secondsElapsed % 10 == 0 {
                // 이 자리에 나중에 설계한 CloudKit 업로드 함수를 연동합니다.
            }
        }
    }
    
    /// 워치와 상호 연동을 위한 정지 신호 전송 로직
    private func sendStopSignalToWatch() {
        guard WCSession.default.activationState == .activated else { return }
        let command = ["command": "STOP_WORKOUT"]
        
        WCSession.default.sendMessage(command, replyHandler: nil) { error in
            print("❌ 워치 세션 정지 명령 전송 실패: \(error.localizedDescription)")
        }
    }
}
