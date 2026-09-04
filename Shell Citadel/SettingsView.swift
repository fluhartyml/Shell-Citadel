//
//  SettingsView.swift
//  Shell Citadel
//
//  Simple by default, Advanced behind a disclosure.
//
//  The ordering is the argument: a customer with one Mac should be able to fill in
//  three fields and connect. Everything tmux-shaped is hidden until they choose
//  Attach, because a setting you cannot use is just a question you cannot answer.
//

import SwiftUI

struct SettingsView: View {
    @Binding var profile: ConnectionProfile
    @Binding var password: String

    /// Supplied when this form is editing a SAVED connection from the library, where
    /// committing has to be a deliberate act with a way to back out. Left nil when the
    /// form edits a tab's own live profile, which is bound directly and needs only "Done".
    var onSave: (() -> Void)? = nil
    var onCancel: (() -> Void)? = nil

    /// What the Port field is currently showing. See the note at the Port field.
    @State private var portText = "22"

    @Environment(\.dismiss) private var dismiss

    /// SSH user names cannot contain a space. Michael's saved Mac held his macOS *full*
    /// name — "Michael Fluharty" — instead of his short name, and the only symptom was a
    /// connection that never worked. A field that can be silently wrong deserves to say so.
    private var usernameLooksWrong: Bool {
        profile.username.contains(where: \.isWhitespace)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Name") {
                        TextField("My Mac", text: $profile.name)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Address") {
                        TextField("mac.local or 100.x.y.z", text: $profile.host)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                    }
                    // ⚠️ PLAIN TEXT, NOT A FORMATTED VALUE. 2026-09-04.
                    //
                    // This was TextField(value: $profile.port, format: .number). A
                    // formatter-bound field validates on every keystroke, so clearing it
                    // to type a new port leaves it momentarily empty — which is not a
                    // number — and the binding puts the old value straight back. From the
                    // outside the field simply refuses to change. Michael: "Port 22 doesnt
                    // let you tap it, it wont let you change from 22."
                    //
                    // Backing it with a String lets the field hold what is being typed,
                    // and the number is written back only when it parses in range.
                    LabeledContent("Port") {
                        TextField("22", text: $portText)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                            .onAppear { portText = String(profile.port) }
                            .onChange(of: portText) { _, new in
                                let digits = new.filter(\.isNumber)
                                if digits != new { portText = digits }
                                if let n = Int(digits), (1...65535).contains(n) {
                                    profile.port = n
                                }
                            }
                    }
                } header: {
                    Text("The machine")
                } footer: {
                    Text("A Mac, a Raspberry Pi, a server — anything running SSH. A name on your network, a Tailscale address, or an IP all work the same, so nothing changes when you leave the house.")
                }

                Section {
                    // .textContentType is what makes iOS offer AutoFill from the
                    // Passwords app. Michael's point, and a better answer than syncing
                    // anything ourselves: the credential is already saved on his
                    // devices, so the OS can fill it and this app stores nothing new.
                    // ⚠️ DO NOT PUT .textContentType BACK ON THESE TWO. 2026-09-04.
                    //
                    // .textContentType(.username) beside .textContentType(.password)
                    // makes iOS treat this pair as a login form and drive AutoFill.
                    // AutoFill takes the field over: the caret appears for a moment and
                    // is then taken away, and no typing lands. Michael, on the user name
                    // field: "i tab the box to type my name it has a cursor once and then
                    // it dissapears." The Address field above has no content type and has
                    // always typed fine — that contrast is what identified this.
                    //
                    // It went in on 2026-08-22 ("Let iOS fill the password — it is
                    // already saved"), which is why THREE rollbacks did not clear it:
                    // Sep 2, Aug 31 and the running iPhone builds all postdate the cause.
                    // The convenience cost him the ability to sign in at all.
                    LabeledContent("User name") {
                        TextField("your macOS account", text: $profile.username)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    LabeledContent("Password") {
                        SecureField("required", text: $password)
                            .multilineTextAlignment(.trailing)
                    }
                    if usernameLooksWrong {
                        Label(
                            "A user name cannot contain a space. This looks like your full name — SSH wants your short account name, the one your home folder is named after.",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.footnote)
                        .foregroundStyle(.orange)
                    }
                } header: {
                    Text("Sign in")
                } footer: {
                    Text("Tap the password field to fill it from Passwords. It is kept in this device's Keychain — never in iCloud, never in a backup. On a Mac, turn on Remote Login in System Settings → General → Sharing; on a Pi, make sure the SSH service is enabled.")
                }

                Section {
                    LabeledContent("Start in") {
                        TextField("home folder", text: $profile.startingDirectory)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                } header: {
                    Text("Starting folder")
                } footer: {
                    Text("Where commands begin. Leave it empty for your home folder. Changing folder with cd works from there, and is remembered between commands.")
                }

                Section("Mode") {
                    Picker("Mode", selection: $profile.mode) {
                        ForEach(ConnectionMode.allCases, id: \.self) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(profile.mode.explanation)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if profile.mode == .attach {
                    Section {
                        LabeledContent("Session") {
                            TextField("main", text: $profile.tmuxSession)
                                .multilineTextAlignment(.trailing)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        LabeledContent("Spoken text") {
                            TextField("~/session-output.txt", text: $profile.voicePath)
                        }
                        LabeledContent("Photo folder") {
                            // Where + -> a photograph lands on the far end, relative to
                            // its home directory. A setting rather than a constant
                            // because it creates a real directory on someone else's
                            // machine, and they should get to name it.
                            TextField("Uploads", text: $profile.uploadFolder)
                                .autocorrectionDisabled()
                                .multilineTextAlignment(.trailing)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                    } header: {
                    // ⚠️ ATTACH MODE ONLY, because direct mode never stamped and
                    // must never start. A coordinate glued to `ls -la` is corruption.
                    // "and place" came out 2026-08-31: the stamp no longer carries a
                    // coordinate, so the old label promised something it stopped doing.
                    // A settings label that overstates is worse than a vague one.
                    Toggle("Tag messages with time and device", isOn: $profile.stampMessages)
                    Text("Advanced")
                } footer: {
                        Text("Run `tmux ls` on that machine to see session names. The spoken-text file is whatever writes plain sentences there — an interactive session redraws its screen constantly, so it cannot be read aloud directly.")
                    }
                }

                AppearanceSettingsView()
            }
            .navigationTitle("Connection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let onCancel {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", role: .cancel, action: onCancel)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if let onSave {
                        Button("Save", action: onSave)
                            .disabled(!profile.isComplete)
                    } else {
                        Button("Done") { dismiss() }
                            .disabled(!profile.isComplete)
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var profile = ConnectionProfile()
    @Previewable @State var password = ""
    return SettingsView(profile: $profile, password: $password)
}
