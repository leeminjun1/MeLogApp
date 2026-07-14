//
//  IntroView.swift
//  MeLogApp
//
//  Created by 이민준 on 11/21/25.
//

import SwiftUI

struct IntroView: View {
    @State private var opacity: Double = 0.0        // 이미지 투명도
    @State private var navigateToLogin = false     // 로그인 화면 이동 상태

    var body: some View {
        NavigationStack {
            ZStack {
                Color.white.ignoresSafeArea()      // 배경

                Image("logo")               // 이미지 이름
                    .resizable()
                    .scaledToFit()
                    .opacity(opacity)              // 투명도 조절
                    .frame(width: 200, height: 200)
            }
            .onAppear {
                // 1. 이미지 서서히 나타나게
                withAnimation(.easeIn(duration: 2.0)) {
                    opacity = 1.0
                }
                

                // 2. 2초 뒤 로그인 화면으로 이동
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    navigateToLogin = true
                }
            }
            .navigationBarBackButtonHidden(true)

            // 3. 프로그래밍 방식 이동
            NavigationLink(destination: SignInView().navigationBarBackButtonHidden(true), isActive: $navigateToLogin) {
                EmptyView()
            }
        }
    }
}

#Preview {
    IntroView()
}

