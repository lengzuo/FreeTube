#if os(iOS)
import SmartTubeIOSCore
import SwiftUI

extension View {
    func playerStripSheetStyle() -> some View {
        presentationDetents([.medium, .large]).playerStripSheetChrome()
    }

    func playerStripSheetStyle(detent: Binding<PresentationDetent>) -> some View {
        presentationDetents([.medium, .large], selection: detent).playerStripSheetChrome()
    }

    private func playerStripSheetChrome() -> some View {
        presentationDragIndicator(.visible)
            .presentationBackground(AppTheme.Palette.surface)
            .tint(AppTheme.Palette.accent)
            .environment(\.colorScheme, .dark)
    }
}

struct PlayerStripSheetHeader: View {
    let title: Text
    let onDismiss: () -> Void

    var body: some View {
        HStack {
            Button(action: onDismiss) {
                Image(systemName: AppSymbol.xmark)
                    .font(AppTheme.Typography.bodyStrong)
                    .foregroundStyle(AppTheme.Palette.text)
                    .frame(
                        width: AppTheme.Layout.minimumTouchTarget, height: AppTheme.Layout.minimumTouchTarget
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Close", bundle: .module))
            Spacer()
            title
                .font(AppTheme.Typography.bodyStrong)
                .foregroundStyle(AppTheme.Palette.text)
            Spacer()
            Color.clear.frame(width: AppTheme.Layout.minimumTouchTarget, height: 1)
        }
        .padding(.horizontal, AppTheme.Space.s1)
        .padding(.top, AppTheme.Space.s3)
    }
}

struct PlayerCommentsSheet: View {
    let comments: [Comment]
    let isLoading: Bool
    let accessibilityId: String
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            PlayerStripSheetHeader(title: Text("Comments", bundle: .module), onDismiss: onDismiss)
            Divider()
            if isLoading {
                ProgressView()
                    .padding(AppTheme.Space.s7)
            } else if comments.isEmpty {
                Text("No comments available.", bundle: .module)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .padding(AppTheme.Space.s7)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: AppTheme.Space.s3) {
                        ForEach(comments) { comment in
                            CommentRowView(comment: comment)
                        }
                    }
                    .padding(AppTheme.Layout.pageMargin)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(accessibilityId)
        .playerStripSheetStyle()
    }
}

struct PlayerChaptersSheet: View {
    let chapters: [Chapter]
    let accessibilityId: String
    let rowAccessibilityId: (Chapter) -> String
    let onSelect: (Chapter) -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            PlayerStripSheetHeader(title: Text("Chapters", bundle: .module), onDismiss: onDismiss)
            Divider()
            if chapters.isEmpty {
                Text("No chapters available.", bundle: .module)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .padding(AppTheme.Space.s7)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(chapters) { chapter in
                            chapterRow(chapter)
                            if chapter.id != chapters.last?.id {
                                Divider()
                            }
                        }
                    }
                    .padding(.horizontal, AppTheme.Layout.pageMargin)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(accessibilityId)
        .playerStripSheetStyle()
    }

    private func chapterRow(_ chapter: Chapter) -> some View {
        Button {
            onSelect(chapter)
        } label: {
            HStack {
                Text(chapter.title)
                    .foregroundStyle(AppTheme.Palette.text)
                    .lineLimit(1)
                Spacer()
                Text(formatDuration(chapter.startTime))
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .monospacedDigit()
            }
            .font(AppTheme.Typography.body)
            .frame(minHeight: AppTheme.Layout.minimumTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(rowAccessibilityId(chapter))
    }
}

struct StripGestureHUD: View {
    let info: GestureAdjustmentInfo

    var body: some View {
        HStack(spacing: AppTheme.Space.s3) {
            Image(systemName: info.systemImage)
                .font(AppTheme.Typography.bodyStrong)
                .frame(width: AppTheme.Space.s5)
            ProgressView(value: Double(info.value))
                .tint(AppTheme.Palette.text)
        }
        .foregroundStyle(AppTheme.Palette.text)
        .padding(.horizontal, AppTheme.Layout.pageMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.Palette.background)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier(
            info.kind == .brightness ? AccessibilityID.TOSPlayer.brightnessHUD : AccessibilityID.TOSPlayer.volumeHUD
        )
        .accessibilityLabel(
            info.kind == .brightness
                ? Text("Brightness \(Int(info.value * 100)) percent", bundle: .module)
                : Text("Volume \(Int(info.value * 100)) percent", bundle: .module)
        )
    }
}
#endif
