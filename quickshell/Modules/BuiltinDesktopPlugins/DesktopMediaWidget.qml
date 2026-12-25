import QtQuick
import Quickshell.Services.Mpris
import qs.Common
import qs.Services
import qs.DCommon.Widgets

Item {
    id: root

    property real widgetWidth: 320
    property real widgetHeight: 132
    property real defaultWidth: 320
    property real defaultHeight: 132
    property real minWidth: style === "compact" ? 200 : 220
    property real minHeight: style === "compact" ? 56 : 96

    property string instanceId: ""
    property var instanceData: null

    readonly property var cfg: instanceData?.config ?? ({})
    readonly property string style: cfg.style ?? "card"
    readonly property string background: cfg.background ?? (style === "minimal" ? "none" : "card")
    readonly property real transparency: cfg.transparency ?? 0.85
    readonly property bool showAlbumArt: cfg.showAlbumArt ?? true
    readonly property bool showControls: cfg.showControls ?? true
    readonly property bool showProgress: cfg.showProgress ?? true
    readonly property bool showArtist: cfg.showArtist ?? true
    readonly property bool hideWhenIdle: cfg.hideWhenIdle ?? false

    readonly property var player: MprisController.activePlayer
    readonly property bool hasMedia: !!player && (MprisController.stableTitle !== "" || (player.trackTitle ?? "") !== "")
    readonly property bool playing: player?.playbackState === MprisPlaybackState.Playing
    readonly property string title: MprisController.stableTitle || player?.trackTitle || I18n.tr("Nothing playing")
    readonly property string artist: MprisController.stableArtist || player?.trackArtist || ""
    readonly property string artUrl: TrackArtService.resolvedArtUrl || player?.trackArtUrl || ""
    readonly property real trackLength: MprisController.activePlayerStableLength || player?.length || 0
    readonly property real trackPosition: player?.position ?? 0
    readonly property real progress: trackLength > 0 ? Math.max(0, Math.min(1, trackPosition / trackLength)) : 0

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

    readonly property bool wantsPosition: visible && enabled && (Window.window?.visible ?? false) && showProgress && style !== "compact" && playing
    property bool _positionRefHeld: false

    function syncPositionRef() {
        if (wantsPosition && !_positionRefHeld) {
            MprisController.addPositionRef();
            _positionRefHeld = true;
        } else if (!wantsPosition && _positionRefHeld) {
            MprisController.removePositionRef();
            _positionRefHeld = false;
        }
    }

    onWantsPositionChanged: syncPositionRef()
    Component.onCompleted: syncPositionRef()
    Component.onDestruction: {
        if (_positionRefHeld) {
            MprisController.removePositionRef();
            _positionRefHeld = false;
        }
    }

    enabled: instanceData?.enabled ?? true
    visible: !hideWhenIdle || hasMedia

    Rectangle {
        anchors.fill: parent
        visible: root.background === "card"
        radius: root.style === "compact" ? Math.min(Theme.cornerRadiusXL, height / 2) : Theme.cornerRadiusXL
        color: Theme.withAlpha(Theme.hostSurface, root.transparency)
    }

    Row {
        id: cardRow
        anchors.fill: parent
        anchors.margins: root.style === "compact" ? Theme.spacingS : Theme.spacingM
        spacing: Theme.spacingM

        Rectangle {
            id: artFrame
            visible: root.showAlbumArt && root.style !== "minimal"
            width: Math.max(Theme.iconSizeLarge, parent.height)
            height: width
            radius: root.style === "compact" ? width / 2 : Theme.cornerRadiusM
            color: Theme.surfaceContainerHigh
            clip: true
            anchors.verticalCenter: parent.verticalCenter

            Image {
                anchors.fill: parent
                source: root.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                visible: status === Image.Ready
            }

            DIcon {
                anchors.centerIn: parent
                name: "music_note"
                size: Math.min(Theme.iconSizeMedium, artFrame.width * 0.5)
                color: root.accentColor
                visible: root.artUrl === ""
            }
        }

        Column {
            id: infoCol
            width: Math.max(0, parent.width - (artFrame.visible ? artFrame.width + parent.spacing : 0) - (compactControls.visible ? compactControls.width + parent.spacing : 0))
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacingXS

            StyledText {
                width: parent.width
                text: root.title
                font.pixelSize: root.style === "compact" ? Theme.fontSizeMedium : Theme.fontSizeLarge
                font.weight: Theme.fontWeightMedium
                color: Theme.surfaceText
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            StyledText {
                width: parent.width
                visible: root.showArtist && root.artist !== "" && (root.style !== "compact" || root.widgetHeight >= 64)
                text: root.artist
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Rectangle {
                visible: root.showProgress && root.style !== "compact" && root.trackLength > 0
                width: parent.width
                height: Theme.spacingXXS + Theme.dividerWidth
                radius: height / 2
                color: Theme.withAlpha(root.accentColor, 0.22)

                Rectangle {
                    width: parent.width * root.progress
                    height: parent.height
                    radius: height / 2
                    color: root.accentColor
                }
            }

            Row {
                visible: root.showControls && root.style !== "compact"
                spacing: Theme.spacingXS

                DActionButton {
                    buttonSize: Theme.iconSizeLarge
                    iconName: "skip_previous"
                    iconSize: Theme.iconSizeSmall
                    iconColor: Theme.surfaceText
                    enabled: !!root.player && (root.player.canGoPrevious ?? false)
                    onClicked: MprisController.previous()
                }

                DActionButton {
                    buttonSize: Theme.iconSizeLarge
                    iconName: root.playing ? "pause" : "play_arrow"
                    iconSize: Theme.iconSizeMedium
                    iconColor: root.accentColor
                    enabled: !!root.player
                    onClicked: MprisController.playPause()
                }

                DActionButton {
                    buttonSize: Theme.iconSizeLarge
                    iconName: "skip_next"
                    iconSize: Theme.iconSizeSmall
                    iconColor: Theme.surfaceText
                    enabled: !!root.player && (root.player.canGoNext ?? false)
                    onClicked: MprisController.next()
                }
            }
        }

        Row {
            id: compactControls
            visible: root.showControls && root.style === "compact"
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacingXXS

            DActionButton {
                buttonSize: Theme.iconSizeMedium + Theme.spacingXS
                iconName: root.playing ? "pause" : "play_arrow"
                iconSize: Theme.iconSizeSmall
                iconColor: root.accentColor
                enabled: !!root.player
                onClicked: MprisController.playPause()
            }

            DActionButton {
                buttonSize: Theme.iconSizeMedium + Theme.spacingXS
                iconName: "skip_next"
                iconSize: Theme.iconSizeSmall
                iconColor: Theme.surfaceText
                enabled: !!root.player && (root.player.canGoNext ?? false)
                onClicked: MprisController.next()
            }
        }
    }
}
