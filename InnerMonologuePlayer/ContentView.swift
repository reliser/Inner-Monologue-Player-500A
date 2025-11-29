//
//  ContentView.swift
//  InnerMonologuePlayer
//
//  Created by Eldiiar on 10/11/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = IMStore()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            CaptureView()
                .environmentObject(store)
                .tabItem {
                    Label("Capture", systemImage: "plus.circle.fill")
                }
                .tag(0)

            LibraryView()
                .environmentObject(store)
                .tabItem {
                    Label("Library", systemImage: "books.vertical.fill")
                }
                .tag(1)

            ListenView()
                .environmentObject(store)
                .tabItem {
                    Label("Listen", systemImage: "headphones.circle.fill")
                }
                .tag(2)

            SettingsView()
                .environmentObject(store)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(Color(hex: "667eea"))
    }
}

#Preview {
    ContentView()
}
