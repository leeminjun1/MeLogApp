//
//  MeLogAppApp.swift
//  MeLogApp
//
//  Created by 이민준 on 11/20/25.
//

import SwiftUI

@main
struct MeLogAppApp: App {
        
    init() {
        UIView.appearance().overrideUserInterfaceStyle = .light
    }
    
    var body: some Scene {
        WindowGroup {
            IntroView()
        }
    }
}
