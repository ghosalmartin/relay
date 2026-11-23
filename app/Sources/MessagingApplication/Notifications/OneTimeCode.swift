import Foundation

/// Finds a sign-in code in a message, so its alert can offer to copy it.
public enum OneTimeCode {
    /// Only messages that talk about a code count, so order numbers and prices in other texts aren't offered.
    private static let mentionsACode = try! NSRegularExpression(
        pattern: #"\b(code|otp|passcode|pin|verification|verify|one[- ]?time|password|2fa|authenticat\w*|log ?in|sign[- ]?in)\b"#,
        options: [.caseInsensitive]
    )

    /// 4 to 8 digits, or 6 split 3 + 3 by a space or hyphen. Not part of a longer number, an amount, a time,
    /// a date or a phone number written in groups. A letter prefix like "G-" is allowed.
    private static let candidate = try! NSRegularExpression(
        pattern: #"(?<![\d+£$€.,:/])(?<!\d[ -])(\d{3}[ -]\d{3}|\d{4,8})(?![\d.,:/%]|[ -]\d)"#
    )

    /// The code's digits, or nil when the message doesn't look like it carries one.
    /// A six-digit candidate wins, as that's what nearly every service sends.
    public static func find(in text: String) -> String? {
        let range = NSRange(text.startIndex..., in: text)
        guard mentionsACode.firstMatch(in: text, range: range) != nil else { return nil }
        let codes = candidate.matches(in: text, range: range)
            .compactMap { Range($0.range(at: 1), in: text) }
            .map { text[$0].filter(\.isNumber) }
        return codes.first { $0.count == 6 } ?? codes.first
    }
}
