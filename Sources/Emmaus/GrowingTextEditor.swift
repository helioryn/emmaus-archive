import AppKit
import SwiftUI

/// A text field that grows with what is typed and can also be dragged taller.
/// Fixed-height TextEditors forced people to scroll inside a two-line box.
struct GrowingTextEditor: View {
    @Binding var text: String
    var fontSize: CGFloat = 13
    var serif = true
    var minHeight: CGFloat = 56
    var maxHeight: CGFloat = 720
    var prompt: String = ""
    var theme: Theme

    @State private var width: CGFloat = 0
    @State private var autoHeight: CGFloat = 0
    @State private var manualHeight: CGFloat?

    private var height: CGFloat {
        let auto = autoHeight == 0 ? minHeight : autoHeight
        return manualHeight ?? min(max(auto, minHeight), maxHeight)
    }

    var body: some View {
        TextEditor(text: $text)
            .font(font)
            .scrollContentBackground(.hidden)
            .frame(height: height)
            .padding(6)
            .background(RoundedRectangle(cornerRadius: 9).fill(theme.card))
            .overlay(alignment: .topLeading) {
                if text.isEmpty, !prompt.isEmpty {
                    Text(prompt)
                        .font(.system(size: 11))
                        .foregroundColor(theme.secondary.opacity(0.75))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 12)
                        .allowsHitTesting(false)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                // A small grabber: drag to give a long section more room, double-click to fit again.
                RoundedRectangle(cornerRadius: 2)
                    .fill(theme.secondary.opacity(0.35))
                    .frame(width: 24, height: 3)
                    .padding(6)
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) { manualHeight = nil }
                    .gesture(
                        DragGesture(minimumDistance: 1)
                            .onChanged { value in
                                let base = manualHeight ?? height
                                manualHeight = min(max(base + value.translation.height, minHeight), maxHeight)
                            }
                    )
                    .help("Drag to resize, double-click to fit")
            }
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(key: EditorWidthKey.self, value: proxy.size.width)
                }
            )
            .onPreferenceChange(EditorWidthKey.self) { value in
                width = value
                recalc()
            }
            .onChange(of: text) { _, _ in recalc() }
            .onAppear { recalc() }
    }

    private var font: Font {
        serif ? Typography.reading(size: fontSize, serif: true) : .system(size: fontSize)
    }

    private func recalc() {
        guard width > 20 else { return }
        autoHeight = GrowingTextEditor.measuredHeight(text: text, width: width - 14,
                                                     fontSize: fontSize, serif: serif)
    }

    /// Approximate the wrapped height of the text in the same type.
    static func measuredHeight(text: String, width: CGFloat, fontSize: CGFloat, serif: Bool) -> CGFloat {
        let base = NSFont.systemFont(ofSize: fontSize)
        let font: NSFont
        if serif, let descriptor = base.fontDescriptor.withDesign(.serif) {
            font = NSFont(descriptor: descriptor, size: fontSize) ?? base
        } else {
            font = base
        }
        let sample = text.isEmpty ? " " : text
        let attributed = NSAttributedString(string: sample, attributes: [.font: font])
        let rect = attributed.boundingRect(
            with: NSSize(width: max(40, width), height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading]
        )
        return ceil(rect.height) + 22
    }
}

private struct EditorWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
