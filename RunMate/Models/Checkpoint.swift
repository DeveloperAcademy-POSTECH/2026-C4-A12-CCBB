//
//  Checkpoint.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import Foundation

enum Checkpoint: String, CaseIterable, Identifiable {
    case seoul = "서울"
    case suwon = "수원"
    case jeonju = "전주"
    case yeosu = "여수"
    case busan = "부산"
    case fukuoka = "후쿠오카"
    case almaty = "알마티"
    case paris = "파리"
    
    var id: String { self.rawValue }
    
    var targetDistanceKM: Double {
        switch self {
        case .seoul:    return 0.0
        case .suwon:    return 30.0
        case .jeonju:   return 190.0
        case .yeosu:    return 330.0
        case .busan:    return 490.0
        case .fukuoka:  return 700.0
        case .almaty:   return 5600.0
        case .paris:    return 10000.0 // 거리 수정 필요
        }
    }
    
    // ⭐️ 편리함: 다음 체크포인트가 어디인지 바로 찾아주는 연산 프로퍼티 - 써보고 필요없으면 삭제하기 ~
    // myLocation.next
    var next: Checkpoint? {
        let allCases = Self.allCases
        guard let currentIndex = allCases.firstIndex(of: self) else { return nil }
        let nextIndex = currentIndex + 1
        return nextIndex < allCases.count ? allCases[nextIndex] : nil
    }
}
