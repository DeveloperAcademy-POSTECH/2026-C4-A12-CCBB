//
//  RouteProgress.swift
//  RunMate
//
//  Created by Jeongbin on 7/15/26.
//

import Foundation

struct RoutePoint: Identifiable {
    let id = UUID()
    let name: String
    let distanceKM: Double
}

enum RunMateRoute {
    static let points: [RoutePoint] = [
        RoutePoint(name: "서울", distanceKM: 0),
        RoutePoint(name: "수원 화성", distanceKM: 30),
        RoutePoint(name: "전주 한옥마을", distanceKM: 190),
        RoutePoint(name: "여수", distanceKM: 330),
        RoutePoint(name: "부산 광안대교", distanceKM: 490),
        RoutePoint(name: "일본 후쿠오카", distanceKM: 700),
        RoutePoint(name: "알마티", distanceKM: 5600),
        RoutePoint(name: "파리", distanceKM: 15000)
    ]
    
    static func currentLocation(totalDistanceKM: Double) -> RoutePoint {
        points.last { totalDistanceKM >= $0.distanceKM } ?? points[0]
    }
    
    static func nextLocation(totalDistanceKM: Double) -> RoutePoint {
        points.first { totalDistanceKM < $0.distanceKM } ?? points[7]
    }
}
