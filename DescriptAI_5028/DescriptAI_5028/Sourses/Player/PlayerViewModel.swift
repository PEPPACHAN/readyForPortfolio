






import Foundation
import AVFoundation
import Combine

final class PlayerViewModel: ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: String = "0:00"
    @Published var duration: String = "0:00"
    @Published var progress: Double = 0.0
    
    private var player: AVPlayer?
    private var timeObserver: Any?
    private var durationObserver: NSKeyValueObservation?
    private var statusObserver: NSKeyValueObservation?
    private var cancellables = Set<AnyCancellable>()
    
    func setupPlayer(player: AVPlayer?) {

        cleanup()
        
        self.player = player
        
        guard let player = player, let playerItem = player.currentItem else { return }
        

        durationObserver = playerItem.observe(\.duration, options: [.new, .initial]) { [weak self] item, _ in
            self?.updateDuration()
        }
        
        statusObserver = playerItem.observe(\.status, options: [.new]) { [weak self] item, _ in
            if item.status == .readyToPlay {
                self?.updateDuration()
            }
        }
        

        updateDuration()
        

        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            let seconds = CMTimeGetSeconds(time)
            self.currentTime = self.formatTime(seconds: seconds)
            
            if let duration = player.currentItem?.duration {
                let totalSeconds = CMTimeGetSeconds(duration)
                if totalSeconds > 0 && totalSeconds.isFinite {
                    self.progress = seconds / totalSeconds
                }
            }
        }
        

        NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)
            .sink { [weak self] _ in
                self?.isPlaying = false
            }
            .store(in: &cancellables)
    }
    
    func cleanup() {

        player?.pause()
        player?.replaceCurrentItem(with: nil)
        

        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }
        

        durationObserver?.invalidate()
        durationObserver = nil
        
        statusObserver?.invalidate()
        statusObserver = nil
        

        cancellables.removeAll()
        

        isPlaying = false
        currentTime = "0:00"
        duration = "0:00"
        progress = 0.0
        
        player = nil
    }
    
    private func updateDuration() {
        guard let player = player, let duration = player.currentItem?.duration else { return }
        let seconds = CMTimeGetSeconds(duration)
        if seconds.isFinite && seconds > 0 {
            DispatchQueue.main.async { [weak self] in
                self?.duration = self?.formatTime(seconds: seconds) ?? "0:00"
            }
        }
    }
    
    func togglePlayPause() {
        guard let player = player else { return }
        
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }
    
    func rewind10() {
        guard let player = player else { return }
        let currentTime = player.currentTime()
        let newTime = CMTimeSubtract(currentTime, CMTime(seconds: 10, preferredTimescale: CMTimeScale(NSEC_PER_SEC)))
        player.seek(to: newTime)
    }
    
    func forward10() {
        guard let player = player else { return }
        let currentTime = player.currentTime()
        let newTime = CMTimeAdd(currentTime, CMTime(seconds: 10, preferredTimescale: CMTimeScale(NSEC_PER_SEC)))
        player.seek(to: newTime)
    }
    
    private func formatTime(seconds: Double) -> String {
        guard seconds.isFinite && !seconds.isNaN && seconds >= 0 else {
            return "0:00"
        }
        
        let totalSeconds = Int(seconds.rounded())
        let minutes = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }
    
    deinit {
        cleanup()
    }
}

