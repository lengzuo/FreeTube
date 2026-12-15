import SmartTubeIOSCore
import SwiftUI

// MARK: - AddRSSFeedView

/// Sheet that lets the user add a new RSS feed URL.

struct AddRSSFeedView: View {
    @State private var feedURL: String = ""
    @State private var feedTitle: String = ""
    @State private var isAdding = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Feed Title (e.g. Tech Reviews)", text: $feedTitle)
                        .foregroundStyle(AppTheme.Palette.text)
                        .accessibilityIdentifier("rss.addFeed.titleField")
                    TextField("RSS Feed URL", text: $feedURL)
                        .foregroundStyle(AppTheme.Palette.text)
                        .textContentType(.URL)
                        .autocorrectionDisabled()
                        #if os(iOS)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                        #endif
                        .accessibilityIdentifier("rss.addFeed.urlField")
                } header: {
                    NightShiftSectionHeader(title: "Feed Details")
                }
                .nightShiftRow()

                Section {
                    Button {
                        addFeed()
                    } label: {
                        if isAdding {
                            HStack {
                                ProgressView()
                                    .tint(AppTheme.Palette.accent)
                                    .padding(.trailing, AppTheme.Space.s1)
                                Text("Adding…")
                                    .font(AppTheme.Typography.bodyStrong)
                                    .foregroundStyle(AppTheme.Palette.text)
                            }
                        } else {
                            Text("Add Feed")
                                .font(AppTheme.Typography.bodyStrong)
                                .foregroundStyle(AppTheme.Palette.accent)
                                .frame(
                                    maxWidth: .infinity, minHeight: AppTheme.Layout.minimumTouchTarget,
                                    alignment: .center)
                        }
                    }
                    .disabled(feedURL.isEmpty || feedTitle.isEmpty || isAdding)
                    .accessibilityIdentifier("rss.addFeed.confirmButton")
                }
                .nightShiftRow()

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .font(AppTheme.Typography.body)
                            .foregroundStyle(AppTheme.Palette.danger)
                    }
                    .nightShiftRow()
                }

                Section {
                    Text(
                        "YouTube RSS feed URLs look like:\n**youtube.com/feeds/videos.xml?channel_id=…**\n\nYou can also find a channel's RSS feed via their channel page URL."
                    )
                    .font(AppTheme.Typography.small)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                }
                .nightShiftRow()
            }
            .nightShiftList()
            .navigationTitle("Add RSS Feed")
            #if !os(macOS) && !os(tvOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func addFeed() {
        let trimmedURL = feedURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTitle = feedTitle.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let url = URL(string: trimmedURL),
            url.scheme == "https" || url.scheme == "http"
        else {
            errorMessage = "Please enter a valid https URL."
            return
        }

        isAdding = true
        errorMessage = nil

        Task {
            let feed = RSSFeedInfo(title: trimmedTitle, feedURL: url)
            await RSSFeedStore.shared.addFeed(feed)
            dismiss()
        }
    }
}
