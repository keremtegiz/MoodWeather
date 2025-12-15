import AVFoundation
import Foundation

final class SoundPlayer {
    static let shared = SoundPlayer()

    func play(for mood: MoodType) {
        let soundID: SystemSoundID
        switch mood {
        case .happy: soundID = 1104 // Tweet
        case .calm: soundID = 1107 // Chime
        case .focused: soundID = 1113 // Tock
        case .tired: soundID = 1005 // Alert
        case .stressed: soundID = 1006 // Alt Alert
        }
        AudioServicesPlaySystemSound(soundID)
    }
}

