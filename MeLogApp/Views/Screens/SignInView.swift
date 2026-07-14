//
//  SignInView.swift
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

struct SignInView: View {
    @StateObject private var authService = AuthService.shared
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var navigateToPTR: Bool = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) { // 전체 form 블록
                Text("로그인")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                
                

                // ── 두 번째 "div" 블록 ──
                VStack(alignment: .leading, spacing: 4) {
                    Text("이메일")
                        .font(.headline)
                    TextField("이메일 입력", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                
                // ── 세 번째 "div" 블록 ──
                VStack(alignment: .leading, spacing: 4) {
                    Text("비밀번호")
                        .font(.headline)
                    SecureField("비밀번호 입력", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)

                // 에러 메시지
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.horizontal)
                }

                HStack {
                    Text("아직 회원이 아니라면?")
                        .foregroundColor(.gray)
                    NavigationLink(destination: SignUpView()) {
                        Text("회원가입하기")
                            .foregroundColor(.blue)
                            .bold()
                    }
                }
                .font(.footnote)
                .padding(.bottom, 8)
                .navigationBarBackButtonHidden(true)

                // 제출 버튼
                Button(action: handleSignIn) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("로그인")
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding()
                .background(isLoading ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
                .disabled(isLoading)

                NavigationLink(destination: PTRView(), isActive: $navigateToPTR) {
                    EmptyView()
                }
                

            }
            .padding()
        }
        .onTapGesture {   // ← 화면 아무 곳이나 터치하면 키보드 내려감
                hideKeyboard()
        }
    }

    // MARK: - Actions
    private func handleSignIn() {
        errorMessage = nil
        isLoading = true

        let credentials = AuthCredentials(email: email, password: password)

        Task {
            do {
                let user = try await authService.signIn(credentials: credentials)
                print("로그인 성공: \(user.name)")

                await MainActor.run {
                    isLoading = false
                    navigateToPTR = true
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

#Preview {
    SignInView()
}
