//
//  ProfileView.swift
//  MeLogApp
//
//  Created by 이민준 on 11/28/25.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var authService = AuthService.shared
    @StateObject private var ptrService = PTRService.shared
    @Environment(\.dismiss) var dismiss
    @State private var showLogoutAlert = false
    @State private var myApplications: [PTRApplication] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 프로필 이미지
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.blue)
                        .padding(.top, 40)

                    // 사용자 정보
                    VStack(spacing: 16) {
                        // 이름
                        VStack(alignment: .leading, spacing: 8) {
                            Text("이름")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text(authService.currentUser?.name ?? "사용자")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)

                        // 이메일
                        VStack(alignment: .leading, spacing: 8) {
                            Text("이메일")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text(authService.currentUser?.email ?? "user@example.com")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)

                        // 가입일
                        VStack(alignment: .leading, spacing: 8) {
                            Text("가입일")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text(formattedDate(authService.currentUser?.createdAt ?? Date()))
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)

                    // 예약 내역
                    VStack(alignment: .leading, spacing: 12) {
                        Text("나의 예약 내역")
                            .font(.headline)
                            .padding(.horizontal)

                        if myApplications.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "calendar.badge.exclamationmark")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray)
                                Text("예약 내역이 없습니다")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        } else {
                            ForEach(myApplications) { application in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(application.roomName)
                                            .font(.headline)
                                        Spacer()
                                        Text(application.status.rawValue)
                                            .font(.caption)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(statusColor(for: application.status))
                                            .cornerRadius(8)
                                    }

                                    Text(application.purpose)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)

                                    HStack {
                                        Label(formattedDateTime(application.startTime), systemImage: "clock")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        Text("~")
                                            .foregroundColor(.gray)
                                        Text(formattedTime(application.endTime))
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.top, 20)

                    // 설정 옵션들
                    VStack(spacing: 12) {
                        Button(action: {
                            showLogoutAlert = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.right.square")
                                Text("로그아웃")
                                Spacer()
                            }
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(12)
                            .foregroundColor(.red)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)

                    Spacer()
                }
            }
            .navigationTitle("프로필")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.primary)
                    }
                }
            }
            .alert("로그아웃", isPresented: $showLogoutAlert) {
                Button("취소", role: .cancel) { }
                Button("로그아웃", role: .destructive) {
                    authService.signOut()
                    dismiss()
                }
            } message: {
                Text("정말 로그아웃 하시겠습니까?")
            }
            .onAppear {
                loadMyApplications()
            }
        }
    }

    // MARK: - Actions
    private func loadMyApplications() {
        guard let userId = authService.currentUser?.id else { return }

        Task {
            do {
                let applications = try await ptrService.getUserApplications(userId: userId)
                await MainActor.run {
                    myApplications = applications
                }
            } catch {
                print("예약 내역 로드 실패: \(error)")
            }
        }
    }

    // MARK: - Helper Methods
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy년 MM월 dd일"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }

    private func formattedDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd HH:mm"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }

    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }

    private func statusColor(for status: PTRStatus) -> Color {
        switch status {
        case .pending:
            return .orange
        case .approved:
            return .green
        case .rejected:
            return .red
        }
    }
}

#Preview {
    ProfileView()
}
