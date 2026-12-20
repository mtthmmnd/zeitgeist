//
//  View+withAccountSwitcher.swift
//  Zeitgeist
//
//  Created by Daniel Eden on 14/01/2026.
//

import SwiftUI

struct WithAccountSwitcherModifier: ViewModifier {
	@Environment(AccountManager.self) private var accountManager

	@State private var presentSettingsView = false
	@State private var presentAccountManagementView = false

	func body(content: Content) -> some View {
		withAccountAvatarToolbarItem(content)
			.toolbar {
				ToolbarItem(placement: .secondaryAction) {
					Button("Settings", systemImage: "gearshape") {
						presentSettingsView = true
					}
				}
			}
			.sheet(isPresented: $presentSettingsView) {
				NavigationStack {
					SettingsView()
				}
			}
			.sheet(isPresented: $presentAccountManagementView) {
				AccountManagementView()
					.presentationDetents([.medium, .large])
			}
	}

	/// On iOS/macOS 26, hides the shared Liquid Glass background behind the
	/// avatar so only the circular avatar is shown. The availability check
	/// lives in a `ViewBuilder` (which supports `if #available`) rather than
	/// in the toolbar builder.
	@ViewBuilder
	private func withAccountAvatarToolbarItem(_ content: Content) -> some View {
		if #available(iOS 26, macOS 26, *) {
			content.toolbar {
				accountAvatarToolbarItem
					.sharedBackgroundVisibility(.hidden)
			}
		} else {
			content.toolbar {
				accountAvatarToolbarItem
			}
		}
	}

	private var accountAvatarToolbarItem: some ToolbarContent {
		ToolbarItem(placement: .navigation) {
			Button {
				presentAccountManagementView = true
			} label: {
				VercelUserAvatarView(account: accountManager.selectedAccount)
					.accessibilityLabel("Manage accounts")
			}
			.buttonBorderShape(.circle)
		}
	}
}

extension View {
	func withAccountSwitcher() -> some View {
		modifier(WithAccountSwitcherModifier())
	}
}
