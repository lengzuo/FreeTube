#if !os(tvOS)
import SmartTubeIOSCore
import SwiftUI

extension PlayerView {
    var captionOverlay: some View {
        captionText.map { text in
            VStack(spacing: 0) {
                Spacer()
                captionCue(text)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.bottom, captionBottomPadding)
                    .animation(.easeInOut(duration: 0.2), value: vm.controlsVisible)
            }
            .ignoresSafeArea()
        }
    }

    private var captionText: String? {
        guard !showTranscript else { return nil }
        let cueText = vm.currentCaptionCue?.text
        return isCaptionStylePresented ? cueText ?? String(localized: "Caption preview", bundle: .module) : cueText
    }

    private var isCaptionStylePresented: Bool {
        #if os(iOS)
        showCaptionStyle
        #else
        false
        #endif
    }

    private var captionBottomPadding: CGFloat {
        guard vm.controlsVisible else { return AppTheme.Space.s5 }
        return usesControlStrip ? AppTheme.Space.s9 : 130
    }

    private func captionCue(_ text: String) -> some View {
        let cue = CaptionCueView(
            text: text, textSize: store.settings.captionTextSize ?? .deviceDefault,
            background: store.settings.captionBackground)
        #if os(iOS)
        return Button {
            presentedStripSheet.wrappedValue = .captionStyle
        } label: {
            cue.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text("Caption style", bundle: .module))
        .accessibilityIdentifier(AccessibilityID.Player.captionCue)
        #else
        return cue.allowsHitTesting(false)
        #endif
    }
}

#if os(iOS)
struct CaptionStylePanel: View {
    @Binding var textSize: AppSettings.CaptionTextSize
    @Binding var background: AppSettings.CaptionBackground
    let onDismiss: () -> Void

    private let backgroundColumns = Array(repeating: GridItem(.flexible(), spacing: AppTheme.Space.s2), count: 3)

    var body: some View {
        PlayerPanel(title: Text("Caption style", bundle: .module), onDismiss: onDismiss) {
            VStack(alignment: .leading, spacing: AppTheme.Space.s3) {
                sectionTitle(Text("Text size", bundle: .module))
                HStack(spacing: AppTheme.Space.s2) {
                    ForEach(AppSettings.CaptionTextSize.allCases, id: \.self, content: textSizeButton)
                }
                sectionTitle(Text("Background color", bundle: .module))
                    .padding(.top, AppTheme.Space.s3)
                LazyVGrid(columns: backgroundColumns, spacing: AppTheme.Space.s3) {
                    ForEach(AppSettings.CaptionBackground.allCases, id: \.self, content: backgroundButton)
                }
            }
            .padding(AppTheme.Layout.pageMargin)
        }
        .dynamicTypeSize(...PortraitControlStripLayout.maximumTypeSize)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.Player.captionStylePanel)
    }

    private func sectionTitle(_ title: Text) -> some View {
        title
            .font(AppTheme.Typography.bodyStrong)
            .accessibilityAddTraits(.isHeader)
    }

    private func textSizeButton(_ size: AppSettings.CaptionTextSize) -> some View {
        Button {
            textSize = size
        } label: {
            Text(verbatim: "A")  // verbatim: text size sample
                .font(.system(size: 18 * size.scale, weight: .semibold))
                .foregroundStyle(AppTheme.Palette.text)
                .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTouchTarget)
                .background(AppTheme.Palette.raised)
                .modifier(CaptionOptionOutline(isSelected: textSize == size))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(size.scale, format: .percent))
        .accessibilityAddTraits(textSize == size ? .isSelected : [])
        .accessibilityIdentifier(AccessibilityID.Player.captionTextSize(size.rawValue))
    }

    private func backgroundButton(_ option: AppSettings.CaptionBackground) -> some View {
        Button {
            background = option
        } label: {
            VStack(spacing: AppTheme.Space.s1) {
                Text(verbatim: "Aa")  // verbatim: caption style sample
                    .font(AppTheme.Typography.bodyStrong)
                    .foregroundStyle(option.textColor)
                    .frame(maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTouchTarget)
                    .background(option.color)
                    .modifier(CaptionOptionOutline(isSelected: background == option))
                option.displayName
                    .font(background == option ? AppTheme.Typography.smallStrong : AppTheme.Typography.small)
                    .foregroundStyle(background == option ? AppTheme.Palette.accent : AppTheme.Palette.textSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(option.displayName)
        .accessibilityAddTraits(background == option ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(AccessibilityID.Player.captionBackground(option.rawValue))
    }
}

private struct CaptionOptionOutline: ViewModifier {
    let isSelected: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: AppTheme.Radius.small)
        content
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(
                    isSelected ? AppTheme.Palette.accent : AppTheme.Palette.border, lineWidth: isSelected ? 2 : 1)
            }
            .contentShape(shape)
    }
}
#endif
#endif
