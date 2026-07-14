//
//  PTRView.swift
//  MeLogApp
//
//  Created by 이민준 on 11/21/25.
//

//
//  SignUpView.swift
//  MeLogApp
//
//  Created by 이민준 on 11/21/25.
//

import SwiftUI

struct PTRView: View {
    @StateObject private var ptrService = PTRService.shared
    @State private var showProfile: Bool = false

    var statistics: RoomStatistics {
        ptrService.getRoomStatistics()
    }

    var body: some View {



        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) { // 전체 form 블록
                    HStack {
                        Spacer()

                        Button(action: {
                            showProfile = true
                        }) {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.top, 50)

                    Text("실습실 현황 대시보드")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.top, 20)

                    // ── 첫 번째 "div" 블록 ──
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("전체 실습실")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            Text("\(statistics.totalRooms)개")
                                .font(.title)
                                .bold()
                        }
                        Spacer()
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)

                    // ── 두 번째 "div" 블록 ──
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("사용중")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            Text("\(statistics.inUseRooms)개")
                                .font(.title)
                                .bold()
                                .foregroundColor(Color.red)
                        }
                        Spacer()
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)

                    // ── 세 번째 "div" 블록 ──
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("사용가능")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            Text("\(statistics.availableRooms)개")
                                .font(.title)
                                .bold()
                                .foregroundColor(Color.blue)
                        }
                        Spacer()
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.bottom, 55)
                    
                    RoomDashboardView()
                        .padding(-30)
                        .padding(.leading, 10)
                        .padding(.trailing, 10)
                                        
                    

                    
                    

                }
                .padding()
                .navigationBarBackButtonHidden(true)
            }
            .sheet(isPresented: $showProfile) {
                ProfileView()
            }
        }
    }
}

#Preview {
    PTRView()
}
