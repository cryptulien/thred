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

    struct Schedule {
        var morning: Date
        var afternoon: Date
        var evening: Date

        static let `default`: Schedule = {
            let calendar = Calendar.current
            let today = Date()
            return Schedule(
                morning: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!,
                afternoon: calendar.date(bySettingHour: 14, minute: 0, second: 0, of: today)!,
                evening: calendar.date(bySettingHour: 20, minute: 0, second: 0, of: today)!
            )
        }()
    }

    var onComplete: () -> Void

    @State private var pageIndex: Int = 0
    @AppStorage("onboarding.focus") private var focusRaw: String = Focus.both.rawValue
    @AppStorage("onboarding.scheduleMorning") private var scheduleMorningSeconds: Double = Schedule.default.morning.timeIntervalSince1970
    @AppStorage("onboarding.scheduleAfternoon") private var scheduleAfternoonSeconds: Double = Schedule.default.afternoon.timeIntervalSince1970
    @AppStorage("onboarding.scheduleEvening") private var scheduleEveningSeconds: Double = Schedule.default.evening.timeIntervalSince1970

    var body: some View {
        TabView(selection: $pageIndex) {
            intro.tag(0)
            focusChoice.tag(1)
            scheduleChoice.tag(2)
            permissionsNotice.tag(3)
            readyToBegin.tag(4)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .background(Color.thredBackground.ignoresSafeArea())
    }

    // MARK: — Pages

    private var intro: some View {
        OnboardingPage(
            eyebrow: "WELCOME",
            title: "Thrēd learns the pattern of your symptoms.",
            message: "Three short check-ins per day, for fourteen days. Then your personal network appears — on this device, and nowhere else.",
            primaryLabel: "Continue",
            onPrimary: { advance() }
        )
    }

    private var focusChoice: some View {
        OnboardingPage(
            eyebrow: "STEP 1 OF 3",
            title: "What do you want to track?",
            message: "This changes which standardised items we include in your check-ins.",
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
                                .font(.thredBodyLarge())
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
                            RoundedRectangle(cornerRadius: Tokens.Radius.card)
                                .strokeBorder(Color.thredRule, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var scheduleChoice: some View {
        OnboardingPage(
            eyebrow: "STEP 2 OF 3",
            title: "When should we ask?",
            message: "Three quiet prompts. You can change these later.",
            primaryLabel: "Continue",
            onPrimary: { advance() }
        ) {
            VStack(spacing: Tokens.Spacing.md) {
                scheduleRow(label: "Morning", seconds: $scheduleMorningSeconds)
                scheduleRow(label: "Afternoon", seconds: $scheduleAfternoonSeconds)
                scheduleRow(label: "Evening", seconds: $scheduleEveningSeconds)
            }
        }
    }

    private func scheduleRow(label: String, seconds: Binding<Double>) -> some View {
        HStack {
            Text(label)
                .font(.thredBody())
                .foregroundStyle(Color.thredPrimaryText)
            Spacer()
            DatePicker(
                "",
                selection: Binding(
                    get: { Date(timeIntervalSince1970: seconds.wrappedValue) },
                    set: { seconds.wrappedValue = $0.timeIntervalSince1970 }
                ),
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
        }
        .padding(Tokens.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: Tokens.Radius.card)
                .strokeBorder(Color.thredRule, lineWidth: 1)
        )
    }

    private var permissionsNotice: some View {
        OnboardingPage(
            eyebrow: "STEP 3 OF 3",
            title: "One permission. Nothing else.",
            message: "We'll ask for notifications — so we can prompt you at your chosen times. Nothing else leaves this device.\n\nNo Health data, no location, no contacts, no analytics. Zero server storage.",
            primaryLabel: "Continue",
            onPrimary: { advance() }
        )
    }

    private var readyToBegin: some View {
        OnboardingPage(
            eyebrow: "READY",
            title: "In fourteen days, your personal network will appear.",
            message: "Until then, three short check-ins per day.",
            primaryLabel: "Begin your first check-in",
            onPrimary: { onComplete() }
        )
    }

    private func advance() {
        withAnimation { pageIndex = min(pageIndex + 1, 4) }
    }
}

private struct OnboardingPage<Extra: View>: View {
    let eyebrow: String
    let title: String
    let message: String
    let primaryLabel: String
    let onPrimary: () -> Void
    @ViewBuilder let extra: () -> Extra

    init(
        eyebrow: String,
        title: String,
        message: String,
        primaryLabel: String,
        onPrimary: @escaping () -> Void,
        @ViewBuilder extra: @escaping () -> Extra = { EmptyView() }
    ) {
        self.eyebrow = eyebrow
        self.title = title
        self.message = message
        self.primaryLabel = primaryLabel
        self.onPrimary = onPrimary
        self.extra = extra
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
            Text(eyebrow).thredCaptionChrome()
            Text(title)
                .font(.thredDisplay())
                .foregroundStyle(Color.thredPrimaryText)
                .minimumScaleFactor(0.7)
            Text(message)
                .font(.thredBodyLarge())
                .foregroundStyle(Color.thredMute)
                .fixedSize(horizontal: false, vertical: true)

            extra()

            Spacer()

            Button(action: onPrimary) {
                Text(primaryLabel)
                    .font(.thredBody())
                    .frame(maxWidth: .infinity, minHeight: Tokens.Layout.minHitTarget)
            }
            .buttonStyle(.borderedProminent)
            .tint(.thredIndigo)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.card))
        }
        .padding(Tokens.Spacing.lg)
        .padding(.bottom, Tokens.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
