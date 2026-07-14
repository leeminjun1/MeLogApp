//
//  Models.swift
//  MeLogApp
//
//  Created by Claude on 11/28/25.
//

import Foundation

// MARK: - User Models
struct User: Identifiable, Codable {
    let id: String
    let name: String
    let email: String
    let createdAt: Date

    init(id: String = UUID().uuidString, name: String, email: String, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.email = email
        self.createdAt = createdAt
    }
}

struct AuthCredentials {
    let email: String
    let password: String
}

struct SignUpCredentials {
    let name: String
    let email: String
    let password: String
    let confirmPassword: String

    var isValid: Bool {
        return !name.isEmpty &&
               !email.isEmpty &&
               !password.isEmpty &&
               password == confirmPassword &&
               email.contains("@")
    }

    var validationError: String? {
        if name.isEmpty {
            return "이름을 입력해주세요"
        }
        if email.isEmpty {
            return "이메일을 입력해주세요"
        }
        if !email.contains("@") {
            return "올바른 이메일 형식이 아닙니다"
        }
        if password.isEmpty {
            return "비밀번호를 입력해주세요"
        }
        if password != confirmPassword {
            return "비밀번호가 일치하지 않습니다"
        }
        return nil
    }
}

// MARK: - Room Models
struct Room: Identifiable, Codable {
    let id: String
    let name: String
    let capacity: Int
    let currentOccupancy: Int
    let temperature: Int
    let isLightOn: Bool
    let status: RoomStatus
    let currentClass: ClassInfo?

    var isAvailable: Bool {
        status == .available
    }
}

enum RoomStatus: String, Codable {
    case available = "사용가능"
    case inUse = "사용중"
    case reserved = "예약됨"
}

struct ClassInfo: Codable {
    let name: String
    let instructor: String
    let endTime: String
}

// MARK: - PTR (Room Reservation) Models
struct PTRApplication: Identifiable, Codable {
    let id: String
    let userId: String
    let roomId: String
    let roomName: String
    let purpose: String
    let startTime: Date
    let endTime: Date
    let status: PTRStatus
    let createdAt: Date

    init(id: String = UUID().uuidString,
         userId: String,
         roomId: String,
         roomName: String,
         purpose: String,
         startTime: Date,
         endTime: Date,
         status: PTRStatus = .pending,
         createdAt: Date = Date()) {
        self.id = id
        self.userId = userId
        self.roomId = roomId
        self.roomName = roomName
        self.purpose = purpose
        self.startTime = startTime
        self.endTime = endTime
        self.status = status
        self.createdAt = createdAt
    }
}

enum PTRStatus: String, Codable {
    case pending = "대기중"
    case approved = "승인됨"
    case rejected = "거절됨"
}

struct RoomStatistics {
    let totalRooms: Int
    let inUseRooms: Int
    let availableRooms: Int
}
