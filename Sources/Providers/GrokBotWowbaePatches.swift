// Grok Bot 1.15+: weekly usage лежит в `.kblob` (ключ в первой строке), не в base32 `.blob`.
// Маркер: wowbae/codenotch:grokbot-kblob-weekly:v1

import Foundation

enum GrokBotWowbaePatches {
    static let kblobWeeklyMarker = "wowbae/codenotch:grokbot-kblob-weekly:v1"

  /// Разбор имени weekly-кэша для `.blob` (base32) и `.kblob` (plain key в line 1).
  static func weeklyCacheEntry(
    url: URL,
    accountPrefix: String,
    weeklySuffix: String,
    decodeBlobName: (String) -> String?
  ) -> (slot: String, url: URL)? {
    guard kblobWeeklyMarker.hasPrefix("wowbae/codenotch:grokbot-kblob-weekly") else { return nil }
    let name = url.lastPathComponent
    let key: String?
    if name.hasSuffix(".blob") {
      key = decodeBlobName(name)
    } else if name.hasSuffix(".kblob") {
      key = sliceKey(fromKblobAt: url)
    } else {
      return nil
    }
    guard let key,
          key.hasSuffix(weeklySuffix),
          key.hasPrefix(accountPrefix)
    else { return nil }
    let slot = String(key.dropFirst(accountPrefix.count).dropLast(weeklySuffix.count))
    return (slot.removingPercentEncoding ?? slot, url)
  }

  /// JSON-тело кэша: `.blob` — весь файл; `.kblob` — вторая строка после ключа.
  static func cachePayload(at url: URL) -> Data? {
    let name = url.lastPathComponent
    guard let raw = try? Data(contentsOf: url) else { return nil }
    guard name.hasSuffix(".kblob") else { return raw }
    guard let text = String(data: raw, encoding: .utf8) else { return nil }
    let lines = text.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: false)
    guard lines.count >= 2 else { return nil }
    return Data(lines[1].utf8)
  }

  private static func sliceKey(fromKblobAt url: URL) -> String? {
    guard let raw = try? Data(contentsOf: url),
          let first = String(data: raw, encoding: .utf8)?
        .split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: false)
        .first
    else { return nil }
    var trimmed = String(first).trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("\""), trimmed.hasSuffix("\""), trimmed.count >= 2 {
      trimmed = String(trimmed.dropFirst().dropLast())
    }
    return trimmed.isEmpty ? nil : trimmed
  }
}