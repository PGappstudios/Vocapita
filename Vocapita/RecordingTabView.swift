import SwiftUI

struct RecordingTabView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var voiceRecorder = VoiceRecorderManager()
    
    @State private var recordingTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showingSocialMediaSelection = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                
                // Recording Status
                VStack(spacing: 16) {
                    if voiceRecorder.isRecording {
                        Text("Recording...")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.red)
                        
                        Text(formatTime(recordingTime))
                            .font(.system(size: 48, weight: .light, design: .monospaced))
                            .foregroundColor(.red)
                    } else {
                        Text("Tap the button to start")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                
                // Record Button
                Button(action: {
                    HapticManager.shared.recording()
                    toggleRecording()
                }) {
                    ZStack {
                        // Outer ring
                        Circle()
                            .strokeBorder(
                                voiceRecorder.isRecording ? Color.red : appState.primaryColor,
                                lineWidth: 4
                            )
                            .frame(width: 120, height: 120)
                        
                        // Inner button
                        RoundedRectangle(
                            cornerRadius: voiceRecorder.isRecording ? 12 : 50
                        )
                        .fill(voiceRecorder.isRecording ? Color.red : appState.primaryColor)
                        .frame(
                            width: voiceRecorder.isRecording ? 40 : 80,
                            height: voiceRecorder.isRecording ? 40 : 80
                        )
                        .animation(.easeInOut(duration: 0.2), value: voiceRecorder.isRecording)
                    }
                }
                .scaleEffect(voiceRecorder.isRecording ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: voiceRecorder.isRecording)
                
                // Transcription Section
                transcriptionSection
                
                // Action Buttons
                if !voiceRecorder.transcription.isEmpty && !voiceRecorder.isTranscribing {
                    actionButtons
                        .padding(.top, 16)
                }
                
                Spacer()
            }
            .padding(.horizontal, 24)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 0) }
            .background(
                appState.backgroundGradient
                    .ignoresSafeArea()
            )
            .navigationTitle("Record")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !appState.isSubscriber {
                        Button {
                            appState.presentPaywall(trigger: .userTapped)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "bolt.fill").font(.system(size: 11, weight: .bold))
                                Text("\(appState.remainingFreeGenerations) left")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(appState.primaryColor, in: Capsule())
                        }
                    }
                }
            }
            .sheet(isPresented: $showingSocialMediaSelection) {
                SocialMediaSelectionView(transcribedText: voiceRecorder.transcription)
            }
            .onAppear {
                voiceRecorder.appState = appState
            }
            .onDisappear {
                // Cleanup timer when view disappears
                timer?.invalidate()
                timer = nil
            }
        }
    }
    
    private var transcriptionSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Transcription")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                if voiceRecorder.isTranscribing {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let errorMessage = voiceRecorder.errorMessage {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 32))
                                .foregroundColor(.orange)
                            
                            Text("Error")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text(errorMessage)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.vertical, 40)
                    } else if voiceRecorder.transcription.isEmpty && !voiceRecorder.isTranscribing {
                        VStack(spacing: 16) {
                            Image(systemName: "waveform")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary.opacity(0.5))
                            
                            Text("Your transcription will appear here")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.vertical, 40)
                    } else if !voiceRecorder.transcription.isEmpty {
                        Text(voiceRecorder.transcription)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.primary)
                            .lineSpacing(4)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    } else if voiceRecorder.isTranscribing {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.2)
                            
                            Text("Processing your recording...")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.vertical, 40)
                    }
                }
                .padding(20)
            }
            .frame(minHeight: 140, maxHeight: 220)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.linearGradient(
                        colors: [.white.opacity(0.3), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
            )
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
    }
    
    private var actionButtons: some View {
        // Only the main Generate AI Captions button
        Button(action: {
            HapticManager.shared.buttonTap()
            showingSocialMediaSelection = true
        }) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .medium))
                
                Text("Generate AI Captions")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(appState.primaryColor)
            .cornerRadius(12)
            .shadow(color: appState.primaryColor.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Helper Functions
    

    
    private func toggleRecording() {
        if voiceRecorder.isRecording {
            stopRecording()
        } else {
            // Out of free credits -> paywall. v1.0 showed a dead-end alert
            // ("try again tomorrow") which sold nothing and just lost the user.
            guard appState.canGenerate() else {
                appState.presentPaywall(trigger: .outOfCredits)
                return
            }
            startRecording()
        }
    }
    
    private func startRecording() {
        // Stop any existing timer first
        timer?.invalidate()
        timer = nil
        
        voiceRecorder.startRecording()
        recordingTime = 0
        
        // Create new timer with proper error handling
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            recordingTime += 1
        }
    }
    
    private func stopRecording() {
        voiceRecorder.stopRecording()
        
        // Properly cleanup timer
        timer?.invalidate()
        timer = nil
        
        print("Recording stopped. Duration: \(formatTime(recordingTime))")
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
}

#Preview {
    RecordingTabView()
        .environmentObject(AppState())
}