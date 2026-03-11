import AVFoundation

final class MusicPlayerService: NSObject, MusicPlayerServiceProtocol {
    private var audioPlayer: AVAudioPlayer?
    private let fileName = "chill_music"
    private let extensions = ["mp3", "m4a"]

    override init() {
        super.init()
        configureAudioSession()
    }

    func play() {
        guard audioPlayer != nil || loadPlayer() else { return }
        audioPlayer?.numberOfLoops = -1
        audioPlayer?.play()
    }

    func stop() {
        audioPlayer?.stop()
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Session config failure – playback may still work
        }
    }

    private func loadPlayer() -> Bool {
        for ext in extensions {
            guard let url = Bundle.main.url(forResource: fileName, withExtension: ext) else { continue }
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: url)
                audioPlayer?.prepareToPlay()
                return true
            } catch {
                continue
            }
        }
        return false
    }
}
