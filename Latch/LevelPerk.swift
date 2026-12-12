//
//  LevelPerk.swift
//  The LEVEL perk (owner, 2026-12-12): LEVEL, our fitness app, gives
//  Demora users its Time Wizard outfit and badge. Demora shows the gift once
//  after setup, then keeps it in You → LEVEL perk. "Claim in LEVEL" asks
//  the Worker for a one-time code (App Attest, `POST /perk/claim`, see
//  Backend/perk.js) and opens levelfitness.app/perk/demora?t=<code>, which
//  LEVEL opens (or, without LEVEL, its web page with the beta link).
//  Nothing about screen time or usage is sent: only the perk's name and
//  the attestation, like the email code requests. LEVEL's side:
//  level-app docs/demora-perk.md.
//

import SwiftUI
import UIKit

enum LevelPerk {
    /// Where "Get LEVEL" goes. LEVEL is in beta, so this is its public
    /// TestFlight link. **The one value to change at LEVEL's launch**
    /// (2 Mar 2027): put LEVEL's App Store URL here; the copy follows
    /// (`isBeta`).
    static let getLevelURL = URL(string: "https://testflight.apple.com/join/TJ3m6wm9")!

    /// True while `getLevelURL` is TestFlight: the copy says beta.
    static var isBeta: Bool { getLevelURL.host == "testflight.apple.com" }

    /// "Free beta on TestFlight" or "Free on the App Store".
    static var whereLine: String {
        isBeta ? tr("Free beta on TestFlight") : tr("Free on the App Store")
    }

    /// The perk LEVEL grants, as the Worker and LEVEL name it.
    static let perkID = "time_wizard"
    /// LEVEL's link for a code (a Universal Link; its web page otherwise).
    static let claimPage = "https://levelfitness.app/perk/demora"
    /// LEVEL's URL scheme, only to ask whether LEVEL is installed
    /// (`LSApplicationQueriesSchemes`); never opened.
    static let levelProbe = URL(string: "level://")!

    /// How many times the gift card has shown (at most twice) and when it
    /// last did (seconds since 1970).
    static let cardShowsKey = "latch.levelPerk.cardShows"
    static let cardLastShownKey = "latch.levelPerk.cardLastShown"
    /// A code was handed to an installed LEVEL.
    static let claimedKey = "latch.levelPerk.claimed"

    /// The same code shape LEVEL accepts: base64url JSON, a dot, a 64-byte
    /// Ed25519 signature.
    static func isCode(_ code: String) -> Bool {
        code.range(of: "^[A-Za-z0-9_-]{20,300}\\.[A-Za-z0-9_-]{86}$",
                   options: .regularExpression) != nil
    }

    /// The link that hands `code` to LEVEL.
    static func claimLink(code: String) -> URL? {
        guard isCode(code), var parts = URLComponents(string: claimPage) else { return nil }
        parts.queryItems = [URLQueryItem(name: "t", value: code)]
        return parts.url
    }

    @MainActor static var levelInstalled: Bool {
        UIApplication.shared.canOpenURL(levelProbe)
    }

    enum ClaimFailure: Error { case busyToday, failed }

    /// Asks the Worker for this phone's code (App Attest) and returns
    /// LEVEL's link for it. Asking again gives the same claim, re-dated.
    static func requestClaimLink() async throws -> URL {
        let reply: [String: Any]
        do {
            reply = try await EmailCodeService.postAttested("perk/claim", ["perk": perkID])
        } catch EmailCodeError.rateLimited {
            throw ClaimFailure.busyToday
        } catch {
            throw ClaimFailure.failed
        }
        guard let code = reply["code"] as? String, let url = claimLink(code: code) else {
            throw ClaimFailure.failed
        }
        return url
    }
}

// MARK: - The gift card, after setup

/// When the gift card may show (owner, 2026-12-12): once, on the tabs after
/// setup; if it closed without a claim ("Not now", Later, Close), one more
/// time 7 days later; then never. Never after a claim. Pure.
enum LevelPerkCardGate {
    static let maxShows = 2
    static let snooze: TimeInterval = 7 * 24 * 3600

    static func shouldShow(shows: Int, lastShown: TimeInterval,
                           claimed: Bool, now: TimeInterval) -> Bool {
        if claimed || shows >= maxShows { return false }
        if shows <= 0 { return true }
        // A clock set back never brings it early; a missing date waits.
        return lastShown > 0 && now - lastShown >= snooze
    }
}

/// Shows the LEVEL gift card on the tabs after setup (new and existing
/// users alike), never during setup, the migration welcome or a demo; at
/// most twice (`LevelPerkCardGate`). You → LEVEL perk always stays.
struct LevelPerkFirstOpen: ViewModifier {
    @AppStorage(LevelPerk.cardShowsKey, store: SharedStore.defaults)
    private var shows = 0
    @AppStorage(LevelPerk.cardLastShownKey, store: SharedStore.defaults)
    private var lastShown: Double = 0
    @AppStorage(LevelPerk.claimedKey, store: SharedStore.defaults)
    private var claimed = false
    @State private var showing = false

    private var due: Bool {
        LevelPerkCardGate.shouldShow(shows: shows, lastShown: lastShown, claimed: claimed,
                                     now: Date().timeIntervalSince1970)
    }

    func body(content: Content) -> some View {
        content
            .task {
                #if DEBUG
                if DemoMode.isOn { return }
                #endif
                guard due else { return }
                // After the tabs settle (and any once-only review prompt).
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                guard !Task.isCancelled, due else { return }
                // Counted before it shows, so it can never show a third time.
                shows += 1
                lastShown = Date().timeIntervalSince1970
                showing = true
            }
            .sheet(isPresented: $showing) {
                LevelPerkSheet(startAtClaim: false)
            }
    }
}

// MARK: - The sheet: the gift, then the claim

struct LevelPerkSheet: View {
    @Environment(\.dismiss) private var dismiss
    let startAtClaim: Bool
    @State private var claimStep = false

    var body: some View {
        NavigationStack {
            ScrollView {
                Group {
                    if claimStep || startAtClaim {
                        LevelPerkClaimPage(onLater: { dismiss() }, onClaimed: { dismiss() })
                    } else {
                        LevelPerkGiftPage(
                            onGet: {
                                UIApplication.shared.open(LevelPerk.getLevelURL)
                                claimStep = true
                            },
                            onNotNow: { dismiss() })
                    }
                }
                .padding(.horizontal, DemoraSpace.pageGutter)
                .padding(.top, DemoraSpace.m)
                .padding(.bottom, DemoraSpace.xl)
                .frame(maxWidth: DemoraSpace.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
            .background(Ink.paper.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(tr("Close")) { dismiss() }
                }
            }
        }
        .onAppear {
            // LEVEL already here: straight to the claim.
            if LevelPerk.levelInstalled { claimStep = true }
        }
    }
}

/// The wizard on LEVEL's dark ground, LEVEL's icon in the corner.
struct LevelPerkHero: View {
    var height: CGFloat = 220

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: DemoraRadius.card, style: .continuous)
                .fill(Color(red: 0.05, green: 0.05, blue: 0.09))
            Image("LevelWizard")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: height)
                .clipShape(RoundedRectangle(cornerRadius: DemoraRadius.card, style: .continuous))
                .accessibilityLabel(tr("The Time Wizard outfit in LEVEL"))
            Image("LevelIcon")
                .resizable()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .padding(DemoraSpace.s)
                .accessibilityHidden(true)
        }
        .frame(height: height)
    }
}

struct LevelPerkGiftPage: View {
    @AppAccent private var accent
    let onGet: () -> Void
    let onNotNow: () -> Void

    private let features: [(String, String)] = [
        ("calendar", "Training plans that fit your week"),
        ("camera", "Nutrition, logged from a photo"),
        ("sparkles", "An AI Coach that knows your day"),
        ("person.2", "Friends to train and compete with"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: DemoraSpace.l) {
            VStack(alignment: .leading, spacing: DemoraSpace.xs) {
                Text(tr("A gift for Demora users"))
                    .demoraType(.label)
                    .foregroundStyle(accent)
                Text(tr("Your saved time, well spent."))
                    .demoraType(.pageTitle)
                    .foregroundStyle(Ink.ink)
                    .accessibilityAddTraits(.isHeader)
                    .fixedSize(horizontal: false, vertical: true)
            }
            LevelPerkHero()
            VStack(alignment: .leading, spacing: DemoraSpace.xxs) {
                Text(tr("From the makers of Demora"))
                    .demoraType(.label)
                    .foregroundStyle(Ink.inkSoft)
                Text(tr("LEVEL is a fitness app for the hours Demora gives back."))
                    .demoraType(.body)
                    .foregroundStyle(Ink.ink)
                Text(LevelPerk.whereLine)
                    .demoraType(.meta)
                    .foregroundStyle(Ink.inkSoft)
            }
            .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: DemoraSpace.s) {
                ForEach(features, id: \.1) { symbol, key in
                    HStack(spacing: DemoraSpace.s) {
                        Image(systemName: symbol)
                            .foregroundStyle(accent)
                            .frame(width: 24)
                            .accessibilityHidden(true)
                        Text(tr(key))
                            .demoraType(.body)
                            .foregroundStyle(Ink.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .paperCard()
            HStack(spacing: DemoraSpace.s) {
                Image("LevelWizardBadge")
                    .resizable()
                    .frame(width: 48, height: 48)
                    .accessibilityHidden(true)
                Text(tr("Free for you: the Time Wizard outfit and badge. Only Demora users get it."))
                    .demoraType(.meta)
                    .foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: DemoraSpace.xs) {
                Button(tr("Get LEVEL"), action: onGet)
                    .buttonStyle(DemoraPrimaryButtonStyle())
                Button(tr("Not now"), action: onNotNow)
                    .buttonStyle(.plain)
                    .demoraType(.body)
                    .foregroundStyle(accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
        }
    }
}

struct LevelPerkClaimPage: View {
    @AppAccent private var accent
    @AppStorage(LevelPerk.claimedKey, store: SharedStore.defaults)
    private var claimed = false
    let onLater: () -> Void
    let onClaimed: () -> Void
    @State private var working = false
    @State private var failure: LevelPerk.ClaimFailure?

    var body: some View {
        VStack(alignment: .leading, spacing: DemoraSpace.l) {
            HStack(spacing: DemoraSpace.s) {
                Image("LevelWizardBadge")
                    .resizable()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
                Text(tr("Got LEVEL? Claim your Wizard."))
                    .demoraType(.pageTitle)
                    .foregroundStyle(Ink.ink)
                    .accessibilityAddTraits(.isHeader)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 0) {
                step(1, title: tr("Get LEVEL"), detail: LevelPerk.whereLine,
                     link: LevelPerk.getLevelURL)
                YouRowDivider()
                step(2, title: tr("Claim in LEVEL"),
                     detail: tr("LEVEL opens and the Wizard is yours."), link: nil)
            }
            .paperCard(padding: 0)
            Text(tr("Demora's server checks this is a real copy of Demora (Apple App Attest) and signs the code. No account, and nothing about your screen time leaves this phone."))
                .demoraType(.meta)
                .foregroundStyle(Ink.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            if let failure {
                Text(failure == .busyToday
                     ? tr("Too many claims today. Try again tomorrow.")
                     : tr("Couldn't get your code. Check your connection and try again."))
                    .demoraType(.meta)
                    .foregroundStyle(Ink.danger)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: DemoraSpace.xs) {
                Button(action: claim) {
                    if working {
                        ProgressView().tint(Ink.paper)
                    } else {
                        Text(tr("Claim in LEVEL"))
                    }
                }
                .buttonStyle(DemoraPrimaryButtonStyle())
                .disabled(working)
                Button(tr("Later"), action: onLater)
                    .buttonStyle(.plain)
                    .demoraType(.body)
                    .foregroundStyle(accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
        }
    }

    private func step(_ n: Int, title: String, detail: String, link: URL?) -> some View {
        HStack(spacing: DemoraSpace.s) {
            Text(n.appFormatted())
                .demoraType(.cardTitle)
                .foregroundStyle(accent)
                .frame(width: 28, height: 28)
                .overlay(Circle().strokeBorder(Ink.hairline, lineWidth: 1))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).demoraType(.body).foregroundStyle(Ink.ink)
                if let link {
                    Link(detail, destination: link)
                        .demoraType(.meta)
                        .foregroundStyle(accent)
                } else {
                    Text(detail).demoraType(.meta).foregroundStyle(Ink.inkSoft)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(DemoraSpace.cardPadding)
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
    }

    private func claim() {
        guard !working else { return }
        working = true
        failure = nil
        Task { @MainActor in
            defer { working = false }
            do {
                let url = try await LevelPerk.requestClaimLink()
                let installed = LevelPerk.levelInstalled
                let opened = await UIApplication.shared.open(url)
                if opened && installed { claimed = true }
                if opened { onClaimed() } else { failure = .failed }
            } catch let error as LevelPerk.ClaimFailure {
                failure = error
            } catch {
                failure = .failed
            }
        }
    }
}

// MARK: - You → LEVEL perk

struct LevelPerkSection: View {
    @AppStorage(LevelPerk.claimedKey, store: SharedStore.defaults)
    private var claimed = false
    @State private var showing = false

    var body: some View {
        VStack(alignment: .leading, spacing: DemoraSpace.cardGap) {
            SectionHeader(tr("LEVEL perk"))
            Button { showing = true } label: {
                HStack(spacing: DemoraSpace.s) {
                    Image("LevelWizardBadge")
                        .resizable()
                        .frame(width: 44, height: 44)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tr("Time Wizard for LEVEL"))
                            .demoraType(.body)
                            .foregroundStyle(Ink.ink)
                        Text(claimed
                             ? tr("Claimed in LEVEL")
                             : tr("A free outfit and badge in LEVEL, the fitness app. Only Demora users get it."))
                            .demoraType(.meta)
                            .foregroundStyle(Ink.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: DemoraSpace.xs)
                    Image(systemName: "chevron.forward")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Ink.inkSoft)
                        .accessibilityHidden(true)
                }
                .padding(DemoraSpace.cardPadding)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .paperCard(padding: 0)
        }
        .sheet(isPresented: $showing) {
            LevelPerkSheet(startAtClaim: false)
        }
    }
}
