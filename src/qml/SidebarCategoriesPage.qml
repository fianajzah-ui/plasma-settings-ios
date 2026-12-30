/*
 * SPDX-FileCopyrightText: 2021-2025 Devin Lin <espidev@gmail.com>
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

import org.kde.plasma.settings

Kirigami.ScrollablePage {
    id: root
    titleDelegate: null

    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false

    // iOS-style background
    background: Rectangle {
        color: Kirigami.Theme.colorSet === Kirigami.Theme.Window ? "#F2F2F7" : "#000000"
    }

    property bool searchMode: false

    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0

    signal delegateClicked(index: var, pluginId: string, isCategory: bool)

    // iOS Large Title Header
    header: ColumnLayout {
        spacing: 0
        background: Rectangle {
            color: "#F2F2F7"
        }

        QQC2.ToolBar {
            Layout.fillWidth: true
            background: Rectangle { color: "transparent" }
            position: QQC2.ToolBar.Header

            RowLayout {
                spacing: Kirigami.Units.smallSpacing
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16

                Kirigami.SearchField {
                    id: searchField
                    Layout.fillWidth: true
                    autoAccept: true
                    placeholderText: i18n("Search")
                    onAccepted: SettingsApp.filterString = searchField.text
                }
            }
        }

        // iOS Title Label
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            Layout.leftMargin: 20

            Text {
                text: i18n("Settings")
                font.pixelSize: 34
                font.weight: Font.Bold
                font.family: "-apple-system, SF Pro Display, Helvetica Neue, sans-serif"
                color: "#000000"
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
            }
        }
    }

    // Bind active index of listview
    Binding {
        target: listView
        property: "currentIndex"
        value: applicationWindow().isWidescreen
                    ? ((SettingsApp.filterString.length > 0) ? SettingsApp.activeSearchRow : SettingsApp.activeCategoryRow)
                    : -1 // Don't need active indexes when page takes up the whole screen
    }

    ListView {
        id: listView
        reuseItems: true
        model: (SettingsApp.filterString.length > 0) ? SettingsApp.searchModel : SettingsApp.categoryModel

        activeFocusOnTab: true
        boundsBehavior: Flickable.StopAtBounds

        Accessible.role: Accessible.List

        section {
            property: "categoryDisplayRole"
            delegate: Kirigami.ListSectionHeader {
                required property string section

                width: ListView.view.width
                label: section
            }
        }

        delegate: Delegates.RoundedItemDelegate {
            id: delegate

            required property int index
            required property string pluginId
            required property string name
            required property string iconName
            required property bool isCategory
            required property bool isKCM
            property string categoryDisplayRole

            text: name
            icon.name: iconName

            highlighted: ListView.isCurrentItem
            showArrow: isCategory

            // iOS Card Style adjustments
            background: Rectangle {
                color: delegate.pressed ? "#D1D1D6" : (delegate.hovered ? "#E5E5EA" : "#FFFFFF")
                radius: 12
                border.width: 0
            }

            padding: 14
            spacing: 14

            onClicked: {
                root.delegateClicked(delegate.ListView.view.model.index(index, 0), pluginId, isCategory);
            }

            Keys.onEnterPressed: clicked();
            Keys.onReturnPressed: clicked();

            Keys.onLeftPressed: {
                if (LayoutMirroring.enabled) {
                    clicked();
                }
            }
            Keys.onRightPressed: {
                if (!LayoutMirroring.enabled) {
                    clicked();
                }
            }
        }
    }
}
