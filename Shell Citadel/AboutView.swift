//
//  AboutView.swift
//  Shell Citadel
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    /// Starts the demonstration in the terminal behind this sheet.
    ///
    /// ⚠️ WHY DEMO MOVED HERE, 2026-08-31. It sat in the toolbar pill beside Disconnect,
    /// which gave a control you use ONCE the same permanent prime space as the one that
    /// ends your session. Michael: "the main screen is getting cluttered… I like moving
    /// the demo to the i."
    ///
    /// It also removes a real hazard rather than only tidying: Demo REPLACES what is on
    /// screen, and it was one thumb-width from Disconnect. Two destructive-feeling
    /// controls side by side in a pill on a phone is a mis-tap waiting to happen.
    var onStartDemo: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Shell Citadel")
                        .font(.title2.weight(.semibold))
                    Text("A terminal you talk to.")
                        .foregroundStyle(.secondary)
                }

                if let onStartDemo {
                    Section {
                        Button("Run the demonstration") {
                            dismiss()
                            onStartDemo()
                        }
                    } footer: {
                        // Says what it costs, because the last version of this button
                        // destroyed the transcript and he lost a reply he was reading.
                        // It no longer does — the screen is given back when the demo
                        // ends — and saying so is what makes the button safe to press.
                        Text("Walks through the setup with nothing connected. Your conversation is put back when it finishes.")
                    }
                }

                Section("Not official") {
                    Text(Attribution.disclaimer)
                }

                Section("Built with") {
                    ForEach(Attribution.components) { component in
                        NavigationLink {
                            LicenseView(component: component)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(component.name)
                                Text("\(component.holder) · \(component.license)")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

                // ⚠️ WHICH BUILD IS THIS? — added 2026-09-04, a diagnostic, not decoration.
                // Every build of this app called itself "1.0 (1)", so a working iPad and
                // three broken iPhones could not be told apart. A full day went into
                // guessing at a difference the app could have simply stated.
                // Selectable on purpose — the point is reading it back to someone who
                // cannot see the screen.
                Section {
                    LabeledContent("Version", value: Self.marketingVersion)
                    LabeledContent("Build", value: Self.buildNumber)
                    LabeledContent("Commit", value: BuildStamp.commit)
                    LabeledContent("Built", value: BuildStamp.built)
                } header: {
                    Text("Build")
                } footer: {
                    Text("The build number counts commits, so it only ever goes up. It is the same number Xcode and App Store Connect show, and it points at the commit beside it.")
                }
                .textSelection(.enabled)
                .font(.system(.footnote, design: .monospaced))

            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    /// The marketing version — `1.0`. What a customer would call the release.
    static var marketingVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    }

    /// The build number — the repository's commit count.
    ///
    /// ⚠️ THE SAME STRING XCODE AND APP STORE CONNECT SHOW, on purpose. It counts
    /// commits, so it only ever goes up — which is what App Store Connect requires
    /// of every upload, and what a hash could never promise.
    static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
    }
}

struct LicenseView: View {
    let component: Attribution.Component

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Link(component.url, destination: URL(string: component.url)!)
                Text(component.text)
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle(component.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    AboutView()
}
