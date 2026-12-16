import SwiftUI

// MARK: - PINKeypadView (#126)
//
// Reusable 4-digit PIN entry: dot progress indicator + on-screen numeric keypad.
// Used both by SettingsPINLockView (verifying an existing PIN to unlock Settings) and
// ParentalControlsSheet (setting/changing/removing the PIN) — built as on-screen buttons
// rather than a TextField/keyboard so behavior is identical on iOS, macOS and tvOS
// (a tvOS on-screen keyboard for a numeric PIN is a poor, slow experience with the
// focus engine; this reads exactly like every other tvOS/iOS PIN pad).

struct PINKeypadView: View {
    let title: LocalizedStringKey
    var subtitle: LocalizedStringKey? = nil
    var errorMessage: String? = nil
    /// Fired once exactly `pinLength` digits have been entered. The caller is
    /// responsible for calling `clear()` (via the returned reset) if the PIN was wrong.
    let onSubmit: (String) -> Void

    private let pinLength = 4

    @State private var digits: [Int] = []

    var body: some View {
        VStack(spacing: AppTheme.Space.s5) {
            VStack(spacing: AppTheme.Space.s2) {
                Text(title, bundle: .module)
                    .font(AppTheme.Typography.h3)
                    .foregroundStyle(AppTheme.Palette.text)
                if let subtitle {
                    Text(subtitle, bundle: .module)
                        .font(AppTheme.Typography.body)
                        .foregroundStyle(AppTheme.Palette.textSecondary)
                }
                if let errorMessage {
                    Text(errorMessage)
                        .font(AppTheme.Typography.body)
                        .foregroundStyle(AppTheme.Palette.danger)
                        .accessibilityIdentifier("pinKeypad.errorMessage")
                }
            }
            .multilineTextAlignment(.center)

            HStack(spacing: AppTheme.Space.s4) {
                ForEach(0..<pinLength, id: \.self) { index in
                    Circle()
                        .strokeBorder(AppTheme.Palette.textSecondary, lineWidth: 1.5)
                        .background(Circle().fill(index < digits.count ? AppTheme.Palette.accent : .clear))
                        .frame(width: AppTheme.Space.s4, height: AppTheme.Space.s4)
                }
            }
            .accessibilityIdentifier("pinKeypad.dots")

            keypad
        }
        .padding(AppTheme.Space.s4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .nightShiftPage()
        .onChange(of: errorMessage) { _, newValue in
            if newValue != nil { digits.removeAll() }
        }
    }

    private var keypad: some View {
        let rows: [[Int?]] = [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
            [nil, 0, -1],  // -1 == delete
        ]
        return VStack(spacing: AppTheme.Space.s4) {
            ForEach(rows.indices, id: \.self) { rowIndex in
                HStack(spacing: AppTheme.Space.s4) {
                    ForEach(rows[rowIndex].indices, id: \.self) { colIndex in
                        keyButton(for: rows[rowIndex][colIndex])
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func keyButton(for value: Int?) -> some View {
        switch value {
        case nil:
            Color.clear.frame(width: AppTheme.Space.s10, height: AppTheme.Space.s10)
        case -1:
            Button {
                guard !digits.isEmpty else { return }
                digits.removeLast()
            } label: {
                Image(systemName: "delete.left")
                    .font(AppTheme.Typography.h3)
                    .foregroundStyle(AppTheme.Palette.text)
                    .frame(width: AppTheme.Space.s10, height: AppTheme.Space.s10)
            }
            .accessibilityIdentifier("pinKeypad.delete")
        case .some(let digit):
            Button {
                appendDigit(digit)
            } label: {
                Text("\(digit)")
                    .font(AppTheme.Typography.h3)
                    .foregroundStyle(AppTheme.Palette.text)
                    .frame(width: AppTheme.Space.s10, height: AppTheme.Space.s10)
                    .background(Circle().fill(AppTheme.Palette.raised))
            }
            .accessibilityIdentifier("pinKeypad.digit\(digit)")
        }
    }

    private func appendDigit(_ digit: Int) {
        guard digits.count < pinLength else { return }
        digits.append(digit)
        if digits.count == pinLength {
            let pin = digits.map(String.init).joined()
            onSubmit(pin)
        }
    }
}
