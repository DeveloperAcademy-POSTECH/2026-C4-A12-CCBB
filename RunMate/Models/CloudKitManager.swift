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
        let recordID = CKRecord.ID(recordName: user.id)
        let record: CKRecord
        
        do {
            // 기존 유저면 먼저 CloudKit에서 가져옴
            record = try await database.record(for: recordID)
            
        } catch let error as CKError where error.code == .unknownItem {
            // 처음 가입한 유저면 새 레코드 생성
            record = CKRecord(
                recordType: CloudSchema.RecordType.userData,
                recordID: recordID
            )
            
        } catch {
            throw error
        }
        
        updateUserRecord(record, from: user)
        
        try await database.save(record)
    }
    private func updateUserRecord(
        _ record: CKRecord,
        from user: UserData
    ) {
        record[CloudSchema.Field.nickname] = user.nickname
        record[CloudSchema.Field.inviteCode] = user.inviteCode
        record[CloudSchema.Field.totalDistanceKM] = user.totalDistanceKM
        record[CloudSchema.Field.liveDistanceKM] = user.liveDistanceKM
        record[CloudSchema.Field.isRunning] = user.isRunning
        
        if let roomID = user.roomID {
            record[CloudSchema.Field.roomID] = roomID
        } else {
            record[CloudSchema.Field.roomID] = nil
        }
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
    func saveRoom(_ room: RoomData) async throws {
        let record = makeRoomRecord(from: room)
        try await database.save(record)
    }
    
    func createRoom(
        host: UserData,
        friendInviteCode: String
    ) async throws -> UserData {
        let friend = try await fetchUser(inviteCode: friendInviteCode)
        
        guard host.id != friend.id else {
            throw CloudKitError.cannotAddMyself
        }
        
        guard host.roomID == nil, friend.roomID == nil else {
            throw CloudKitError.userAlreadyInRoom
        }
        
        let room = RoomData(
            id: UUID().uuidString,
            hostUserID: host.id,
            friendUserID: friend.id,
            status: .connected
        )
        
        var updatedHost = host
        updatedHost.roomID = room.id
        
        var updatedFriend = friend
        updatedFriend.roomID = room.id
        
        try await saveRoom(room)
        try await saveUser(updatedHost)
        try await saveUser(updatedFriend)
        
        return updatedHost
    }
    
    func fetchUser(inviteCode: String) async throws -> UserData {
        let predicate = NSPredicate(
            format: "%K == %@",
            CloudSchema.Field.inviteCode,
            inviteCode
        )
        
        let query = CKQuery(
            recordType: CloudSchema.RecordType.userData,
            predicate: predicate
        )
        
        let (results, _) = try await database.records(
            matching: query,
            resultsLimit: 1
        )
        
        guard let (_, result) = results.first else {
            throw CloudKitError.userNotFound
        }
        
        let record = try result.get()
        
        guard let user = makeUserData(from: record) else {
            throw CloudKitError.invalidUserRecord
        }
        
        return user
    }
    
    private func makeRoomRecord(from room: RoomData) -> CKRecord {
        let record = CKRecord(
            recordType: CloudSchema.RecordType.roomData,
            recordID: CKRecord.ID(recordName: room.id)
        )
        
        record[CloudSchema.Field.hostUserID] = room.hostUserID
        record[CloudSchema.Field.friendUserID] = room.friendUserID
        record[CloudSchema.Field.roomStatus] = room.status.rawValue
        
        return record
    }
    
    func fetchRoom(roomID: String) async throws -> RoomData {
        let recordID = CKRecord.ID(recordName: roomID)
        let record = try await database.record(for: recordID)
        
        guard
            let hostUserID = record[CloudSchema.Field.hostUserID] as? String,
            let statusRaw = record[CloudSchema.Field.roomStatus] as? String,
            let status = RoomStatus(rawValue: statusRaw)
        else {
            throw CloudKitError.invalidRoomRecord
        }
        
        return RoomData(
            id: record.recordID.recordName,
            hostUserID: hostUserID,
            friendUserID: record[CloudSchema.Field.friendUserID] as? String,
            status: status
        )
    }
    
    
    // 유저의 누적 거리를 CloudKit에 업데이트
    func updateUserTotalDistance(userID: String, newTotalDistance: Double) async throws {
        let recordID = CKRecord.ID(recordName: userID)
        let record = try await database.record(for: recordID)
        
        record["totalDistanceKM"] = newTotalDistance
        record["isRunning"] = false
        record["liveDistanceKM"] = 0.0
        
        try await database.save(record)
    }
    
    // 개별 러닝 기록(RecordView 표시용)을 CloudKit에 저장
    func saveRunRecord(userID: String, distance: Double, duration: Int, pace: String) async throws {
        let record = CKRecord(recordType: "RunRecord")
        record["userID"] = userID
        record["distanceKM"] = distance
        record["durationSeconds"] = duration
        record["pace"] = pace
        record["createdAt"] = Date()
        
        try await database.save(record)
    }
    
    
    func fetchRunRecords(userID: String) async throws -> [RunRecord] {
        let predicate = NSPredicate(
            format: "%K == %@",
            "userID",
            userID
        )
        
        let query = CKQuery(
            recordType: "RunRecord",
            predicate: predicate
        )
        
        query.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]
        
        let (results, _) = try await database.records(
            matching: query
        )
        
        return try results.compactMap { _, result in
            let record = try result.get()
            
            // 💡 핵심 수정 부분: 숫자는 무조건 NSNumber로 먼저 받아야 0이 들어와도 안 튕깁니다!
            guard
                let distanceNum = record["distanceKM"] as? NSNumber,
                let durationNum = record["durationSeconds"] as? NSNumber,
                let pace = record["pace"] as? String,
                let createdAt = record["createdAt"] as? Date
            else {
                print("⚠️ 파싱 실패 (이 데이터는 화면에 안 뜸): \(record.recordID.recordName)")
                return nil
            }
            
            return RunRecord(
                id: record.recordID.recordName,
                userID: userID,
                distance: distanceNum.doubleValue, // NSNumber를 안전하게 Double로!
                duration: durationNum.intValue,    // NSNumber를 안전하게 Int로!
                pace: pace,
                createdAt: createdAt
            )
        }
    }
    
    func deleteRoom(roomID: String) async throws {
        
        // 1. 방 정보 가져오기
        let room = try await fetchRoom(roomID: roomID)
        
        // 2. 두 유저 가져오기
        var host = try await fetchUser(userID: room.hostUserID)
        
        guard let friendID = room.friendUserID else {
            throw CloudKitError.invalidRoomRecord
        }
        
        var friend = try await fetchUser(userID: friendID)
        
        // 3. 내 RunRecord 삭제
        try await deleteRunRecords(userID: host.id)
        
        // 4. 친구 RunRecord 삭제
        try await deleteRunRecords(userID: friend.id)
        
        try await deleteRunEvents(userID: host.id)
        try await deleteRunEvents(userID: friend.id)
        
        // 5. Room 삭제
        let roomRecordID = CKRecord.ID(recordName: roomID)
        _ = try await database.deleteRecord(withID: roomRecordID)
        
        
        
        host.inviteCode = makeInviteCode()
        friend.inviteCode = makeInviteCode()
        
        // 6. roomID 제거
        host.totalDistanceKM = 0
        friend.totalDistanceKM = 0
        
        host.roomID = nil
        friend.roomID = nil
        
        
        
        // 7. User 저장
        try await saveUser(host)
        try await saveUser(friend)
    }
    
    private func deleteRunRecords(userID: String) async throws {
        
        let predicate = NSPredicate(
            format: "%K == %@",
            "userID",
            userID
        )
        
        let query = CKQuery(
            recordType: "RunRecord",
            predicate: predicate
        )
        
        let (results, _) = try await database.records(matching: query)
        
        for (_, result) in results {
            
            let record = try result.get()
            
            _ = try await database.deleteRecord(
                withID: record.recordID
            )
        }
    }
    
    private func deleteRunEvents(userID: String) async throws {
        let predicate = NSPredicate(format: "senderID == %@", userID)
        let query = CKQuery(recordType: "RunEvent", predicate: predicate)
        
        let (results, _) = try await database.records(matching: query)
        for (_, result) in results {
            let record = try result.get()
            _ = try await database.deleteRecord(withID: record.recordID)
        }
    }
}

enum CloudKitError: Error {
    case invalidUserRecord
    case invalidRoomRecord
    case userNotFound
    case cannotAddMyself
    case userAlreadyInRoom
}


extension CloudKitManager {
    func subscribeToUserData(userID: String) async {
        let subscriptionID = "sub-user-\(userID)"
        
        do {
            _ = try await database.subscription(for: subscriptionID)
            return // 이미 구독 중이면 중복 생성 방지
        } catch { }
        
        // 특정 userID를 가진 레코드가 "업데이트" 될 때 작동하도록 조건 설정
        let predicate = NSPredicate(format: "recordID == %@", CKRecord.ID(recordName: userID))
        let subscription = CKQuerySubscription(
            recordType: CloudSchema.RecordType.userData,
            predicate: predicate,
            subscriptionID: subscriptionID,
            options: [.firesOnRecordUpdate] // 💡 업데이트 감지!
        )
        
        // 배너 알림 없이 백그라운드 데이터만 깨우는 조용한 푸시 설정
        let notificationInfo = CKSubscription.NotificationInfo()
        notificationInfo.shouldSendContentAvailable = true
        subscription.notificationInfo = notificationInfo
        
        do {
            try await database.save(subscription)
            print("✅ 데이터 구독 성공! (구독대상 ID: \(userID))")
        } catch {
            print("❌ 구독 실패: \(error)")
        }
    }
    
    // 💡 1. 수정된 구독 함수 (UserData 대신 RunEvent 감시)
    func subscribeToFriendRunning(friendID: String) async {
        let subscriptionID = "run_event_\(friendID)"
        
        do {
            _ = try await database.subscription(for: subscriptionID)
            return // 이미 구독 중이면 패스
        } catch { }
        
        // 감시 조건: 이벤트를 보낸 사람(senderID)이 '내 친구'일 때!
        let predicate = NSPredicate(format: "senderID == %@", friendID)
        
        let subscription = CKQuerySubscription(
            recordType: "RunEvent", // ⭐️ 갱신되는 UserData가 아닌 새 이벤트 레코드
            predicate: predicate,
            subscriptionID: subscriptionID,
            options: [.firesOnRecordCreation] // ⭐️ 업데이트가 아니라 '처음 만들어질 때' 딱 한 번만 발동!
        )
        
        let notificationInfo = CKSubscription.NotificationInfo()
        notificationInfo.title = "PacePort"
        notificationInfo.alertBody = "친구가 러닝을 시작했어요!"
        notificationInfo.soundName = "default"
        
        subscription.notificationInfo = notificationInfo
        
        do {
            try await database.save(subscription)
            print("✅ 성공적으로 친구 러닝 알림을 구독했습니다! (구독대상 ID: \(friendID))")
        } catch {
            print("❌ 구독 실패: \(error.localizedDescription)")
        }
    }
    
    // 💡 2. 새로 추가하는 함수 (러닝 시작 시 알림 티켓 발급용)
    func sendRunStartEvent(senderID: String) async throws {
        let record = CKRecord(recordType: "RunEvent")
        record["senderID"] = senderID
        try await database.save(record)
    }
}
