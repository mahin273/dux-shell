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
        text: I18n.tr("Show condition")
        checked: root.cfg.showCondition ?? true
        onToggled: checked => root.updateConfig("showCondition", checked)
    }

    SettingsToggleRow {
        visible: root.style !== "compact"
        text: I18n.tr("Show city")
        checked: root.cfg.showCity ?? true
        onToggled: checked => root.updateConfig("showCity", checked)
    }

    SettingsToggleRow {
        visible: root.style !== "compact"
        text: I18n.tr("Show humidity and wind")
        checked: root.cfg.showDetails ?? true
        onToggled: checked => root.updateConfig("showDetails", checked)
    }
}
