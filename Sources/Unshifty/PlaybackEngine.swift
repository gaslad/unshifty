import Combine
import Foundation
import SwiftUI

@MainActor
final class PlaybackEngine: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published var speed: Double = 42
    @Published var countdownEnabled = true
    @Published var countdownSeconds: Int = 3
    @Published private(set) var checkpointOffset: CGFloat?
    @Published private(set) var loopStartOffset: CGFloat?
    @Published private(set) var loopEndOffset: CGFloat?

    private var accumulatedOffset: CGFloat = 0
    private var resetOffset: CGFloat = 0
    private var maximumOffset: CGFloat?
    private var playbackStartDate: Date?
    private var countdownArmed = false
    private var cancellables = Set<AnyCancellable>()

    init() {
        speed = Persistence.read(Keys.speed, default: speed)
        countdownEnabled = Persistence.read(Keys.countdownEnabled, default: countdownEnabled)
        countdownSeconds = Persistence.read(Keys.countdownSeconds, default: countdownSeconds)

        $speed.dropFirst().sink { Persistence.write($0, forKey: Keys.speed) }.store(in: &cancellables)
        $countdownEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.countdownEnabled) }.store(in: &cancellables)
        $countdownSeconds.dropFirst().sink { Persistence.write($0, forKey: Keys.countdownSeconds) }.store(in: &cancellables)
    }

    func currentOffset(at date: Date) -> CGFloat {
        guard isPlaying, let playbackStartDate else {
            return clampedOffset(accumulatedOffset)
        }

        if date < playbackStartDate {
            return clampedOffset(accumulatedOffset)
        }

        let rawOffset = accumulatedOffset + CGFloat(date.timeIntervalSince(playbackStartDate) * speed)
        return loopedOffset(rawOffset)
    }

    func togglePlayback(at date: Date = Date()) {
        if isPlaying {
            accumulatedOffset = currentOffset(at: date)
            playbackStartDate = nil
            isPlaying = false
        } else {
            let leadIn = consumeCountdownLeadIn()
            playbackStartDate = leadIn > 0 ? date.addingTimeInterval(TimeInterval(leadIn)) : date
            isPlaying = true
        }
    }

    func hasReachedEnd(at date: Date = Date(), tolerance: CGFloat = 0.5) -> Bool {
        guard let maximumOffset else { return false }
        guard activeLoopRange == nil else { return false }
        return currentOffset(at: date) >= maximumOffset - tolerance
    }

    func restartPlayback(at date: Date = Date()) {
        objectWillChange.send()
        accumulatedOffset = resetOffset
        countdownArmed = false
        playbackStartDate = date
        isPlaying = true
    }

    func resetScroll(at date: Date = Date(), armsCountdown: Bool = false) {
        objectWillChange.send()
        accumulatedOffset = resetOffset
        countdownArmed = armsCountdown
        if isPlaying {
            let leadIn = consumeCountdownLeadIn()
            playbackStartDate = leadIn > 0 ? date.addingTimeInterval(TimeInterval(leadIn)) : date
        } else {
            playbackStartDate = nil
        }
    }

    var currentResetOffset: CGFloat {
        resetOffset
    }

    func configureResetOffset(_ offset: CGFloat, maximumOffset: CGFloat? = nil, at date: Date = Date()) {
        let clampedResetOffset = max(0, offset)
        let clampedMaximumOffset = maximumOffset.map { max(clampedResetOffset, $0) }
        let previousResetOffset = resetOffset
        let current = currentOffset(at: date)
        let wasAtResetPosition = abs(current - previousResetOffset) < 0.5

        resetOffset = clampedResetOffset
        self.maximumOffset = clampedMaximumOffset

        if wasAtResetPosition || (!isPlaying && accumulatedOffset < clampedResetOffset) {
            accumulatedOffset = clampedResetOffset
        }
        accumulatedOffset = clampedOffset(accumulatedOffset)
    }

    func setSpeed(_ newValue: Double, at date: Date = Date()) {
        let frozenOffset = currentOffset(at: date)
        accumulatedOffset = frozenOffset
        speed = clamped(newValue, to: 0...220)
        if isPlaying, let start = playbackStartDate, date >= start {
            // Already past countdown; restart the clock from now so speed change is smooth.
            playbackStartDate = date
        }
    }

    func adjustSpeed(by delta: Double) {
        setSpeed(speed + delta)
    }

    var hasCheckpoint: Bool {
        checkpointOffset != nil
    }

    var hasLoopRange: Bool {
        activeLoopRange != nil
    }

    func setCheckpoint(_ offset: CGFloat? = nil, at date: Date = Date()) {
        checkpointOffset = clampedOffset(offset ?? currentOffset(at: date))
    }

    func jumpToCheckpoint(at date: Date = Date()) {
        guard let checkpointOffset else { return }
        setOffset(checkpointOffset, at: date)
    }

    func clearCheckpoint() {
        checkpointOffset = nil
    }

    func setLoopStart(_ offset: CGFloat, at date: Date = Date()) {
        let start = clampedOffset(offset)
        loopStartOffset = start

        if let loopEndOffset, loopEndOffset <= start {
            self.loopEndOffset = nil
        }
        if isPlaying {
            accumulatedOffset = currentOffset(at: date)
            playbackStartDate = date
        }
    }

    func setLoopEnd(_ offset: CGFloat, at date: Date = Date()) {
        let end = clampedOffset(offset)
        loopEndOffset = end

        if let loopStartOffset, end <= loopStartOffset {
            self.loopStartOffset = nil
        }
        if isPlaying {
            accumulatedOffset = currentOffset(at: date)
            playbackStartDate = date
        }
    }

    func clearLoop() {
        loopStartOffset = nil
        loopEndOffset = nil
    }

    func offset(forProgress fraction: Double) -> CGFloat {
        let clampedFraction = min(1, max(0, fraction))
        let upperBound = maximumOffset ?? resetOffset
        return resetOffset + CGFloat(clampedFraction) * max(0, upperBound - resetOffset)
    }

    func setProgress(_ fraction: Double, at date: Date = Date()) {
        setOffset(offset(forProgress: fraction), at: date)
    }

    func clampedReadableOffset(_ offset: CGFloat) -> CGFloat {
        clampedOffset(offset)
    }

    func nudge(by delta: CGFloat, at date: Date = Date()) {
        let current = currentOffset(at: date)
        accumulatedOffset = clampedOffset(current + delta)
        countdownArmed = false
        if isPlaying {
            playbackStartDate = date
        }
    }

    func setOffset(_ offset: CGFloat, at date: Date = Date()) {
        accumulatedOffset = clampedOffset(offset)
        countdownArmed = false
        if isPlaying {
            playbackStartDate = date
        }
    }

    /// Returns the integer seconds remaining in the lead-in, or `nil` if not counting down.
    func countdownRemaining(at date: Date) -> Int? {
        guard isPlaying, let start = playbackStartDate, date < start else { return nil }
        return max(1, Int(ceil(start.timeIntervalSince(date))))
    }

    private enum Keys {
        static let speed = "playback.speed"
        static let countdownEnabled = "playback.countdownEnabled"
        static let countdownSeconds = "playback.countdownSeconds"
    }

    private func consumeCountdownLeadIn() -> Int {
        guard countdownArmed, countdownEnabled else {
            countdownArmed = false
            return 0
        }

        countdownArmed = false
        return max(0, countdownSeconds)
    }

    private func clampedOffset(_ offset: CGFloat) -> CGFloat {
        let lowerBound = resetOffset
        let upperBound = maximumOffset ?? CGFloat.greatestFiniteMagnitude
        return min(max(lowerBound, offset), upperBound)
    }

    private var activeLoopRange: ClosedRange<CGFloat>? {
        guard let loopStartOffset,
              let loopEndOffset,
              loopEndOffset > loopStartOffset + 0.5 else {
            return nil
        }

        return loopStartOffset...loopEndOffset
    }

    private func loopedOffset(_ offset: CGFloat) -> CGFloat {
        let clamped = clampedOffset(offset)
        guard let range = activeLoopRange, clamped >= range.upperBound else {
            return clamped
        }

        let span = max(1, range.upperBound - range.lowerBound)
        let distance = clamped - range.lowerBound
        return range.lowerBound + distance.truncatingRemainder(dividingBy: span)
    }
}
