import SwiftUI
import ThredDesign

struct OnboardingView: View {
    enum Focus: String, CaseIterable, Identifiable {
        case anxiety, depression, both
        var id: String { rawValue }
        var label: String {
            switch self {
            case .anxiety: "Anxiety"
            case .depression: "Depression"
            case .both: "Both"
            }
        }
    }

    static let defaultCheckInHour = 20
    static let defaultCheckInTime: Date = {
        Calendar.current.date(bySettingHour: defaultCheckInHour, minute: 0, second: 0, of: Date()) ?? Date()
    }()

    var onComplete: () -> Void

    @State private var pageIndex: Int = 0
    @AppStorage("onboarding.focus") private var focusRaw: String = Focus.both.rawValue
    @AppStorage("onboarding.dailyCheckInTimeSeconds") private var dailyCheckInTimeSeconds: Double = OnboardingView.defaultCheckInTime.timeIntervalSince1970

    private let totalPages = 6

    var body: some View {
        TabView(selection: $pageIndex) {
            intro.tag(0)
            focusChoice.tag(1)
            scheduleChoice.tag(2)
            permissionsNotice.tag(3)
            aiDisclosure.tag(4)
            readyToBegin.tag(5)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
    }

    // MARK: — Page 01 — Dark, welcoming, serif headline, numbered guarantees

    private var intro: some View {
        DarkOnboardingChrome(
            pageIndex: 0,
            totalPages: totalPages,
            eyebrow: "WELCOME",
            eyebrowTint: .thredCoral,
            title: "Thrēd learns the pattern of your symptoms.",
            subtitle: "One quiet check-in a day for four weeks. Your first personal network appears on day 28 — the loops and bridges that hold your anxiety or depression in place.",
            primaryLabel: "Begin — 3 minutes",
            primaryStyle: .coral,
            secondaryLabel: "I already have an account",
            onPrimary: { advance() },
            onSecondary: { advance() }
        ) {
            VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
                Rectangle()
                    .fill(Color.white.opacity(0.15))
                    .frame(height: 1)
                numberedRow("01", "Everything stays on your phone.")
                numberedRow("02", "No account. No email. No analytics.")
                numberedRow("03", "Open source. AGPLv3.")
            }
        }
    }

    private func numberedRow(_ number: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(number)
                .font(.thredMono(11))
                .foregroundStyle(Color.white.opacity(0.45))
            Text(text)
                .font(.system(size: 14))
                .foregroundStyle(Color.white.opacity(0.88))
        }
    }

    // MARK: — Page 02 — Focus

    private var focusChoice: some View {
        OnboardingPage(
            pageIndex: 1,
            totalPages: totalPages,
            eyebrow: "STEP 1 OF 4",
            title: "What do you want to track?",
            subtitle: "This changes which standardised items we include in your check-ins.",
            primaryLabel: "Continue",
            onPrimary: { advance() }
        ) {
            VStack(spacing: Tokens.Spacing.sm) {
                ForEach(Focus.allCases) { focus in
                    Button {
                        focusRaw = focus.rawValue
                    } label: {
                        HStack {
                            Text(focus.label)
                                .font(.thredBody())
                                .foregroundStyle(Color.thredPrimaryText)
                            Spacer()
                            if focusRaw == focus.rawValue {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.thredCoral)
                            }
                        }
                        .padding(Tokens.Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            Rectangle()
                                .stroke(focusRaw == focus.rawValue ? Color.thredCoral : Color.thredRule, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: — Page 03 — Single daily anchor

    private var scheduleChoice: some View {
        OnboardingPage(
            pageIndex: 2,
            totalPages: totalPages,
            eyebrow: "STEP 2 OF 4",
            title: "When should we ask?",
            subtitle: "One quiet prompt, once a day. A check-in takes under two minutes. You can change this later.",
            primaryLabel: "Continue",
            onPrimary: { advance() }
        ) {
            HStack {
                Text("Daily check-in")
                    .font(.thredBody())
                    .foregroundStyle(Color.thredPrimaryText)
                Spacer()
                DatePicker(
                    "",
                    selection: Binding(
                        get: { Date(timeIntervalSince1970: dailyCheckInTimeSeconds) },
                        set: { dailyCheckInTimeSeconds = $0.timeIntervalSince1970 }
                    ),
                    displayedComponents: .hourAndMinute
                )
                .labelsHidden()
            }
            .padding(Tokens.Spacing.md)
            .overlay(
                Rectangle().stroke(Color.thredRule, lineWidth: 1)
            )
        }
    }

    // MARK: — Page 04 — Permissions

    private var permissionsNotice: some View {
        OnboardingPage(
            pageIndex: 3,
            totalPages: totalPages,
            eyebrow: "STEP 3 OF 4",
            title: "One permission. Nothing else.",
            subtitle: "We'll ask for notifications — so we can prompt you at your chosen time. Nothing else leaves this device.\n\nNo Health data, no location, no contacts, no analytics. Zero server storage.",
            primaryLabel: "Continue",
            onPrimary: { advance() }
        )
    }

    // MARK: — Page 05 — AI disclosure (AUP compliance)

    private var aiDisclosure: some View {
        OnboardingPage(
            pageIndex: 4,
            totalPages: totalPages,
            eyebrow: "STEP 4 OF 4 · AI DISCLOSURE",
            title: "Claude helps here.",
            subtitle: "Thrēd uses Claude AI to read your data and help you and your psychiatrist make sense of it. Every piece of AI-generated content is reviewed by you and your clinician before any clinical decision — Thrēd never acts on its own.\n\nBefore anything leaves this device, names, places, phone numbers and emails are stripped on-device. Anthropic does not train models on your data.\n\nIf you'd rather not use Claude, skip the API key in Settings. The app works fully with deterministic fallbacks.",
            primaryLabel: "I understand",
            onPrimary: { advance() }
        )
    }

    // MARK: — Page 06 — Ready

    private var readyToBegin: some View {
        OnboardingPage(
            pageIndex: 5,
            totalPages: totalPages,
            eyebrow: "READY",
            title: "In four weeks, your personal network will appear.",
            subtitle: "Until then, one short check-in per day.",
            primaryLabel: "Begin your first check-in",
            onPrimary: { onComplete() }
        )
    }

    private func advance() {
        withAnimation { pageIndex = min(pageIndex + 1, totalPages - 1) }
    }
}

// MARK: — Dark onboarding chrome (page 01)

private struct DarkOnboardingChrome<Extra: View>: View {
    enum PrimaryStyle { case coral, paper }

    let pageIndex: Int
    let totalPages: Int
    let eyebrow: String
    let eyebrowTint: Color
    let title: String
    let subtitle: String
    let primaryLabel: String
    let primaryStyle: PrimaryStyle
    let secondaryLabel: String?
    let onPrimary: () -> Void
    let onSecondary: (() -> Void)?
    @ViewBuilder let extra: () -> Extra

    init(
        pageIndex: Int,
        totalPages: Int,
        eyebrow: String,
        eyebrowTint: Color,
        title: String,
        subtitle: String,
        primaryLabel: String,
        primaryStyle: PrimaryStyle,
        secondaryLabel: String?,
        onPrimary: @escaping () -> Void,
        onSecondary: (() -> Void)?,
        @ViewBuilder extra: @escaping () -> Extra = { EmptyView() }
    ) {
        self.pageIndex = pageIndex
        self.totalPages = totalPages
        self.eyebrow = eyebrow
        self.eyebrowTint = eyebrowTint
        self.title = title
        self.subtitle = subtitle
        self.primaryLabel = primaryLabel
        self.primaryStyle = primaryStyle
        self.secondaryLabel = secondaryLabel
        self.onPrimary = onPrimary
        self.onSecondary = onSecondary
        self.extra = extra
    }

    var body: some View {
        ZStack {
            Color.thredInk.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                header
                Spacer().frame(height: 56)
                Text(eyebrow)
                    .font(.thredMono(10))
                    .tracking(1.4)
                    .foregroundStyle(eyebrowTint)
                    .padding(.bottom, 18)
                Text(title)
                    .font(.system(size: 40, weight: .regular, design: .serif))
                    .foregroundStyle(Color(thredHex: "#EFECE3"))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.system(size: 15.5))
                    .foregroundStyle(Color(thredHex: "#EFECE3").opacity(0.7))
                    .padding(.top, 24)
                    .fixedSize(horizontal: false, vertical: true)
                extra()
                    .padding(.top, 40)
                Spacer()
                VStack(spacing: 12) {
                    Button(action: onPrimary) {
                        Text(primaryLabel)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity, minHeight: 52)
                    }
                    .background(primaryStyle == .coral ? Color.thredCoral : Color.thredPaper)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                    if let secondaryLabel, let onSecondary {
                        Button(action: onSecondary) {
                            Text(secondaryLabel)
                                .font(.system(size: 14))
                                .foregroundStyle(Color(thredHex: "#EFECE3"))
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 3)
                                .stroke(Color.white.opacity(0.22), lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 96)
            .padding(.bottom, 36)
        }
    }

    private var header: some View {
        HStack {
            ThredWordmark(size: 16, color: Color(thredHex: "#EFECE3"))
            Spacer()
            Text(String(format: "%02d / %02d", pageIndex + 1, totalPages))
                .font(.thredMono(10))
                .tracking(1.4)
                .foregroundStyle(Color.white.opacity(0.5))
        }
    }
}

// MARK: — Light onboarding page (pages 02–06)

private struct OnboardingPage<Extra: View>: View {
    let pageIndex: Int
    let totalPages: Int
    let eyebrow: String
    let title: String
    let subtitle: String
    let primaryLabel: String
    let onPrimary: () -> Void
    @ViewBuilder let extra: () -> Extra

    init(
        pageIndex: Int,
        totalPages: Int,
        eyebrow: String,
        title: String,
        subtitle: String,
        primaryLabel: String,
        onPrimary: @escaping () -> Void,
        @ViewBuilder extra: @escaping () -> Extra = { EmptyView() }
    ) {
        self.pageIndex = pageIndex
        self.totalPages = totalPages
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.primaryLabel = primaryLabel
        self.onPrimary = onPrimary
        self.extra = extra
    }

    var body: some View {
        ZStack {
            Color.thredBackground.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                header
                Spacer().frame(height: 48)
                Text(eyebrow)
                    .font(.thredMono(10))
                    .tracking(1.4)
                    .foregroundStyle(Color.thredMute)
                    .padding(.bottom, 14)
                Text(title)
                    .font(.system(size: 32, weight: .regular, design: .serif))
                    .foregroundStyle(Color.thredPrimaryText)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.system(size: 15.5))
                    .foregroundStyle(Color.thredMute)
                    .padding(.top, 16)
                    .fixedSize(horizontal: false, vertical: true)
                extra()
                    .padding(.top, 32)
                Spacer()
                Button(action: onPrimary) {
                    Text(primaryLabel)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .background(Color.thredInk)
                .clipShape(RoundedRectangle(cornerRadius: 3))
            }
            .padding(.horizontal, 28)
            .padding(.top, 72)
            .padding(.bottom, 36)
        }
    }

    private var header: some View {
        HStack {
            ThredWordmark(size: 15, color: .thredPrimaryText)
            Spacer()
            Text(String(format: "%02d / %02d", pageIndex + 1, totalPages))
                .font(.thredMono(10))
                .tracking(1.4)
                .foregroundStyle(Color.thredMute)
        }
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
