import Foundation
import SwiftUI

struct RenderedMarkdownLine: Identifiable, Equatable {
    let id: Int
    let style: RenderedMarkdownLineStyle
    let marker: String?
    let content: AttributedString
}

enum RenderedMarkdownLineStyle: Equatable {
    case blank
    case paragraph
    case heading(level: Int)
    case listItem
    case blockquote
    case separator
    case cue(seconds: Double)
}

enum MarkdownRenderer {
    static func render(_ source: String) -> [RenderedMarkdownLine] {
        let text = source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Paste your script into the editor."
            : source.replacingOccurrences(of: "\r\n", with: "\n")

        return text
            .split(separator: "\n", omittingEmptySubsequences: false)
            .enumerated()
            .map { index, line in renderLine(String(line), id: index) }
    }

    private static func renderLine(_ line: String, id: Int) -> RenderedMarkdownLine {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmed.isEmpty {
            return RenderedMarkdownLine(id: id, style: .blank, marker: nil, content: AttributedString(" "))
        }

        if trimmed == "---" || trimmed == "***" || trimmed == "___" {
            return RenderedMarkdownLine(id: id, style: .separator, marker: nil, content: AttributedString(""))
        }

        if let seconds = pauseCue(from: trimmed) {
            return RenderedMarkdownLine(
                id: id,
                style: .cue(seconds: seconds),
                marker: nil,
                content: AttributedString("pause \(formatSeconds(seconds))")
            )
        }

        if let body = blockquote(from: line) {
            return RenderedMarkdownLine(
                id: id,
                style: .blockquote,
                marker: nil,
                content: inlineMarkdown(body)
            )
        }

        if let heading = heading(from: line) {
            return RenderedMarkdownLine(
                id: id,
                style: .heading(level: heading.level),
                marker: nil,
                content: inlineMarkdown(heading.text)
            )
        }

        if let listItem = unorderedListItem(from: line) {
            return RenderedMarkdownLine(
                id: id,
                style: .listItem,
                marker: "-",
                content: inlineMarkdown(listItem)
            )
        }

        if let orderedListItem = orderedListItem(from: line) {
            return RenderedMarkdownLine(
                id: id,
                style: .listItem,
                marker: orderedListItem.marker,
                content: inlineMarkdown(orderedListItem.text)
            )
        }

        return RenderedMarkdownLine(id: id, style: .paragraph, marker: nil, content: inlineMarkdown(line))
    }

    private static func inlineMarkdown(_ text: String) -> AttributedString {
        do {
            return try AttributedString(
                markdown: text,
                options: AttributedString.MarkdownParsingOptions(
                    interpretedSyntax: .inlineOnlyPreservingWhitespace,
                    failurePolicy: .returnPartiallyParsedIfPossible
                )
            )
        } catch {
            return AttributedString(text)
        }
    }

    private static func heading(from line: String) -> (level: Int, text: String)? {
        let hashCount = line.prefix { $0 == "#" }.count
        guard hashCount > 0, hashCount <= 6 else {
            return nil
        }

        let rest = line.dropFirst(hashCount)
        guard rest.first == " " else {
            return nil
        }

        return (hashCount, String(rest.dropFirst()))
    }

    private static func unorderedListItem(from line: String) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)

        for marker in ["- ", "* ", "+ "] where trimmed.hasPrefix(marker) {
            return String(trimmed.dropFirst(marker.count))
        }

        return nil
    }

    private static func blockquote(from line: String) -> String? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("> ") else { return nil }
        return String(trimmed.dropFirst(2))
    }

    private static func pauseCue(from trimmed: String) -> Double? {
        guard trimmed.hasPrefix("[pause:"), trimmed.hasSuffix("]") else { return nil }
        let inside = trimmed.dropFirst("[pause:".count).dropLast()
        // Order matters: strip the longer "sec" alias before "s", otherwise
        // [pause:5sec] becomes "5ec" and fails to parse as a Double.
        let cleaned = inside
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "sec", with: "")
            .replacingOccurrences(of: "s", with: "")
            .trimmingCharacters(in: .whitespaces)
        return Double(cleaned)
    }

    private static func formatSeconds(_ seconds: Double) -> String {
        if seconds == seconds.rounded() {
            return "\(Int(seconds))s"
        }
        return String(format: "%.1fs", seconds)
    }

    private static func orderedListItem(from line: String) -> (marker: String, text: String)? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        let digits = trimmed.prefix { $0.isNumber }

        guard !digits.isEmpty else {
            return nil
        }

        let rest = trimmed.dropFirst(digits.count)
        guard rest.hasPrefix(". ") else {
            return nil
        }

        return ("\(digits).", String(rest.dropFirst(2)))
    }
}
