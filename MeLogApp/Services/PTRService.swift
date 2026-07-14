//
//  PTRService.swift
//  MeLogApp
//
//  Created by Claude on 11/28/25.
//

import Foundation
import Combine

class PTRService: ObservableObject {
    static let shared = PTRService()

    @Published var rooms: [Room] = []
    @Published var applications: [PTRApplication] = []

    private init() {
        loadMockRooms()
    }

    // MARK: - Mock Data
    private func loadMockRooms() {
        rooms = [
            Room(
                id: "1",
                name: "컴퓨터실습실 1",
                capacity: 30,
                currentOccupancy: 28,
                temperature: 22,
                isLightOn: true,
                status: .available,
                currentClass: ClassInfo(name: "웹프로그래밍", instructor: "김선생님", endTime: "14:30")
            ),
            Room(
                id: "2",
                name: "컴퓨터실습실 2",
                capacity: 30,
                currentOccupancy: 0,
                temperature: 20,
                isLightOn: false,
                status: .available,
                currentClass: nil
            ),
            Room(
                id: "3",
                name: "컴퓨터실습실 3",
                capacity: 30,
                currentOccupancy: 15,
                temperature: 23,
                isLightOn: true,
                status: .available,
                currentClass: ClassInfo(name: "자료구조", instructor: "이선생님", endTime: "16:00")
            ),
            Room(
                id: "4",
                name: "컴퓨터실습실 4",
                capacity: 30,
                currentOccupancy: 0,
                temperature: 21,
                isLightOn: false,
                status: .available,
                currentClass: nil
            ),
            Room(
                id: "5",
                name: "컴퓨터실습실 5",
                capacity: 30,
                currentOccupancy: 0,
                temperature: 22,
                isLightOn: false,
                status: .available,
                currentClass: nil
            )
        ]
    }

    // MARK: - Room Statistics
    func getRoomStatistics() -> RoomStatistics {
        let total = rooms.count
        let inUse = rooms.filter { $0.status == .inUse }.count
        let available = rooms.filter { $0.status == .available }.count

        return RoomStatistics(
            totalRooms: total,
            inUseRooms: inUse,
            availableRooms: available
        )
    }

    // MARK: - Get Rooms
    func fetchRooms() async throws -> [Room] {
        // 네트워크 지연 시뮬레이션
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5초

        await MainActor.run {
            // 데이터가 이미 로드되어 있으므로 그대로 반환
        }

        return rooms
    }

    // MARK: - Get Room by ID
    func getRoom(id: String) -> Room? {
        return rooms.first { $0.id == id }
    }

    // MARK: - Submit Application
    func submitApplication(
        roomId: String,
        roomName: String,
        purpose: String,
        startTime: Date,
        endTime: Date
    ) async throws -> PTRApplication {
        // 입력 검증
        guard !purpose.isEmpty else {
            throw PTRError.invalidPurpose
        }

        guard endTime > startTime else {
            throw PTRError.invalidTimeRange
        }

        // 현재 사용자 확인
        guard let currentUser = AuthService.shared.currentUser else {
            throw PTRError.userNotAuthenticated
        }

        // 실습실 확인
        guard let roomIndex = rooms.firstIndex(where: { $0.id == roomId }) else {
            throw PTRError.roomNotAvailable
        }

        // 네트워크 지연 시뮬레이션
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1초

        // 신청서 생성
        let application = PTRApplication(
            userId: currentUser.id,
            roomId: roomId,
            roomName: roomName,
            purpose: purpose,
            startTime: startTime,
            endTime: endTime,
            status: .approved // 테스트를 위해 자동 승인
        )

        await MainActor.run {
            self.applications.append(application)

            // 실습실 상태를 "사용중"으로 변경
            let currentRoom = self.rooms[roomIndex]
            self.rooms[roomIndex] = Room(
                id: currentRoom.id,
                name: currentRoom.name,
                capacity: currentRoom.capacity,
                currentOccupancy: currentRoom.currentOccupancy,
                temperature: currentRoom.temperature,
                isLightOn: currentRoom.isLightOn,
                status: .inUse, // 사용중으로 변경
                currentClass: currentRoom.currentClass
            )
        }

        return application
    }

    // MARK: - Get User Applications
    func getUserApplications(userId: String) async throws -> [PTRApplication] {
        // 네트워크 지연 시뮬레이션
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5초

        return applications.filter { $0.userId == userId }
    }

    // MARK: - Cancel Application
    func cancelApplication(id: String) async throws {
        // 네트워크 지연 시뮬레이션
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5초

        await MainActor.run {
            self.applications.removeAll { $0.id == id }
        }
    }
}

// MARK: - PTR Errors
enum PTRError: LocalizedError {
    case invalidPurpose
    case invalidTimeRange
    case userNotAuthenticated
    case roomNotAvailable
    case applicationNotFound

    var errorDescription: String? {
        switch self {
        case .invalidPurpose:
            return "사용 목적을 입력해주세요"
        case .invalidTimeRange:
            return "종료 시간은 시작 시간보다 늦어야 합니다"
        case .userNotAuthenticated:
            return "로그인이 필요합니다"
        case .roomNotAvailable:
            return "해당 실습실을 사용할 수 없습니다"
        case .applicationNotFound:
            return "신청 내역을 찾을 수 없습니다"
        }
    }
}
