import SmartTubeIOSCore
import SwiftUI

// MARK: - SectionsSettingsView

/// Lets the user configure which sections appear in the sidebar / tab bar.
/// Mirrors Android's `MainUIData` section ordering/enabling UI.
struct SectionsSettingsView: View {
    @Environment(SettingsStore.self) private var store

    private let allSections = BrowseSection.allSections

    /// #156: visible sections in the user's own order (drag-to-reorder below), each
    /// resolved back to its `BrowseSection` for a title/icon.
    private var visibleSections: [BrowseSection] {
        store.settings.enabledSections.compactMap { type in allSections.first { $0.type == type } }
    }

    private var hiddenSections: [BrowseSection] {
        allSections.filter { !store.settings.enabledSections.contains($0.type) }
    }

    var body: some View {
        @Bindable var store = store
        List {
            Section {
                ForEach(visibleSections) { section in
                    HStack {
                        Text(section.title)
                            .foregroundStyle(AppTheme.Palette.text)
                        Spacer()
                        Button {
                            // Don't allow disabling the last section.
                            guard store.settings.enabledSections.count > 1 else { return }
                            store.settings.enabledSections.removeAll { $0 == section.type }
                        } label: {
                            Image(systemName: AppSymbol.removeCircle)
                                .foregroundStyle(AppTheme.Palette.danger)
                                .frame(
                                    minWidth: AppTheme.Layout.minimumTouchTarget,
                                    minHeight: AppTheme.Layout.minimumTouchTarget
                                )
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("Hide \(section.title)", bundle: .module))
                        .disabled(store.settings.enabledSections.count <= 1)
                    }
                    .nightShiftRow()
                }
                .onMove { offsets, destination in
                    store.settings.enabledSections.move(fromOffsets: offsets, toOffset: destination)
                }
            } header: {
                NightShiftSectionHeader(title: "Visible — drag to reorder")
            }

            if !hiddenSections.isEmpty {
                Section {
                    ForEach(hiddenSections) { section in
                        Button {
                            // Append to the end of the user's current order, rather than
                            // recomputing from canonical order, so re-enabling a section
                            // doesn't discard any reordering already done above.
                            store.settings.enabledSections.append(section.type)
                        } label: {
                            HStack {
                                Text(section.title).foregroundStyle(AppTheme.Palette.text)
                                Spacer()
                                Image(systemName: "plus.circle.fill").foregroundStyle(AppTheme.Palette.accent)
                                    .frame(
                                        minWidth: AppTheme.Layout.minimumTouchTarget,
                                        minHeight: AppTheme.Layout.minimumTouchTarget
                                    )
                                    .contentShape(Rectangle())
                            }
                        }
                        .buttonStyle(.plain)
                        .nightShiftRow()
                    }
                } header: {
                    NightShiftSectionHeader(title: "Hidden")
                }
            }
        }
        .nightShiftList()
        .navigationTitle("Visible Sections")
        #if os(iOS)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(AppTheme.Palette.background, for: .navigationBar)
        #endif
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

// MARK: - SponsorBlockExcludedChannelsView

/// Lists channels excluded from SponsorBlock processing.
/// Channels can be added from ChannelView and removed here via swipe-to-delete.
struct SponsorBlockExcludedChannelsView: View {
    @Environment(SettingsStore.self) private var store

    var body: some View {
        @Bindable var store = store
        let sortedChannels = store.settings.sponsorBlockExcludedChannels
            .sorted { $0.value.localizedCompare($1.value) == .orderedAscending }
        return List {
            if sortedChannels.isEmpty {
                NightShiftEmptyStateView(
                    symbol: "person.crop.circle.badge.minus",
                    title: "No Excluded Channels",
                    subtitle: "Open a channel and tap \u{201C}Exclude from SponsorBlock\u{201D} to add it here."
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(sortedChannels, id: \.key) { channelId, title in
                    Text(title)
                        .foregroundStyle(AppTheme.Palette.text)
                        .nightShiftRow()
                }
                .onDelete { indices in
                    let ids = indices.map { sortedChannels[$0].key }
                    ids.forEach { store.settings.sponsorBlockExcludedChannels.removeValue(forKey: $0) }
                }
            }
        }
        .nightShiftList()
        .navigationTitle("Excluded Channels")
        #if os(iOS)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(AppTheme.Palette.background, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            EditButton()
        }
        #endif
    }
}
