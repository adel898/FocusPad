// Core/Workspace/ClipboardHelper.swift
import Foundation
import UIKit

@MainActor
enum ClipboardHelper {
    static func setString(_ value: String) {
        UIPasteboard.general.string = value
    }
}
