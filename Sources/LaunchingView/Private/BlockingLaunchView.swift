//
//  BlockingLaunchView.swift
//
//
//  Created by SwiftMan on 2026/05/17.
//

import SwiftUI

@available(iOS 16.0, macOS 13, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
struct BlockingLaunchView: View {
  let kind: Launching.State.BlockingAlert.Kind
  let title: String
  let message: String
  let buttonTitle: String
  let linkURL: URL?
  let onButtonTapped: (URL?) -> Void

  var body: some View {
    ViewThatFits(in: .vertical) {
      content.fixedSize(horizontal: false, vertical: true)
      ScrollView {
        content
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(backgroundColor)
  }

  private var content: some View {
    VStack(spacing: 24) {
      VStack(spacing: 12) {
        Image(systemName: kind == .update ? "arrow.down.circle.fill" : "exclamationmark.triangle.fill")
          .font(.system(size: 44, weight: .semibold))
          .foregroundStyle(.tint)
          .accessibilityHidden(true)

        Text(title)
          .font(.title2)
          .fontWeight(.semibold)
          .accessibilityAddTraits(.isHeader)
          .multilineTextAlignment(.center)

        if !message.isEmpty {
          Text(message)
            .font(.body)
            .foregroundColor(.secondary)
            .multilineTextAlignment(kind == .notice ? .leading : .center)
        }
      }

      if let linkURL {
        Button {
          onButtonTapped(linkURL)
        } label: {
          Text(buttonTitle)
            .font(.headline)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .frame(maxWidth: 320)
      }
    }
    .frame(maxWidth: 480)
    .padding(24)
    .frame(maxWidth: .infinity)
  }

  private var backgroundColor: Color {
    #if os(iOS)
      Color(uiColor: .systemBackground)
    #elseif os(macOS)
      Color(nsColor: .windowBackgroundColor)
    #else
      Color.clear
    #endif
  }
}
