//
//  ContentView.swift
//  IOSApp4
//
//  Created by Muhammad Kamran Aslam on 2025-10-29.
//

import SwiftUI
import FirebaseCore
import FirebaseDatabase

// MARK: - Firebase Initialization
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

// MARK: - Main App
@main
struct IOSApp4App: App {
    // Register AppDelegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Timer View
struct ContentView: View {
    @State private var minutes: Int = 1
    @State private var isRunning: Bool = false
    @State private var remaining: Int = 60
    @State private var timer: Timer? = nil
    @State private var message: String = ""

    var body: some View {
        VStack(spacing: 20) {
            Text("⏱ Timer App with Firebase")
                .font(.headline)
                .padding()

            Text("Time Remaining: \(remaining) sec")
                .font(.title2)
                .foregroundColor(.blue)

            HStack(spacing: 20) {
                Button(action: startTimer) {
                    Text("Start")
                        .frame(width: 100, height: 40)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(isRunning)

                Button(action: stopTimer) {
                    Text("Stop")
                        .frame(width: 100, height: 40)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(!isRunning)
            }

            Text(message)
                .foregroundColor(.gray)
                .padding(.top, 10)
        }
        .padding()
    }

    // MARK: - Timer Functions
    func startTimer() {
        guard !isRunning else { return }
        isRunning = true
        remaining = minutes * 60
        message = ""

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remaining > 0 {
                remaining -= 1
            } else {
                stopTimer()
                message = "✅ Timer finished!"
                saveToFirebase()
            }
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    // MARK: - Firebase Save
    func saveToFirebase() {
        let ref = Database.database().reference()
        let timestamp = Int(Date().timeIntervalSince1970)
        let data: [String: Any] = [
            "timestamp": timestamp,
            "status": "completed",
            "duration": "\(minutes) minute(s)"
        ]

        ref.child("timers").childByAutoId().setValue(data) { error, _ in
            if let error = error {
                message = "❌ Firebase Error: \(error.localizedDescription)"
            } else {
                message = "✅ Saved to Firebase successfully!"
            }
        }
    }
}
