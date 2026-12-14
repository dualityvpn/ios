import SwiftUI
#if os(macOS)
import AppKit
#endif

struct LanguageSelectionView: View {
    @ObservedObject private var languageManager = ServicesDI.shared.languageManager
    @Environment(\.dismiss) private var dismiss
    @State private var showRestartAlert = false
    @State private var selectedLanguage: AppLanguage?
    @State private var searchText: String = ""

    private var filteredLanguages: [AppLanguage] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return AppLanguage.allCases }
        let needle = trimmed.lowercased()
        return AppLanguage.allCases.filter { language in
            language.displayName.lowercased().contains(needle)
                || language.nativeDisplayName.lowercased().contains(needle)
                || language.rawValue.lowercased().contains(needle)
        }
    }

    var body: some View {
        ScrollView {
            Spacer.fixedHeight(8)
            VStack(alignment: .leading, spacing: 16) {
                searchField
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(filteredLanguages, id: \.self) { language in
                        Button(action: {
                            if languageManager.currentLanguage != language {
                                selectedLanguage = language
                                showRestartAlert = true
                            }
                        }, label: {
                            LocationRowView(
                                content: HStack {
                                    Flag(isoCode: language.flagISOCode)
                                        .makeRectangularSmallImageFlag
                                    Spacer.fixedWidth(12)
                                    OneText(text: language.displayName, style: .bodyRegular)
                                        .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
                                    Spacer()
                                },
                                isLockedByPremium: false,
                                isSelected: languageManager.currentLanguage == language
                            )
                        })
                        .macOSButtonModifier()
                        .divided(condition: language != filteredLanguages.last)
                    }
                }
                Spacer()
            }
        }
        .padding(16)
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
        .navigationTitle(Loc.ChangeLanguage.title)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .alert(Loc.ChangeLanguage.RestartRequired.title, isPresented: $showRestartAlert) {
            Button(Loc.Common.cancel, role: .cancel) {
                selectedLanguage = nil
            }
            Button(Loc.ChangeLanguage.RestartRequired.restartNow) {
                applySelectedLanguage()
            }
        } message: {
            if let language = selectedLanguage {
                Text(Loc.ChangeLanguage.RestartRequired.message(language.nativeDisplayName))
            }
        }
#else
        // On macOS the view lives inside MenuBarExtra(.window). SwiftUI's `.alert`
        // presents a system window that steals focus, which dismisses the menu bar
        // popover and leaves MenuBarExtraAccess's isPresented binding stale — the
        // icon then appears "stuck" until clicked twice. Use the in-view overlay
        // alert instead so the popover stays alive.
        .alertView(
            isShowing: $showRestartAlert,
            title: Loc.ChangeLanguage.RestartRequired.title,
            description: selectedLanguage.map { Loc.ChangeLanguage.RestartRequired.message($0.nativeDisplayName) },
            buttons: [
                .init(title: Loc.Common.cancel, style: .cancel) {
                    selectedLanguage = nil
                },
                .init(title: Loc.ChangeLanguage.RestartRequired.restartNow, style: .primary) {
                    applySelectedLanguage()
                }
            ]
        )
#endif
    }

    private func applySelectedLanguage() {
        guard let language = selectedLanguage else { return }
        _ = languageManager.setLanguage(language)
#if os(macOS)
        relaunchApp()
#else
        exit(0)
#endif
    }

#if os(macOS)
    private func relaunchApp() {
        let bundleURL = Bundle.main.bundleURL
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-n", bundleURL.path]
        try? task.run()
        DispatchQueue.main.async {
            NSApp.terminate(nil)
        }
    }
#endif

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Asset.TextColor.grayNew.swiftUIColor)
            TextField("Search", text: $searchText)
                .font(OneStyle.bodyRegular.font)
                .textFieldStyle(.plain)
#if os(iOS)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
#endif
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Asset.TextColor.grayNew.swiftUIColor)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Asset.BackgroundColor.gray.swiftUIColor)
        )
    }
}

#Preview {
    LanguageSelectionView()
}
