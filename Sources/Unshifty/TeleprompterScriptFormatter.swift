import Foundation

enum TeleprompterScriptFormatter {
    static let universalPrompt = """
    Convert the provided script into a teleprompter-ready reading copy.

    Goal:
    Keep only the words the speaker should read aloud, arranged for calm on-camera delivery.

    Rules:
    - Preserve the speaker's meaning, order, voice, and phrasing.
    - Remove production notes, stage directions, camera directions, edit notes, metadata, labels, timestamps, and section headers.
    - Remove Markdown formatting markers while keeping the readable words.
    - Remove speaker labels unless the label is part of the spoken sentence.
    - Keep pronunciation hints and intentional pause cues when they are clearly meant for delivery.
    - Use one sentence or natural spoken phrase per line.
    - Keep one blank line between larger beats.
    - Use a line containing only * * * for a deliberate off-prompter break or scene reset.
    - Do not add a title, summary, footer, word count, runtime estimate, or commentary.
    - Return only the cleaned teleprompter script.

    Quality check:
    The output should be readable from a teleprompter without interpreting Markdown, brackets, labels, file metadata, or production shorthand.
    """

    static func prompt(for script: String) -> String {
        """
        \(universalPrompt)

        SCRIPT TO CLEAN:
        <<<UNSHIFTY_SCRIPT>>>
        \(script.trimmingCharacters(in: .whitespacesAndNewlines))
        <<<END_UNSHIFTY_SCRIPT>>>
        """
    }

    static func cleanForReading(_ source: String) -> String {
        var output: [String] = []
        let normalized = source.replacingOccurrences(of: "\r\n", with: "\n")

        for rawLine in normalized.split(separator: "\n", omittingEmptySubsequences: false) {
            var line = String(rawLine).trimmingCharacters(in: .whitespaces)

            if line.isEmpty {
                appendBlank(to: &output)
                continue
            }

            if isSceneBreak(line) {
                appendSceneBreak(to: &output)
                continue
            }

            line = stripBlockquote(from: line)

            if shouldDropLine(line) {
                appendBlank(to: &output)
                continue
            }

            line = stripProductionLabel(from: line)
            line = stripMarkdownLinkSyntax(from: line)
            line = stripBracketedDirections(from: line)
            line = stripListMarker(from: line)
            line = stripInlineMarkdownMarkers(from: line)
            line = normalizedSpacing(line)

            if line.isEmpty || shouldDropLine(line) {
                appendBlank(to: &output)
            } else {
                output.append(line)
            }
        }

        return trimBlankEdges(output).joined(separator: "\n")
    }

    private static func appendBlank(to output: inout [String]) {
        guard output.last?.isEmpty == false else { return }
        output.append("")
    }

    private static func appendSceneBreak(to output: inout [String]) {
        appendBlank(to: &output)
        output.append("* * *")
        output.append("")
    }

    private static func trimBlankEdges(_ lines: [String]) -> [String] {
        var trimmed = lines
        while trimmed.first?.isEmpty == true {
            trimmed.removeFirst()
        }
        while trimmed.last?.isEmpty == true {
            trimmed.removeLast()
        }
        return trimmed
    }

    private static func isSceneBreak(_ line: String) -> Bool {
        line == "* * *" || line == "---" || line == "***" || line == "___"
    }

    private static func stripBlockquote(from line: String) -> String {
        var trimmed = line.trimmingCharacters(in: .whitespaces)
        while trimmed.hasPrefix(">") {
            trimmed = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)
        }
        return trimmed
    }

    private static func shouldDropLine(_ line: String) -> Bool {
        let trimmed = stripInlineMarkdownMarkers(from: line).trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return true }

        if trimmed.hasPrefix("#") {
            return true
        }

        if isWholeLineBracketedDirection(trimmed) {
            return true
        }

        if isLabelOnly(trimmed) {
            return true
        }

        if isMetadataLine(trimmed) {
            return true
        }

        if isAllCapsProductionNote(trimmed) {
            return true
        }

        return false
    }

    private static func isWholeLineBracketedDirection(_ line: String) -> Bool {
        guard line.hasPrefix("["), line.hasSuffix("]") else { return false }
        return !isPauseCue(line)
    }

    private static func isPauseCue(_ line: String) -> Bool {
        let lower = line.lowercased()
        return lower.hasPrefix("[pause:") && lower.hasSuffix("]")
    }

    private static func isLabelOnly(_ line: String) -> Bool {
        let cleaned = line
            .replacingOccurrences(of: ":", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        return productionLabels.contains(cleaned)
    }

    private static func isMetadataLine(_ line: String) -> Bool {
        let stripped = stripInlineMarkdownMarkers(from: line).lowercased()
        let keys = [
            "title:",
            "working title:",
            "length target:",
            "runtime:",
            "duration:",
            "voice:",
            "tone:",
            "format:",
            "audience:",
            "status:",
            "draft:"
        ]
        return keys.contains { stripped.hasPrefix($0) }
    }

    private static func isAllCapsProductionNote(_ line: String) -> Bool {
        let letters = line.filter(\.isLetter)
        guard !letters.isEmpty, line.count <= 80 else { return false }
        let uppercaseLetters = letters.filter(\.isUppercase)
        guard uppercaseLetters.count == letters.count else { return false }
        return line.split(whereSeparator: \.isWhitespace).count <= 8
    }

    private static func stripProductionLabel(from line: String) -> String {
        var trimmed = stripInlineMarkdownMarkers(from: line).trimmingCharacters(in: .whitespaces)

        for label in productionLabels {
            if trimmed.uppercased() == label {
                return ""
            }

            let colonPrefix = "\(label):"
            if trimmed.uppercased().hasPrefix(colonPrefix) {
                trimmed = String(trimmed.dropFirst(colonPrefix.count)).trimmingCharacters(in: .whitespaces)
                break
            }
        }

        return trimmed
    }

    private static func stripMarkdownLinkSyntax(from line: String) -> String {
        var result = line
        let pattern = #"\[([^\]]+)\]\([^)]+\)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return result
        }
        let range = NSRange(result.startIndex..<result.endIndex, in: result)
        let matches = regex.matches(in: result, range: range).reversed()

        for match in matches {
            guard
                let fullRange = Range(match.range(at: 0), in: result),
                let labelRange = Range(match.range(at: 1), in: result)
            else { continue }
            result.replaceSubrange(fullRange, with: result[labelRange])
        }

        return result
    }

    private static func stripBracketedDirections(from line: String) -> String {
        if isPauseCue(line.trimmingCharacters(in: .whitespaces)) {
            return line
        }

        var result = ""
        var bracketDepth = 0

        for character in line {
            if character == "[" {
                bracketDepth += 1
                continue
            }

            if character == "]" {
                bracketDepth = max(0, bracketDepth - 1)
                continue
            }

            if bracketDepth == 0 {
                result.append(character)
            }
        }

        return result
    }

    private static func stripListMarker(from line: String) -> String {
        let trimmed = line.trimmingCharacters(in: .whitespaces)

        for marker in ["- ", "* ", "+ "] where trimmed.hasPrefix(marker) {
            return String(trimmed.dropFirst(marker.count))
        }

        let digits = trimmed.prefix { $0.isNumber }
        if !digits.isEmpty {
            let rest = trimmed.dropFirst(digits.count)
            if rest.hasPrefix(". ") {
                return String(rest.dropFirst(2))
            }
        }

        return line
    }

    private static func stripInlineMarkdownMarkers(from line: String) -> String {
        line
            .replacingOccurrences(of: "**", with: "")
            .replacingOccurrences(of: "__", with: "")
            .replacingOccurrences(of: "`", with: "")
            .replacingOccurrences(of: "*", with: "")
            .replacingOccurrences(of: "_", with: "")
    }

    private static func normalizedSpacing(_ line: String) -> String {
        line
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let productionLabels: Set<String> = [
        "B-ROLL",
        "CAMERA",
        "CUT TO",
        "DELIVERY",
        "DIRECTION",
        "DIRECTIONS",
        "EDIT",
        "HOOK",
        "LOWER THIRD",
        "MUSIC",
        "NOTE",
        "NOTES",
        "ON SCREEN",
        "SCENE",
        "SFX",
        "SHOT",
        "TITLE CARD",
        "VISUAL",
        "VO"
    ]
}
