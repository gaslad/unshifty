import Foundation
import NaturalLanguage

enum TeleprompterScriptFormatter {
    static let universalPrompt = """
    Convert the provided script into a teleprompter-ready reading copy.

    Goal:
    Keep only the words the speaker should read aloud, arranged for calm on-camera delivery.

    Rules:
    - Preserve the speaker's meaning, order, voice, and phrasing.
    - Remove production notes, stage directions, camera directions, edit notes, metadata, labels, timestamps, and section headers.
    - For transcript-style inputs, remove timestamp prefixes, source lines, and URLs, then merge adjacent transcript chunks back into natural spoken sentences before formatting.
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
        var paragraphBuffer: [String] = []

        let normalized = source.replacingOccurrences(of: "\r\n", with: "\n")
        let withoutFrontmatter = stripYAMLFrontmatter(normalized)
        let withoutCodeBlocks = stripFencedCodeBlocks(withoutFrontmatter)
        let lines = collapseTranscriptSpacerBlanks(in: withoutCodeBlocks)

        for rawLine in lines {
            var line = rawLine.trimmingCharacters(in: .whitespaces)

            if line.isEmpty {
                flushParagraphBuffer(&paragraphBuffer, into: &output)
                appendBlank(to: &output)
                continue
            }

            if isSceneBreak(line) {
                flushParagraphBuffer(&paragraphBuffer, into: &output)
                appendSceneBreak(to: &output)
                continue
            }

            line = stripBlockquote(from: line)
            line = stripTimestampPrefix(from: line)

            if shouldDropLine(line) {
                flushParagraphBuffer(&paragraphBuffer, into: &output)
                appendBlank(to: &output)
                continue
            }

            line = stripProductionLabel(from: line)
            line = stripMarkdownLinkSyntax(from: line)
            line = stripBracketedDirections(from: line)
            line = stripListMarker(from: line)
            line = stripInlineMarkdownMarkers(from: line)
            line = normalizedSpacing(line)

            if isPauseCue(line) {
                flushParagraphBuffer(&paragraphBuffer, into: &output)
                output.append(line)
                continue
            }

            if line.isEmpty || shouldDropLine(line) {
                flushParagraphBuffer(&paragraphBuffer, into: &output)
                appendBlank(to: &output)
            } else {
                paragraphBuffer.append(line)
            }
        }

        flushParagraphBuffer(&paragraphBuffer, into: &output)
        return trimBlankEdges(output).joined(separator: "\n")
    }

    private static func collapseTranscriptSpacerBlanks(in source: String) -> [String] {
        let rawLines = source.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var collapsed: [String] = []

        for (index, line) in rawLines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty,
               let previous = previousNonEmptyLine(before: index, in: rawLines),
               let next = nextNonEmptyLine(after: index, in: rawLines),
               hasTimestampPrefix(previous),
               hasTimestampPrefix(next) {
                continue
            }

            collapsed.append(line)
        }

        return collapsed
    }

    private static func previousNonEmptyLine(before index: Int, in lines: [String]) -> String? {
        guard index > 0 else { return nil }
        for candidate in lines[..<index].reversed() {
            let trimmed = candidate.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty {
                return trimmed
            }
        }
        return nil
    }

    private static func nextNonEmptyLine(after index: Int, in lines: [String]) -> String? {
        guard index + 1 < lines.count else { return nil }
        for candidate in lines[(index + 1)...] {
            let trimmed = candidate.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty {
                return trimmed
            }
        }
        return nil
    }

    private static func flushParagraphBuffer(_ buffer: inout [String], into output: inout [String]) {
        guard !buffer.isEmpty else { return }

        let paragraph = normalizedSpacing(buffer.joined(separator: " "))
        if !paragraph.isEmpty {
            let sentences = sentenceLines(from: paragraph)
            if sentences.isEmpty {
                output.append(paragraph)
            } else {
                output.append(contentsOf: sentences)
            }
        }

        buffer.removeAll(keepingCapacity: true)
    }

    private static func sentenceLines(from paragraph: String) -> [String] {
        let tokenizer = NLTokenizer(unit: .sentence)
        tokenizer.string = paragraph

        var sentences: [String] = []
        tokenizer.enumerateTokens(in: paragraph.startIndex..<paragraph.endIndex) { range, _ in
            let sentence = normalizedSpacing(String(paragraph[range]))
            if !sentence.isEmpty {
                sentences.append(sentence)
            }
            return true
        }

        return sentences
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
        let withoutTimestamp = stripTimestampPrefix(from: line)
        let trimmed = stripInlineMarkdownMarkers(from: withoutTimestamp).trimmingCharacters(in: .whitespaces)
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

        if isBareTimestamp(trimmed) {
            return true
        }

        if isAgentStatusBanner(trimmed) {
            return true
        }

        if isCommitLine(trimmed) {
            return true
        }

        if isFilePathOrFilenameOnly(trimmed) {
            return true
        }

        if isDiffStatsLine(trimmed) {
            return true
        }

        if isShellCommandLine(trimmed) {
            return true
        }

        if isUIChromeToken(trimmed) {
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
            "video:",
            "working title:",
            "length target:",
            "runtime:",
            "duration:",
            "voice:",
            "tone:",
            "format:",
            "audience:",
            "source:",
            "status:",
            "draft:",
            "date:",
            "author:",
            "tags:",
            "slug:",
            "category:",
            "description:",
            "name:",
            "summary:"
        ]

        if keys.contains(where: { stripped.hasPrefix($0) }) {
            return true
        }

        return stripped.hasPrefix("http://") || stripped.hasPrefix("https://")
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

    private static func hasTimestampPrefix(_ line: String) -> Bool {
        let pattern = #"^(?:\d{1,2}:)?\d{1,2}:\d{2}\b"#
        return line.range(of: pattern, options: .regularExpression) != nil
    }

    private static func stripTimestampPrefix(from line: String) -> String {
        let pattern = #"^(?:\d{1,2}:)?\d{1,2}:\d{2}\s+"#
        return line.replacingOccurrences(of: pattern, with: "", options: .regularExpression)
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

    private static func isBareTimestamp(_ line: String) -> Bool {
        let pattern = #"^(?:\d{1,2}:)?\d{1,2}:\d{2}$"#
        return line.range(of: pattern, options: .regularExpression) != nil
    }

    private static func isAgentStatusBanner(_ line: String) -> Bool {
        let lower = line.lowercased()

        if lower == "done" || lower == "done." {
            return true
        }

        if line.range(of: #"^(Worked|Working) for\b"#, options: .regularExpression) != nil {
            return true
        }

        let activityVerbs = ["Edited", "Created", "Read", "Listed", "Explored", "Ran", "Added", "Updated", "Modified", "Deleted", "Renamed", "Moved", "Copied"]
        for verb in activityVerbs {
            let pattern = "^\(verb)\\s+(\\d+\\s+)?(file|files|command|commands|directory|directories)\\b"
            if line.range(of: pattern, options: .regularExpression) != nil {
                return true
            }
        }

        if line.range(of: #"^Running\s+\S"#, options: .regularExpression) != nil {
            return true
        }

        if line.range(of: #"^Committed\s+\d+\s+(file|files)\b"#, options: .regularExpression) != nil {
            return true
        }

        return false
    }

    private static func isCommitLine(_ line: String) -> Bool {
        if line.range(of: #"^Committed:\s+[0-9a-f]{7,40}\b"#, options: .regularExpression) != nil {
            return true
        }

        if line.range(of: #"^[0-9a-f]{7,40}$"#, options: .regularExpression) != nil {
            return true
        }

        if line.range(of: #"^commit\s+[0-9a-f]{7,40}\b"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return true
        }

        return false
    }

    private static func isFilePathOrFilenameOnly(_ line: String) -> Bool {
        guard !line.contains(" ") else { return false }

        if line.hasPrefix("/") || line.hasPrefix("~/") || line.hasPrefix("./") {
            return true
        }

        let pattern = #"^[A-Za-z0-9_.\-/]+\.[A-Za-z0-9]{1,6}$"#
        if line.range(of: pattern, options: .regularExpression) != nil {
            return true
        }

        return false
    }

    private static func isDiffStatsLine(_ line: String) -> Bool {
        if line.range(of: #"^[+\-]\d+(\s+[+\-]\d+)*$"#, options: .regularExpression) != nil {
            return true
        }

        if line.range(of: #"^\d+\s+files?\s+changed\b"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return true
        }

        return false
    }

    private static func isShellCommandLine(_ line: String) -> Bool {
        let firstToken = line.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
        let commands: Set<String> = ["cd", "ls", "git", "npm", "pnpm", "yarn", "swift", "xcodebuild", "bash", "sh", "zsh", "make", "cargo", "go", "python", "python3", "pip", "rm", "mv", "cp", "mkdir", "touch", "open", "chmod", "chown", "sudo", "brew", "docker"]

        if commands.contains(firstToken) {
            return true
        }

        if firstToken.hasPrefix("./") {
            return true
        }

        return false
    }

    private static func isUIChromeToken(_ line: String) -> Bool {
        let chrome: Set<String> = ["open", "undo", "review", "edit", "delete", "duplicate", "copy", "paste", "cut", "save", "cancel", "ok", "apply", "discard", "close"]

        let lower = line.lowercased()
        if chrome.contains(lower) {
            return true
        }

        if line.range(of: #"^Show\s+\d+\s+more\b"#, options: .regularExpression) != nil {
            return true
        }

        if line.range(of: #"^Document\s*[·•|]\s*"#, options: .regularExpression) != nil {
            return true
        }

        return false
    }

    private static func stripYAMLFrontmatter(_ source: String) -> String {
        let lines = source.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)

        var firstNonEmpty: Int?
        for (index, line) in lines.enumerated() {
            if !line.trimmingCharacters(in: .whitespaces).isEmpty {
                firstNonEmpty = index
                break
            }
        }

        guard let start = firstNonEmpty,
              lines[start].trimmingCharacters(in: .whitespaces) == "---" else {
            return source
        }

        var closingIndex: Int?
        for index in (start + 1)..<lines.count {
            if lines[index].trimmingCharacters(in: .whitespaces) == "---" {
                closingIndex = index
                break
            }
        }

        guard let close = closingIndex, close > start + 1 else { return source }

        for index in (start + 1)..<close {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }
            if !looksLikeYAMLEntry(trimmed) {
                return source
            }
        }

        return lines[(close + 1)...].joined(separator: "\n")
    }

    private static func looksLikeYAMLEntry(_ line: String) -> Bool {
        if line.hasPrefix("- ") || line.hasPrefix("-\t") {
            return true
        }

        guard let colonIndex = line.firstIndex(of: ":") else {
            return false
        }

        let key = line[..<colonIndex]
        guard !key.isEmpty, key.count <= 32 else { return false }

        for char in key {
            if !(char.isLetter || char.isNumber || char == "_" || char == "-" || char == " ") {
                return false
            }
        }

        return true
    }

    private static func stripFencedCodeBlocks(_ source: String) -> String {
        let lines = source.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var output: [String] = []
        var insideFence = false

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            let isFenceMarker = trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~")

            if isFenceMarker {
                insideFence.toggle()
                continue
            }

            if !insideFence {
                output.append(line)
            }
        }

        return output.joined(separator: "\n")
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
