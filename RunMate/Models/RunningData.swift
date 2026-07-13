//
//  RunningData.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

// iOS, watchOS 둘 다 사용

import Foundation

struct RunningData: Identifiable {
    let id = UUID()
    var dateString: String = ""          // 운동한 날짜
    var durationString: String = "00:00"  // 총 운동 시간
    var distanceKM: Double = 0.0         // 총 달린 거리
    var heartRateBPM: Double = 0.0       // 심박수
    var paceString: String = "-'--"      // 페이스
}
