//
//  AuthService.swift
//  MeLogApp
//
//  Created by Claude on 11/28/25.
//

import Foundation
import Combine

class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false

    // Mock user storage (앱 재시작시 초기화됨)
    private var users: [String: (user: User, password: String)] = [:]

    private init() {
        // 테스트용 기본 사용자 추가
        let testUser = User(name: "테스트유저", email: "test@test.com")
        users["test@test.com"] = (testUser, "1234")
    }

    // MARK: - Sign Up
    func signUp(credentials: SignUpCredentials) async throws -> User {
        // 입력 검증
        if let error = credentials.validationError {
            throw AuthError.validationFailed(error)
        }

        // 이메일 중복 체크
        if users[credentials.email] != nil {
            throw AuthError.emailAlreadyExists
        }

        // 네트워크 지연 시뮬레이션
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1초

        // 새 사용자 생성
        let newUser = User(name: credentials.name, email: credentials.email)
        users[credentials.email] = (newUser, credentials.password)

        // 자동 로그인
        await MainActor.run {
            self.currentUser = newUser
            self.isAuthenticated = true
        }

        return newUser
    }

    // MARK: - Sign In
    func signIn(credentials: AuthCredentials) async throws -> User {
        // 입력 검증
        if credentials.email.isEmpty || credentials.password.isEmpty {
            throw AuthError.invalidCredentials
        }

        // 네트워크 지연 시뮬레이션
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1초

        // 사용자 확인
        guard let storedData = users[credentials.email] else {
            throw AuthError.userNotFound
        }

        // 비밀번호 확인
        guard storedData.password == credentials.password else {
            throw AuthError.incorrectPassword
        }

        // 로그인 성공
        await MainActor.run {
            self.currentUser = storedData.user
            self.isAuthenticated = true
        }

        return storedData.user
    }

    // MARK: - Sign Out
    func signOut() {
        currentUser = nil
        isAuthenticated = false
    }

    // MARK: - Helper Methods
    func isEmailRegistered(_ email: String) -> Bool {
        return users[email] != nil
    }
}

// MARK: - Auth Errors
enum AuthError: LocalizedError {
    case validationFailed(String)
    case emailAlreadyExists
    case userNotFound
    case incorrectPassword
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .validationFailed(let message):
            return message
        case .emailAlreadyExists:
            return "이미 등록된 이메일입니다"
        case .userNotFound:
            return "등록되지 않은 사용자입니다"
        case .incorrectPassword:
            return "비밀번호가 일치하지 않습니다"
        case .invalidCredentials:
            return "이메일과 비밀번호를 입력해주세요"
        }
    }
}
