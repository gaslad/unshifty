import XCTest
@testable import Unshifty

@MainActor
final class PlaybackEngineTests: XCTestCase {
    /// PlaybackEngine reads/writes UserDefaults.standard. The test process has
    /// its own defaults plist, so wiping it before each test gives a clean slate
    /// without touching the user's real Unshifty settings.
    override func setUp() async throws {
        try await super.setUp()
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
    }

    func testInitialStateIsPaused() {
        let engine = PlaybackEngine()
        XCTAssertFalse(engine.isPlaying)
        XCTAssertEqual(engine.speed, 42, accuracy: 0.001)
    }

    // MARK: - Countdown gating regression

    func testTogglePlaybackSkipsCountdownUntilFullRewindArmsIt() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = true
        engine.countdownSeconds = 3

        let t0 = Date()
        engine.togglePlayback(at: t0)

        XCTAssertTrue(engine.isPlaying)
        XCTAssertNil(engine.countdownRemaining(at: t0))
    }

    func testFullRewindArmsCountdownForNextPlay() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = true
        engine.countdownSeconds = 3

        let t0 = Date()
        engine.resetScroll(at: t0, armsCountdown: true)
        engine.togglePlayback(at: t0)

        XCTAssertNotNil(engine.countdownRemaining(at: t0))
        XCTAssertEqual(engine.countdownRemaining(at: t0), 3)
    }

    func testTogglePlaybackResumeSkipsCountdown_regression() {
        // Wave 2 review fix: after pause-then-resume mid-script, countdown
        // should NOT re-fire. Countdown is now only armed by full rewind.
        let engine = PlaybackEngine()
        engine.countdownEnabled = true
        engine.countdownSeconds = 3

        let t0 = Date()
        engine.resetScroll(at: t0, armsCountdown: true)
        engine.togglePlayback(at: t0)            // start (with countdown)

        // Walk forward past the countdown so accumulatedOffset advances.
        let t1 = t0.addingTimeInterval(5)        // 5s after start = 2s into scrolling
        engine.togglePlayback(at: t1)            // pause
        XCTAssertFalse(engine.isPlaying)
        XCTAssertGreaterThan(engine.currentOffset(at: t1), 0)

        // Resume — should NOT trigger another countdown.
        let t2 = t1.addingTimeInterval(1)
        engine.togglePlayback(at: t2)
        XCTAssertTrue(engine.isPlaying)
        XCTAssertNil(engine.countdownRemaining(at: t2),
                     "Countdown re-fired on resume — bug from before the Wave 2 review fix")
    }

    func testTogglePlaybackAfterPlainResetSkipsCountdown() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = true
        engine.countdownSeconds = 2

        let t0 = Date()
        engine.resetScroll(at: t0, armsCountdown: true)
        engine.togglePlayback(at: t0)
        let t1 = t0.addingTimeInterval(5)
        engine.togglePlayback(at: t1) // pause mid-script
        engine.resetScroll(at: t1)    // plain reset -> accumulatedOffset goes back to 0

        // Now play again -> countdown should not fire unless full rewind armed it.
        let t2 = t1.addingTimeInterval(1)
        engine.togglePlayback(at: t2)
        XCTAssertNil(engine.countdownRemaining(at: t2))
    }

    func testFullRewindWhilePlayingShowsCountdown() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = true
        engine.countdownSeconds = 2

        let t0 = Date()
        engine.togglePlayback(at: t0)
        let t1 = t0.addingTimeInterval(1)
        engine.resetScroll(at: t1, armsCountdown: true)

        XCTAssertTrue(engine.isPlaying)
        XCTAssertEqual(engine.countdownRemaining(at: t1), 2)
    }

    func testScrollClearsArmedCountdown() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = true
        engine.countdownSeconds = 2

        let t0 = Date()
        engine.resetScroll(at: t0, armsCountdown: true)
        engine.setOffset(24, at: t0)
        engine.togglePlayback(at: t0)

        XCTAssertNil(engine.countdownRemaining(at: t0))
    }

    func testResetScrollUsesConfiguredResetOffset() {
        let engine = PlaybackEngine()
        engine.configureResetOffset(72)

        engine.resetScroll()

        XCTAssertEqual(engine.currentOffset(at: Date()), 72, accuracy: 0.001)
    }

    func testConfigureResetOffsetKeepsIdleResetPositionAligned() {
        let engine = PlaybackEngine()
        engine.configureResetOffset(60)
        engine.resetScroll()

        engine.configureResetOffset(84)

        XCTAssertEqual(engine.currentOffset(at: Date()), 84, accuracy: 0.001)
    }

    func testSetOffsetClampsToConfiguredReadableRange() {
        let engine = PlaybackEngine()
        engine.configureResetOffset(20, maximumOffset: 80)

        engine.setOffset(5)
        XCTAssertEqual(engine.currentOffset(at: Date()), 20, accuracy: 0.001)

        engine.setOffset(120)
        XCTAssertEqual(engine.currentOffset(at: Date()), 80, accuracy: 0.001)
    }

    func testPlayingOffsetClampsAtConfiguredMaximum() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = false
        engine.speed = 100
        engine.configureResetOffset(0, maximumOffset: 50)

        let t0 = Date()
        engine.togglePlayback(at: t0)

        XCTAssertEqual(engine.currentOffset(at: t0.addingTimeInterval(2)), 50, accuracy: 0.001)
    }

    func testRestartPlaybackReturnsToResetOffsetAndContinuesPlaying() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = false
        engine.speed = 100
        engine.configureResetOffset(10, maximumOffset: 60)

        let t0 = Date()
        engine.togglePlayback(at: t0)
        let t1 = t0.addingTimeInterval(1)

        XCTAssertTrue(engine.hasReachedEnd(at: t1))

        engine.restartPlayback(at: t1)

        XCTAssertTrue(engine.isPlaying)
        XCTAssertEqual(engine.currentOffset(at: t1), 10, accuracy: 0.001)
        XCTAssertEqual(engine.currentOffset(at: t1.addingTimeInterval(0.25)), 35, accuracy: 0.5)
    }

    func testProgressFractionMapsToReadableRange() {
        let engine = PlaybackEngine()
        engine.configureResetOffset(20, maximumOffset: 120)

        XCTAssertEqual(engine.offset(forProgress: 0), 20, accuracy: 0.001)
        XCTAssertEqual(engine.offset(forProgress: 0.5), 70, accuracy: 0.001)
        XCTAssertEqual(engine.offset(forProgress: 1), 120, accuracy: 0.001)

        engine.setProgress(0.25)
        XCTAssertEqual(engine.currentOffset(at: Date()), 45, accuracy: 0.001)
    }

    func testCheckpointStoresAndJumpsWithinReadableRange() {
        let engine = PlaybackEngine()
        engine.configureResetOffset(10, maximumOffset: 80)

        engine.setCheckpoint(120)
        XCTAssertEqual(engine.checkpointOffset ?? -1, 80, accuracy: 0.001)

        engine.setOffset(20)
        engine.jumpToCheckpoint()

        XCTAssertEqual(engine.currentOffset(at: Date()), 80, accuracy: 0.001)
    }

    func testLoopRangeWrapsPlaybackBeforeEndDetection() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = false
        engine.speed = 20
        engine.configureResetOffset(0, maximumOffset: 200)
        engine.setLoopStart(40)
        engine.setLoopEnd(80)

        let t0 = Date()
        engine.setOffset(70, at: t0)
        engine.togglePlayback(at: t0)

        XCTAssertTrue(engine.hasLoopRange)
        XCTAssertEqual(engine.currentOffset(at: t0.addingTimeInterval(1)), 50, accuracy: 0.5)
        XCTAssertFalse(engine.hasReachedEnd(at: t0.addingTimeInterval(20)))
    }

    // MARK: - Offset math

    func testCurrentOffsetWhilePlaying() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = false
        engine.speed = 100 // pt/s

        let t0 = Date()
        engine.togglePlayback(at: t0)

        let t1 = t0.addingTimeInterval(2.0)
        // 2 seconds × 100 pt/s = 200pt scrolled.
        XCTAssertEqual(engine.currentOffset(at: t1), 200, accuracy: 0.5)
    }

    func testCurrentOffsetIsAccumulatedWhilePaused() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = false
        engine.speed = 100

        let t0 = Date()
        engine.togglePlayback(at: t0)
        let t1 = t0.addingTimeInterval(1.5)
        engine.togglePlayback(at: t1) // pause at ~150pt

        let frozen = engine.currentOffset(at: t1)
        // After pausing, time advancing should NOT change the offset.
        let later = engine.currentOffset(at: t1.addingTimeInterval(10))
        XCTAssertEqual(frozen, later, accuracy: 0.001)
    }

    func testCurrentOffsetDuringCountdownStaysZero() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = true
        engine.countdownSeconds = 3
        engine.speed = 100

        let t0 = Date()
        engine.resetScroll(at: t0, armsCountdown: true)
        engine.togglePlayback(at: t0)
        // During the 3s lead-in, offset should be 0.
        XCTAssertEqual(engine.currentOffset(at: t0.addingTimeInterval(1.0)), 0, accuracy: 0.001)
        XCTAssertEqual(engine.currentOffset(at: t0.addingTimeInterval(2.5)), 0, accuracy: 0.001)
    }

    func testSetSpeedFreezesAndContinuesSmoothly() {
        let engine = PlaybackEngine()
        engine.countdownEnabled = false
        engine.speed = 100

        let t0 = Date()
        engine.togglePlayback(at: t0)
        let t1 = t0.addingTimeInterval(1.0) // 100pt scrolled
        let pre = engine.currentOffset(at: t1)
        engine.setSpeed(50, at: t1)         // change speed at t1

        // Immediately after speed change, offset is unchanged.
        XCTAssertEqual(engine.currentOffset(at: t1), pre, accuracy: 0.5)

        // 1s later at 50pt/s, offset should be pre + 50.
        let t2 = t1.addingTimeInterval(1.0)
        XCTAssertEqual(engine.currentOffset(at: t2), pre + 50, accuracy: 0.5)
    }

    func testNudgeClampsAtZero() {
        let engine = PlaybackEngine()
        engine.nudge(by: -1000)
        XCTAssertEqual(engine.currentOffset(at: Date()), 0, accuracy: 0.001)
    }

    func testSpeedPersistsAcrossInstances() {
        let engine = PlaybackEngine()
        engine.speed = 137

        // Allow the Combine sink to flush.
        RunLoop.current.run(until: Date().addingTimeInterval(0.05))

        let reborn = PlaybackEngine()
        XCTAssertEqual(reborn.speed, 137, accuracy: 0.001)
    }
}
