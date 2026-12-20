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

	/// Matches the 44pt glass toolbar buttons on iOS/macOS 26.
	private var avatarSize: CGFloat {
		if #available(iOS 26, macOS 26, *) {
			44
		} else {
			32
		}
	}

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

	/// On iOS/macOS 26, the toolbar's shared Liquid Glass background stretches
	/// into a pill around the avatar. Hide it and show the avatar on its own,
	/// at the size of a standard glass toolbar button. The availability check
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
				VercelUserAvatarView(account: accountManager.selectedAccount, size: avatarSize)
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
