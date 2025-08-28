import Foundation
import AVFoundation

@MainActor
class VoiceRecorderManager: ObservableObject {
    @Published var isRecording = false
    @Published var isTranscribing = false
    @Published var transcription = ""
    @Published var recordingLevel: Float = 0.0
    @Published var hasPermission = false
    @Published var errorMessage: String?
    
    private var audioRecorder: AVAudioRecorder?
    private var recordingURL: URL?
    private var levelTimer: Timer?
    private let chatGPTService = ChatGPTService.shared

    
    // Callback for when transcription completes successfully
    var onTranscriptionComplete: ((String, TimeInterval) -> Void)?
    private var recordingStartTime: Date?
    
    // Reference to AppState for usage tracking
    weak var appState: AppState?
    
    init() {
        requestPermissions()
        setupAudioSession()
    }
    
    func requestPermissions() {
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                self?.hasPermission = granted
                if !granted {
                    self?.errorMessage = "Microphone permission is required for recording"
                }
            }
        }
    }
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)
            print("Audio session setup successfully")
        } catch {
            print("Failed to setup audio session: \(error)")
            errorMessage = "Failed to setup audio session: \(error.localizedDescription)"
        }
    }
    
    func startRecording() {
        // Allow recording even if usage limit reached - paywall will be triggered after transcription
        // This ensures users can record but are prompted to subscribe when they hit the limit
        
        // Check current permission status
        let currentStatus = AVAudioSession.sharedInstance().recordPermission
        
        switch currentStatus {
        case .granted:
            hasPermission = true
        case .denied:
            hasPermission = false
            errorMessage = "Microphone permission denied. Please enable it in Settings."
            return
        case .undetermined:
            requestPermissions()
            return
        @unknown default:
            requestPermissions()
            return
        }
        
        guard hasPermission else {
            return
        }
        
        isRecording = true
        transcription = ""
        errorMessage = nil
        recordingStartTime = Date()
        
        print("Starting recording...")
        startFileRecording()
        startAudioLevelMonitoring()
    }
    
    func stopRecording() {
        isRecording = false
        
        audioRecorder?.stop()
        levelTimer?.invalidate()
        levelTimer = nil
        recordingLevel = 0.0
        
        // Start transcription after recording stops
        if let recordingURL = recordingURL {
            transcribeRecording(from: recordingURL)
        }
    }
    
    private func startFileRecording() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentsPath.appendingPathComponent("recording_\(Date().timeIntervalSince1970).m4a")
        recordingURL = audioFilename
        
        print("Recording to: \(audioFilename.path)")
        
        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            // Re-activate audio session before recording
            try AVAudioSession.sharedInstance().setActive(true)
            
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            
            let recordingStarted = audioRecorder?.record() ?? false
            if recordingStarted {
                print("Recording started successfully")
            } else {
                throw NSError(domain: "RecordingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to start recording"])
            }
        } catch {
            print("Could not start recording: \(error)")
            errorMessage = "Could not start recording: \(error.localizedDescription)"
            isRecording = false
        }
    }
    
    private func transcribeRecording(from url: URL) {
        isTranscribing = true
        print("Starting transcription for file: \(url.path)")
        
        // Check if file exists and has content
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("Audio file does not exist at path: \(url.path)")
            isTranscribing = false
            errorMessage = "Recording file not found"
            return
        }
        
        do {
            let fileSize = try FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64 ?? 0
            print("Audio file size: \(fileSize) bytes")
            
            if fileSize == 0 {
                isTranscribing = false
                errorMessage = "Recording file is empty"
                return
            }
        } catch {
            print("Error checking file attributes: \(error)")
        }
        
        Task {
            do {
                print("Calling OpenAI Whisper API...")
                let transcribedText = try await chatGPTService.transcribeAudio(from: url)
                print("Transcription successful: \(transcribedText.prefix(50))...")
                
                await MainActor.run {
                    self.transcription = transcribedText
                    self.isTranscribing = false
                    
                    // Calculate recording duration and trigger auto-save callback
                    if let startTime = self.recordingStartTime {
                        let duration = Date().timeIntervalSince(startTime)
                        self.onTranscriptionComplete?(transcribedText, duration)
                    }
                    
                    // Increment usage count for successful transcription
                    if let appState = self.appState, !appState.isSubscriber {
                        appState.incrementUsage()
                        print("✅ Usage incremented. New count: \(appState.dailyUsageCount)/\(AppState.dailyFreeLimit)")
                    } else if self.appState?.isSubscriber == true {
                        print("✅ Subscriber - unlimited usage")
                    } else {
                        print("⚠️ AppState not connected - usage not tracked")
                    }
                }
                
                // Clean up the temporary audio file
                try? FileManager.default.removeItem(at: url)
                
            } catch {
                await MainActor.run {
                    self.errorMessage = "Transcription failed: \(error.localizedDescription)"
                    self.isTranscribing = false
                    print("❌ Transcription error: \(error)")
                    
                    // Don't increment usage count on failed transcription
                    print("❌ Usage NOT incremented due to transcription failure")
                }
                
                // Clean up the temporary audio file even on error
                try? FileManager.default.removeItem(at: url)
            }
        }
    }
    
    private func startAudioLevelMonitoring() {
        levelTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let recorder = self.audioRecorder, self.isRecording else { return }
            
            recorder.updateMeters()
            let averagePower = recorder.averagePower(forChannel: 0)
            let normalizedLevel = pow(10.0, averagePower / 20.0)
            
            DispatchQueue.main.async {
                self.recordingLevel = Float(normalizedLevel)
            }
        }
    }
}