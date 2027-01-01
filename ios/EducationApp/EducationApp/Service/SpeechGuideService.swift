import AVFoundation
import Foundation

/// User-triggered Vietnamese speech guidance for Grades 1–2 (never autoplays).
final class SpeechGuideService: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechGuideService()

    private let synthesizer = AVSpeechSynthesizer()
    private(set) var isSpeaking: Bool = false
    var onStateChanged: ((Bool) -> Void)?

    private override init() {
        super.init()
        synthesizer.delegate = self
    }

    func toggleSpeak(text: String, soundEnabled: Bool) {
        guard soundEnabled else { return }
        if synthesizer.isSpeaking {
            stop()
            return
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "vi-VN")
        utterance.rate = 0.48
        isSpeaking = true
        onStateChanged?(true)
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        onStateChanged?(false)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
            self.onStateChanged?(false)
        }
    }
}
