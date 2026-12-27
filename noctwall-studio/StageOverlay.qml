import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: studio
    property var api: null

    readonly property bool isOpen: studio.api ? studio.api.studioOpen : false
    readonly property bool isEditorOpen: studio.api ? studio.api.editorOpen : false
    readonly property color accentCol: studio.api ? studio.api.activeAccent : "#7aa2f7"
    readonly property var cfg: studio.api ? studio.api.cfg : ({})
    readonly property var car: (studio.cfg && studio.cfg.carousel) ? studio.cfg.carousel : ({})
    readonly property var trn: (studio.cfg && studio.cfg.transitions) ? studio.cfg.transitions : ({})
    readonly property var pth: (studio.cfg && studio.cfg.paths) ? studio.cfg.paths : ({})
    readonly property var enabledList: (studio.cfg && studio.cfg.plugins && Array.isArray(studio.cfg.plugins.enabled))
        ? studio.cfg.plugins.enabled
        : ["noctwall-openrgb", "noctwall-studio"]

    // Match the exact vertical geometry of the central dark backdrop band
    readonly property real carH: (studio.car && studio.car.height !== undefined) ? Number(studio.car.height) : 560
    readonly property real blurPad: studio.isEditorOpen
        ? ((studio.car && studio.car.blurEditorPadding !== undefined) ? Number(studio.car.blurEditorPadding) : 240)
        : ((studio.car && studio.car.blurPadding !== undefined) ? Number(studio.car.blurPadding) : 96)
    readonly property real bandH: studio.carH + studio.blurPad
    readonly property real bandBottomY: (studio.height + studio.bandH) / 2

    property bool savedFlash: false
    property bool sliderDragging: false
    onIsOpenChanged: if (!isOpen) sliderDragging = false
    property string actionFeedback: ""

    readonly property string activeFgMode: (studio.trn && studio.trn.fgMode) ? studio.trn.fgMode : "random"
    readonly property string activeGenMode: (studio.trn && studio.trn.genMode) ? studio.trn.genMode : "random"
    readonly property var modeMeta: ({
        perfil:   { title: "Perfil",      duration: 2000, p1: { label: "Contour Width",  def: 1.5,   min: 0.5,   max: 6.0,   step: 0.1,   dec: 1, suf: " px" }, p2: { label: "Subject Zoom",    def: 0.03,  min: 0.0,   max: 0.15,  step: 0.005, dec: 3, suf: "" }, p3: { label: "Ink Opacity",     def: 0.75, min: 0.0,  max: 1.0,  step: 0.05, dec: 2, suf: "" } },
        parallax: { title: "2.5D Pop",    duration: 2000, p1: { label: "Pop Zoom Scale", def: 0.07,  min: 0.0,   max: 0.25,  step: 0.01,  dec: 2, suf: "" },    p2: { label: "Drop Shadow",     def: 0.55,  min: 0.0,   max: 1.0,   step: 0.05,  dec: 2, suf: "" }, p3: { label: "Rim Glow",        def: 0.75, min: 0.0,  max: 2.0,  step: 0.05, dec: 2, suf: "" } },
        aura:     { title: "Aura Wave",   duration: 2000, p1: { label: "Aura Spread",    def: 0.04,  min: 0.01,  max: 0.25,  step: 0.01,  dec: 2, suf: "" },    p2: { label: "Aura Intensity",  def: 0.90,  min: 0.0,   max: 2.5,   step: 0.05,  dec: 2, suf: "" }, p3: { label: "Subject Zoom",    def: 0.02, min: 0.0,  max: 0.15, step: 0.005,dec: 3, suf: "" } },
        prism:    { title: "Prism Cut",   duration: 1900, p1: { label: "RGB Split",      def: 26.0,  min: 0.0,   max: 120.0, step: 2.0,   dec: 0, suf: " px" }, p2: { label: "Curtain Tilt",    def: 0.00,  min: -1.0,  max: 1.0,   step: 0.05,  dec: 2, suf: "" }, p3: { label: "Edge Flash",      def: 0.60, min: 0.0,  max: 2.0,  step: 0.05, dec: 2, suf: "" } },
        eclipse:  { title: "Studio Veil", duration: 2100, p1: { label: "Veil Angle",     def: 0.35,  min: -1.0,  max: 1.0,   step: 0.05,  dec: 2, suf: "" },    p2: { label: "Reveal Delay",    def: 0.55,  min: 0.15,  max: 0.80,  step: 0.05,  dec: 2, suf: "" }, p3: { label: "Outline Pulse",   def: 0.80, min: 0.0,  max: 2.0,  step: 0.05, dec: 2, suf: "" } },
        contagio: { title: "Contagio",    duration: 1800, p1: { label: "Ember Trail",    def: 0.05,  min: 0.01,  max: 0.20,  step: 0.01,  dec: 2, suf: "" },    p2: { label: "Burn Glow",       def: 0.65,  min: 0.0,   max: 2.0,   step: 0.05,  dec: 2, suf: "" }, p3: { label: "Zoom Drift",      def: 0.025,min: 0.0,  max: 0.12, step: 0.005,dec: 3, suf: "" } },
        iris:     { title: "Radial Iris", duration: 1700, p1: { label: "Refraction",     def: 0.012, min: 0.0,   max: 0.060, step: 0.002, dec: 3, suf: "" },    p2: { label: "Wave Ring Glow",  def: 0.55,  min: 0.0,   max: 2.0,   step: 0.05,  dec: 2, suf: "" }, p3: { label: "Centre Scatter",  def: 0.28, min: 0.0,  max: 0.50, step: 0.02, dec: 2, suf: "" } },
        curtain:  { title: "Light Sweep", duration: 1700, p1: { label: "Sweep Angle",    def: 0.35,  min: -1.0,  max: 1.0,   step: 0.05,  dec: 2, suf: "" },    p2: { label: "Beam Glow",       def: 0.60,  min: 0.0,   max: 2.0,   step: 0.05,  dec: 2, suf: "" }, p3: { label: "Edge Softness",   def: 0.075,min: 0.01, max: 0.25, step: 0.01, dec: 3, suf: "" } },
        mosaic:   { title: "Mosaic",      duration: 1800, p1: { label: "Tile Size",      def: 28.0,  min: 8.0,   max: 120.0, step: 2.0,   dec: 0, suf: " px" }, p2: { label: "Horizontal Sweep",def: 0.35,  min: 0.0,   max: 1.0,   step: 0.05,  dec: 2, suf: "" }, p3: { label: "Tile Flash",      def: 1.00, min: 0.0,  max: 2.5,  step: 0.05, dec: 2, suf: "" } },
        luma:     { title: "Luma Flow",   duration: 1800, p1: { label: "Luma Weight",    def: 0.65,  min: 0.0,   max: 1.0,   step: 0.05,  dec: 2, suf: "" },    p2: { label: "Edge Softness",   def: 0.04,  min: 0.01,  max: 0.25,  step: 0.01,  dec: 2, suf: "" }, p3: { label: "Shadow Priority", def: 0.00, min: 0.0,  max: 1.0,  step: 0.05, dec: 2, suf: "" } }
    })

    function setModeParam(modeKey, paramKey, val) {
        if (!studio.api) return
        let modes = (studio.trn && studio.trn.modes) ? JSON.parse(JSON.stringify(studio.trn.modes)) : {}
        if (!modes[modeKey]) modes[modeKey] = {}
        modes[modeKey][paramKey] = val
        studio.api.updateConfigSection("transitions", { modes: modes })
    }

    function resetModeParams(modeKey) {
        if (!studio.api) return
        const m = studio.modeMeta[modeKey]
        if (!m) return
        let modes = (studio.trn && studio.trn.modes) ? JSON.parse(JSON.stringify(studio.trn.modes)) : {}
        modes[modeKey] = { duration: m.duration, p1: m.p1.def, p2: m.p2.def, p3: m.p3.def }
        studio.api.updateConfigSection("transitions", { modes: modes })
    }

    function setParam(section, key, val) {
        if (!studio.api) return
        let patch = {}
        patch[key] = val
        studio.api.updateConfigSection(section, patch)
    }


    // --- palette options shared by Studio drawer and carousel panel ---
    property var communityPalettes: []
    readonly property string paletteEngine: (studio.cfg && studio.cfg.palette && studio.cfg.palette.engine) ? studio.cfg.palette.engine : "noctalia"
    readonly property bool paletteOnCarousel: !!(studio.cfg && studio.cfg.palette && studio.cfg.palette.showOnCarousel)

    function paletteKey(engine) {
        return engine === "noctalia" ? "noctaliaScheme"
             : engine === "matugen" ? "matugenScheme"
             : engine === "pywal" ? "pywalBackend" : "wallustPalette"
    }
    function paletteDefault(engine) {
        return engine === "noctalia" ? "previous"
             : engine === "matugen" ? "scheme-tonal-spot"
             : engine === "pywal" ? "wal" : "auto"
    }
    function paletteLabel(engine) {
        return engine === "noctalia" ? "Wallpaper scheme (Noctalia)"
             : engine === "matugen" ? "Scheme (matugen)"
             : engine === "pywal" ? "Backend (pywal)" : "Palette (wallust)"
    }
    function paletteOptions(engine) {
        if (engine === "noctalia") {
            let opts = [
                {key:"previous",       label:"Previous (restore)"},
                {key:"vibrant",        label:"Vibrant"},
                {key:"faithful",       label:"Faithful"},
                {key:"soft",           label:"Soft"},
                {key:"muted",          label:"Muted"},
                {key:"dysfunctional",  label:"Dysfunctional"},
                {key:"m3-tonal-spot",  label:"M3 Tonal Spot"},
                {key:"m3-content",     label:"M3 Content"},
                {key:"m3-fruit-salad", label:"M3 Fruit Salad"},
                {key:"m3-rainbow",     label:"M3 Rainbow"},
                {key:"m3-monochrome",  label:"M3 Monochrome"}
            ]
            for (let i = 0; i < studio.communityPalettes.length; i++)
                opts.push({key: "community:" + studio.communityPalettes[i],
                           label: "Community: " + studio.communityPalettes[i]})
            return opts
        }
        if (engine === "matugen") return [
            {key:"scheme-tonal-spot", label:"Tonal Spot"},
            {key:"scheme-vibrant",    label:"Vibrant"},
            {key:"scheme-expressive", label:"Expressive"},
            {key:"scheme-fidelity",   label:"Fidelity"},
            {key:"scheme-content",    label:"Content"},
            {key:"scheme-neutral",    label:"Neutral"},
            {key:"scheme-monochrome", label:"Monochrome"},
            {key:"scheme-rainbow",    label:"Rainbow"},
            {key:"scheme-fruit-salad",label:"Fruit Salad"},
            {key:"scheme-smart",      label:"Smart"}
        ]
        if (engine === "pywal") return [
            {key:"wal",              label:"wal (default)"},
            {key:"colorthief",       label:"colorthief"},
            {key:"fast_colorthief",  label:"fast_colorthief"},
            {key:"modern_colorthief",label:"modern_colorthief"},
            {key:"okthief",          label:"okthief"},
            {key:"colorz",           label:"colorz"},
            {key:"haishoku",         label:"haishoku"},
            {key:"schemer2",         label:"schemer2"},
            {key:"random",           label:"Random"}
        ]
        return [
            {key:"auto",             label:"Auto (by mode)"},
            {key:"dark16",           label:"Dark16"},
            {key:"darkcomp16",       label:"DarkComp16"},
            {key:"ansidark16",       label:"AnsiDark16"},
            {key:"harddark16",       label:"HardDark16"},
            {key:"harddarkcomp16",   label:"HardDarkComp16"},
            {key:"softdark16",       label:"SoftDark16"},
            {key:"softdarkcomp16",   label:"SoftDarkComp16"},
            {key:"light16",          label:"Light16"},
            {key:"lightcomp16",      label:"LightComp16"},
            {key:"softlight16",      label:"SoftLight16"},
            {key:"softlightcomp16",  label:"SoftLightComp16"}
        ]
    }

    // Apply the configured palette to the current wallpaper right away,
    // without waiting for a wallpaper change. Config must be saved first:
    // the tool reads config.json from disk.
    function applyPaletteNow() {
        if (!studio.api) return
        const wp = studio.api.currentWallPath || studio.api.centeredWallPath
        if (!wp) return
        Quickshell.execDetached(["sh", "-c",
            'exec python3 "$HOME/.local/bin/noctwall-palette" "$1"',
            "noctwall-palette", wp])
    }

    Process {
        id: communityProc
        command: ["sh", "-c", "ls -1 \"$HOME/.local/state/noctalia/community-palettes\" 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                let names = []
                const lines = text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    let n = lines[i].trim()
                    if (n.endsWith(".json")) {
                        try { n = decodeURIComponent(n.slice(0, -5)) } catch (e) { n = n.slice(0, -5) }
                        if (n) names.push(n)
                    }
                }
                names.sort()
                studio.communityPalettes = names
            }
        }
    }
    Component.onCompleted: communityProc.running = true

    function togglePlugin(pluginId) {
        if (!studio.api) return
        let list = studio.enabledList.slice()
        const idx = list.indexOf(pluginId)
        if (idx >= 0) list.splice(idx, 1)
        else list.push(pluginId)
        if (list.indexOf("noctwall-studio") < 0) list.push("noctwall-studio")
        studio.api.updateConfigSection("plugins", { enabled: list })
    }

    Timer {
        id: savedTimer
        interval: 1500
        onTriggered: studio.savedFlash = false
    }

    Timer {
        id: actionTimer
        interval: 2200
        onTriggered: studio.actionFeedback = ""
    }

    component SectionHeader: Text {
        color: studio.accentCol
        font.pixelSize: 11
        font.weight: Font.Bold
        font.letterSpacing: 0.8
        topPadding: 6
    }

    component ToggleRow: Row {
        id: tRow
        property string label: ""
        property bool checked: false
        signal toggled()

        width: parent ? parent.width : 308
        height: 24

        Text {
            width: parent.width - pill.width
            anchors.verticalCenter: parent.verticalCenter
            text: tRow.label
            color: "#cfd5e6"
            font.pixelSize: 11
        }
        Rectangle {
            id: pill
            width: 38
            height: 20
            radius: 10
            anchors.verticalCenter: parent.verticalCenter
            color: tRow.checked ? studio.accentCol : "#262a36"
            Rectangle {
                width: 14
                height: 14
                radius: 7
                y: 3
                x: tRow.checked ? 21 : 3
                color: "#ffffff"
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }
            MouseArea {
                anchors.fill: parent
                preventStealing: true
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tRow.toggled()
            }
        }
    }

    component SliderRow: Column {
        id: sRow
        property string label: ""
        property string sectionName: "carousel"
        property string keyName: ""
        property real defaultVal: 0
        property real minVal: 0
        property real maxVal: 100
        property real stepSize: 1
        property int decimals: 0
        property string suffix: ""

        readonly property real currentVal: {
            const sec = studio.cfg ? studio.cfg[sRow.sectionName] : null
            const v = (sec && sec[sRow.keyName] !== undefined) ? Number(sec[sRow.keyName]) : sRow.defaultVal
            return isNaN(v) ? sRow.defaultVal : v
        }
        readonly property real ratio: Math.max(0, Math.min(1, (sRow.currentVal - sRow.minVal) / Math.max(0.000001, sRow.maxVal - sRow.minVal)))

        width: parent ? parent.width : 308
        spacing: 5

        Row {
            width: parent.width
            Text {
                width: parent.width - valTxt.implicitWidth
                text: sRow.label
                color: "#cfd5e6"
                font.pixelSize: 11
            }
            Text {
                id: valTxt
                text: sRow.currentVal.toFixed(sRow.decimals) + sRow.suffix
                color: "#ffffff"
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }

        Item {
            id: track
            width: parent.width
            height: 18

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 4
                radius: 2
                color: "#262a36"

                Rectangle {
                    width: knob.x + knob.width / 2
                    height: parent.height
                    radius: 2
                    color: studio.accentCol
                }
            }

            Rectangle {
                id: knob
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14
                radius: 7
                color: "#ffffff"
                border.width: 2
                border.color: studio.accentCol
                x: sRow.ratio * Math.max(1, track.width - width)
            }

            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -6
                anchors.bottomMargin: -4
                preventStealing: true
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                function applyMouse(mx) {
                    const usable = Math.max(1, track.width - knob.width)
                    const r = Math.max(0, Math.min(1, (mx - knob.width / 2) / usable))
                    const raw = sRow.minVal + r * (sRow.maxVal - sRow.minVal)
                    const stepped = Math.round(raw / sRow.stepSize) * sRow.stepSize
                    const clamped = Math.max(sRow.minVal, Math.min(sRow.maxVal, Number(stepped.toFixed(sRow.decimals))))
                    studio.setParam(sRow.sectionName, sRow.keyName, clamped)
                }
                onPressed: (mouse) => {
                    studio.sliderDragging = true
                    applyMouse(mouse.x)
                }
                onPositionChanged: (mouse) => {
                    if (pressed) applyMouse(mouse.x)
                }
                onReleased: studio.sliderDragging = false
                onCanceled: studio.sliderDragging = false
            }
        }
    }

    component CycleRow: Column {
        id: cRow
        property string label: ""
        property string sectionName: "transitions"
        property string keyName: ""
        property string defaultVal: "random"
        property var options: []
        property var onSelected: null

        readonly property string currentVal: {
            const sec = studio.cfg ? studio.cfg[cRow.sectionName] : null
            const v = (sec && sec[cRow.keyName] !== undefined) ? sec[cRow.keyName] : cRow.defaultVal
            return v
        }

        width: parent ? parent.width : 308
        spacing: 4

        Text {
            text: cRow.label
            color: "#9aa3ba"
            font.pixelSize: 10
        }

        Flow {
            width: parent.width
            spacing: 4
            Repeater {
                model: cRow.options
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool active: cRow.currentVal === modelData.key
                    height: 22
                    width: pillLabel.implicitWidth + 16
                    radius: 11
                    color: active
                        ? Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.28)
                        : "#1b1e28"
                    border.width: 1
                    border.color: active ? studio.accentCol : Qt.rgba(1, 1, 1, 0.14)
                    Text {
                        id: pillLabel
                        anchors.centerIn: parent
                        text: modelData.label
                        color: active ? "#ffffff" : "#9aa3ba"
                        font.pixelSize: 10
                        font.weight: active ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        anchors.fill: parent
                        preventStealing: true
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            studio.setParam(cRow.sectionName, cRow.keyName, modelData.key)
                            if (studio.api) studio.api.saveConfig()
                            if (cRow.onSelected) cRow.onSelected()
                        }
                    }
                }
            }
        }
    }

    component DropdownRow: Column {
        id: dRow
        property string label: ""
        property string sectionName: "palette"
        property string keyName: ""
        property string defaultVal: ""
        property var options: []
        property bool expanded: false
        property var onSelected: null

        readonly property string currentVal: {
            const sec = studio.cfg ? studio.cfg[dRow.sectionName] : null
            return (sec && sec[dRow.keyName] !== undefined) ? sec[dRow.keyName] : dRow.defaultVal
        }
        readonly property string currentLabel: {
            for (let i = 0; i < dRow.options.length; i++)
                if (dRow.options[i].key === dRow.currentVal) return dRow.options[i].label
            return dRow.currentVal
        }

        width: parent ? parent.width : 308
        spacing: 4

        Text {
            text: dRow.label
            color: "#9aa3ba"
            font.pixelSize: 10
        }

        Rectangle {
            width: parent.width
            height: 26
            radius: 8
            color: "#1b1e28"
            border.width: 1
            border.color: dRow.expanded ? studio.accentCol : Qt.rgba(1, 1, 1, 0.14)
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: dRow.currentLabel
                color: "#ffffff"
                font.pixelSize: 11
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: dRow.expanded ? "\u25b2" : "\u25bc"
                color: "#9aa3ba"
                font.pixelSize: 9
            }
            MouseArea {
                anchors.fill: parent
                preventStealing: true
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: dRow.expanded = !dRow.expanded
            }
        }

        Rectangle {
            visible: dRow.expanded
            width: parent.width
            height: Math.min(182, dRow.options.length * 26)
            radius: 8
            color: "#141722"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            clip: true
            ListView {
                anchors.fill: parent
                anchors.margins: 2
                model: dRow.options
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool active: dRow.currentVal === modelData.key
                    width: ListView.view.width
                    height: 26
                    radius: 6
                    color: active
                        ? Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.28)
                        : "transparent"
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        color: active ? "#ffffff" : "#c6cbda"
                        font.pixelSize: 11
                        font.weight: active ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        anchors.fill: parent
                        preventStealing: true
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            studio.setParam(dRow.sectionName, dRow.keyName, modelData.key)
                            if (studio.api) studio.api.saveConfig()
                            dRow.expanded = false
                            if (dRow.onSelected) dRow.onSelected()
                        }
                    }
                }
            }
        }
    }

    component ModeTunerCard: Rectangle {
        id: mtCard
        property string modeKey: "random"
        readonly property var meta: studio.modeMeta[mtCard.modeKey] || null
        readonly property var sliderSpecs: mtCard.meta ? [
            { key: "duration", label: "Duration",          def: mtCard.meta.duration, min: 300,              max: 4000,             step: 100,               dec: 0,                suf: " ms" },
            { key: "p1",       label: mtCard.meta.p1.label, def: mtCard.meta.p1.def,   min: mtCard.meta.p1.min, max: mtCard.meta.p1.max, step: mtCard.meta.p1.step, dec: mtCard.meta.p1.dec, suf: mtCard.meta.p1.suf },
            { key: "p2",       label: mtCard.meta.p2.label, def: mtCard.meta.p2.def,   min: mtCard.meta.p2.min, max: mtCard.meta.p2.max, step: mtCard.meta.p2.step, dec: mtCard.meta.p2.dec, suf: mtCard.meta.p2.suf },
            { key: "p3",       label: mtCard.meta.p3.label, def: mtCard.meta.p3.def,   min: mtCard.meta.p3.min, max: mtCard.meta.p3.max, step: mtCard.meta.p3.step, dec: mtCard.meta.p3.dec, suf: mtCard.meta.p3.suf }
        ] : []

        width: parent ? parent.width : 308
        radius: 10
        color: "#171a24"
        border.width: 1
        border.color: mtCard.meta ? Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.32) : Qt.rgba(1, 1, 1, 0.08)
        implicitHeight: mtCol.implicitHeight + 16

        Column {
            id: mtCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: 7

            Text {
                visible: !mtCard.meta
                width: parent.width
                wrapMode: Text.WordWrap
                text: "Random rotates all 5 modes using each effect" + String.fromCharCode(39) + "s saved parameters."
                color: "#7e879c"
                font.pixelSize: 10
            }

            Row {
                visible: Boolean(mtCard.meta)
                width: parent.width
                Text {
                    width: parent.width - resetPill.width
                    anchors.verticalCenter: parent.verticalCenter
                    text: mtCard.meta ? (mtCard.meta.title + " Parameters") : ""
                    color: studio.accentCol
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
                Rectangle {
                    id: resetPill
                    width: 44
                    height: 18
                    radius: 9
                    color: "#222634"
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.14)
                    Text {
                        anchors.centerIn: parent
                        text: "Reset"
                        color: "#9aa3ba"
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        anchors.fill: parent
                        preventStealing: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: studio.resetModeParams(mtCard.modeKey)
                    }
                }
            }

            Repeater {
                model: mtCard.sliderSpecs
                delegate: Column {
                    id: msRow
                    required property var modelData
                    readonly property real currentVal: {
                        const modes = (studio.trn && studio.trn.modes) ? studio.trn.modes : null
                        const mObj = (modes && modes[mtCard.modeKey]) ? modes[mtCard.modeKey] : null
                        const v = (mObj && mObj[msRow.modelData.key] !== undefined) ? Number(mObj[msRow.modelData.key]) : Number(msRow.modelData.def)
                        return isNaN(v) ? Number(msRow.modelData.def) : v
                    }
                    readonly property real ratio: Math.max(0, Math.min(1, (msRow.currentVal - msRow.modelData.min) / Math.max(0.000001, msRow.modelData.max - msRow.modelData.min)))

                    width: mtCol.width
                    spacing: 4

                    Row {
                        width: parent.width
                        Text {
                            width: parent.width - mValTxt.implicitWidth
                            text: msRow.modelData.label
                            color: "#cfd5e6"
                            font.pixelSize: 10
                        }
                        Text {
                            id: mValTxt
                            text: msRow.currentVal.toFixed(msRow.modelData.dec) + msRow.modelData.suf
                            color: "#ffffff"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }

                    Item {
                        id: mTrack
                        width: parent.width
                        height: 16

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 4
                            radius: 2
                            color: "#262a36"

                            Rectangle {
                                width: mKnob.x + mKnob.width / 2
                                height: parent.height
                                radius: 2
                                color: studio.accentCol
                            }
                        }

                        Rectangle {
                            id: mKnob
                            anchors.verticalCenter: parent.verticalCenter
                            width: 12
                            height: 12
                            radius: 6
                            color: "#ffffff"
                            border.width: 2
                            border.color: studio.accentCol
                            x: msRow.ratio * Math.max(1, mTrack.width - width)
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.topMargin: -5
                            anchors.bottomMargin: -4
                            preventStealing: true
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            function applyMouse(mx) {
                                const usable = Math.max(1, mTrack.width - mKnob.width)
                                const r = Math.max(0, Math.min(1, (mx - mKnob.width / 2) / usable))
                                const raw = msRow.modelData.min + r * (msRow.modelData.max - msRow.modelData.min)
                                const stepped = Math.round(raw / msRow.modelData.step) * msRow.modelData.step
                                const clamped = Math.max(msRow.modelData.min, Math.min(msRow.modelData.max, Number(stepped.toFixed(msRow.modelData.dec))))
                                studio.setModeParam(mtCard.modeKey, msRow.modelData.key, clamped)
                            }
                            onPressed: (mouse) => { studio.sliderDragging = true; applyMouse(mouse.x) }
                            onPositionChanged: (mouse) => { if (pressed) applyMouse(mouse.x) }
                            onReleased: studio.sliderDragging = false
                            onCanceled: studio.sliderDragging = false
                        }
                    }
                }
            }
        }
    }

    // Palette panel on the main carousel (left edge), toggled from Studio.
    // Selecting anything applies the palette immediately.
    Rectangle {
        id: palettePanel
        visible: studio.paletteOnCarousel && !studio.isOpen
        anchors.left: parent.left
        anchors.leftMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        width: 252
        height: paletteCol.implicitHeight + 24
        radius: 14
        color: "#e612141a"
        border.width: 1
        border.color: Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.50)
        z: 9

        MouseArea {
            anchors.fill: parent
            onWheel: (e) => { e.accepted = true }
        }

        Column {
            id: paletteCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 8

            Text {
                text: "PALETTE"
                color: "#9aa3ba"
                font.pixelSize: 10
                font.weight: Font.DemiBold
                font.letterSpacing: 1.2
            }

            CycleRow {
                label: "Engine"
                sectionName: "palette"
                keyName: "engine"
                defaultVal: "noctalia"
                onSelected: studio.applyPaletteNow()
                options: [
                    {key:"noctalia", label:"Noctalia"},
                    {key:"matugen",  label:"matugen"},
                    {key:"pywal",    label:"pywal"},
                    {key:"wallust",  label:"wallust"}
                ]
            }

            CycleRow {
                label: "Mode"
                sectionName: "palette"
                keyName: "mode"
                defaultVal: "auto"
                onSelected: studio.applyPaletteNow()
                options: [
                    {key:"auto",  label:"Auto"},
                    {key:"dark",  label:"Dark"},
                    {key:"light", label:"Light"}
                ]
            }

            DropdownRow {
                label: studio.paletteLabel(studio.paletteEngine)
                sectionName: "palette"
                keyName: studio.paletteKey(studio.paletteEngine)
                defaultVal: studio.paletteDefault(studio.paletteEngine)
                options: studio.paletteOptions(studio.paletteEngine)
                onSelected: studio.applyPaletteNow()
            }

            Rectangle {
                width: parent.width
                height: 26
                radius: 8
                color: applyMouse.containsMouse
                    ? Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.35)
                    : Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.18)
                border.width: 1
                border.color: Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.55)
                Text {
                    anchors.centerIn: parent
                    text: "Apply"
                    color: "#ffffff"
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    id: applyMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: studio.applyPaletteNow()
                }
            }
        }
    }

    // Subtle debossed "studio" button stamped into the bottom-right corner of the picker band
    Rectangle {
        id: toggleBtn
        y: studio.bandBottomY - height - 10
        anchors.right: parent.right
        anchors.rightMargin: 18
        width: btnRow.implicitWidth + 18
        height: 24
        radius: 6
        clip: true
        color: studio.isOpen
            ? Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.22)
            : (btnMouse.containsMouse ? "#66000000" : "#4d000000")
        border.width: 1
        border.color: studio.isOpen
            ? Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.55)
            : "#73000000"
        z: 10

        Behavior on y {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }

        // Top inner shadow + bottom highlight lip for a debossed/imprinted feel
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: "#80000000"
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: studio.isOpen ? Qt.rgba(1, 1, 1, 0.22) : "#22ffffff"
        }

        Row {
            id: btnRow
            anchors.centerIn: parent
            spacing: 6

            Canvas {
                id: gearIcon
                width: 12
                height: 12
                anchors.verticalCenter: parent.verticalCenter
                property color iconColor: studio.isOpen ? "#ffffff" : (btnMouse.containsMouse ? "#d6dcec" : "#8f98b0")
                onIconColorChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    const cx = width / 2
                    const cy = height / 2
                    const teeth = 8
                    const rOuter = 5.4
                    const rInner = 3.8
                    ctx.save()
                    ctx.fillStyle = iconColor
                    ctx.beginPath()
                    for (let i = 0; i < teeth * 2; i++) {
                        const r = (i % 2 === 0) ? rOuter : rInner
                        const a = (i * Math.PI) / teeth
                        const px = cx + Math.cos(a) * r
                        const py = cy + Math.sin(a) * r
                        if (i === 0) ctx.moveTo(px, py)
                        else ctx.lineTo(px, py)
                    }
                    ctx.closePath()
                    ctx.fill()
                    ctx.globalCompositeOperation = "destination-out"
                    ctx.beginPath()
                    ctx.arc(cx, cy, 1.75, 0, Math.PI * 2)
                    ctx.fill()
                    ctx.restore()
                }
            }

            Text {
                text: "studio"
                color: studio.isOpen ? "#ffffff" : (btnMouse.containsMouse ? "#d6dcec" : "#8f98b0")
                font.pixelSize: 11
                font.weight: Font.Medium
                font.letterSpacing: 0.4
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!studio.api) return
                studio.api.studioOpen = !studio.api.studioOpen
                if (!studio.api.studioOpen) studio.api.refocusStage()
            }
        }
    }

    // Right-hand Glassmorphism Tuner Drawer opening directly above the debossed button
    Rectangle {
        id: drawer
        anchors.bottom: toggleBtn.top
        anchors.right: toggleBtn.right
        anchors.bottomMargin: 10
        width: 344
        height: Math.min(Math.max(260, toggleBtn.y - 64), contentCol.implicitHeight + 32)
        radius: 14
        color: "#f012141a"
        border.width: 1
        border.color: Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.50)
        visible: opacity > 0.01
        opacity: studio.isOpen ? 1.0 : 0.0
        z: 9

        Behavior on opacity {
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }

        // Absorb clicks and leftover wheel events at scroll bounds so carousel stays locked
        MouseArea {
            anchors.fill: parent
            onWheel: (e) => { e.accepted = true }
        }

        Flickable {
            id: flick
            interactive: !studio.sliderDragging
            anchors.fill: parent
            anchors.margins: 16
            contentWidth: width
            contentHeight: contentCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: contentCol
                width: parent.width
                spacing: 10

                Row {
                    width: parent.width
                    Text {
                        width: parent.width - badge.implicitWidth
                        text: "NoctWall Studio"
                        color: "#ffffff"
                        font.pixelSize: 14
                        font.weight: Font.Bold
                    }
                    Text {
                        id: badge
                        text: "LIVE"
                        color: studio.accentCol
                        font.pixelSize: 10
                        font.weight: Font.Bold
                    }
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.1) }

                SectionHeader { text: "ACTIVE PLUGINS" }

                ToggleRow {
                    label: "OpenRGB Zone Sync (Keyboard RGB)"
                    checked: studio.enabledList.indexOf("noctwall-openrgb") >= 0
                    onToggled: studio.togglePlugin("noctwall-openrgb")
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.1) }

                SectionHeader { text: "CAROUSEL GEOMETRY" }

                SliderRow { label: "Card Width"; sectionName: "carousel"; keyName: "cardWidth"; defaultVal: 720; minVal: 420; maxVal: 1080; stepSize: 10; suffix: " px" }
                SliderRow { label: "Card Height"; sectionName: "carousel"; keyName: "cardHeight"; defaultVal: 406; minVal: 240; maxVal: 620; stepSize: 6; suffix: " px" }
                SliderRow { label: "Skew Angle"; sectionName: "carousel"; keyName: "skew"; defaultVal: -0.35; minVal: -0.60; maxVal: 0.60; stepSize: 0.01; decimals: 2 }
                SliderRow { label: "Slot Spacing"; sectionName: "carousel"; keyName: "slotWidth"; defaultVal: 360; minVal: 180; maxVal: 560; stepSize: 10; suffix: " px" }
                SliderRow { label: "Side Scale"; sectionName: "carousel"; keyName: "sideScale"; defaultVal: 0.56; minVal: 0.30; maxVal: 0.90; stepSize: 0.02; decimals: 2 }
                SliderRow { label: "3D Perspective"; sectionName: "carousel"; keyName: "perspective"; defaultVal: 0.00022; minVal: 0.0; maxVal: 0.00080; stepSize: 0.00002; decimals: 5 }
                SliderRow { label: "Border Width"; sectionName: "carousel"; keyName: "borderWidth"; defaultVal: 3; minVal: 0; maxVal: 10; stepSize: 1; suffix: " px" }
                SliderRow { label: "Backdrop Height"; sectionName: "carousel"; keyName: "blurPadding"; defaultVal: 96; minVal: 24; maxVal: 260; stepSize: 4; suffix: " px" }

                ToggleRow {
                    label: "Side Card Borders"
                    checked: (studio.car && studio.car.sideBordersEnabled !== undefined) ? Boolean(studio.car.sideBordersEnabled) : true
                    onToggled: studio.setParam("carousel", "sideBordersEnabled", !((studio.car && studio.car.sideBordersEnabled !== undefined) ? Boolean(studio.car.sideBordersEnabled) : true))
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.1) }

                SectionHeader { text: "CARD GLOW" }

                ToggleRow {
                    label: "Ambient Card Glow"
                    checked: (studio.car && studio.car.glowEnabled !== undefined) ? Boolean(studio.car.glowEnabled) : true
                    onToggled: studio.setParam("carousel", "glowEnabled", !((studio.car && studio.car.glowEnabled !== undefined) ? Boolean(studio.car.glowEnabled) : true))
                }

                SliderRow { label: "Glow Range"; sectionName: "carousel"; keyName: "glowRadius"; defaultVal: 28; minVal: 0; maxVal: 64; stepSize: 2; suffix: " px" }
                SliderRow { label: "Glow Intensity"; sectionName: "carousel"; keyName: "glowIntensity"; defaultVal: 1.00; minVal: 0.0; maxVal: 2.0; stepSize: 0.05; decimals: 2 }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.1) }

                SectionHeader { text: "WALLPAPER TRANSITIONS" }

                SliderRow { label: "Shader Edge Glow"; sectionName: "transitions"; keyName: "glow"; defaultVal: 0.90; minVal: 0.0; maxVal: 2.0; stepSize: 0.05; decimals: 2 }

                CycleRow {
                    label: "Foreground Mode"
                    sectionName: "transitions"
                    keyName: "fgMode"
                    defaultVal: "random"
                    options: [
                        {key:"random",   label:"Random"},
                        {key:"perfil",   label:"Perfil"},
                        {key:"parallax", label:"2.5D Pop"},
                        {key:"aura",     label:"Aura Wave"},
                        {key:"prism",    label:"Prism Cut"},
                        {key:"eclipse",  label:"Studio Veil"}
                    ]
                }

                ModeTunerCard { modeKey: studio.activeFgMode }

                CycleRow {
                    label: "General Mode"
                    sectionName: "transitions"
                    keyName: "genMode"
                    defaultVal: "random"
                    options: [
                        {key:"random",   label:"Random"},
                        {key:"contagio", label:"Contagio"},
                        {key:"iris",     label:"Radial Iris"},
                        {key:"curtain",  label:"Light Sweep"},
                        {key:"mosaic",   label:"Mosaic"},
                        {key:"luma",     label:"Luma Flow"}
                    ]
                }

                ModeTunerCard { modeKey: studio.activeGenMode }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.1) }

                SectionHeader { text: "PALETTE GENERATOR" }

                CycleRow {
                    label: "Engine (applies on next wallpaper change)"
                    sectionName: "palette"
                    keyName: "engine"
                    defaultVal: "noctalia"
                    options: [
                        {key:"noctalia", label:"Noctalia"},
                        {key:"matugen",  label:"matugen"},
                        {key:"pywal",    label:"pywal"},
                        {key:"wallust",  label:"wallust"}
                    ]
                }

                CycleRow {
                    label: "Mode"
                    sectionName: "palette"
                    keyName: "mode"
                    defaultVal: "auto"
                    options: [
                        {key:"auto",  label:"Auto"},
                        {key:"dark",  label:"Dark"},
                        {key:"light", label:"Light"}
                    ]
                }

                DropdownRow {
                    label: studio.paletteLabel(studio.paletteEngine)
                    sectionName: "palette"
                    keyName: studio.paletteKey(studio.paletteEngine)
                    defaultVal: studio.paletteDefault(studio.paletteEngine)
                    options: studio.paletteOptions(studio.paletteEngine)
                }

                Row {
                    spacing: 8
                    Rectangle {
                        width: 16; height: 16; radius: 4
                        anchors.verticalCenter: parent.verticalCenter
                        color: studio.paletteOnCarousel
                            ? Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.35)
                            : "#1b1e28"
                        border.width: 1
                        border.color: studio.paletteOnCarousel ? studio.accentCol : Qt.rgba(1, 1, 1, 0.25)
                        Text {
                            anchors.centerIn: parent
                            visible: studio.paletteOnCarousel
                            text: "\u2713"
                            color: "#ffffff"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                        MouseArea {
                            anchors.fill: parent
                            preventStealing: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                studio.setParam("palette", "showOnCarousel", !studio.paletteOnCarousel)
                                if (studio.api) studio.api.saveConfig()
                            }
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Show palette options on carousel"
                        color: "#c6cbda"
                        font.pixelSize: 11
                    }
                }

                Text {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: "External engines need matugen, wal (pywal) or wallust installed; if missing, NoctWall keeps the native Noctalia palette. Auto follows Noctalia's theme mode."
                    color: "#7e879c"
                    font.pixelSize: 10
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.1) }

                SectionHeader { text: "WALLPAPER PATHS & CACHE" }

                Text { text: "Wallpapers Directory"; color: "#9aa3ba"; font.pixelSize: 10 }
                Rectangle {
                    width: parent.width
                    height: 28
                    radius: 6
                    color: "#1b1e28"
                    border.width: 1
                    border.color: dirInput.activeFocus ? studio.accentCol : Qt.rgba(1, 1, 1, 0.14)
                    TextInput {
                        id: dirInput
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        color: "#ffffff"
                        font.pixelSize: 11
                        clip: true
                        selectByMouse: true
                        text: (studio.pth && studio.pth.wallpapersDir) ? studio.pth.wallpapersDir : "~/Pictures/Wallpapers"
                        onEditingFinished: {
                            studio.setParam("paths", "wallpapersDir", text)
                            if (studio.api) studio.api.refocusStage()
                        }
                        Keys.onReturnPressed: (e) => {
                            editingFinished()
                            e.accepted = true
                        }
                        Keys.onEnterPressed: (e) => {
                            editingFinished()
                            e.accepted = true
                        }
                        Keys.onEscapePressed: (e) => {
                            focus = false
                            if (studio.api) studio.api.refocusStage()
                            e.accepted = true
                        }
                    }
                }

                Text { text: "Random Subdirectory"; color: "#9aa3ba"; font.pixelSize: 10 }
                Rectangle {
                    width: parent.width
                    height: 28
                    radius: 6
                    color: "#1b1e28"
                    border.width: 1
                    border.color: subInput.activeFocus ? studio.accentCol : Qt.rgba(1, 1, 1, 0.14)
                    TextInput {
                        id: subInput
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        color: "#ffffff"
                        font.pixelSize: 11
                        clip: true
                        selectByMouse: true
                        text: (studio.pth && studio.pth.randomSubdir) ? studio.pth.randomSubdir : "UltraDual"
                        onEditingFinished: {
                            studio.setParam("paths", "randomSubdir", text)
                            if (studio.api) studio.api.refocusStage()
                        }
                        Keys.onReturnPressed: (e) => {
                            editingFinished()
                            e.accepted = true
                        }
                        Keys.onEnterPressed: (e) => {
                            editingFinished()
                            e.accepted = true
                        }
                        Keys.onEscapePressed: (e) => {
                            focus = false
                            if (studio.api) studio.api.refocusStage()
                            e.accepted = true
                        }
                    }
                }

                // Cache maintenance actions
                Row {
                    width: parent.width
                    spacing: 8

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 28
                        radius: 6
                        color: "#1b1e28"
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                        Text {
                            anchors.centerIn: parent
                            text: "Refresh Thumbs"
                            color: "#cfd5e6"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!studio.api) return
                                studio.api.rebuildThumbs()
                                studio.actionFeedback = "Refreshing thumbnails..."
                                actionTimer.restart()
                            }
                        }
                    }

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 28
                        radius: 6
                        color: "#1b1e28"
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                        Text {
                            anchors.centerIn: parent
                            text: "Warm Masks"
                            color: "#cfd5e6"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!studio.api) return
                                studio.api.warmMasks()
                                studio.actionFeedback = "Precomputing outline masks..."
                                actionTimer.restart()
                            }
                        }
                    }
                }

                Text {
                    visible: studio.actionFeedback !== ""
                    text: studio.actionFeedback
                    color: studio.accentCol
                    font.pixelSize: 10
                }

                Item { width: 1; height: 2 }

                // Action buttons: Reset & Save
                Row {
                    width: parent.width
                    spacing: 8

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 32
                        radius: 8
                        color: "#222634"
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.16)
                        Text {
                            anchors.centerIn: parent
                            text: "Reset Defaults"
                            color: "#cfd5e6"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (studio.api) studio.api.resetConfig()
                        }
                    }

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 32
                        radius: 8
                        color: studio.savedFlash ? "#2e7d32" : studio.accentCol
                        Text {
                            anchors.centerIn: parent
                            text: studio.savedFlash ? "Saved!" : "Save Config"
                            color: "#ffffff"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!studio.api) return
                                studio.api.saveConfig()
                                studio.savedFlash = true
                                savedTimer.restart()
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            visible: flick.contentHeight > flick.height
            anchors.right: parent.right
            anchors.rightMargin: 5
            width: 3
            radius: 1.5
            color: Qt.rgba(studio.accentCol.r, studio.accentCol.g, studio.accentCol.b, 0.55)
            y: 16 + (flick.visibleArea.yPosition * flick.height)
            height: Math.max(24, flick.visibleArea.heightRatio * flick.height)
        }
    }
}
