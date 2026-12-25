import QtQuick
import qs.Common
import qs.Modules.Settings.Widgets

DesktopWidgetInstanceSettings {
    id: root

    backgroundOption: true

    readonly property var styles: ["card", "compact", "minimal"]
    readonly property var styleLabels: [I18n.tr("Card", "desktop widget background option"), I18n.tr("Compact"), I18n.tr("Minimal")]
    readonly property string style: cfg.style ?? "card"

    SettingsDropdownRow {
        text: I18n.tr("Style")
        options: root.styleLabels
        currentValue: root.styleLabels[Math.max(0, root.styles.indexOf(root.style))]
        onValueChanged: value => {
            const idx = root.styleLabels.indexOf(value);
            if (idx >= 0)
                root.updateConfig("style", root.styles[idx]);
        }
    }

    SettingsToggleRow {
        visible: root.style !== "minimal"
        text: I18n.tr("Show album art")
        checked: root.cfg.showAlbumArt ?? true
        onToggled: checked => root.updateConfig("showAlbumArt", checked)
    }

    SettingsToggleRow {
        text: I18n.tr("Show artist")
        checked: root.cfg.showArtist ?? true
        onToggled: checked => root.updateConfig("showArtist", checked)
    }

    SettingsToggleRow {
        visible: root.style !== "compact"
        text: I18n.tr("Show progress bar")
        checked: root.cfg.showProgress ?? true
        onToggled: checked => root.updateConfig("showProgress", checked)
    }

    SettingsToggleRow {
        text: I18n.tr("Show playback controls")
        checked: root.cfg.showControls ?? true
        onToggled: checked => root.updateConfig("showControls", checked)
    }

    SettingsToggleRow {
        text: I18n.tr("Hide when nothing is playing")
        checked: root.cfg.hideWhenIdle ?? false
        onToggled: checked => root.updateConfig("hideWhenIdle", checked)
    }
}
