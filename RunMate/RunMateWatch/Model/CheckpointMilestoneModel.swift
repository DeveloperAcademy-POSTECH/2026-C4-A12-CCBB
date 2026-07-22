//
//  CheckpointMilestoneModel.swift
//  RunMateWatch
//

import Combine
import Foundation

// 거리 기반 체크포인트(마일스톤) 도달 판정을 전담하는 모델
final class CheckpointMilestoneModel: ObservableObject {
    @Published private(set) var activeCheckpoint: Checkpoint? // 현재 화면에 띄워줄 활성화된 체크포인트 (nil이면 미노출)

    private var achievedCheckpointIds: Set<String> = [] // 이번 러닝 세션 중 이미 팝업을 띄운 체크포인트 (중복 방지)

    // 새 러닝 세션 시작 시 초기화
    func reset() {
        achievedCheckpointIds = []
        activeCheckpoint = nil
    }

    // 거리가 바뀔 때마다 호출해서 체크포인트 도달 여부 판정 (HealthKit 콜백은 백그라운드 스레드일 수 있음)
    func checkAchievement(distanceKM: Double) {
        let currentLoc = Checkpoint.currentLocation(totalDistanceKM: distanceKM)
        guard currentLoc != .seoul, !achievedCheckpointIds.contains(currentLoc.id) else { return }

        achievedCheckpointIds.insert(currentLoc.id)
        DispatchQueue.main.async { [weak self] in
            self?.activeCheckpoint = currentLoc
        }
    }

    // 마일스톤 화면 확인/닫기
    func dismiss() {
        activeCheckpoint = nil
    }
}
