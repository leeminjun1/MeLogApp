//
//  RoomDashboardView.swift
//  MeLogApp
//
//  Created by 이민준 on 11/21/25.
//

import SwiftUI

struct RoomDashboardView: View {
    @StateObject private var ptrService = PTRService.shared

    // 2열 그리드 설정
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(ptrService.rooms) { room in
                    RoomCardView(room: room)
                }
            }
            .padding()
        }
    }
}

struct RoomCardView: View {
    let room: Room
    @State private var showModal = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // --- 상단: 실습실 이름 + 상태 ---
            HStack {
                Text(room.name)
                    .font(.system(size: 15))
                    .bold()

                Spacer()

                Text(room.status.rawValue)
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(statusColor)
                    .cornerRadius(12)
            }

            // --- 인원 / 온도 ---
            HStack {
                Label("\(room.currentOccupancy)/\(room.capacity)명", systemImage: "person.2")
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Spacer()

                Label("\(room.temperature)℃", systemImage: "thermometer")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            // --- 강의 정보 박스 ---
            if let classInfo = room.currentClass {
                VStack(alignment: .leading, spacing: 8) {
                    Text(classInfo.name)
                        .font(.subheadline)
                        .bold()

                    HStack {
                        Text(classInfo.instructor)
                            .foregroundColor(.gray)

                        Spacer()

                        Label("~\(classInfo.endTime)", systemImage: "clock")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.08))
                .cornerRadius(12)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text("수업 없음")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.gray)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.08))
                .cornerRadius(12)
            }

            // --- 하단: 전등 정보 ---
            Label(room.isLightOn ? "전등 ON" : "전등 OFF", systemImage: "lightbulb")
                .foregroundColor(room.isLightOn ? .orange : .gray)
                .font(.subheadline)

        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
        .onTapGesture {
            showModal = true
        }
        .sheet(isPresented: $showModal) {
            PTRApplicationModal(room: room)
        }
    }

    private var statusColor: Color {
        switch room.status {
        case .available:
            return .green
        case .inUse:
            return .red
        case .reserved:
            return .orange
        }
    }
}

#Preview {
    RoomDashboardView()
}
