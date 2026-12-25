import QtQuick
import qs.Common
import qs.Services
import qs.DCommon.Widgets

Item {
    id: root

    property real widgetWidth: 260
    property real widgetHeight: 140
    property real defaultWidth: 260
    property real defaultHeight: 140
    property real minWidth: style === "compact" ? 150 : 180
    property real minHeight: style === "compact" ? 56 : 100

    property string instanceId: ""
    property var instanceData: null

    readonly property var cfg: instanceData?.config ?? ({})
    readonly property string style: cfg.style ?? "card"
    readonly property string background: cfg.background ?? (style === "minimal" ? "none" : "card")
    readonly property real transparency: cfg.transparency ?? 0.85
    readonly property bool showCity: cfg.showCity ?? true
    readonly property bool showCondition: cfg.showCondition ?? true
    readonly property bool showDetails: cfg.showDetails ?? true

    readonly property var weather: WeatherService.weather
    readonly property bool available: weather?.available ?? false
    readonly property real tempValue: SettingsData.useFahrenheit ? (weather?.tempF ?? 0) : (weather?.temp ?? 0)
    readonly property string tempUnit: SettingsData.useFahrenheit ? "°F" : "°C"
    readonly property string tempText: available ? `${Math.round(tempValue)}${tempUnit}` : "--°"
    readonly property string iconName: available ? WeatherService.getWeatherIcon(weather.wCode, weather.isDay) : "cloud_off"
    readonly property string conditionText: available ? WeatherService.getWeatherCondition(weather.wCode) : I18n.tr("No data")
    readonly property string cityText: weather?.city ?? ""

    readonly property color accentColor: {
        switch (cfg.colorMode) {
        case "secondary":
            return Theme.secondary;
        case "custom":
            return cfg.customColor ?? Theme.primary;
        default:
            return Theme.primary;
        }
    }

    enabled: instanceData?.enabled ?? true

    Component.onCompleted: WeatherService.addRef()
    Component.onDestruction: WeatherService.removeRef()

    Rectangle {
        anchors.fill: parent
        visible: root.background === "card"
        radius: root.style === "compact" ? Math.min(Theme.cornerRadiusXL, height / 2) : Theme.cornerRadiusXL
        color: Theme.withAlpha(Theme.hostSurface, root.transparency)
    }

    Column {
        anchors.fill: parent
        anchors.margins: root.style === "compact" ? Theme.spacingS : Theme.spacingM
        spacing: Theme.spacingS

        Row {
            width: parent.width
            spacing: Theme.spacingM

            DIcon {
                name: root.iconName
                size: root.style === "compact" ? Theme.iconSizeLarge : Theme.iconSizeLarge + Theme.spacingM
                color: root.accentColor
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                width: Math.max(0, parent.width - (root.style === "compact" ? Theme.iconSizeLarge : Theme.iconSizeLarge + Theme.spacingM) - parent.spacing)
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.spacingXXS

                StyledText {
                    width: parent.width
                    text: root.tempText
                    font.pixelSize: root.style === "compact" ? Theme.fontSizeLarge : Theme.fontSizeLarge * 1.5
                    font.weight: Theme.fontWeightMedium
                    color: Theme.surfaceText
                    elide: Text.ElideRight
                }

                StyledText {
                    width: parent.width
                    visible: root.showCondition
                    text: root.conditionText
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    elide: Text.ElideRight
                }

                StyledText {
                    width: parent.width
                    visible: root.showCity && root.cityText !== "" && root.style !== "compact"
                    text: root.cityText
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    elide: Text.ElideRight
                }
            }
        }

        Row {
            visible: root.showDetails && root.available && root.style !== "compact"
            width: parent.width
            spacing: Theme.spacingM

            Row {
                spacing: Theme.spacingXXS
                visible: (root.weather?.humidity ?? 0) > 0

                DIcon {
                    name: "water_drop"
                    size: Theme.iconSizeSmall
                    color: root.accentColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                StyledText {
                    text: `${Math.round(root.weather.humidity)}%`
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                spacing: Theme.spacingXXS
                visible: (root.weather?.wind ?? "") !== ""

                DIcon {
                    name: "air"
                    size: Theme.iconSizeSmall
                    color: root.accentColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                StyledText {
                    text: root.weather.wind
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.surfaceVariantText
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
