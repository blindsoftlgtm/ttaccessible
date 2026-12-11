import AVFoundation
import Foundation

/// Only macOS can grant microphone access. Never persist permission in a profile:
/// the user can revoke it while the app is running or between launches.
@MainActor
final class MicrophonePermission {
    static let shared = MicrophonePermission()
    private var waiting: [(Bool) -> Void] = []

    func check(completion: @escaping (Bool) -> Void) {
        check(status: AVCaptureDevice.authorizationStatus(for: .audio), request: { finish in
            AVCaptureDevice.requestAccess(for: .audio) { _ in
                DispatchQueue.main.async {
                    finish(AVCaptureDevice.authorizationStatus(for: .audio) == .authorized)
                }
            }
        }, completion: completion)
    }

    func check(status: AVAuthorizationStatus,
               request: (@escaping (Bool) -> Void) -> Void,
               completion: @escaping (Bool) -> Void) {
        switch status {
        case .authorized: completion(true)
        case .denied, .restricted: completion(false)
        case .notDetermined:
            waiting.append(completion)
            guard waiting.count == 1 else { return }
            request { [self] granted in
                let callbacks = waiting
                waiting.removeAll()
                callbacks.forEach { $0(granted) }
            }
        @unknown default: completion(false)
        }
    }
}
