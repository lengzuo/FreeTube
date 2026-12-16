import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftUI

#if os(macOS)
import AppKit
#endif

// MARK: - SignInView
//
// Google Device Authorization Grant sign-in UI (mirrors Android's equivalent).
// No browser redirect — the user enters a short code at youtube.com/activate.

public struct SignInView: View {
    @Environment(AuthService.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var showError = false
    #if os(iOS) && !targetEnvironment(macCatalyst)
    @State private var activationBrowser = ActivationBrowserSession()
    #endif

    public init() {}

    public var body: some View {
        #if os(tvOS)
        tvBody
        #else
        NavigationStack {
            Group {
                if let info = auth.pendingActivation {
                    activationView(info: info)
                } else {
                    loadingView
                }
            }
            .nightShiftPage()
            .navigationTitle("Sign In")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.Palette.background, for: .navigationBar)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        auth.cancelSignIn()
                        closeActivationBrowser()
                        dismiss()
                    }
                }
            }
            .alert("Sign-In Failed", isPresented: $showError, presenting: auth.error) { _ in
                Button("Try Again") { Task { await auth.beginSignIn() } }
                Button("Cancel", role: .cancel) { auth.error = nil }
            } message: { err in
                Text(err.localizedDescription)
            }
            .onChange(of: auth.error == nil ? 0 : 1) { _, hasError in
                if hasError == 1 { showError = true }
            }
        }
        .task {
            await auth.beginSignIn()
        }
        .onChange(of: auth.isSignedIn) { _, signedIn in
            if signedIn {
                closeActivationBrowser()
                dismiss()
            }
        }
        .onChange(of: auth.pendingActivation?.userCode) { _, _ in
            closeActivationBrowser()
        }
        .onDisappear { closeActivationBrowser() }
        #endif
    }

    private func openActivationPage(info: AuthService.ActivationInfo) {
        let url = URL(string: activationQRURL(info: info)) ?? info.verificationURL
        #if os(macOS)
        NSWorkspace.shared.open(url)
        #elseif os(iOS) && !targetEnvironment(macCatalyst)
        activationBrowser.open(url)
        #else
        openURL(url)
        #endif
    }

    private func closeActivationBrowser() {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        activationBrowser.close()
        #endif
    }

    #if os(tvOS)
    /// Full-screen tvOS sign-in layout — two-column, 10-foot-UI friendly.
    private var tvBody: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.opacity(0.85).ignoresSafeArea()

            if let info = auth.pendingActivation {
                tvActivationView(info: info)
            } else {
                tvLoadingView
            }

            Button {
                auth.cancelSignIn()
                dismiss()
            } label: {
                Label("Cancel", systemImage: "xmark")
                    .font(.headline)
            }
            .padding(AppTheme.Space.s7)
        }
        .alert("Sign-In Failed", isPresented: $showError, presenting: auth.error) { _ in
            Button("Try Again") { Task { await auth.beginSignIn() } }
            Button("Cancel", role: .cancel) { auth.error = nil }
        } message: { err in
            Text(err.localizedDescription)
        }
        .onChange(of: auth.error == nil ? 0 : 1) { _, hasError in
            if hasError == 1 { showError = true }
        }
        .task { await auth.beginSignIn() }
        .onChange(of: auth.isSignedIn) { _, signedIn in
            if signedIn { dismiss() }
        }
    }

    private var tvLoadingView: some View {
        VStack(spacing: AppTheme.Space.s5) {
            ProgressView().controlSize(.large)
            Text("Connecting to Google…")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func tvActivationView(info: AuthService.ActivationInfo) -> some View {
        HStack(alignment: .center, spacing: AppTheme.Space.s11) {
            // Left column: instructions + code + countdown
            VStack(alignment: .leading, spacing: AppTheme.Space.s6) {
                VStack(alignment: .leading, spacing: AppTheme.Space.s3) {
                    Image(systemName: AppSymbol.tvMediabox)
                        .font(.system(size: 56))
                        .foregroundStyle(.red)

                    Text("Sign in to FreeTube")
                        .font(.largeTitle).fontWeight(.bold)

                    Text("On any device, open the link below and enter the code.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: AppTheme.Space.s2) {
                    Text("Go to:")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Text(info.verificationURL.absoluteString)
                        .font(.title3).fontWeight(.semibold)
                        .foregroundStyle(.blue)
                }

                Text(info.userCode)
                    .font(.system(size: 56, weight: .bold, design: .monospaced))
                    .tracking(10)
                    .padding(.vertical, AppTheme.Space.s4)
                    .padding(.horizontal, AppTheme.Space.s6)
                    .background(Color.secondary.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.large))

                CountdownView(expiresAt: info.expiresAt) {
                    Task { await auth.beginSignIn() }
                }

                HStack(spacing: AppTheme.Space.s3) {
                    ProgressView()
                    Text("Waiting for authorisation…")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Right column: QR code
            VStack(spacing: AppTheme.Space.s4) {
                QRCodeView(content: activationQRURL(info: info))
                    .frame(width: 280, height: 280)
                    .padding(AppTheme.Space.s4)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.large))

                Text("Scan to open activation page")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(AppTheme.Space.s10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    #endif

    // MARK: - Loading screen

    private var loadingView: some View {
        VStack(spacing: AppTheme.Space.s4) {
            ProgressView()
                .controlSize(.large)
                .tint(AppTheme.Palette.accent)
            Text("Connecting to Google…")
                .font(AppTheme.Typography.body)
                .foregroundStyle(AppTheme.Palette.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Activation code screen

    /// Builds the URL that Google accepts to auto-fill the user code:
    /// https://www.google.com/device?user_code=XXXX-XXXX
    private func activationQRURL(info: AuthService.ActivationInfo) -> String {
        guard var components = URLComponents(url: info.verificationURL, resolvingAgainstBaseURL: false) else {
            return info.verificationURL.absoluteString
        }
        let existing = components.queryItems ?? []
        components.queryItems = existing + [URLQueryItem(name: "user_code", value: info.userCode)]
        return components.url?.absoluteString ?? info.verificationURL.absoluteString
    }

    private func userCodeBox(info: AuthService.ActivationInfo) -> some View {
        Text(info.userCode)
            .font(AppTheme.Typography.h1.monospaced())
            .foregroundStyle(AppTheme.Palette.text)
            .tracking(AppTheme.Space.s1)
            .minimumScaleFactor(0.6)
            .lineLimit(1)
            .padding(.vertical, AppTheme.Space.s5)
            .padding(.horizontal, AppTheme.Space.s6)
            .background(AppTheme.Palette.surface, in: RoundedRectangle(cornerRadius: AppTheme.Radius.large))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.large)
                    .stroke(AppTheme.Palette.border, lineWidth: AppTheme.Layout.hairline)
            )
    }

    private func activationView(info: AuthService.ActivationInfo) -> some View {
        ScrollView {
            VStack(spacing: AppTheme.Space.s5) {
                Spacer(minLength: AppTheme.Space.s4)

                Image(systemName: AppSymbol.tvMediabox)
                    .font(AppTheme.Typography.h1)
                    .foregroundStyle(AppTheme.Palette.accent)

                VStack(spacing: AppTheme.Space.s2) {
                    Text("Activate FreeTube")
                        .font(AppTheme.Typography.h3)
                        .foregroundStyle(AppTheme.Palette.text)
                    Text(
                        "On this device, tap the button below — the sign-in page opens with your code already filled in."
                    )
                    .font(AppTheme.Typography.body)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .multilineTextAlignment(.center)
                }

                Button {
                    openActivationPage(info: info)
                } label: {
                    Label("Open Activation Page", systemImage: "arrow.up.right")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryAction)

                // ── Or: scan from another device ────────────────────────────
                HStack(spacing: AppTheme.Space.s2) {
                    Rectangle().fill(AppTheme.Palette.border).frame(height: AppTheme.Layout.hairline)
                    Text("Or scan from another device")
                        .font(AppTheme.Typography.small)
                        .foregroundStyle(AppTheme.Palette.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .layoutPriority(1)
                    Rectangle().fill(AppTheme.Palette.border).frame(height: AppTheme.Layout.hairline)
                }

                // QR code — scan to open the activation URL with code pre-filled
                QRCodeView(content: activationQRURL(info: info))
                    .frame(width: 180, height: 180)
                    .padding(AppTheme.Space.s2)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.medium))

                Text("Scan to open activation page")
                    .font(AppTheme.Typography.small)
                    .foregroundStyle(AppTheme.Palette.textSecondary)

                userCodeBox(info: info)

                Button {
                    #if os(iOS)
                    UIPasteboard.general.string = info.userCode
                    #elseif os(macOS)
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(info.userCode, forType: .string)
                    #endif
                } label: {
                    Label("Copy Code", systemImage: AppSymbol.copyDoc)
                }
                .buttonStyle(.secondaryAction)

                // Countdown
                CountdownView(expiresAt: info.expiresAt) {
                    // Code expired — restart
                    Task { await auth.beginSignIn() }
                }

                VStack(spacing: AppTheme.Space.s2) {
                    ProgressView().tint(AppTheme.Palette.accent)
                    Text("Waiting for authorisation…")
                        .font(AppTheme.Typography.small)
                        .foregroundStyle(AppTheme.Palette.textSecondary)
                }
                .padding(.top, AppTheme.Space.s2)

                Button(role: .cancel) {
                    auth.cancelSignIn()
                } label: {
                    Text("Use a different account")
                        .font(AppTheme.Typography.body)
                        .foregroundStyle(AppTheme.Palette.textSecondary)
                        .frame(minHeight: AppTheme.Layout.minimumTouchTarget)
                }

                Spacer(minLength: AppTheme.Space.s4)
            }
            .padding(AppTheme.Layout.pageMargin)
        }
    }
}

// MARK: - QRCodeView

struct QRCodeView: View {
    let content: String

    var body: some View {
        if let img = makeQRImage() {
            GeometryReader { geo in
                img
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width, height: geo.size.height)
            }
        } else {
            Image(systemName: AppSymbol.qrcode)
                .resizable()
                .scaledToFit()
                .foregroundStyle(AppTheme.Palette.textSecondary)
        }
    }

    private func makeQRImage() -> Image? {
        let filter = CIFilter.qrCodeGenerator()
        filter.correctionLevel = "M"
        guard let data = content.data(using: .utf8) else { return nil }
        filter.message = data

        guard let ciImage = filter.outputImage else { return nil }

        // Scale up so the QR is crisp at any display size
        let scale = CGAffineTransform(scaleX: 10, y: 10)
        let scaled = ciImage.transformed(by: scale)

        let context = CIContext()
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }

        #if os(macOS)
        let nsImage = NSImage(cgImage: cgImage, size: .zero)
        return Image(nsImage: nsImage)
        #else
        let uiImage = UIImage(cgImage: cgImage)
        return Image(uiImage: uiImage)
        #endif
    }
}

// MARK: - CountdownView

private struct CountdownView: View {
    let expiresAt: Date
    let onExpired: () -> Void

    @State private var remaining: TimeInterval = 0

    var body: some View {
        Group {
            if remaining > 0 {
                Label(timeString, systemImage: AppSymbol.clock)
                    .font(AppTheme.Typography.small)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
            } else {
                Text("Code expired")
                    .font(AppTheme.Typography.small)
                    .foregroundStyle(AppTheme.Palette.danger)
            }
        }
        .task {
            remaining = max(0, expiresAt.timeIntervalSinceNow)
            while remaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                remaining = max(0, expiresAt.timeIntervalSinceNow)
            }
            // Give an in-flight poll (e.g. fired by handleForeground on app return)
            // a few seconds to complete before creating a new device code.
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            onExpired()
        }
    }

    private var timeString: String {
        let mins = Int(remaining) / 60
        let secs = Int(remaining) % 60
        let fmt = String(localized: "Code expires in %d:%02d", bundle: .module)
        return String(format: fmt, mins, secs)
    }
}
