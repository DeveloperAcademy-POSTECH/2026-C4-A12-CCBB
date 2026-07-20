//
//  RunningStatus.swift
//  RunMate
//
//  Created by 최정원 on 7/14/26.
//

enum RunningStatus {
    case ready // 시작 전
    case start // 시작 (달리는 중)
    case pause // 일시정지
    case stop // 종료
    case checkpoint // 체크포인트
}
