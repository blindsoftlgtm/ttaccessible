import Combine
import CoreAudio
import CoreMotion
import SwiftUI

// The mixer reads a timestamped snapshot on its producer queue, never in AUHAL.
nonisolated final class HeadPose: @unchecked Sendable {
    private let lock = NSLock()
    private var sample: (angle: Double, time: Double)?

    func publish(_ angle: Double?, at time: Double = ProcessInfo.processInfo.systemUptime) {
        lock.lock()
        sample = angle.map { ($0, time) }
        lock.unlock()
    }

    func yaw(at time: Double = ProcessInfo.processInfo.systemUptime) -> Double? {
        lock.lock()
        defer { lock.unlock() }
        guard let sample, time - sample.time < 0.4 else { return nil }
        return sample.angle
    }

    static func supportsRoute(_ device: AudioDeviceID) -> Bool {
        var address = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyTransportType,
            mScope: kAudioObjectPropertyScopeGlobal, mElement: 0)
        var transport: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(device, &address, 0, nil, &size, &transport) == noErr else { return false }
        return transport == kAudioDeviceTransportTypeBluetooth || transport == kAudioDeviceTransportTypeBluetoothLE
    }
}

@available(macOS 14, *)
@MainActor final class HeadTracking: ObservableObject {
    static let shared = HeadTracking()
    private let manager = CMHeadphoneMotionManager()
    private var outputs: [UUID: HeadPose] = [:]
    private var timer: Timer?
    private var centre: Double?
    private var lastTimestamp: Double?
    private var lastUpdate = 0.0
    @Published private(set) var status = "idle"
    @Published var enabled = UserDefaults.standard.bool(forKey: "voiceHeadTracking") {
        didSet {
            UserDefaults.standard.set(enabled, forKey: "voiceHeadTracking")
            refresh()
        }
    }

    func route(_ id: UUID, pose: HeadPose?) {
        outputs[id]?.publish(nil)
        outputs[id] = pose
        refresh()
    }

    func recentre() { centre = nil }

    private func refresh() {
        timer?.invalidate()
        timer = nil
        if manager.isDeviceMotionActive { manager.stopDeviceMotionUpdates() }
        outputs.values.forEach { $0.publish(nil) }
        centre = nil
        lastTimestamp = nil
        status = "idle"
        guard enabled, !outputs.isEmpty else { return }
        poll()
    }

    private func poll() {
        var next = "waiting"
        let auth = CMHeadphoneMotionManager.authorizationStatus()
        if auth == .denied || auth == .restricted {
            next = "denied"
        } else if manager.isDeviceMotionAvailable {
            if !manager.isDeviceMotionActive { manager.startDeviceMotionUpdates() }
            let now = ProcessInfo.processInfo.systemUptime
            if let motion = manager.deviceMotion, motion.attitude.yaw.isFinite {
                if motion.timestamp != lastTimestamp {
                    let yaw = motion.attitude.yaw
                    if centre == nil { centre = yaw }
                    outputs.values.forEach { $0.publish(yaw - (centre ?? yaw), at: now) }
                    lastTimestamp = motion.timestamp
                    lastUpdate = now
                }
                if now - lastUpdate < 0.4 { next = "active" }
            }
        }
        if next != "active" {
            outputs.values.forEach { $0.publish(nil) }
            centre = nil
            if !manager.isDeviceMotionAvailable && manager.isDeviceMotionActive {
                manager.stopDeviceMotionUpdates()
            }
        }
        if status != next { status = next }
        let interval = next == "active" ? 1.0 / 60 : 0.5
        if timer?.timeInterval != interval {
            timer?.invalidate()
            let clock = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.poll() }
            }
            timer = clock
            RunLoop.main.add(clock, forMode: .common)
        }
    }
}

@available(macOS 14, *)
struct HeadTrackingControls: View {
    @ObservedObject private var tracking = HeadTracking.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(L10n.text("preferences.audio.tracking"), isOn: $tracking.enabled)
            if tracking.enabled {
                Text(L10n.text("preferences.audio.tracking." + tracking.status))
                    .font(.caption).fixedSize(horizontal: false, vertical: true)
                Button(L10n.text("preferences.audio.tracking.centre")) { tracking.recentre() }
                    .disabled(tracking.status != "active")
            }
        }
    }
}

// Horizontal binaural cues: delay and attenuate the far ear. Core Motion yaw
// increases when turning left, so a stationary voice moves to the right.
nonisolated struct VoicePosition {
    private var history: [Float]
    private var cursor = 0
    private var previous: Float?
    private let maxDelay: Float
    private let smoothing: Float

    init(rate: Double) {
        maxDelay = Float(rate * 0.00063)
        history = Array(repeating: 0, count: Int(maxDelay) + 3)
        smoothing = Float(1 - exp(-1 / (rate * 0.008)))
    }

    static func lateral(seat: Double, pan: Float, yaw: Double) -> Float {
        let angle = abs(pan) > 0.0001 ? Double(pan) * .pi / 2 : seat
        return Float(sin(angle + yaw))
    }

    mutating func render(_ input: Float, side: Float) -> (Float, Float) {
        let old = previous ?? side
        let x = old + smoothing * (side - old)
        previous = x
        history[cursor] = input
        let delay = abs(x) * maxDelay
        let whole = Int(delay)
        let fraction = delay - Float(whole)
        let i = (cursor + history.count - whole) % history.count
        let j = (i + history.count - 1) % history.count
        let far = (history[i] + fraction * (history[j] - history[i])) * (1 - 0.6 * abs(x))
        cursor = (cursor + 1) % history.count
        return x > 0 ? (far, input) : (input, far)
    }
}
