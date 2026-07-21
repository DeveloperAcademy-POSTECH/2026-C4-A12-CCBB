//
//  CloudData.swift
//  RunMate
//
//  Created by Jeongbin on 7/14/26.
//

import Foundation
import CloudKit

//Cloudkit 데이터
enum CloudSchema {
    enum RecordType {
        static let userData = "UserData"
        static let roomData = "RoomData"
    }

    enum Field {
        // UserData
        static let nickname = "nickname"
        static let inviteCode = "inviteCode"
        static let totalDistanceKM = "totalDistanceKM"
        static let liveDistanceKM = "liveDistanceKM"
        static let isRunning = "isRunning"
        static let roomID = "roomID"

        // RoomData
        static let hostUserID = "hostUserID"
        static let friendUserID = "friendUserID"
        static let roomStatus = "roomStatus"
    }
}

//앱에서 사용할 데이터
struct UserData: Codable, Identifiable, Sendable {
    let id: String
    var nickname: String
    var inviteCode: String
    var totalDistanceKM: Double

    // 러닝 중 친구에게 보여줄 현재 상태
    var liveDistanceKM: Double
    var isRunning: Bool

    // 친구 방에 들어가 있으면 roomID 있음
    var roomID: String?
}

struct RoomData: Codable, Identifiable, Sendable {
    let id: String
    let hostUserID: String
    var friendUserID: String?
    var status: RoomStatus
}

enum RoomStatus: String, Codable, Sendable {
    case waitingForFriend
    case connected
}

struct RunRecord: Codable, Identifiable, Sendable {
    let id: String
    let userID: String
    let distance: Double
    let duration: Int
    let pace: String
    let createdAt: Date
}
