// Прозрачный фон notch: только кольца без сплошной чёрной подложки (macOS 15 solid fallback).
// Маркер в бинарнике: wowbae/codenotch:transparent-notch-bg:v1

import Foundation

enum NotchWowbaePatches {
    /// Для `install-codenotch-cursor-patch.sh` (`strings | grep`).
    static let transparentNotchMarker = "wowbae/codenotch:transparent-notch-bg:v1"

    /// Главный рубильник в исходниках: `false` + пересборка → stock-чёрная таблетка.
    static let transparentNotchBackgroundDefault = true

    private static let userDefaultsKey = "wowbae.transparentNotchBackground"

    /// Отключить без пересборки: `defaults write com.vinz.codenotch wowbae.transparentNotchBackground -bool false`
    static var transparentNotchBackground: Bool {
        guard transparentNotchBackgroundDefault else { return false }
        guard transparentNotchMarker.hasPrefix("wowbae/codenotch:transparent-notch-bg") else { return false }
        if UserDefaults.standard.object(forKey: userDefaultsKey) != nil {
            return UserDefaults.standard.bool(forKey: userDefaultsKey)
        }
        return true
    }

    /// Нужно ли скрыть заливку `Palette.notch` (как у glass на macOS 26).
    static func hidesSolidNotchFill(glassy: Bool, dock: Bool, drawsMergedNotch: Bool) -> Bool {
        glassy || dock || drawsMergedNotch || transparentNotchBackground
    }
}