import CoreAudio
import Foundation

/// How long sound takes to get from the player to your ears on the current output. A few hundredths of a second on the
/// built-in speakers, but often 0.15 s or more on Bluetooth headphones, where words would otherwise light up before they are heard.
enum OutputLatency {
    private static func number<T>(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope, _ start: T) -> T? {
        var address = AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
        var value = start
        var size = UInt32(MemoryLayout<T>.size)
        let status = withUnsafeMutablePointer(to: &value) { AudioObjectGetPropertyData(object, &address, 0, nil, &size, $0) }
        return status == noErr ? value : nil
    }

    private static func firstStream(of device: AudioObjectID) -> AudioObjectID? {
        var address = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyStreams, mScope: kAudioObjectPropertyScopeOutput, mElement: kAudioObjectPropertyElementMain)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(device, &address, 0, nil, &size) == noErr else { return nil }
        let count = Int(size) / MemoryLayout<AudioObjectID>.size
        guard count > 0 else { return nil }
        var streams = [AudioObjectID](repeating: 0, count: count)
        guard AudioObjectGetPropertyData(device, &address, 0, nil, &size, &streams) == noErr else { return nil }
        return streams.first
    }

    static func current() -> Double {
        guard let device: AudioObjectID = number(AudioObjectID(kAudioObjectSystemObject), kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal, AudioObjectID(0)),
              device != 0,
              let rate: Double = number(device, kAudioDevicePropertyNominalSampleRate, kAudioObjectPropertyScopeGlobal, Double(0)), rate > 0 else { return 0 }
        let output = kAudioObjectPropertyScopeOutput
        var frames: UInt32 = 0
        frames += number(device, kAudioDevicePropertyLatency, output, UInt32(0)) ?? 0
        frames += number(device, kAudioDevicePropertySafetyOffset, output, UInt32(0)) ?? 0
        frames += number(device, kAudioDevicePropertyBufferFrameSize, kAudioObjectPropertyScopeGlobal, UInt32(0)) ?? 0
        if let stream = firstStream(of: device) {
            frames += number(stream, kAudioStreamPropertyLatency, kAudioObjectPropertyScopeGlobal, UInt32(0)) ?? 0
        }
        return min(0.6, Double(frames) / rate)
    }
}
