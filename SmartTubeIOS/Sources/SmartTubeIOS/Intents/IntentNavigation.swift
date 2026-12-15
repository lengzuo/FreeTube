import Foundation

// MARK: - Navigation requests from App Intents / Spotlight
//
// AppEntry.handleOpenURL turns `freetube://search` and `freetube://section/…` routes into
// these notifications; MainTabView (RootView.swift) switches tab and section.

extension Notification.Name {
    /// userInfo: "query" (String)
    public static let freeTubeOpenSearch = Notification.Name("com.freetube.intent.openSearch")
    /// userInfo: "section" (BrowseSection.SectionType raw value)
    public static let freeTubeOpenSection = Notification.Name("com.freetube.intent.openSection")
}
