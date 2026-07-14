//
//  PTRApplicationModal.swift
//  MeLogApp
//
//  Created by 이민준 on 11/21/25.
//

import SwiftUI

struct PTRApplicationModal: View {
    let room: Room
    @StateObject private var ptrService = PTRService.shared
    @State private var purpose: String = ""
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var showSuccessAlert: Bool = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("\(room.name) 예약")
                        .font(.system(size: 24, weight: .bold))

                    Spacer()

                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20))
                            .foregroundColor(.black)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
                
                // Content
                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        // 사용 목적
                        VStack(alignment: .leading, spacing: 12) {
                            Text("사용 목적")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            TextField("예: 프로젝트 작업, 자습 등", text: $purpose)
                                .padding()
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.blue, lineWidth: 2)
                                )
                        }
                        
                        // 시작 시간
                        VStack(alignment: .leading, spacing: 12) {
                            Text("시작 시간")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            DatePicker("", selection: $startTime, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .padding()
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                        
                        // 종료 시간
                        VStack(alignment: .leading, spacing: 12) {
                            Text("종료 시간")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                            DatePicker("", selection: $endTime, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .padding()
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }

                        // 에러 메시지
                        if let errorMessage = errorMessage {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.horizontal)
                        }

                        Spacer(minLength: 40)

                        // 예약 확인 버튼
                        Button(action: handleSubmit) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                            } else {
                                Text("예약 확인")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                            }
                        }
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: isLoading ? [Color.gray, Color.gray] : [Color.blue, Color.blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .disabled(isLoading)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarHidden(true)
            .alert("예약 완료", isPresented: $showSuccessAlert) {
                Button("확인") {
                    dismiss()
                }
            } message: {
                Text("실습실 예약이 성공적으로 완료되었습니다.")
            }
        }
    }

    // MARK: - Actions
    private func handleSubmit() {
        errorMessage = nil
        isLoading = true

        Task {
            do {
                let application = try await ptrService.submitApplication(
                    roomId: room.id,
                    roomName: room.name,
                    purpose: purpose,
                    startTime: startTime,
                    endTime: endTime
                )
                print("예약 완료: \(application.id)")

                await MainActor.run {
                    isLoading = false
                    showSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

// Preview
#Preview {
    let mockRoom = Room(
        id: "1",
        name: "컴퓨터실습실 1",
        capacity: 30,
        currentOccupancy: 28,
        temperature: 22,
        isLightOn: true,
        status: .available,
        currentClass: ClassInfo(name: "웹프로그래밍", instructor: "김선생님", endTime: "14:30")
    )
    return PTRApplicationModal(room: mockRoom)
}
