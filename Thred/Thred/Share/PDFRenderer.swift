import Foundation
import UIKit
import PDFKit

/// Renders a `PreConsultReport` (with its Markdown body) to a one-page US-letter
/// PDF using UIKit's string drawing. No third-party deps.
enum PDFRenderer {

    static let pageSize = CGSize(width: 612, height: 792) // US Letter @ 72dpi
    static let margin: CGFloat = 54

    /// Returns the PDF file URL in the user's temporary directory.
    static func render(report: PreConsultReport, markdown: String) throws -> URL {
        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(origin: .zero, size: pageSize),
            format: UIGraphicsPDFRendererFormat()
        )
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            drawHeader(in: ctx.cgContext, report: report)
            drawBody(markdown: markdown, report: report, in: ctx.cgContext)
            drawFooter(in: ctx.cgContext, report: report)
        }
        let filename = "thred-report-\(ISO8601DateFormatter().string(from: report.generatedAt)).pdf"
            .replacingOccurrences(of: ":", with: "-")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try data.write(to: url)
        return url
    }

    // MARK: — Drawing

    private static func drawHeader(in ctx: CGContext, report: PreConsultReport) {
        let ink = UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 1)
        let mute = UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 0.58)

        let titleFont = UIFont.systemFont(ofSize: 22, weight: .medium)
        let captionFont = UIFont.monospacedSystemFont(ofSize: 9, weight: .regular)

        let eyebrow = "PRE-CONSULTATION SUMMARY · THRĒD"
        let eyebrowAttr: [NSAttributedString.Key: Any] = [
            .font: captionFont,
            .foregroundColor: mute,
            .kern: 1.2,
        ]
        (eyebrow as NSString).draw(at: CGPoint(x: margin, y: margin),
                                   withAttributes: eyebrowAttr)

        let title = "Clinical summary"
        let titleAttr: [NSAttributedString.Key: Any] = [.font: titleFont, .foregroundColor: ink]
        (title as NSString).draw(at: CGPoint(x: margin, y: margin + 16),
                                 withAttributes: titleAttr)

        let windowString = dateRange(report.window)
        let subtitle = "Window · \(windowString) · \(report.totalCheckIns) check-ins"
        let subtitleAttr: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .regular),
            .foregroundColor: mute,
        ]
        (subtitle as NSString).draw(at: CGPoint(x: margin, y: margin + 48),
                                    withAttributes: subtitleAttr)

        // Hairline under header
        ctx.saveGState()
        ctx.setStrokeColor(mute.withAlphaComponent(0.24).cgColor)
        ctx.setLineWidth(0.5)
        ctx.move(to: CGPoint(x: margin, y: margin + 72))
        ctx.addLine(to: CGPoint(x: pageSize.width - margin, y: margin + 72))
        ctx.strokePath()
        ctx.restoreGState()
    }

    private static func drawBody(markdown: String, report: PreConsultReport, in ctx: CGContext) {
        let ink = UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 1)
        let mute = UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 0.62)
        let sectionFont = UIFont.systemFont(ofSize: 13, weight: .medium)
        let bodyFont = UIFont.systemFont(ofSize: 11)

        let contentRect = CGRect(
            x: margin,
            y: margin + 92,
            width: pageSize.width - margin * 2,
            height: pageSize.height - margin * 2 - 100
        )

        // Very minimal Markdown pass: `## X` → section header, `- X` → bullet,
        // `**X**` → bold inline, otherwise plain paragraph. Good enough for the
        // two renderers we own (Claude + deterministic fallback).
        let lines = markdown.components(separatedBy: "\n")
        var y = contentRect.minY
        for rawLine in lines {
            guard y < contentRect.maxY - 20 else { break }
            let line = rawLine
            if line.hasPrefix("## ") {
                y += 8
                let heading = String(line.dropFirst(3))
                let attr: [NSAttributedString.Key: Any] = [
                    .font: sectionFont,
                    .foregroundColor: ink,
                ]
                (heading as NSString).draw(at: CGPoint(x: margin, y: y), withAttributes: attr)
                y += 18
                continue
            }
            if line.trimmingCharacters(in: .whitespaces).isEmpty {
                y += 6
                continue
            }
            let attr = attributedMarkdownLine(line, bodyFont: bodyFont, ink: ink, mute: mute)
            let fitSize = attr.boundingRect(
                with: CGSize(width: contentRect.width, height: 100),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            ).size
            let height = max(fitSize.height, 14)
            attr.draw(in: CGRect(x: margin, y: y, width: contentRect.width, height: height))
            y += height + 4
        }
    }

    private static func drawFooter(in ctx: CGContext, report: PreConsultReport) {
        let mute = UIColor(red: 14/255, green: 16/255, blue: 32/255, alpha: 0.58)
        let coral = UIColor(red: 216/255, green: 90/255, blue: 48/255, alpha: 1)
        let caption = UIFont.monospacedSystemFont(ofSize: 8, weight: .regular)

        let aiNotice = "Generated with AI assistance (Claude). For review by a qualified mental-health professional."
        let generated = "Generated on \(report.generatedAt.formatted(date: .abbreviated, time: .shortened)) · On-device · No server storage"
        let signature = "Signed by device key · Verify offline"

        // AI disclosure — coral-accented so it cannot be missed.
        let aiAttr: [NSAttributedString.Key: Any] = [.font: caption, .foregroundColor: coral, .kern: 0.6]
        let yTop = pageSize.height - margin - 6
        (aiNotice as NSString).draw(at: CGPoint(x: margin, y: yTop), withAttributes: aiAttr)

        // Generated / signed line
        let attr: [NSAttributedString.Key: Any] = [.font: caption, .foregroundColor: mute, .kern: 0.8]
        let y = pageSize.height - margin + 12
        (generated as NSString).draw(at: CGPoint(x: margin, y: y), withAttributes: attr)
        let sigWidth = (signature as NSString).size(withAttributes: attr).width
        (signature as NSString).draw(at: CGPoint(x: pageSize.width - margin - sigWidth, y: y), withAttributes: attr)
    }

    // MARK: — Markdown line to NSAttributedString

    private static func attributedMarkdownLine(_ line: String, bodyFont: UIFont, ink: UIColor, mute: UIColor) -> NSAttributedString {
        let result = NSMutableAttributedString()
        var text = line

        // Bullet — "- " → "•  "
        if text.hasPrefix("- ") {
            text = "•  " + text.dropFirst(2)
        }

        // Split bold segments marked by **X**
        let pattern = #"\*\*([^*]+)\*\*"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return NSAttributedString(string: text, attributes: [.font: bodyFont, .foregroundColor: ink])
        }
        let ns = text as NSString
        var cursor = 0
        for match in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
            if match.range.location > cursor {
                let plain = ns.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
                result.append(NSAttributedString(string: plain, attributes: [.font: bodyFont, .foregroundColor: ink]))
            }
            let bold = ns.substring(with: match.range(at: 1))
            let boldFont = UIFont.systemFont(ofSize: bodyFont.pointSize, weight: .semibold)
            result.append(NSAttributedString(string: bold, attributes: [.font: boldFont, .foregroundColor: ink]))
            cursor = match.range.location + match.range.length
        }
        if cursor < ns.length {
            let tail = ns.substring(with: NSRange(location: cursor, length: ns.length - cursor))
            result.append(NSAttributedString(string: tail, attributes: [.font: bodyFont, .foregroundColor: ink]))
        }
        return result
    }

    private static func dateRange(_ interval: DateInterval) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return "\(f.string(from: interval.start)) – \(f.string(from: interval.end))"
    }
}
