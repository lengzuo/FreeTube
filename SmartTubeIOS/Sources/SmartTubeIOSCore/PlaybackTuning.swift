import Foundation

public enum PlaybackTuning {
    /// How long AVPlayer may take to make a first item ready before the router reopens
    /// the video in TOS (ADR-0010).
    public static let avPlayerStartBudget: Duration = .seconds(10)
}
