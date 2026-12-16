import SmartTubeIOSCore
import SwiftUI

struct AppServicesModifier: ViewModifier {
    let api: InnerTubeAPI
    let authService: AuthService
    let browseViewModel: BrowseViewModel
    let settingsStore: SettingsStore

    func body(content: Content) -> some View {
        content
            .environment(authService)
            .environment(browseViewModel)
            .environment(settingsStore)
            .environment(\.innerTubeAPI, api)
            .onChange(of: authService.accessToken, initial: true) { _, newToken in
                Task {
                    await api.setAuthToken(newToken)
                    await browseViewModel.updateAuthToken(newToken)
                }
            }
            .onChange(of: authService.sapisid, initial: true) { _, newSapisid in
                Task { await api.setSAPISID(newSapisid) }
            }
            .onChange(of: settingsStore.settings.enabledSections) { _, newSections in
                browseViewModel.configureSections(newSections)
            }
            .onChange(of: settingsStore.settings.historyState, initial: true) { _, newState in
                browseViewModel.updateHistoryEnabled(newState == .enabled)
            }
            .onChange(of: settingsStore.settings.perDeviceRecommendationsEnabled) { _, enabled in
                Task {
                    if !enabled { await api.resetVisitorData() }
                    browseViewModel.loadContent(refresh: true, source: "perDeviceRecommendationsChanged")
                }
            }
    }
}

extension View {
    public func appServices(
        api: InnerTubeAPI,
        authService: AuthService,
        browseViewModel: BrowseViewModel,
        settingsStore: SettingsStore
    ) -> some View {
        modifier(
            AppServicesModifier(
                api: api,
                authService: authService,
                browseViewModel: browseViewModel,
                settingsStore: settingsStore
            ))
    }
}
