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

	/// The account switcher isn't a navigation action, so on iOS it goes at
	/// the leading edge of the top bar rather than in the `.navigation` slot.
	private var avatarPlacement: ToolbarItemPlacement {
		#if os(iOS)
			.topBarLeading
		#else
			.navigation
		#endif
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
	/// into a pill around the avatar. Hide it and draw a thin circular glass
	/// ring around the avatar instead, at the size of a standard glass toolbar
	/// button. The availability check lives in a `ViewBuilder` (which supports
	/// `if #available`) rather than in the toolbar builder.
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
		ToolbarItem(placement: avatarPlacement) {
			Button {
				presentAccountManagementView = true
			} label: {
				accountAvatarLabel
					.accessibilityLabel("Manage accounts")
			}
			.buttonBorderShape(.circle)
		}
	}

	@ViewBuilder
	private var accountAvatarLabel: some View {
		if #available(iOS 26, macOS 26, *) {
			// 38pt avatar + 3pt ring = 44pt, the size of a glass toolbar button.
			VercelUserAvatarView(account: accountManager.selectedAccount, size: 38)
				.padding(3)
				.glassEffect(.regular.interactive(), in: .circle)
		} else {
			VercelUserAvatarView(account: accountManager.selectedAccount)
		}
	}
}

extension View {
	func withAccountSwitcher() -> some View {
		modifier(WithAccountSwitcherModifier())
	}
}
