import CryptoKit
import Foundation
#if canImport(FoundationModels) && arch(arm64)
import FoundationModels
#endif

/// Reads the lyrics with Apple's on-device language model (macOS 26 and later with Apple Intelligence on), so the meaning
/// comes from the whole song rather than from single words. Nothing leaves the Mac. Where the model isn't available,
/// `LyricMoodAnalyzer`'s word lists stand in.
enum LyricReader {
    struct Reading: Codable {
        let emotion: String
        let energy: Double
        let keyWord: String
        /// Word -> motion
        let acts: [String: String]
        /// Where the line takes place, if it suggests a place
        let scene: String?
    }

    private static let batchSize = 10

    static var isAvailable: Bool {
        #if canImport(FoundationModels) && arch(arm64)
        if #available(macOS 26.0, *) { return SystemLanguageModel.default.isAvailable }
        #endif
        return false
    }

    /// Reads each different line once and hands back what it has after every batch, keyed by the line's text.
    static func read(title: String, artist: String, lines: [String], onUpdate: @escaping @MainActor ([String: Reading]) -> Void) async {
        let url = cacheURL(title: title, artist: artist, lines: lines)
        var found: [String: Reading] = [:]
        if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode([String: Reading].self, from: data) {
            await onUpdate(saved)
            return
        }
        guard isAvailable else { return }
        var seen = Set<String>()
        let unique = lines.filter { !$0.isEmpty && seen.insert($0).inserted }
        var complete = true
        var start = 0
        while start < unique.count {
            if Task.isCancelled { return }
            let batch = Array(unique[start..<min(start + batchSize, unique.count)])
            if let readings = await ask(title: title, artist: artist, batch: batch), !readings.isEmpty {
                found.merge(readings) { _, new in new }
                await onUpdate(found)
            } else {
                complete = false
            }
            start += batchSize
        }
        if complete, !found.isEmpty, let data = try? JSONEncoder().encode(found) {
            try? data.write(to: url, options: .atomic)
        }
    }

    private static func ask(title: String, artist: String, batch: [String]) async -> [String: Reading]? {
        #if canImport(FoundationModels) && arch(arm64)
        if #available(macOS 26.0, *) {
            let feelings = Emotion.allCases.map(\.rawValue).joined(separator: ", ")
            let acts = WordAct.allCases.map(\.rawValue).joined(separator: ", ")
            let scenes = LyricTheme.allCases.map(\.rawValue).joined(separator: ", ")
            let instructions = """
            You direct animated lyrics. For each numbered line, decide what the singer really feels, using the lines around it. \
            Notice negation, irony and metaphor: "I'm fine without you" is sadness, not joy.
            Answer with one row per line and nothing else, in this form:
            number|feeling|energy|word|motions|scene
            feeling: one of \(feelings)
            energy: 1 (whispered) to 10 (screamed)
            word: the one word in that line that carries the meaning, copied exactly
            motions: every word in the line that can be acted out, written word=motion and separated by commas, or none. \
            Each motion is one of \(acts). For example: broken=shatter, downhill=down, cold=shiver
            scene: the background that best shows the line, one of \(scenes), or none
            """
            let numbered = batch.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")
            do {
                let model = SystemLanguageModel(guardrails: .permissiveContentTransformations)
                let session = LanguageModelSession(model: model, instructions: instructions)
                let response = try await session.respond(to: "Song: \(title) by \(artist)\n\(numbered)", options: GenerationOptions(temperature: 0.2))
                return parse(response.content, batch: batch)
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }

    static func parse(_ answer: String, batch: [String]) -> [String: Reading] {
        var result: [String: Reading] = [:]
        for row in answer.components(separatedBy: .newlines) {
            let parts = row.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count >= 4,
                  let number = Int(parts[0].filter(\.isNumber)), batch.indices.contains(number - 1),
                  Emotion(rawValue: parts[1].lowercased()) != nil else { continue }
            var acts: [String: String] = [:]
            if parts.count > 4 {
                for pair in parts[4].components(separatedBy: ",") {
                    let sides = pair.components(separatedBy: "=").map { $0.trimmingCharacters(in: .whitespaces) }
                    let motion = sides.count == 2 ? sides[1].lowercased() : ""
                    if WordAct(rawValue: motion) != nil { acts[LyricMoodAnalyzer.clean(sides[0])] = motion }
                }
            }
            let energy = Double(parts[2].filter { $0.isNumber || $0 == "." }) ?? 5
            result[batch[number - 1]] = Reading(emotion: parts[1].lowercased(), energy: min(1, max(0, energy / 10)),
                                                keyWord: parts[3], acts: acts,
                                                scene: parts.count > 5 ? parts[5].lowercased() : nil)
        }
        return result
    }

    private static func cacheURL(title: String, artist: String, lines: [String]) -> URL {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NOCTA/Readings", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let key = "r2|\(title)|\(artist)|" + lines.joined(separator: "\n")
        let name = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        return folder.appendingPathComponent(name + ".json")
    }
}
