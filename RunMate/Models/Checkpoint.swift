//
//  Checkpoint.swift
//  RunMate
//
//  Created by 최정원 on 7/13/26.
//

import Foundation

enum Checkpoint: String, CaseIterable, Identifiable {
    case seoul = "서울"
    case sahara = "사하라 사막"
    case machuPicchu = "마추픽추"
    case pamukkale = "파묵칼레"
    case pinkSandBeach = "핑크샌드비치"
    case salarDeUyuni = "우유니 사막"
    case northernLights = "아이슬란드"
    case antarcticStation = "남극기지"
    
    var id: String { self.rawValue }
    
    var targetDistanceKM: Double {
        switch self {
        case .seoul:            return 0.0

        case .sahara:           return 0.01 // 테스트용 10m

        case .machuPicchu:      return 250.0
        case .pamukkale:        return 600.0
        case .pinkSandBeach:    return 1200.0
        case .salarDeUyuni:     return 2500.0
        case .northernLights:   return 5000.0
        case .antarcticStation: return 10000.0
        }
    }
    
    var bgImageName: String {
        switch self {
        case .seoul:            return "SEOUL"
        case .sahara:           return "SAHARA"
        case .machuPicchu:      return "MACHUPICCHU"
        case .pamukkale:        return "PAMUKKALE"
        case .pinkSandBeach:    return "PINKSAND"
        case .salarDeUyuni:     return "UYUNI"
        case .northernLights:   return "AURORA"
        case .antarcticStation: return "ANTARCTIC"
        }
    }
    
    static func currentLocation(totalDistanceKM: Double) -> Checkpoint {
        Self.allCases.last { totalDistanceKM >= $0.targetDistanceKM } ?? .seoul
    }
    
    static func nextLocation(totalDistanceKM: Double) -> Checkpoint {
        Self.allCases.first { totalDistanceKM < $0.targetDistanceKM } ?? .antarcticStation
    }
}
