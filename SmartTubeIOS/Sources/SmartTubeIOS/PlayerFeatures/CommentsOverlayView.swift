import SmartTubeIOSCore
import SwiftUI

// MARK: - Comments overlay
//
// Shared between PlayerView (standard player, including tvOS) and
// TOSPlayerView — both rendered an identical dim-backdrop bottom sheet
// listing `CommentRowView`s. tvOS-only focus handling stays behind
// `#if os(tvOS)` since PlayerView renders this on tvOS too.

/// Dim-backdrop bottom sheet listing video comments, or a loading/empty state.
struct CommentsOverlayView: View {
    let comments: [Comment]
    let isLoading: Bool
    let onDismiss: () -> Void
    #if os(tvOS)
    var focusNamespace: Namespace.ID
    #endif
    var accessibilityId: String? = nil

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 0) {
                HStack {
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .padding(AppTheme.Space.s3)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text("Comments")
                        .fontWeight(.semibold)
                    Spacer()
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, AppTheme.Space.s1)
                Divider()
                if isLoading {
                    ProgressView()
                        .padding(AppTheme.Space.s7)
                } else if comments.isEmpty {
                    Text("No comments available.")
                        .foregroundStyle(.secondary)
                        .padding(AppTheme.Space.s7)
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: AppTheme.Space.s3) {
                            ForEach(comments) { comment in
                                CommentRowView(comment: comment)
                            }
                        }
                        .padding(AppTheme.Space.s4)
                    }
                    .frame(maxHeight: 400)
                }
            }
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.large))
            #if os(tvOS)
            .focusScope(focusNamespace)
            .onExitCommand { onDismiss() }
            #endif
            .padding(.horizontal, AppTheme.Space.s2)
            .safeAreaPadding(.horizontal)
            .padding(.bottom, AppTheme.Space.s2)
        }
        .ignoresSafeArea()
        .accessibilityIdentifier(accessibilityId)
    }
}

private extension View {
    @ViewBuilder
    func accessibilityIdentifier(_ id: String?) -> some View {
        if let id {
            self.accessibilityIdentifier(id)
        } else {
            self
        }
    }
}
