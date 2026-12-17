import Foundation

// MARK: - Navigation requests from App Intents / Spotlight
//
// AppEntry.handleOpenURL turns `nonstop://search` and `nonstop://section/…` routes into
// these notifications; MainTabView (RootView.swift) switches tab and section.

extension Notification.Name {
    /// userInfo: "query" (String)
    public static let nonstopOpenSearch = Notification.Name("com.nonstop.intent.openSearch")
    /// userInfo: "section" (BrowseSection.SectionType raw value)
    public static let nonstopOpenSection = Notification.Name("com.nonstop.intent.openSection")
}
