//
//  CloudKitManager.swift
//  RunMate
//
//  Created by Jeongbin on 7/15/26.
//

import Foundation
import CloudKit

final class CloudKitManager {
    private let database = CKContainer.default().publicCloudDatabase
    
    func saveUser(_ user: UserData) async throws {
        let record = makeUserRecord(from: user)
        try await database.save(record)
    }
    
    func makeInviteCode() -> String {
        let number = Int.random(in: 100000...999999)
        return "#\(number)"
    }
    
    private func makeUserRecord(from user: UserData) -> CKRecord {
        let recordID = CKRecord.ID(recordName: user.id)
        
        let record = CKRecord(
            recordType: CloudSchema.RecordType.userData,
            recordID: recordID
        )
        
        record[CloudSchema.Field.nickname] = user.nickname
        record[CloudSchema.Field.inviteCode] = user.inviteCode
        record[CloudSchema.Field.totalDistanceKM] = user.totalDistanceKM
        record[CloudSchema.Field.liveDistanceKM] = user.liveDistanceKM
        record[CloudSchema.Field.isRunning] = user.isRunning
        
        if let roomID = user.roomID {
            record[CloudSchema.Field.roomID] = roomID
        }
        
        return record
    }
    
    func createUser(nickname: String) async throws -> UserData {
        let user = UserData(
            id: UUID().uuidString,
            nickname: nickname,
            inviteCode: makeInviteCode(),
            totalDistanceKM: 0,
            liveDistanceKM: 0,
            isRunning: false,
            roomID: nil
        )

        try await saveUser(user)

        return user
    }
    
    //Cloudkit에 있는 데이터들을 불러오는
    func fetchUser(userID: String) async throws -> UserData {
        let recordID = CKRecord.ID(recordName: userID)
        let record = try await database.record(for: recordID)

        guard let user = makeUserData(from: record) else {
            throw CloudKitError.invalidUserRecord
        }

        return user
    }

    //cloutkit정보들을 데이터로 받아오기
    private func makeUserData(from record: CKRecord) -> UserData? {
        guard
            let nickname = record[CloudSchema.Field.nickname] as? String,
            let inviteCode = record[CloudSchema.Field.inviteCode] as? String,
            let totalDistanceKM = record[CloudSchema.Field.totalDistanceKM] as? Double,
            let liveDistanceKM = record[CloudSchema.Field.liveDistanceKM] as? Double,
            let isRunning = record[CloudSchema.Field.isRunning] as? Bool
        else {
            return nil
        }

        return UserData(
            id: record.recordID.recordName,
            nickname: nickname,
            inviteCode: inviteCode,
            totalDistanceKM: totalDistanceKM,
            liveDistanceKM: liveDistanceKM,
            isRunning: isRunning,
            roomID: record[CloudSchema.Field.roomID] as? String
        )
    }
    
}

enum CloudKitError: Error {
    case invalidUserRecord
}
