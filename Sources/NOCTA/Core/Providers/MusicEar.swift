import CoreAudio
import Foundation

/// Listens to the music player's sound (only the player's, never the microphone or other apps) so the light and waves move on the
/// real beat. Needs macOS 14.2 and a one-time permission from macOS. Nothing is recorded: each 10 ms of sound becomes six
/// numbers, and the sound itself is dropped.
final class MusicEar: @unchecked Sendable {
    private let work = DispatchQueue(label: "nocta.ear", qos: .userInitiated)
    private let sound = DispatchQueue(label: "nocta.ear.sound", qos: .userInteractive)   // apart from `work`, so stopping never waits on itself
    private let lock = NSLock()
    private var steps = [BeatDetector.Step](repeating: BeatDetector.Step(), count: 256)   // the last 2.5 seconds
    private var next = 0
    private var lastHeard = 0.0

    // Only touched on `sound`.
    private var detector: BeatDetector?
    private var rate = 48_000.0
    // Only touched on `work`.
    private var tap = AudioObjectID(0)
    private var device = AudioObjectID(0)
    private var callback: AudioDeviceIOProcID?
    private var setup = ""
    private var retryAfter = 0.0

    // MARK: What was heard

    /// True while there is music coming through.
    var isHearing: Bool {
        lock.lock(); defer { lock.unlock() }
        return Date.timeIntervalSinceReferenceDate - lastHeard < 1.2
    }

    func step(atWall wall: Double) -> BeatDetector.Step? {
        lock.lock(); defer { lock.unlock() }
        guard Date.timeIntervalSinceReferenceDate - lastHeard < 1.2 else { return nil }
        for back in 1...steps.count {
            let step = steps[(next - back + steps.count) % steps.count]
            guard step.time > 0 else { return nil }
            guard step.time <= wall else { continue }
            var result = step
            result.pulse *= exp(-max(0, wall - step.time) * 5.6)     // fills the gap between steps, so it stays smooth
            return result
        }
        return nil
    }

    // MARK: Starting and stopping

    /// Call every couple of seconds. `player` is the bundle identifier to listen to, or nil to stop.
    func follow(_ player: String?) {
        work.async { [self] in
            guard #available(macOS 14.2, *) else { return }
            guard let player else { stop(); return }
            let processes = Self.processes(of: player)
            guard let output = Self.outputUID(), !processes.isEmpty else { stop(); return }
            let wanted = "\(output)|\(processes.sorted())"
            guard wanted != setup else { return }
            let now = Date.timeIntervalSinceReferenceDate
            guard now > retryAfter else { return }
            stop()
            if start(processes, output: output) { setup = wanted } else { stop(); retryAfter = now + 30 }
        }
    }

    @available(macOS 14.2, *)
    private func start(_ processes: [AudioObjectID], output: String) -> Bool {
        let description = CATapDescription(stereoMixdownOfProcesses: processes)
        description.uuid = UUID()
        description.name = "NOCTA beat"
        description.isPrivate = true
        description.muteBehavior = .unmuted
        guard AudioHardwareCreateProcessTap(description, &tap) == noErr else { return false }

        let settings: [String: Any] = [
            kAudioAggregateDeviceNameKey: "NOCTA beat",
            kAudioAggregateDeviceUIDKey: "com.devasye.nocta.beat." + UUID().uuidString,
            kAudioAggregateDeviceMainSubDeviceKey: output,
            kAudioAggregateDeviceIsPrivateKey: true,
            kAudioAggregateDeviceIsStackedKey: false,
            kAudioAggregateDeviceTapAutoStartKey: true,
            kAudioAggregateDeviceSubDeviceListKey: [[kAudioSubDeviceUIDKey: output]],
            kAudioAggregateDeviceTapListKey: [[kAudioSubTapDriftCompensationKey: true, kAudioSubTapUIDKey: description.uuid.uuidString]]
        ]
        guard AudioHardwareCreateAggregateDevice(settings as CFDictionary, &device) == noErr else { return false }

        let found: Double = Self.read(device, kAudioDevicePropertyNominalSampleRate, 48_000.0) ?? 48_000
        let speed = found > 8_000 ? found : 48_000
        sound.sync {
            rate = speed
            detector = BeatDetector(rate: speed)
        }
        let made = AudioDeviceCreateIOProcIDWithBlock(&callback, device, sound) { [weak self] _, input, _, _, _ in
            self?.hear(input)
        }
        guard made == noErr, let callback else { return false }
        return AudioDeviceStart(device, callback) == noErr
    }

    private func stop() {
        if let callback, device != 0 {
            AudioDeviceStop(device, callback)
            AudioDeviceDestroyIOProcID(device, callback)
        }
        callback = nil
        if device != 0 { AudioHardwareDestroyAggregateDevice(device) }
        device = 0
        if #available(macOS 14.2, *), tap != 0 { AudioHardwareDestroyProcessTap(tap) }
        tap = 0
        setup = ""
        sound.sync { detector = nil }
    }

    private func hear(_ input: UnsafePointer<AudioBufferList>) {
        let buffers = UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: input))
        // A headset's own input would come first; the player's sound is always the last stream.
        guard let buffer = buffers.last, let data = buffer.mData else { return }
        let channels = max(1, Int(buffer.mNumberChannels))
        let samples = data.assumingMemoryBound(to: Float.self)
        let frames = Int(buffer.mDataByteSize) / MemoryLayout<Float>.size / channels
        let end = Date.timeIntervalSinceReferenceDate
        var fresh: [BeatDetector.Step] = []
        for frame in 0..<frames {
            var mixed: Float = 0
            for channel in 0..<channels { mixed += samples[frame * channels + channel] }
            if var step = detector?.hear(Double(mixed) / Double(channels)) {
                step.time = end - Double(frames - frame) / rate
                fresh.append(step)
            }
        }
        guard !fresh.isEmpty else { return }
        lock.lock()
        for step in fresh {
            steps[next] = step
            next = (next + 1) % steps.count
            if step.heard { lastHeard = end }
        }
        lock.unlock()
    }

    // MARK: Asking Core Audio

    private static func address(_ selector: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
    }

    private static func read<T>(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector, _ start: T) -> T? {
        var place = address(selector)
        var value = start
        var size = UInt32(MemoryLayout<T>.size)
        let status = withUnsafeMutablePointer(to: &value) { AudioObjectGetPropertyData(object, &place, 0, nil, &size, $0) }
        return status == noErr ? value : nil
    }

    private static func text(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector) -> String? {
        var place = address(selector)
        var value: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        guard AudioObjectGetPropertyData(object, &place, 0, nil, &size, &value) == noErr else { return nil }
        return value?.takeRetainedValue() as String?
    }

    private static func outputUID() -> String? {
        guard let output: AudioObjectID = read(AudioObjectID(kAudioObjectSystemObject), kAudioHardwarePropertyDefaultOutputDevice, AudioObjectID(0)), output != 0 else { return nil }
        return text(output, kAudioDevicePropertyDeviceUID)
    }

    /// The player and its helpers, as Core Audio knows them.
    @available(macOS 14.2, *)
    private static func processes(of player: String) -> [AudioObjectID] {
        let system = AudioObjectID(kAudioObjectSystemObject)
        var place = address(kAudioHardwarePropertyProcessObjectList)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &place, 0, nil, &size) == noErr, size > 0 else { return [] }
        var list = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &place, 0, nil, &size, &list) == noErr else { return [] }
        return list.filter { text($0, kAudioProcessPropertyBundleID)?.lowercased().hasPrefix(player.lowercased()) == true }
    }
}
