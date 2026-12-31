; ================================================================================================================================================================
; SCRIPT INFORMATION.
; ================================================================================================================================================================

/*

Name:           GlobalMenu
Description:    A global context menu for quick access to configurable URLs, programs, and file system paths.
Type:           AutoHotkey v2 Script
Version:        1.0
Date:           2026-12-31
Author:         Ellie Melloy
Source:         https://github.com/EllieMelloy/GlobalMenu
Requirements:   AutoHotkey v2
Dependencies:   JSON support is bundled with the script.
                No external JXON library is required.
Licence:        MIT
Terms:          https://opensource.org/license/mit

Purpose and features:
    A global context menu for quick access to configurable URLs, programs, and file system paths.
    Items can be launched with the mouse, arrow keys and Enter, or their optional underlined shortcut key.
    The menu and script dialogs support Light, Dark, and Follow system themes.
    Timed message banners can display launch errors or other messages, with an option to choose between
    internal AutoHotkey banners or Windows toast notifications.

Usage:
    Run the script with AutoHotkey v2 installed.
    On first run it will create a JSON configuration file in the script directory, with a default configuration.

    Open the menu from anywhere with either global trigger:
    - Press Win+Ctrl+E (the default keyboard trigger).
    - Press and hold the middle mouse (scroll wheel) button (default) for the configured threshold (default 500 ms).
      The menu opens if the mouse stays within the configured movement tolerance (default 5 px in each direction) until
      the threshold. Releasing sooner passes the click through at the current cursor position. Moving beyond the tolerance
      cancels the menu trigger and passes the held mouse button through from its original press position, allowing normal
      dragging.
    The menu opens at the mouse pointer. Use the mouse, arrow keys and Enter or an optional shortcut key to launch an item.
    Press Escape or click outside the menu to close it.

    With the default configuration, double-clicking the tray icon opens the Settings dialog. Right-clicking it shows the tray
    menu with three script related items (Settings, Reload, Exit). These items can be configured to appear in the tray menu,
    popup menu, or both, and the tray icon can be enabled or disabled independently.

Configuration:
    Settings:
        The Settings dialog can add, edit, delete, and reorder items. A new item is inserted below the selected row,
        or at the bottom if no row is selected. Separators can be added to create visual groups.
        Configurable script options:
        - Configurable hotkey and mouse button.
        - Mouse-button hold duration (500-10000 ms).
        - Movement tolerance (0-50 px per axis).
        - Enabling banners, their display duration, and whether to use Windows toast notifications or the built-in AutoHotkey
          notifications.
        - Enabling the tray icon and choosing its colour.
        - Light, Dark, or Follow system theme for the menu and dialog windows.
        - Displaying the functional script items (Settings, Reload, Exit) in the popup menu, tray menu, or both. These
          three items cannot be edited or deleted, but can be reordered in the popup menu and Reload can be hidden. Settings
          and Exit must remain accessible from either the popup menu or tray menu. If the tray icon is disabled, both
          must be enabled in the popup menu.

    Item configuration:
        Launch items and settings are stored in a JSON file beside the script. Items appear in ascending index order.
        Each launch item has a type, display name, optional single-letter or digit shortcut key, and destination.
        Windows environment variables in file system and program destinations are expanded when the menu is built.
        Saving an item with a duplicate shortcut key is allowed but shows a warning. Duplicate keys remain in the
        configuration, but only the first item in the list will be assigned the shortcut in the menu.

        Supported launch item types:
        - URL:                      Opens a web address in the default browser.
        - Program (.exe or .lnk):   Launches an .exe program or .lnk Windows shortcut.
        - Directory (explorer):     Opens a file system path in File Explorer by calling explorer.exe. A new window is
                                    always opened, but may take longer than the Directory (shell) method.
        - Directory (shell):        Opens a file system path through the Windows shell. This is faster than calling
                                    explorer.exe, but if an existing Explorer window is already open at that location
                                    then Windows will generally activate the existing window instead of opening a new one.
        - Separator:                Adds a visual separator between menu groups; it has no name, key, or destination.

Known Issues:
    Toast notifications on Windows 10 may remain visible after they are displayed. This behaviour is unpredictable and
    is an issue specific to Windows 10, not AutoHotkey.
    Recommended action if running on Windows 10 is to use the built-in AutoHotkey notifications provided by the script
    instead of toast notifications.

Licence:
    MIT License

    Copyright (c) 2026 Ellie Melloy

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.

Attributions:
    This project includes third-party code and artwork which are not relicenced under the project's own MIT Licence.
    Their respective licence terms apply separately. Their licence notices must be kept and distributed with any copies
    of this project that include those components.

    Name:       JXON_ahk2
    Type:       AutoHotkey JSON parser and serialiser
    Author:     TheArkive
    Source:     https://github.com/TheArkive/JXON_ahk2
    Licence:    MIT
    Terms:      https://opensource.org/license/mit
    Changes:    No changes made.
    Notes:      The code is included in this script. The original
                source files are not included. When redistributing,
                retain the copyright and permission notice below.

    MIT License

    Copyright (c) 2021 TheArkive

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.

    Name:       square-menu
    Type:       Icon
    Author:     Lucide Icons and Contributors
    Source:     https://lucide.dev/icons/square-menu
    Licence:    ISC
    Terms:      https://opensource.org/license/isc
    Changes:    Converted 256x256 PNG > 32x32 ICO > Base64.
                Colour set: Red (#EC2020), Orange (#E87E0C),
                Yellow (#F2D307), Green (#11C63E), Blue (#1B59E0),
                Violet (#A855F7), Pink (#E92989), Black (#0B101A),
                Grey (#757575), White (#E0E0E0)
    Notes:      The icons are included in this script. The original
                source files are not included. When redistributing,
                retain the copyright and permission notice below.

    ISC License

    Copyright (c) 2026 Lucide Icons and Contributors

    Permission to use, copy, modify, and/or distribute this software for any
    purpose with or without fee is hereby granted, provided that the above
    copyright notice and this permission notice appear in all copies.

    THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
    WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY
    AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT,
    INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS
    OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER
    TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF
    THIS SOFTWARE.

*/

; ================================================================================================================================================================
; POWERSHELL ICO TO BASE64 ENCODER.
; ================================================================================================================================================================

/*

function EncodeAllIconsInDirectory {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $directoryPath = (Resolve-Path -LiteralPath $Path).ProviderPath
    if (-not (Test-Path -LiteralPath $directoryPath -PathType Container)) {
        throw "Directory not found: $directoryPath"
    }

    foreach ($iconFile in Get-ChildItem -LiteralPath $directoryPath -Filter '*.ico' -File) {
        # Load bytes.
        [byte[]] $iconBytes = [System.IO.File]::ReadAllBytes($iconFile.FullName)

        # Compute Base64.
        [string] $iconBase64 = [Convert]::ToBase64String($iconBytes)

        # Create output filename.
        [string] $outputPath = Join-Path -Path $iconFile.DirectoryName -ChildPath "$($iconFile.BaseName)_Base64.txt"

        # Write output file.
        [System.IO.File]::WriteAllText(
            $outputPath,
            $iconBase64,
            [System.Text.UTF8Encoding]::new($false)
        )

        # Create output object.
        [pscustomobject] @{
            iconPath     = $iconFile.FullName
            outputPath   = $outputPath
            byteLength   = $iconBytes.Length
            base64Length = $iconBase64.Length
            base64       = $iconBase64
        }
    }
}

# EncodeAllIconsInDirectory -Path (Get-Location)

*/

; ================================================================================================================================================================
; DECLARATIONS.
; ================================================================================================================================================================

#Requires AutoHotkey v2.0
#SingleInstance Force

; ================================================================================================================================================================
; CLASSES.
; ================================================================================================================================================================

class ConfigDialog {
    __New() {
        global scriptName
        global scriptConfig
        global menuItems

        SetConfigDialogActive(true)

        this.menuItems := CloneMenuItems(menuItems)
        this.originalConfig := CloneConfig(scriptConfig)
        this.menuItemsChanged := false
        this.editor := 0
        this.window := Gui("", scriptName " -  Settings")
        this.window.SetFont("s10")
        ApplyGuiTheme(this.window)

        this.window.Add("Text", "xm y+12 w130", "Items:")

        itemListOptions := "xm y+4 w509 r15"
        this.itemList := this.window.Add("ListBox", DarkControlOptions(itemListOptions), [])
        this.itemList.OnEvent("Change", this.UpdateButtons.Bind(this))
        this.itemList.OnEvent("DoubleClick", this.OnEdit.Bind(this))

        this.addButton := this.window.Add("Button", "xm y+8 w95 h28", "Add...")
        this.addButton.OnEvent("Click", this.OnAdd.Bind(this))

        this.editButton := this.window.Add("Button", "x+8 yp w95 h28", "Edit...")
        this.editButton.OnEvent("Click", this.OnEdit.Bind(this))

        this.deleteButton := this.window.Add("Button", "x+8 yp w95 h28", "Remove")
        this.deleteButton.OnEvent("Click", this.OnDelete.Bind(this))

        this.upButton := this.window.Add("Button", "x+8 yp w95 h28", "Move Up")
        this.upButton.OnEvent("Click", this.OnMoveUp.Bind(this))

        this.downButton := this.window.Add("Button", "x+8 yp w95 h28", "Move Down")
        this.downButton.OnEvent("Click", this.OnMoveDown.Bind(this))

        this.window.Add("Text", "xm y+20 w170", "Mouse button")
        this.mouseButton := this.window.Add("DropDownList", "x200 yp-3 w200", ["Left", "Middle", "Right"])

        this.window.Add("Text", "xm y+12 w170", "Hold threshold (ms)")
        this.mouseClickDuration := this.window.Add("Edit", DarkControlOptions("x200 yp-3 w80"))
        this.mouseClickDuration.Text := scriptConfig["mouseClickDuration"]

        this.window.Add("Text", "xm y+12 w180", "Movement tolerance (px)")
        this.mouseThresholdPx := this.window.Add("Edit", DarkControlOptions("x200 yp-3 w80"))
        this.mouseThresholdPx.Text := scriptConfig["mouseThresholdPx"]

        this.window.Add("Text", "xm y+12 w170", "Keyboard modifier")
        this.hotkeyModifier := this.window.Add("DropDownList", "x200 yp-3 w200", ["Win + Ctrl", "Win + Alt", "Win + Shift"])

        this.window.Add("Text", "xm y+12 w170", "Hotkey")
        this.hotkey := this.window.Add("DropDownList", "x200 yp-3 w200", GetHotkeyOptions())

        this.bannerMessageEnabled := this.window.Add("CheckBox", "xm y+20 w400", "Enable message banners")
        this.bannerMessageEnabled.Value := scriptConfig["bannerMessageEnabled"]
        
        this.bannerMessageTrayTip := this.window.Add("CheckBox", "xm y+12 w400", "Use Windows toast notifications for message banners")
        this.bannerMessageTrayTip.Value := scriptConfig["bannerMessageTrayTip"]

        this.window.Add("Text", "xm y+12 w130", "Banner duration (ms)")
        this.bannerMessageTime := this.window.Add("Edit", DarkControlOptions("x200 yp-3 w80"))
        this.bannerMessageTime.Text := scriptConfig["bannerMessageTime"]

        this.window.Add("Text", "xm y+20 w170", "Show 'Settings' in")
        this.settingsMenuItem := this.window.Add("DropDownList", "x200 yp-3 w200", ["Popup menu", "Tray menu", "Popup and tray menus"])

        this.window.Add("Text", "xm y+12 w170", "Show 'Reload' in")
        this.reloadMenuItem := this.window.Add("DropDownList", "x200 yp-3 w200", ["Popup menu", "Tray menu", "Popup and tray menus", "Hide"])

        this.window.Add("Text", "xm y+12 w170", "Show 'Exit' in")
        this.exitMenuItem := this.window.Add("DropDownList", "x200 yp-3 w200", ["Popup menu", "Tray menu", "Popup and tray menus"])

        this.showTrayIcon := this.window.Add("CheckBox", "xm y+20 w400", "Enable tray icon")
        this.showTrayIcon.Value := scriptConfig["showTrayIcon"]

        this.window.Add("Text", "xm y+12 w105", "Icon colour")
        this.iconColour := this.window.Add("DropDownList", "x200 yp-3 w200", GetIconColours())

        this.window.Add("Text", "xm y+12 w105", "Theme")
        this.uiTheme := this.window.Add("DropDownList", "x200 yp-3 w200", ["Light", "Dark", "Follow system"])

        this.okButton := this.window.Add("Button", "Default xm y+20 w95 h28", "OK")
        this.okButton.OnEvent("Click", this.OnSave.Bind(this))

        this.cancelButton := this.window.Add("Button", "x+8 yp w95 h28", "Cancel")
        this.cancelButton.OnEvent("Click", this.OnCancel.Bind(this))

        this.aboutButton := this.window.Add("Button", "x+16 yp w95 h28", "About...")
        this.aboutButton.OnEvent("Click", (*) => ShowAboutWindow(this.window.Hwnd))

        this.window.OnEvent("Close", this.OnClose.Bind(this))
        this.window.OnEvent("Escape", this.OnCancel.Bind(this))
        this.settingsMenuItem.Choose(MenuRouteChoice(scriptConfig["settingsMenuItem"]))
        this.reloadMenuItem.Choose(MenuRouteChoice(scriptConfig["reloadMenuItem"], true))
        this.exitMenuItem.Choose(MenuRouteChoice(scriptConfig["exitMenuItem"]))
        this.iconColour.Choose(scriptConfig["iconColour"])
        this.uiTheme.Choose(UiThemeChoice(scriptConfig["uiTheme"]))
        this.mouseButton.Choose(MouseButtonLabel(scriptConfig["mouseButton"]))
        this.hotkeyModifier.Choose(HotkeyModifierLabel(scriptConfig["hotkeyModifier"]))
        this.hotkey.Choose(scriptConfig["hotkey"])

        ApplyGuiControlTheme(this.window)
        this.RefreshList()

        this.window.Show("AutoSize")
    }

    RefreshList(selectIndex := 0) {
        labels := []
        for item in this.menuItems
            labels.Push(ListItemLabel(item))
        this.itemList.Delete()
        if labels.Length
            this.itemList.Add(labels)
        if (selectIndex > 0 && selectIndex <= labels.Length)
            this.itemList.Choose(selectIndex)
        this.UpdateButtons()
    }

    UpdateButtons(*) {
        selected := this.itemList.Value
        selectedType := selected ? this.menuItems[selected]["type"] : ""
        canEdit := selected && !IsSystemMenuItem(selectedType)
        this.editButton.Opt(canEdit ? "-Disabled" : "+Disabled")
        this.deleteButton.Opt(canEdit ? "-Disabled" : "+Disabled")
        this.upButton.Opt(selected > 1 ? "-Disabled" : "+Disabled")
        this.downButton.Opt(selected && selected < this.menuItems.Length ? "-Disabled" : "+Disabled")
    }

    OnAdd(*) {
        if this.editor
            return
        selected := this.itemList.Value
        insertPosition := selected ? selected + 1 : this.menuItems.Length + 1
        this.OpenItemEditor(0, 0, "Add Item", insertPosition)
    }

    OnEdit(*) {
        if this.editor
            return
        selected := this.itemList.Value
        if !selected
            return
        item := this.menuItems[selected]
        if IsSystemMenuItem(item["type"])
            return
        itemName := item["type"] = "separator"
            ? "---- Separator ----"
            : (item.Has("name") ? item["name"] : "Invalid item")
        title := "Edit Item (" itemName ")"
        this.OpenItemEditor(item, selected, title)
    }

    OpenItemEditor(item, position, title, insertPosition := 0) {
        this.window.Opt("+Disabled")
        try {
            this.editor := EditorDialog(
                this.window.Hwnd,
                item,
                this.OnItemSaved.Bind(this, position, insertPosition),
                this.OnEditorClosed.Bind(this),
                title
            )
        } catch as err {
            this.window.Opt("-Disabled")
            throw err
        }
    }

    OnItemSaved(position, insertPosition, item) {
        if position {
            item["index"] := position
            this.menuItems[position] := item
        } else {
            this.menuItems.InsertAt(insertPosition, item)
            this.ReindexMenuItems()
            position := insertPosition
        }
        this.menuItemsChanged := true
        duplicateShortcutKey := item.Has("shortcutKey") ? item["shortcutKey"] : ""
        if (duplicateShortcutKey != "" && HasDuplicateShortcutKey(this.menuItems, duplicateShortcutKey, position)) {
            ShowBannerMessage(
                "Shortcut '" StrUpper(duplicateShortcutKey) "' is already used.",
                "Shortcut will only apply to first item."
            )
        }
        this.RefreshList(position)
    }

    OnEditorClosed(*) {
        this.editor := 0
        this.window.Opt("-Disabled")
        if (WinGetID("A") != this.window.Hwnd)
            WinActivate("ahk_id " this.window.Hwnd)
    }

    OnDelete(*) {
        selected := this.itemList.Value
        if !selected || IsSystemMenuItem(this.menuItems[selected]["type"])
            return
        this.menuItems.RemoveAt(selected)
        this.ReindexMenuItems()
        this.menuItemsChanged := true
        this.RefreshList(Min(selected, this.menuItems.Length))
    }

    OnMoveUp(*) {
        selected := this.itemList.Value
        if (selected <= 1)
            return
        this.SwapMenuItems(selected, selected - 1)
    }

    OnMoveDown(*) {
        selected := this.itemList.Value
        if (selected < 1 || selected >= this.menuItems.Length)
            return
        this.SwapMenuItems(selected, selected + 1)
    }

    SwapMenuItems(first, second) {
        temp := this.menuItems[first]
        this.menuItems[first] := this.menuItems[second]
        this.menuItems[second] := temp
        this.ReindexMenuItems()
        this.menuItemsChanged := true
        this.RefreshList(second)
    }

    ReindexMenuItems() {
        for index, item in this.menuItems
            item["index"] := index
    }

    IsDirty() {
        global configNeedsSave

        return configNeedsSave || this.HasUserChanges()
    }

    HasUserChanges() {
        if this.menuItemsChanged
            return true
        return this.bannerMessageEnabled.Value != this.originalConfig["bannerMessageEnabled"]
            || this.bannerMessageTrayTip.Value != this.originalConfig["bannerMessageTrayTip"]
            || Trim(this.bannerMessageTime.Text) != this.originalConfig["bannerMessageTime"]
            || Trim(this.mouseClickDuration.Text) != this.originalConfig["mouseClickDuration"]
            || Trim(this.mouseThresholdPx.Text) != this.originalConfig["mouseThresholdPx"]
            || NormaliseMouseButton(this.mouseButton.Text) != this.originalConfig["mouseButton"]
            || NormaliseHotkeyModifier(this.hotkeyModifier.Text) != this.originalConfig["hotkeyModifier"]
            || NormaliseHotkey(this.hotkey.Text) != this.originalConfig["hotkey"]
            || (this.showTrayIcon.Value = 1) != this.originalConfig["showTrayIcon"]
            || NormaliseMenuRoute(this.settingsMenuItem.Text) != this.originalConfig["settingsMenuItem"]
            || NormaliseMenuRoute(this.reloadMenuItem.Text) != this.originalConfig["reloadMenuItem"]
            || NormaliseMenuRoute(this.exitMenuItem.Text) != this.originalConfig["exitMenuItem"]
            || this.iconColour.Text != this.originalConfig["iconColour"]
            || NormaliseUiTheme(this.uiTheme.Text) != this.originalConfig["uiTheme"]
    }

    ReadConfig(&config) {
        bannerMessageTimeText := Trim(this.bannerMessageTime.Text)
        mouseClickDurationText := Trim(this.mouseClickDuration.Text)
        mouseThresholdPxText := Trim(this.mouseThresholdPx.Text)
        if !RegExMatch(bannerMessageTimeText, "^\d+$") || bannerMessageTimeText < 101 || bannerMessageTimeText > 10000 {
            ShowConfirmationDialog(
                "Banner duration must be an integer from 101 to 10000 milliseconds.",
                scriptName " - Invalid setting",
                "OK",
                this.window.Hwnd
            )
            return false
        }
        if !RegExMatch(mouseThresholdPxText, "^\d+$")
            || mouseThresholdPxText < 0 || mouseThresholdPxText > 50 {
            ShowConfirmationDialog(
                "Mouse movement tolerance must be an integer from 0 to 50 pixels.",
                scriptName " - Invalid setting",
                "OK",
                this.window.Hwnd
            )
            return false
        }
        if !RegExMatch(mouseClickDurationText, "^\d+$") || mouseClickDurationText < 500 || mouseClickDurationText > 10000 {
            ShowConfirmationDialog(
                "Mouse-button hold duration must be an integer from 500 to 10000 milliseconds.",
                scriptName " - Invalid setting",
                "OK",
                this.window.Hwnd
            )
            return false
        }
        mouseButton := NormaliseMouseButton(this.mouseButton.Text)
        hotkeyModifier := NormaliseHotkeyModifier(this.hotkeyModifier.Text)
        hotkey := NormaliseHotkey(this.hotkey.Text)
        if (mouseButton = "" || hotkeyModifier = "" || hotkey = ""
            || GetKeyboardHotkeyName(hotkeyModifier, hotkey) = "") {
            ShowConfirmationDialog(
                "Select a valid mouse button, keyboard modifier, and hotkey.",
                scriptName " - Invalid setting",
                "OK",
                this.window.Hwnd
            )
            return false
        }

        showTrayIcon := this.showTrayIcon.Value = 1
        settingsMenuItem := NormaliseMenuRoute(this.settingsMenuItem.Text)
        reloadMenuItem := NormaliseMenuRoute(this.reloadMenuItem.Text)
        exitMenuItem := NormaliseMenuRoute(this.exitMenuItem.Text)
        uiTheme := NormaliseUiTheme(this.uiTheme.Text)
        if (uiTheme = "") {
            ShowConfirmationDialog("Select a valid theme.", scriptName " - Invalid setting", "OK", this.window.Hwnd)
            return false
        }
        if !HasRequiredMenuAccess(showTrayIcon, settingsMenuItem, exitMenuItem) {
            ShowConfirmationDialog(
                "If the tray icon is disabled, Settings and Exit must be enabled in the popup menu.",
                scriptName " - Settings",
                "OK",
                this.window.Hwnd
            )
            return false
        }

        config := Map(
            "bannerMessageEnabled", this.bannerMessageEnabled.Value = 1,
            "bannerMessageTime", bannerMessageTimeText + 0,
            "bannerMessageTrayTip", this.bannerMessageTrayTip.Value = 1,
            "hotkey", hotkey,
            "hotkeyModifier", hotkeyModifier,
            "iconColour", this.iconColour.Text,
            "mouseButton", mouseButton,
            "mouseClickDuration", mouseClickDurationText + 0,
            "mouseThresholdPx", mouseThresholdPxText + 0,
            "exitMenuItem", exitMenuItem,
            "reloadMenuItem", reloadMenuItem,
            "settingsMenuItem", settingsMenuItem,
            "showTrayIcon", showTrayIcon,
            "uiTheme", uiTheme
        )
        return true
    }

    OnSave(*) {
        if !this.IsDirty() {
            this.Finish()
            return
        }
        config := Map()
        if !this.ReadConfig(&config)
            return
        if WriteConfigFile(this.menuItems, config)
            this.Finish()
    }

    OnCancel(*) {
        if this.HasUserChanges() {
            answer := ShowConfirmationDialog(
                "Save changes before closing?",
                scriptName " - Settings",
                "YesNoCancel",
                this.window.Hwnd
            )
            if (answer = "Cancel")
                return
            if (answer = "Yes") {
                this.OnSave()
                return
            }
        }
        this.Finish()
    }

    OnClose(*) {
        this.OnCancel()
        return true
    }

    Finish() {
        global activeConfigDialog
        if !UnregisterGuiDropdownLists(this.window)
            return
        this.window.Destroy()
        SetConfigDialogActive(false)
        activeConfigDialog := 0
    }
}

class EditorDialog {
    __New(ownerHwnd, originalItem, saveCallback, closeCallback, title) {
        this.originalItem := IsObject(originalItem) ? CloneMenuItems([originalItem])[1] : Map()
        this.saveCallback := saveCallback
        this.closeCallback := closeCallback
        this.window := Gui("+Owner" ownerHwnd, title)
        this.window.Opt("+OwnDialogs")
        this.window.SetFont("s10")
        ApplyGuiTheme(this.window)

        this.window.Add("Text", "xm y+12 w75", "Type")
        typeOptions := []
        for itemType in ItemTypeOrder()
            typeOptions.Push(ItemTypeLabel(itemType))
        this.typeControl := this.window.Add("DropDownList", "x110 yp-3 w200", typeOptions)
        this.typeControl.OnEvent("Change", this.UpdateFields.Bind(this))

        this.window.Add("Text", "xm y+12 w75", "Name")
        this.nameControl := this.window.Add("Edit", DarkControlOptions("x110 yp-3 w455"))

        this.window.Add("Text", "xm y+12 w75", "Target")
        this.targetControl := this.window.Add("Edit", DarkControlOptions("x110 yp-3 w360"))

        this.browseButton := this.window.Add("Button", "x+8 yp-2 w88 h28", "Browse...")
        this.browseButton.OnEvent("Click", this.OnBrowse.Bind(this))

        this.window.Add("Text", "xm y+12 w75", "Shortcut key")
        this.shortcutKeyControl := this.window.Add("Edit", DarkControlOptions("x110 yp-3 w80"))

        this.okButton := this.window.Add("Button", "Default xm y+20 w95 h28", "OK")
        this.okButton.OnEvent("Click", this.OnSave.Bind(this))

        this.cancelButton := this.window.Add("Button", "x+8 yp w95 h28", "Cancel")
        this.cancelButton.OnEvent("Click", this.OnCancel.Bind(this))

        this.window.OnEvent("Close", this.OnClose.Bind(this))
        this.window.OnEvent("Escape", this.OnCancel.Bind(this))

        itemType := this.originalItem.Has("type") ? this.originalItem["type"] : ""
        typeLabel := ItemTypeLabel(itemType)
        this.typeControl.Choose(typeLabel != "" ? typeLabel : ItemTypeLabel("program"))
        if (itemType != "separator") {
            this.nameControl.Text := this.originalItem.Has("name") ? this.originalItem["name"] : ""
            this.shortcutKeyControl.Text := this.originalItem.Has("shortcutKey")
                ? this.originalItem["shortcutKey"] : ""
            this.targetControl.Text := this.originalItem.Has("target") ? this.originalItem["target"] : ""
        }
        this.UpdateFields()
        ApplyGuiControlTheme(this.window)
        this.window.Show("AutoSize")
    }

    UpdateFields(*) {
        entryType := ItemTypeFromLabel(this.typeControl.Text)
        disabled := entryType = "separator" ? "+Disabled" : "-Disabled"
        this.nameControl.Opt(disabled)
        this.shortcutKeyControl.Opt(disabled)
        this.targetControl.Opt(disabled)
        browseDisabled := entryType = "program" || entryType = "explorerpath" || entryType = "shellpath"
            ? "-Disabled" : "+Disabled"
        this.browseButton.Opt(browseDisabled)
    }

    OnBrowse(*) {
        entryType := ItemTypeFromLabel(this.typeControl.Text)
        currentTarget := ExpandEnvVars(Trim(this.targetControl.Text))
        try {
            switch entryType {
                case "program":
                    if !SplitProgramTarget(currentTarget, &programPath, &parameters)
                        programPath := currentTarget, parameters := ""
                    selectedTarget := FileSelect(
                        33,
                        programPath,
                        "Select a program or shortcut",
                        "Programs (*.exe; *.lnk)"
                    )
                case "explorerpath", "shellpath":
                    startingFolder := DirExist(currentTarget) ? currentTarget : A_Desktop
                    selectedTarget := DirSelect("*" startingFolder, 1, "Select a directory")
                default:
                    return
            }
        } catch as err {
            ShowBannerMessage("Failed opening browse dialog.", err.Message)
            return
        }

        if (selectedTarget != "") {
            if (entryType = "program" && parameters != "")
                selectedTarget .= " " parameters
            this.targetControl.Text := selectedTarget
        }
    }

    OnSave(*) {
        entryType := ItemTypeFromLabel(this.typeControl.Text)
        if (entryType = "") {
            ShowConfirmationDialog("Select a valid item type.", scriptName " - Invalid item", "OK", this.window.Hwnd)
            return
        }
        if (entryType = "separator") {
            item := Map("type", "separator")
            if this.originalItem.Has("index")
                item["index"] := this.originalItem["index"]
            this.saveCallback.Call(item)
            this.Finish()
            return
        }

        name := Trim(this.nameControl.Text)
        shortcutKey := Trim(this.shortcutKeyControl.Text)
        target := Trim(this.targetControl.Text)
        if (name = "" || InStr(name, "|")) {
            ShowConfirmationDialog(
                "Name must not be empty or contain a pipe character.",
                scriptName " - Invalid item",
                "OK",
                this.window.Hwnd
            )
            return
        }
        if (shortcutKey != "" && !RegExMatch(shortcutKey, "^[A-Za-z0-9]$")) {
            ShowConfirmationDialog(
                "Shortcut key must be blank or a single letter or number.",
                scriptName " - Invalid item",
                "OK",
                this.window.Hwnd
            )
            return
        }
        if !IsValidItemTarget(entryType, target, false) {
            ShowConfirmationDialog(
                "Target format is invalid for type '" this.typeControl.Text "'.",
                scriptName " - Invalid item",
                "OK",
                this.window.Hwnd
            )
            return
        }

        item := Map("type", entryType, "name", name, "shortcutKey", shortcutKey, "target", target)
        if this.originalItem.Has("index")
            item["index"] := this.originalItem["index"]
        this.saveCallback.Call(item)
        this.Finish()
    }

    OnCancel(*) {
        this.Finish()
    }

    OnClose(*) {
        this.Finish()
        return true
    }

    Finish() {
        if !UnregisterGuiDropdownLists(this.window)
            return
        this.window.Destroy()
        this.closeCallback.Call()
    }
}

; ================================================================================================================================================================
; FUNCTIONS.
; ================================================================================================================================================================

Jxon_Load(&src, args*) {
	key := "", is_key := false
	stack := [ tree := [] ]
	next := '"{[01234567890-tfn'
	pos := 0
	
	while ( (ch := SubStr(src, ++pos, 1)) != "" ) {
		if InStr(" `t`n`r", ch)
			continue
		if !InStr(next, ch, true) {
			testArr := StrSplit(SubStr(src, 1, pos), "`n")
			
			ln := testArr.Length
			col := pos - InStr(src, "`n",, -(StrLen(src)-pos+1))

			msg := Format("{}: line {} col {} (char {})"
			,   (next == "")      ? ["Extra data", ch := SubStr(src, pos)][1]
			  : (next == "'")     ? "Unterminated string starting at"
			  : (next == "\")     ? "Invalid \escape"
			  : (next == ":")     ? "Expecting ':' delimiter"
			  : (next == '"')     ? "Expecting object key enclosed in double quotes"
			  : (next == '"}')    ? "Expecting object key enclosed in double quotes or object closing '}'"
			  : (next == ",}")    ? "Expecting ',' delimiter or object closing '}'"
			  : (next == ",]")    ? "Expecting ',' delimiter or array closing ']'"
			  : [ "Expecting JSON value(string, number, [true, false, null], object or array)"
			    , ch := SubStr(src, pos, (SubStr(src, pos)~="[\]\},\s]|$")-1) ][1]
			, ln, col, pos)

			throw Error(msg, -1, ch)
		}
		
		obj := stack[1]
        is_array := (obj is Array)
		
		if i := InStr("{[", ch) { ; start new object / map?
			val := (i = 1) ? Map() : Array()	; ahk v2
			
			is_array ? obj.Push(val) : obj[key] := val
			stack.InsertAt(1,val)
			
			next := '"' ((is_key := (ch == "{")) ? "}" : "{[]0123456789-tfn")
		} else if InStr("}]", ch) {
			stack.RemoveAt(1)
            next := (stack[1]==tree) ? "" : (stack[1] is Array) ? ",]" : ",}"
		} else if InStr(",:", ch) {
			is_key := (!is_array && ch == ",")
			next := is_key ? '"' : '"{[0123456789-tfn'
		} else { ; string | number | true | false | null
			if (ch == '"') { ; string
				i := pos
				while i := InStr(src, '"',, i+1) {
					val := StrReplace(SubStr(src, pos+1, i-pos-1), "\\", "\u005C")
					if (SubStr(val, -1) != "\")
						break
				}
				if !i ? (pos--, next := "'") : 0
					continue

				pos := i ; update pos

				val := StrReplace(val, "\/", "/")
				val := StrReplace(val, '\"', '"')
				, val := StrReplace(val, "\b", "`b")
				, val := StrReplace(val, "\f", "`f")
				, val := StrReplace(val, "\n", "`n")
				, val := StrReplace(val, "\r", "`r")
				, val := StrReplace(val, "\t", "`t")

				i := 0
				while i := InStr(val, "\",, i+1) {
					if (SubStr(val, i+1, 1) != "u") ? (pos -= StrLen(SubStr(val, i)), next := "\") : 0
						continue 2

					xxxx := Abs("0x" . SubStr(val, i+2, 4)) ; \uXXXX - JSON unicode escape sequence
					if (xxxx < 0x100)
						val := SubStr(val, 1, i-1) . Chr(xxxx) . SubStr(val, i+6)
				}
				
				if is_key {
					key := val, next := ":"
					continue
				}
			} else { ; number | true | false | null
				val := SubStr(src, pos, i := RegExMatch(src, "[\]\},\s]|$",, pos)-pos)
				
                if IsInteger(val)
                    val += 0
                else if IsFloat(val)
                    val += 0
                else if (val == "true" || val == "false")
                    val := (val == "true")
                else if (val == "null")
                    val := ""
                else if is_key {
                    pos--, next := "#"
                    continue
                }
				
				pos += i-1
			}
			
			is_array ? obj.Push(val) : obj[key] := val
			next := obj == tree ? "" : is_array ? ",]" : ",}"
		}
	}
	
	return tree[1]
}

Jxon_Dump(obj, indent:="", lvl:=1) {
	if IsObject(obj) {
        If !(obj is Array || obj is Map || obj is String || obj is Number)
			throw Error("Object type not supported.", -1, Format("<Object at 0x{:p}>", ObjPtr(obj)))
		
		if IsInteger(indent)
		{
			if (indent < 0)
				throw Error("Indent parameter must be a postive integer.", -1, indent)
			spaces := indent, indent := ""
			
			Loop spaces ; ===> changed
				indent .= " "
		}
		indt := ""
		
		Loop indent ? lvl : 0
			indt .= indent
        
        is_array := (obj is Array)
        
		lvl += 1, out := "" ; Make #Warn happy
		for k, v in obj {
			if IsObject(k) || (k == "")
				throw Error("Invalid object key.", -1, k ? Format("<Object at 0x{:p}>", ObjPtr(obj)) : "<blank>")
			
			if !is_array ;// key ; ObjGetCapacity([k], 1)
				out .= (ObjGetCapacity([k]) ? Jxon_Dump(k) : escape_str(k)) (indent ? ": " : ":") ; token + padding
			
			out .= Jxon_Dump(v, indent, lvl) ; value
				.  ( indent ? ",`n" . indt : "," ) ; token + indent
		}

		if (out != "") {
			out := Trim(out, ",`n" . indent)
			if (indent != "")
				out := "`n" . indt . out . "`n" . SubStr(indt, StrLen(indent)+1)
		}
		
		return is_array ? "[" . out . "]" : "{" . out . "}"
	
    } Else If (obj is Number)
        return obj
    
    Else ; String
        return escape_str(obj)
	
    escape_str(obj) {
        obj := StrReplace(obj,"\","\\")
        obj := StrReplace(obj,"`t","\t")
        obj := StrReplace(obj,"`r","\r")
        obj := StrReplace(obj,"`n","\n")
        obj := StrReplace(obj,"`b","\b")
        obj := StrReplace(obj,"`f","\f")
        obj := StrReplace(obj,"/","\/")
        obj := StrReplace(obj,'"','\"')
        
        return '"' obj '"'
    }
}

ShowDialogMessage(line1 := "", line2 := "", line3 := "", line4 := "", line5 := "", line6 := "", line7 := "", line8 := "", line9 := "", line10 := "") {
	global scriptName
	messageText := ""
	if (line1) messageText .= line1
	if (line2) messageText .= "`n" line2
	if (line3) messageText .= "`n" line3
	if (line4) messageText .= "`n" line4
	if (line5) messageText .= "`n" line5
	if (line6) messageText .= "`n" line6
	if (line7) messageText .= "`n" line7
	if (line8) messageText .= "`n" line8
	if (line9) messageText .= "`n" line9
	if (line10) messageText .= "`n" line10
	messageText := RTrim(messageText, "`n")
	dialogGui := Gui("+AlwaysOnTop +Border -MinimizeBox -MaximizeBox", scriptName)
	dialogGui.SetFont("s10")
	ApplyGuiTheme(dialogGui)
	dialogGui.Add("Text", "Left", messageText)
	dialogGui.Add("Button", "Default w80", "OK").OnEvent("Click", (*) => DestroyThemedGui(dialogGui))
	dialogGui.OnEvent("Close", DestroyThemedGui.Bind(dialogGui))
	dialogGui.OnEvent("Escape", DestroyThemedGui.Bind(dialogGui))
	ApplyGuiControlTheme(dialogGui)
	dialogGui.Show("AutoSize Center")
	WinWaitClose(dialogGui.Hwnd)
}

; Toast notifications support up to four short body lines.
ShowBannerMessage(line1 := "", line2 := "", line3 := "", line4 := "") {
    global scriptConfig

    if scriptConfig["bannerMessageEnabled"] {
        if (!scriptConfig["bannerMessageTrayTip"]) {
            messageText := scriptName
            if (line1) messageText .= "`n" line1
            if (line2) messageText .= "`n" line2
            if (line3) messageText .= "`n" line3
            if (line4) messageText .= "`n" line4

            messageText := RTrim(messageText, "`n")

            bannerGui := Gui("-Caption +ToolWindow +AlwaysOnTop +Border +E0x80020 +E0x08000000")
            bannerGui.SetFont("s11")
            ApplyGuiTheme(bannerGui, 11)
            bannerGui.Add("Text", "Center", messageText)
            ApplyGuiControlTheme(bannerGui)
            bannerGui.Show("AutoSize Center NA")

            WinSetTransparent(255, bannerGui.Hwnd)

            SetTimer(() => DestroyThemedGui(bannerGui), scriptConfig["bannerMessageTime"])
        } else {
            toastLines := []
            for line in [line1, line2, line3, line4] {
                line := FormatToastLine(line)
                if (line != "")
                    toastLines.Push(line)
            }
            messageText := ""
            for line in toastLines
                messageText .= (messageText = "" ? "" : "`n") line
            TrayTip(messageText, scriptName, 16)
            SetTimer(ClearBannerMessageTrayTip, -scriptConfig["bannerMessageTime"])
        }
    }
}

FormatToastLine(text) {
    text := Trim(RegExReplace(text, "[\r\n]+", " "))
    if (StrLen(text) > 48)
        text := SubStr(text, 1, 45) "..."
    return text
}

ClearBannerMessageTrayTip(*) {
    TrayTip()
}

ShowConfigAdvisories(advisories) {
    if !advisories.Length
        return

    advisoryCount := advisories.Length
    title := advisoryCount = 1 ? "One config warning." : advisoryCount " config warnings."
    firstDetail := advisories[1]
    secondDetail := advisoryCount > 1 ? advisories[2] : ""
    remainingDetail := advisoryCount > 2
        ? Format("{1} more; review config.", advisoryCount - 2)
        : ""
    ShowBannerMessage(title, firstDetail, secondDetail, remainingDetail)
}

ShowConfirmationDialog(messageText, title, buttonSet, ownerHwnd := 0) {
    switch buttonSet {
        case "OK":
            buttonLabels := ["OK"]
            closeResult := "OK"
        case "YesNoCancel":
            buttonLabels := ["Yes", "No", "Cancel"]
            closeResult := "Cancel"
        default:
            throw Error("Unsupported button set: " buttonSet)
    }

    options := "+Border -MinimizeBox -MaximizeBox"
    if ownerHwnd
        options .= " +Owner" ownerHwnd
    dialogGui := Gui(options, title)
    dialogGui.SetFont("s10")
    ApplyGuiTheme(dialogGui)
    dialogGui.Add("Text", "Left", messageText)
    result := Map("value", "")
    for index, label in buttonLabels {
        buttonOptions := index = 1 ? "Default w80" : "x+8 yp w80"
        button := dialogGui.Add("Button", buttonOptions, label)
        button.OnEvent("Click", CloseConfirmationDialog.Bind(dialogGui, result, label, ownerHwnd))
    }
    dialogGui.OnEvent("Close", CloseConfirmationDialog.Bind(dialogGui, result, closeResult, ownerHwnd))
    dialogGui.OnEvent("Escape", CloseConfirmationDialog.Bind(dialogGui, result, closeResult, ownerHwnd))

    ApplyGuiControlTheme(dialogGui)
    dialogHwnd := dialogGui.Hwnd
    if ownerHwnd
        WinSetEnabled(false, "ahk_id " ownerHwnd)
    try {
        dialogGui.Show("AutoSize Center")
        WinWaitClose(dialogHwnd)
    } finally {
        if WinExist("ahk_id " dialogHwnd) {
            if UnregisterGuiDropdownLists(dialogGui)
                dialogGui.Destroy()
        }
        if ownerHwnd && (WinGetStyle("ahk_id " ownerHwnd) & 0x08000000)
            WinSetEnabled(true, "ahk_id " ownerHwnd)
    }
    return result["value"]
}

CloseConfirmationDialog(dialogGui, result, answer, ownerHwnd, *) {
    result["value"] := answer
    if UnregisterGuiDropdownLists(dialogGui)
        dialogGui.Destroy()
    if ownerHwnd {
        WinSetEnabled(true, "ahk_id " ownerHwnd)
        if (WinGetID("A") != ownerHwnd)
            WinActivate("ahk_id " ownerHwnd)
    }
    return true
}

RegisterGuiThemeHandling() {
    OnMessage(0x0134, HandleDarkDropdownListColour)
    OnExit(CleanupDarkListBrush)
}

IsGuiDarkMode() {
    global scriptConfig

    switch scriptConfig["uiTheme"] {
        case "dark":
            return true
        case "system":
            try {
                return RegRead(
                    "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize",
                    "AppsUseLightTheme"
                ) = 0
            } catch {
                return false
            }
    }
    return false
}

ApplyGuiTheme(guiWindow, fontSize := 10) {
    if !IsGuiDarkMode()
        return

    guiWindow.BackColor := "202020"
    guiWindow.SetFont("s" fontSize " cE0E0E0")

    DllCall(
        "dwmapi\DwmSetWindowAttribute",
        "ptr", guiWindow.Hwnd,
        "uint", 20,
        "int*", 1,
        "uint", 4,
        "int"
    )
}

DarkControlOptions(options) {
    if IsGuiDarkMode()
        return options " Background303030 cFFFFFF -E0x200 Border"
    return options
}

SetThemedGuiFont(guiWindow, options, fontName := "") {
    if IsGuiDarkMode()
        options .= " cE0E0E0"
    if (fontName = "")
        guiWindow.SetFont(options)
    else
        guiWindow.SetFont(options, fontName)
}

ApplyGuiControlTheme(guiWindow) {
    global darkDropdownListWindows
    global darkListBrush
    global themedGuiWindowHandles

    themedGuiWindowHandles[ObjPtr(guiWindow)] := guiWindow.Hwnd
    if !IsGuiDarkMode()
        return

    for guiControl in guiWindow {
        switch guiControl.Type {
            case "Button", "Edit", "CheckBox", "ComboBox", "ListBox":
                themeName := "DarkMode_Explorer"
            case "Progress", "DDL":
                themeName := "DarkMode_CFD"
            default:
                continue
        }

        if (guiControl.Type = "DDL")
            guiControl.Opt("Background303030 cFFFFFF")
        else if (guiControl.Type = "Progress")
            guiControl.Opt("c4A90D9 Background303030")

        DllCall(
            "uxtheme\SetWindowTheme",
            "ptr", guiControl.Hwnd,
            "wstr", themeName,
            "ptr", 0,
            "int"
        )

        if (guiControl.Type = "DDL") {
            cbInfo := Buffer(40 + 3 * A_PtrSize, 0)
            NumPut("uint", cbInfo.Size, cbInfo, 0)
            if !DllCall("GetComboBoxInfo", "ptr", guiControl.Hwnd, "ptr", cbInfo, "int")
                throw OSError()

            listHwnd := NumGet(cbInfo, 40 + 2 * A_PtrSize, "ptr")
            if listHwnd {
                if !darkListBrush {
                    darkListBrush := DllCall("gdi32\CreateSolidBrush", "uint", 0x202020, "ptr")
                    if !darkListBrush
                        throw OSError()
                }
                DllCall("uxtheme\SetWindowTheme", "ptr", listHwnd, "wstr", "DarkMode_Explorer", "ptr", 0, "int")
                darkDropdownListWindows[listHwnd] := guiWindow.Hwnd
            }
        }
    }
}

HandleDarkDropdownListColour(hdc, listHwnd, msg, hwnd) {
    global darkDropdownListWindows
    global darkListBrush

    if !IsGuiDarkMode() || !darkListBrush || !darkDropdownListWindows.Has(listHwnd)
        return

    if (DllCall("gdi32\SetTextColor", "ptr", hdc, "uint", 0xE0E0E0, "uint") = 0xFFFFFFFF)
        throw OSError()
    if (DllCall("gdi32\SetBkColor", "ptr", hdc, "uint", 0x202020, "uint") = 0xFFFFFFFF)
        throw OSError()

    return darkListBrush
}

UnregisterGuiDropdownLists(guiWindow) {
    global darkDropdownListWindows
    global themedGuiWindowHandles

    guiKey := ObjPtr(guiWindow)
    if !themedGuiWindowHandles.Has(guiKey)
        return false

    ownerHwnd := themedGuiWindowHandles[guiKey]
    themedGuiWindowHandles.Delete(guiKey)
    listHandles := []
    for listHwnd, listOwnerHwnd in darkDropdownListWindows {
        if (listOwnerHwnd = ownerHwnd)
            listHandles.Push(listHwnd)
    }
    for listHwnd in listHandles
        darkDropdownListWindows.Delete(listHwnd)
    return true
}

DestroyThemedGui(guiWindow, *) {
    if !UnregisterGuiDropdownLists(guiWindow)
        return true
    guiWindow.Destroy()
    return true
}

CleanupDarkListBrush(*) {
    global darkListBrush

    if darkListBrush {
        DllCall("gdi32\DeleteObject", "ptr", darkListBrush, "int")
        darkListBrush := 0
    }
}

LoadConfig(configPath) {
    global scriptConfig
    global menuItems
    global configNeedsSave

    defaultJson := "
    (
    {
        "menuItems": [
            { "index": 1, "type": "url", "name": "DuckDuckGo (example url)", "shortcutKey": "d", "target": "https://duckduckgo.com" },
            { "index": 2, "type": "separator" },
            { "index": 3, "type": "program", "name": "Notepad (example program)", "shortcutKey": "n", "target": "%WINDIR%\\System32\\notepad.exe" },
            { "index": 4, "type": "program", "name": "Task Manager (example shortcut)", "shortcutKey": "t", "target": "%ALLUSERSPROFILE%\\Microsoft\\Windows\\Start Menu\\Programs\\System Tools\\Task Manager.lnk" },
            { "index": 5, "type": "separator" },
            { "index": 6, "type": "shellpath", "name": "Desktop (example shellpath)", "shortcutKey": "1", "target": "%USERPROFILE%\\Desktop" },
            { "index": 7, "type": "explorerpath", "name": "Desktop (example explorerpath)", "shortcutKey": "2", "target": "%USERPROFILE%\\Desktop" },
            { "index": 8, "type": "separator" },
            { "index": 9, "type": "settings" },
            { "index": 10, "type": "reload" },
            { "index": 11, "type": "exit" }
        ],
        "config": {
            "bannerMessageEnabled": true,
            "bannerMessageTime": 5000,
            "bannerMessageTrayTip": false,
            "hotkey": "E",
            "hotkeyModifier": "ctrl",
            "iconColour": "Pink",
            "mouseButton": "middle",
            "mouseClickDuration": 500,
            "mouseThresholdPx": 5,
            "exitMenuItem": "traymenu",
            "reloadMenuItem": "traymenu",
            "settingsMenuItem": "both",
            "showTrayIcon": true,
            "uiTheme": "light"
        }
    }
    )"

    if !FileExist(configPath) {
        try {
            defaults := Jxon_Load(&defaultJson)
            FileAppend(Jxon_Dump(defaults, 4), configPath, "UTF-8")
        }
        catch as err {
            ShowDialogMessage("LoadConfig: Failed to create the configuration file.", configPath, err.Message)
            return false
        }
    }

    try source := FileRead(configPath, "UTF-8")
    catch as err {
        ShowDialogMessage("LoadConfig: Failed to read the configuration file.", configPath, err.Message)
        return false
    }

    try entries := Jxon_Load(&source)
    catch as err {
        ShowDialogMessage("LoadConfig: Invalid JSON.", configPath, err.Message)
        return false
    }

    if !(entries is Map) || !entries.Has("menuItems") || !entries.Has("config")
        || !(entries["menuItems"] is Array) || !(entries["config"] is Map) {
        ShowDialogMessage("LoadConfig: Invalid data.", "Expected a menuItems array and a settings section.", configPath)
        return false
    }

    loadedConfig := entries["config"]
    advisories := []
    requiredConfig := [
        "bannerMessageEnabled", "bannerMessageTrayTip", "bannerMessageTime",
        "mouseClickDuration", "iconColour"
    ]
    for settingName in requiredConfig {
        if !loadedConfig.Has(settingName) {
            ShowDialogMessage("LoadConfig: Missing configuration property.", settingName)
            return false
        }
    }

    bannerMessageEnabled := loadedConfig["bannerMessageEnabled"]
    bannerMessageTrayTip := loadedConfig["bannerMessageTrayTip"]
    bannerMessageTime := loadedConfig["bannerMessageTime"]
    mouseClickDuration := loadedConfig["mouseClickDuration"]
    needsConfigSave := !loadedConfig.Has("mouseButton")
        || !loadedConfig.Has("hotkeyModifier")
        || !loadedConfig.Has("hotkey")
        || !loadedConfig.Has("mouseThresholdPx")
    mouseThresholdPx := loadedConfig.Has("mouseThresholdPx")
        ? loadedConfig["mouseThresholdPx"] : 5
    mouseButton := loadedConfig.Has("mouseButton")
        ? (Type(loadedConfig["mouseButton"]) = "String" ? NormaliseMouseButton(loadedConfig["mouseButton"]) : "")
        : "middle"
    if !loadedConfig.Has("mouseButton")
        needsConfigSave := true
    hotkeyModifier := loadedConfig.Has("hotkeyModifier")
        ? (Type(loadedConfig["hotkeyModifier"]) = "String" ? NormaliseHotkeyModifier(loadedConfig["hotkeyModifier"]) : "")
        : "ctrl"
    if !loadedConfig.Has("hotkeyModifier")
        needsConfigSave := true
    hotkey := loadedConfig.Has("hotkey") ? loadedConfig["hotkey"] : "E"
    hotkey := Type(hotkey) = "String" ? NormaliseHotkey(hotkey) : ""
    if (IsInteger(mouseClickDuration) && mouseClickDuration >= 1 && mouseClickDuration < 500) {
        adjustedDuration := 500
        migrationMessage := Format(
            "The saved threshold is below the supported 500-10000 ms range. Using {1} ms; save Settings to update the configuration.",
            adjustedDuration
        )
        advisories.Push(migrationMessage)
        mouseClickDuration := adjustedDuration
        needsConfigSave := true
    }
    showTrayIcon := loadedConfig.Has("showTrayIcon") ? loadedConfig["showTrayIcon"] : true
    settingsMenuItem := loadedConfig.Has("settingsMenuItem")
        ? loadedConfig["settingsMenuItem"] : "both"
    settingsMenuItem := Type(settingsMenuItem) = "String" ? NormaliseMenuRoute(settingsMenuItem) : ""
    reloadMenuItem := loadedConfig.Has("reloadMenuItem") ? loadedConfig["reloadMenuItem"] : "traymenu"
    reloadMenuItem := Type(reloadMenuItem) = "String" ? NormaliseMenuRoute(reloadMenuItem) : ""
    exitMenuItem := loadedConfig.Has("exitMenuItem") ? loadedConfig["exitMenuItem"] : "traymenu"
    exitMenuItem := Type(exitMenuItem) = "String" ? NormaliseMenuRoute(exitMenuItem) : ""
    iconColour := Type(loadedConfig["iconColour"]) = "String"
        ? NormaliseIconColour(Trim(loadedConfig["iconColour"])) : ""
    uiTheme := loadedConfig.Has("uiTheme")
        ? (Type(loadedConfig["uiTheme"]) = "String" ? NormaliseUiTheme(loadedConfig["uiTheme"]) : "")
        : "light"
    if ((bannerMessageEnabled != true && bannerMessageEnabled != false)
        || (bannerMessageTrayTip != true && bannerMessageTrayTip != false)
        || (showTrayIcon != true && showTrayIcon != false)
        || !IsInteger(bannerMessageTime) || bannerMessageTime <= 100 || bannerMessageTime > 10000
        || !IsInteger(mouseClickDuration) || mouseClickDuration < 500 || mouseClickDuration > 10000
        || !IsInteger(mouseThresholdPx) || mouseThresholdPx < 0 || mouseThresholdPx > 50
        || (mouseButton = "") || (hotkeyModifier = "") || (hotkey = "")
        || (GetKeyboardHotkeyName(hotkeyModifier, hotkey) = "")
        || !IsValidMenuRoute(settingsMenuItem)
        || !IsValidMenuRoute(reloadMenuItem, true)
        || !IsValidMenuRoute(exitMenuItem)
        || !HasRequiredMenuAccess(showTrayIcon, settingsMenuItem, exitMenuItem)
        || (iconColour = "")
        || (uiTheme = "")) {
        ShowDialogMessage(
            "LoadConfig: Invalid setting.",
            "One or more settings, triggers, or menu routes are invalid. Settings and Exit must have an access path if the tray icon is disabled."
        )
        return false
    }

    scriptConfig := Map(
        "bannerMessageEnabled", bannerMessageEnabled,
        "bannerMessageTime", bannerMessageTime,
        "bannerMessageTrayTip", bannerMessageTrayTip,
        "hotkey", hotkey,
        "hotkeyModifier", hotkeyModifier,
        "iconColour", iconColour,
        "mouseButton", mouseButton,
        "mouseClickDuration", mouseClickDuration,
        "mouseThresholdPx", mouseThresholdPx,
        "exitMenuItem", exitMenuItem,
        "reloadMenuItem", reloadMenuItem,
        "settingsMenuItem", settingsMenuItem,
        "showTrayIcon", showTrayIcon,
        "uiTheme", uiTheme
    )
    orderedMenuItems := []
    usedIndexes := Map()
    systemItems := Map()
    maxItemIndex := 0
    for entryPosition, entry in entries["menuItems"] {
        entryIsMap := entry is Map
        entryType := entryIsMap && entry.Has("type") && Type(entry["type"]) = "String"
            ? StrLower(Trim(entry["type"])) : ""
        hasValidIndex := entryIsMap && entry.Has("index")
            && IsInteger(entry["index"]) && entry["index"] >= 1
        itemIndex := hasValidIndex ? entry["index"] + 0 : entryPosition
        maxItemIndex := Max(maxItemIndex, itemIndex)
        item := Map("index", itemIndex, "type", entryType)
        invalidReason := ""

        if !entryIsMap {
            item["type"] := "__invalid"
            item["name"] := "Invalid item " entryPosition
            item["shortcutKey"] := ""
            item["target"] := ""
            invalidReason := "Item " entryPosition " is not an object."
        } else {
            if !hasValidIndex
                advisories.Push("Item " entryPosition " has an invalid index; its list position is used.")
            if usedIndexes.Has(itemIndex)
                advisories.Push("Index " itemIndex " is duplicated; items remain in their current order.")
            usedIndexes[itemIndex] := true

            if IsSystemMenuItem(entryType) {
                if systemItems.Has(entryType) {
                    item["type"] := "__invalid"
                    item["name"] := "Duplicate built-in item: " entryType
                    item["shortcutKey"] := ""
                    item["target"] := ""
                    invalidReason := "Duplicate built-in item '" entryType "'."
                } else {
                    systemItems[entryType] := true
                }
            } else if (entryType = "separator") {
                if (entry.Has("name") || entry.Has("shortcutKey") || entry.Has("target"))
                    invalidReason := "Separator items cannot have a name, shortcut key, or target."
            } else if InStr("|program|explorerpath|shellpath|url|", "|" entryType "|") {
                item["name"] := entry.Has("name") && Type(entry["name"]) = "String"
                    ? Trim(entry["name"]) : ""
                item["shortcutKey"] := entry.Has("shortcutKey") && Type(entry["shortcutKey"]) = "String"
                    ? Trim(entry["shortcutKey"]) : ""
                item["target"] := entry.Has("target") && Type(entry["target"]) = "String"
                    ? Trim(entry["target"]) : ""
                if (!entry.Has("name") || !entry.Has("shortcutKey") || !entry.Has("target")
                    || Type(entry.Get("name", "")) != "String"
                    || Type(entry.Get("shortcutKey", "")) != "String"
                    || Type(entry.Get("target", "")) != "String") {
                    invalidReason := "Item " entryPosition " has invalid fields."
                } else if (item["name"] = "" || item["target"] = ""
                    || (item["shortcutKey"] != "" && !RegExMatch(item["shortcutKey"], "^[A-Za-z0-9]$"))) {
                    invalidReason := "Item " entryPosition " has an empty name/target or invalid shortcut key."
                } else {
                    resolvedTarget := entryType = "url" ? item["target"] : ExpandEnvVars(item["target"])
                    if !IsValidItemTarget(entryType, resolvedTarget, true)
                        invalidReason := "Item " entryPosition " has an invalid or unavailable target."
                }
            } else {
                item["type"] := "__invalid"
                item["name"] := entry.Has("name") && Type(entry["name"]) = "String"
                    ? Trim(entry["name"]) : "Invalid item " entryPosition
                item["shortcutKey"] := entry.Has("shortcutKey") && Type(entry["shortcutKey"]) = "String"
                    ? Trim(entry["shortcutKey"]) : ""
                item["target"] := entry.Has("target") && Type(entry["target"]) = "String"
                    ? Trim(entry["target"]) : ""
                invalidReason := "Item " entryPosition " has an unknown or missing type."
            }
        }

        if (invalidReason != "") {
            item["_invalidReason"] := invalidReason
            item["_rawEntry"] := entry
            advisories.Push(invalidReason " It remains available in Settings to edit.")
        }

        insertPosition := 1
        while (insertPosition <= orderedMenuItems.Length && orderedMenuItems[insertPosition]["index"] < itemIndex)
            insertPosition += 1
        orderedMenuItems.InsertAt(insertPosition, item)
    }

    for entryType in ["settings", "reload", "exit"] {
        if !systemItems.Has(entryType) {
            maxItemIndex += 1
            orderedMenuItems.Push(Map("index", maxItemIndex, "type", entryType))
        }
    }

    menuItems := orderedMenuItems
    configNeedsSave := needsConfigSave
    ShowConfigAdvisories(advisories)
    return true
}

IsSystemMenuItem(itemType) {
    return InStr("|settings|reload|exit|", "|" itemType "|") != 0
}

IsValidMenuRoute(route, allowHide := false) {
    validRoutes := allowHide ? "|popupmenu|traymenu|both|hide|" : "|popupmenu|traymenu|both|"
    return InStr(validRoutes, "|" route "|") != 0
}

HasRequiredMenuAccess(showTrayIcon, settingsMenuItem, exitMenuItem) {
    return showTrayIcon
        || (MenuRouteIncludes(settingsMenuItem, "popupmenu")
            && MenuRouteIncludes(exitMenuItem, "popupmenu"))
}

GetSystemItemRoute(itemType, config) {
    switch itemType {
        case "settings":
            return config["settingsMenuItem"]
        case "reload":
            return config["reloadMenuItem"]
        case "exit":
            return config["exitMenuItem"]
    }
    return "hide"
}

MenuRouteIncludes(route, menuName) {
    return route = "both" || route = menuName
}

SystemItemLabel(itemType) {
    switch itemType {
        case "settings":
            return "Settings"
        case "reload":
            return "Reload"
        case "exit":
            return "Exit"
    }
    return ""
}

ItemTypeDisplayNames() {
    return Map(
        "url", "URL",
        "program", "Program (.exe or .lnk)",
        "explorerpath", "Directory (explorer)",
        "shellpath", "Directory (shell)",
        "separator", "Separator"
    )
}

ItemTypeOrder() {
    return ["url", "program", "explorerpath", "shellpath", "separator"]
}

ItemTypeLabel(itemType) {
    names := ItemTypeDisplayNames()
    return names.Has(itemType) ? names[itemType] : ""
}

ItemTypeFromLabel(label) {
    for itemType in ItemTypeOrder() {
        if (ItemTypeLabel(itemType) = label)
            return itemType
    }
    return ""
}

ListItemLabel(item) {
    if (item["type"] = "separator")
        return "---- Separator ----"
    if IsSystemMenuItem(item["type"])
        return SystemItemLabel(item["type"])
    label := item.Has("name") ? item["name"] : "Invalid item"
    return item.Has("_invalidReason") ? "! " label : label
}

NormaliseMenuRoute(label) {
    route := StrLower(Trim(label))
    switch route {
        case "popup menu", "popupmenu":
            return "popupmenu"
        case "tray menu", "traymenu":
            return "traymenu"
        case "popup and tray menus", "popupandtraymenus", "both":
            return "both"
        case "hide":
            return "hide"
    }
    return ""
}

MenuRouteChoice(route, allowHide := false) {
    switch route {
        case "popupmenu":
            return 1
        case "traymenu":
            return 2
        case "both":
            return 3
        case "hide":
            return allowHide ? 4 : 1
    }
    return 1
}

NormaliseUiTheme(theme) {
    switch StrLower(Trim(theme)) {
        case "light":
            return "light"
        case "dark":
            return "dark"
        case "follow system", "system":
            return "system"
    }
    return ""
}

UiThemeChoice(theme) {
    switch theme {
        case "light":
            return 1
        case "dark":
            return 2
        case "system":
            return 3
    }
    return 1
}

IsValidItemTarget(entryType, target, checkExists := true) {
    switch entryType {
        case "url":
            return RegExMatch(target, "i)^https?://[^/?#\s]+(?:[/?#][^\s]*)?$")
        case "program":
            if !SplitProgramTarget(target, &programPath, &parameters)
                return false
            if !IsValidWindowsPathFormat(programPath)
                return false
            fileAttributes := FileExist(programPath)
            return !checkExists || (fileAttributes && !InStr(fileAttributes, "D"))
        case "explorerpath", "shellpath":
            return IsValidWindowsPathFormat(target) && (!checkExists || DirExist(target))
    }
    return false
}

SplitProgramTarget(target, &programPath, &parameters) {
    programPath := ""
    parameters := ""
    if RegExMatch(target, "[\r\n]")
        return false

    if RegExMatch(target, 'i)^"([^"]+\.(?:exe|lnk))"(?:\s+(.*))?$', &match) {
        programPath := match[1]
        parameters := match[2]
    } else if RegExMatch(target, "i)^(.+?\.(?:exe|lnk))(?=\s|$)(?:\s+(.*))?$", &match) {
        programPath := match[1]
        parameters := match[2]
    } else {
        return false
    }

    return (programPath != "") && !RegExMatch(parameters, "[\r\n]")
}

IsValidWindowsPathFormat(path) {
    if InStr(path, Chr(34)) || RegExMatch(path, "[<>|?*]")
        return false
    return RegExMatch(path, "i)^(?:[A-Z]:\\|\\\\[^\\]+\\[^\\]+|%[^%]+%(?:\\|$))")
}

SetConfigDialogActive(isActive) {
    global configDialogOpen
    configDialogOpen := isActive
}

CloneConfig(source) {
    result := Map()
    for key, value in source
        result[key] := value
    return result
}

CloneMenuItems(source) {
    result := []
    for item in source {
        copy := Map()
        for key, value in item
            copy[key] := value
        result.Push(copy)
    }
    return result
}

HasDuplicateShortcutKey(menuItems, shortcutKey, ignoredIndex) {
    normalisedShortcutKey := StrLower(shortcutKey)
    for index, item in menuItems {
        if (index = ignoredIndex || !item.Has("shortcutKey") || item["shortcutKey"] = "")
            continue
        if (StrLower(item["shortcutKey"]) = normalisedShortcutKey)
            return true
    }
    return false
}

WriteConfigFile(menuItemsToSave, config) {
    global scriptConfig
    global configFile
    global configDialogOpen
    global menuItems
    global configNeedsSave

    orderedMenuItems := []
    for index, item in menuItemsToSave {
        if item.Has("_rawEntry") {
            rawEntry := item["_rawEntry"]
            if rawEntry is Map {
                rawEntry := CloneConfig(rawEntry)
                rawEntry["index"] := index
            }
            orderedMenuItems.Push(rawEntry)
            continue
        }
        serializedItem := Map("index", index, "type", item["type"])
        if (item["type"] != "separator" && !IsSystemMenuItem(item["type"])) {
            serializedItem["name"] := item["name"]
            serializedItem["shortcutKey"] := item["shortcutKey"]
            serializedItem["target"] := item["target"]
        }
        orderedMenuItems.Push(serializedItem)
    }

    serializedConfig := Map(
        "bannerMessageEnabled", config["bannerMessageEnabled"],
        "bannerMessageTime", config["bannerMessageTime"],
        "bannerMessageTrayTip", config["bannerMessageTrayTip"],
        "hotkey", config["hotkey"],
        "hotkeyModifier", config["hotkeyModifier"],
        "iconColour", config["iconColour"],
        "mouseButton", config["mouseButton"],
        "mouseClickDuration", config["mouseClickDuration"],
        "mouseThresholdPx", config["mouseThresholdPx"],
        "exitMenuItem", config["exitMenuItem"],
        "reloadMenuItem", config["reloadMenuItem"],
        "settingsMenuItem", config["settingsMenuItem"],
        "showTrayIcon", config["showTrayIcon"],
        "uiTheme", config["uiTheme"]
    )
    root := Map("menuItems", orderedMenuItems, "config", serializedConfig)

    temporaryPath := configFile ".tmp-" A_TickCount
    try {
        json := Jxon_Dump(root, 4)
        file := FileOpen(temporaryPath, "w", "UTF-8")
        if !IsObject(file)
            throw Error("FileOpen returned no temporary file handle.")
        try file.Write(json)
        finally file.Close()
        FileMove(temporaryPath, configFile, true)

        scriptConfig := serializedConfig
        menuItems := CloneMenuItems(menuItemsToSave)
        RebuildMenus()
        RegisterGlobalTriggers()
        configNeedsSave := false
        if configDialogOpen
            SetConfigDialogActive(true)
        return true
    } catch as err {
        if FileExist(temporaryPath) {
            try FileDelete(temporaryPath)
            catch as cleanupError {
                ShowDialogMessage(
                    "WriteConfigFile: Failed to remove temporary file.",
                    temporaryPath,
                    cleanupError.Message
                )
            }
        }
        ShowDialogMessage("WriteConfigFile: Failed to save.", configFile, err.Message)
        return false
    }
}

ShowConfigDialog(*) {
    global activeConfigDialog
    global configDialogOpen

    if configDialogOpen {
        if IsObject(activeConfigDialog) {
            targetHwnd := activeConfigDialog.editor
                ? activeConfigDialog.editor.window.Hwnd
                : activeConfigDialog.window.Hwnd
            WinActivate("ahk_id " targetHwnd)
        }
        return
    }
    activeConfigDialog := ConfigDialog()
}

DecodeIconBase64(base64) {
    size := 0
    ok := DllCall(
        "Crypt32\CryptStringToBinary",
        "Str",  base64,
        "UInt", StrLen(base64),
        "UInt", 1,
        "Ptr",  0,
        "UInt*", &size,
        "Ptr",  0,
        "Ptr",  0
    )

    if (!ok || size = 0)
        throw Error("CryptStringToBinary size probe failed")

    buf := Buffer(size)
    ok := DllCall(
        "Crypt32\CryptStringToBinary",
        "Str",  base64,
        "UInt", StrLen(base64),
        "UInt", 1,
        "Ptr",  buf,
        "UInt*", &size,
        "Ptr",  0,
        "Ptr",  0
    )

    if (!ok)
        throw Error("CryptStringToBinary decode failed")

    return buf
}

CreateHicon(base64) {
    icoBuffer := DecodeIconBase64(base64)
    if !icoBuffer
        throw Error("DecodeIconBase64 returned null")

    ; Correct offsets for ICONDIRENTRY:
    ; bytesInRes  at offset 14
    ; imageOffset at offset 18
    bytesInRes  := NumGet(icoBuffer, 14, "UInt")
    imageOffset := NumGet(icoBuffer, 18, "UInt")

    if (imageOffset + bytesInRes > icoBuffer.Size)
        throw Error("ICO structure invalid: offset/size mismatch")

    pngPtr  := icoBuffer.Ptr + imageOffset
    pngSize := bytesInRes

    ; Optional: PNG signature check
    sig := Format("{:02X}{:02X}{:02X}{:02X}",
        NumGet(icoBuffer, imageOffset,     "UChar"),
        NumGet(icoBuffer, imageOffset + 1, "UChar"),
        NumGet(icoBuffer, imageOffset + 2, "UChar"),
        NumGet(icoBuffer, imageOffset + 3, "UChar")
    )

    hIcon := DllCall(
        "User32\CreateIconFromResourceEx",
        "Ptr", pngPtr,
        "UInt", pngSize,
        "Int",  true,
        "UInt", 0x00030000,
        "Int",  0,
        "Int",  0,
        "UInt", 0,
        "Ptr"
    )

    if (!hIcon)
        throw Error("CreateIconFromResourceEx returned null")

    return hIcon
}

GetIconColours() {
    return ["Red", "Orange", "Yellow", "Green", "Blue", "Violet", "Pink", "Black", "Grey", "White"]
}

NormaliseIconColour(iconColour) {
    for colour in GetIconColours() {
        if (StrLower(colour) = StrLower(iconColour))
            return colour
    }
    return ""
}

SelectIconBase64(iconColour) {
    switch StrLower(iconColour) {
        case "red":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAICDtACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDtAAAAAAAAAAAAAAAAACAg7AAgIOwAICDsACAg7AcgIOwzICDsVCAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FQgIOwyICDsBiAg7AAgIOwAICDtAAAAAAAAAAAAICDsACAg7AAgIOwZICDsnSAg7O0gIOz8ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/CAg7O0gIOybICDsGCAg7AAgIOwAAAAAAAAAAAAgIOwAICDsByAg7J0gIOz/ICDs/yAg7P8gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz/ICDs/yAg7P8gIOybICDsBiAg7AAAAAAAAAAAACAg7AAgIOw1ICDs7iAg7P8gIOzQICDsaSAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7GogIOzSICDs/yAg7O0gIOwyICDsAAAAAAAAAAAAICDsACAg7FcgIOz9ICDs/yAg7GcgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7GogIOz/ICDs/CAg7FQgIOwAAAAAAAAAAAAgIOwAICDsXCAg7P4gIOz9ICDsWCAg7AAgIOwAICDsACAg6wAfH+sAHx/rAB8f6wAfH+sAHx/rAB8f6wAfH+sAHx/rAB8f6wAfH+sAHx/rAB8f6wAgIOsAICDsACAg7AAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxcICDs/iAg7P0gIOxZICDsACAg7AAgIOwAHx/qAR8f6wIfH+sCHx/rAh8f6wIfH+sCHx/rAh8f6wIfH+sCHx/rAh8f6wIfH+sCHx/rAh8f6gEgIOwAICDsACAg7AAgIOxcICDs/iAg7P0gIOxZICDsAAAAAAAAAAAAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAICDtAiAg7FYgIOyjICDspSAg7KUgIOylICDspSAg7KUgIOylICDspSAg7KUgIOylICDspSAg7KUgIOylICDsoyAg7FYgIO0CICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAAAAAAAAAAAAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAgIOwWICDs1iAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs1iAg7BYgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxcICDs/iAg7P0gIOxZICDsACAg7AggIOyOICDs4CAg7OAgIOzgICDs4CAg7OAgIOzgICDs4CAg7OAgIOzgICDs4CAg7OAgIOzgICDs4CAg7OAgIOyOICDsCCAg7AAgIOxcICDs/iAg7P0gIOxZICDsAAAAAAAAAAAAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAICDsACAg7AcgIOwdICDsHiAg7B4gIOweICDsHiAg7B4gIOweICDsHiAg7B4gIOweICDsHiAg7B4gIOweICDsHSAg7AcgIOwAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAAAAAAAAAAAAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxcICDs/iAg7P0gIOxZICDsACAg7AAgIOwjICDsViAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FYgIOwjICDsACAg7AAgIOxcICDs/iAg7P0gIOxZICDsAAAAAAAAAAAAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAICDsDyAg7LwgIOz/ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/yAg7LwgIOwPICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAAAAAAAAAAAAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAgIOwQICDsviAg7P8gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz/ICDsviAg7BAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxcICDs/iAg7P0gIOxZICDsACAg7AAgIOwlICDsWiAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FogIOwlICDsACAg7AAgIOxcICDs/iAg7P0gIOxZICDsAAAAAAAAAAAAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAAAAAAAAAAAAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAgIOwAICDsCCAg7B8gIOwhICDsISAg7CEgIOwhICDsISAg7CEgIOwhICDsISAg7CEgIOwhICDsISAg7CEgIOwfICDsCCAg7AAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxcICDs/iAg7P0gIOxZICDsACAg7AggIOyRICDs4iAg7OIgIOziICDs4iAg7OIgIOziICDs4iAg7OIgIOziICDs4iAg7OIgIOziICDs4iAg7OIgIOyRICDsCCAg7AAgIOxcICDs/iAg7P0gIOxZICDsAAAAAAAAAAAAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAICDsFiAg7NYgIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7NYgIOwWICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAAAAAAAAAAAAgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAhIewBICDsUyAg7KAgIOyiICDsoiAg7KIgIOyiICDsoiAg7KIgIOyiICDsoiAg7KIgIOyiICDsoiAg7KIgIOygICDsUyEh7QEgIOwAICDsXCAg7P4gIOz9ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxcICDs/iAg7P0gIOxZICDsACAg7AAgIOwAEBDYABwc5gEcHOYBHBzmARwc5gEcHOYBHBzmARwc5gEcHOYBHBzmARwc5gEcHOYBHBzmARQU2AAgIOwAICDsACAg7AAgIOxcICDs/iAg7P0gIOxZICDsAAAAAAAAAAAAICDsACAg7FwgIOz+ICDs/SAg7FggIOwAICDrAB8f6wAfH+oAHx/qAB8f6gAfH+oAHx/qAB8f6gAfH+oAHx/qAB8f6gAfH+oAHx/qAB8f6gAfH+oAHx/qACAg6wAgIOsAICDsACAg7FwgIOz+ICDs/SAg7FkgIOwAAAAAAAAAAAAgIOwAICDsVyAg7P0gIOz/ICDsZiAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsaSAg7P8gIOz8ICDsVCAg7AAAAAAAAAAAACAg7AAgIOw2ICDs7yAg7P8gIOzOICDsZiAg7FggIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWCAg7GcgIOzQICDs/yAg7O0gIOwzICDsAAAAAAAAAAAAICDsACAg7AcgIOygICDs/yAg7P8gIOz/ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/SAg7P0gIOz9ICDs/yAg7P8gIOz/ICDsnSAg7AcgIOwAAAAAAAAAAAAgIOwAICDsACAg7BsgIOygICDs7yAg7P0gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz+ICDs/iAg7P4gIOz9ICDs7iAg7J0gIOwZICDsACAg7AAAAAAAAAAAACAg7QAgIOwAICDsACAg7AcgIOw2ICDsVyAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FwgIOxcICDsXCAg7FcgIOw1ICDsByAg7AAgIOwAICDtAAAAAAAAAAAAAAAAACAg7QAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "orange":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH/pAAAAAAAAAAAAAAAAAAt95wAMfugADH7oAAx+6AcMfugzDH7oVAx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FQMfugyDH7oBgx+6AAMfugADH/pAAAAAAAAAAAADH7oAAx+6AAMfugZDH7onQx+6O0Mfuj8DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/Ax+6O0MfuibDH7oGAx+6AAMfugAAAAAAAAAAAAMfugADH7oBwx+6J0Mfuj/DH7o/wx+6P8Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj/DH7o/wx+6P8MfuibDH7oBgx+6AAAAAAAAAAAAAx+6AAMfug1DH7o7gx+6P8MfujQDH7oaQx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6GoMfujSDH7o/wx+6O0MfugyDH7oAAAAAAAAAAAADH7oAAx+6FcMfuj9DH7o/wx+6GcMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6GoMfuj/DH7o/Ax+6FQMfugAAAAAAAAAAAAMfugADH7oXAx+6P4Mfuj9DH7oWAx+6AAMfugADX7oAAx+5wALfucAC37nAAt+5wALfucAC37nAAt+5wALfucAC37nAAt+5wALfucAC37nAAt+5wAMfucADX7oAAx+6AAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAx+6AAMfugAC37lAQt+5QILfuUCC37lAgt+5QILfuUCC37lAgt+5QILfuUCC37lAgt+5QILfuUCC37lAgt+5QEMfugADH7oAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAAAAAAAAAAADH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugADH/pAgx+6FYMfuijDH7opQx+6KUMfuilDH7opQx+6KUMfuilDH7opQx+6KUMfuilDH7opQx+6KUMfuilDH7oowx+6FYMf+kCDH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugAAAAAAAAAAAAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAMfugWDH7o1gx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o1gx+6BYMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAx+6AgMfuiODH7o4Ax+6OAMfujgDH7o4Ax+6OAMfujgDH7o4Ax+6OAMfujgDH7o4Ax+6OAMfujgDH7o4Ax+6OAMfuiODH7oCAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAAAAAAAAAAADH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugADH7oAAx+6AcMfugdDH7oHgx+6B4MfugeDH7oHgx+6B4MfugeDH7oHgx+6B4MfugeDH7oHgx+6B4MfugeDH7oHQx+6AcMfugADH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugAAAAAAAAAAAAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAx+6AAMfugjDH7oVgx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FYMfugjDH7oAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAAAAAAAAAAADH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugADH7oDwx+6LwMfuj/DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/Qx+6P0Mfuj9DH7o/wx+6LwMfugPDH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugAAAAAAAAAAAAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAMfugQDH7ovgx+6P8Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj+DH7o/gx+6P4Mfuj/DH7ovgx+6BAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAx+6AAMfuglDH7oWgx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6FwMfuhcDH7oXAx+6FoMfuglDH7oAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAAAAAAAAAAADH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6FwMfuj+DH7o/Qx+6FkMfugAAAAAAAAAAAAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAMfugADH7oCAx+6B8MfughDH7oIQx+6CEMfughDH7oIQx+6CEMfughDH7oIQx+6CEMfughDH7oIQx+6CEMfugfDH7oCAx+6AAMfugADH7oXAx+6P4Mfuj9DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhcDH7o/gx+6P0MfuhZDH7oAAx+6AgMfuiRDH7o4gx+6OIMfujiDH7o4gx+6OIMfujiDH7o4gx+6OIMfujiDH7o4gx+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"
        case "yellow":
            iconBase64 := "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8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyXAfT8v4H0/L9B9PyWQfT8gAAAAAAAAAAAAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAfT8gAH0/IjB9PyVgfT8lkH0/JZB9PyWQfT8lkH0/JZB9PyWQfT8lkH0/JZB9PyWQfT8lkH0/JZB9PyWQfT8lYH0/IjB9PyAAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAAAAAAAAAAAB9PyAAfT8lwH0/L+B9Py/QfT8lkH0/IAB9PyDwfT8rwH0/L/B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/wfT8rwH0/IPB9PyAAfT8lwH0/L+B9Py/QfT8lkH0/IAAAAAAAAAAAAH0/IAB9PyXAfT8v4H0/L9B9PyWQfT8gAH0/IQB9PyvgfT8v8H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L/B9PyvgfT8hAH0/IAB9PyXAfT8v4H0/L9B9PyWQfT8gAAAAAAAAAAAAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAfT8gAH0/IlB9PyWgfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8loH0/IlB9PyAAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAAAAAAAAAAAB9PyAAfT8lwH0/L+B9Py/QfT8lkH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8lwH0/L+B9Py/QfT8lkH0/IAAAAAAAAAAAAH0/IAB9PyXAfT8v4H0/L9B9PyWQfT8gAH0/IAB9PyCAfT8h8H0/IhB9PyIQfT8iEH0/IhB9PyIQfT8iEH0/IhB9PyIQfT8iEH0/IhB9PyIQfT8iEH0/IfB9PyCAfT8gAH0/IAB9PyXAfT8v4H0/L9B9PyWQfT8gAAAAAAAAAAAAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAfT8ggH0/KRB9Py4gfT8uIH0/LiB9Py4gfT8uIH0/LiB9Py4gfT8uIH0/LiB9Py4gfT8uIH0/LiB9Py4gfT8uIH0/KRB9PyCAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAAAAAAAAAAAB9PyAAfT8lwH0/L+B9Py/QfT8lkH0/IAB9PyFgfT8tYH0/L/B9Py/wfT8v8H0/L/B9Py/wfT8v8H0/L/B9Py/wfT8v8H0/L/B9Py/wfT8v8H0/L/B9Py/wfT8tYH0/IWB9PyAAfT8lwH0/L+B9Py/QfT8lkH0/IAAAAAAAAAAAAH0/IAB9PyXAfT8v4H0/L9B9PyWQfT8gAH0/IBB9PyUwfT8qAH0/KiB9PyogfT8qIH0/KiB9PyogfT8qIH0/KiB9PyogfT8qIH0/KiB9PyogfT8qIH0/KgB9PyUwfT8gEH0/IAB9PyXAfT8v4H0/L9B9PyWQfT8gAAAAAAAAAAAAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAfT8gAH0/IAE9nxAAvV8gEL1fIBC9XyAQvV8gEL1fIBC9XyAQvV8gEL1fIBC9XyAQvV8gEL1fIBC9XyARPZ8QAH0/IAB9PyAAfT8gAH0/JcB9Py/gfT8v0H0/JZB9PyAAAAAAAAAAAAB9PyAAfT8lwH0/L+B9Py/QfT8lgH0/IAB9PyAAfS8QAI0/IACNTyAAjU8gAI1PIACNTyAAjU8gAI1PIACNTyAAjU8gAI1PIACNTyAAjU8gAI1PIACNPyAAfS8QAH0/EAB9PyAAfT8lwH0/L+B9Py/QfT8lkH0/IAAAAAAAAAAAAH0/IAB9PyVwfT8v0H0/L/B9PyZgfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyaQfT8v8H0/L8B9PyVAfT8gAAAAAAAAAAAAfT8gAH0/I2B9Py7wfT8v8H0/LOB9PyZgfT8lgH0/JZB9PyWQfT8lkH0/JZB9PyWQfT8lkH0/JZB9PyWQfT8lkH0/JZB9PyWQfT8lkH0/JZB9PyWQfT8lkH0/JZB9PyWAfT8mcH0/LQB9Py/wfT8u0H0/IzB9PyAAAAAAAAAAAAB9PyAAfT8gcH0/KgB9Py/wfT8v8H0/L/B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/QfT8v0H0/L9B9Py/wfT8v8H0/L/B9PynQfT8gcH0/IAAAAAAAAAAAAH0/IAB9PyAAfT8hsH0/KgB9Py7wfT8v0H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L+B9Py/gfT8v4H0/L9B9Py7gfT8p0H0/IZB9PyAAfT8gAAAAAAAAAAAAfU8gAH0/IAB9PyAAfT8gcH0/I2B9PyVwfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8lwH0/JcB9PyXAfT8lcH0/I1B9PyBwfT8gAH0/IACNPzAAAAAAAAAAAAAAAAAAfU8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8gAH0/IAB9PyAAfT8QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "green":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPscQAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPscSAAAAAAAAAAAAAAAAAD3GEQA+xhEAPsYRAD7GEQc+xhEzPsYRVD7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVQ+xhEyPsYRBj7GEQA+xhEAPscSAAAAAAAAAAAAPsYRAD7GEQA+xhEZPsYRnT7GEe0+xhH8PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/D7GEe0+xhGbPsYRGD7GEQA+xhEAAAAAAAAAAAA+xhEAPsYRBz7GEZ0+xhH/PsYR/z7GEf8+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH/PsYR/z7GEf8+xhGbPsYRBj7GEQAAAAAAAAAAAD7GEQA+xhE1PsYR7j7GEf8+xhHQPsYRaT7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEWo+xhHSPsYR/z7GEe0+xhEyPsYRAAAAAAAAAAAAPsYRAD7GEVc+xhH9PsYR/z7GEWc+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEWo+xhH/PsYR/D7GEVQ+xhEAAAAAAAAAAAA+xhEAPsYRXD7GEf4+xhH9PsYRWD7GEQA+xxEAPscRAD7FEQA+xREAPsURAD7FEQA+xREAPsURAD7FEQA+xREAPsURAD7FEQA+xREAPsURAD7FEQA+xREAPscRAD7HEQA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAD7GEQA+xhEAPsQRAT7DEQI+wxECPsMRAj7DEQI+wxECPsMRAj7DEQI+wxECPsMRAj7DEQI+wxECPsMRAj7EEQE+xhEAPsYRAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAPscRAj7GEVY+xhGjPsYRpT7GEaU+xhGlPsYRpT7GEaU+xhGlPsYRpT7GEaU+xhGlPsYRpT7GEaU+xhGlPsYRoz7GEVY+xxECPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQA+xhEWPsYR1j7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR1j7GERY+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAD7GEQg+xhGOPsYR4D7GEeA+xhHgPsYR4D7GEeA+xhHgPsYR4D7GEeA+xhHgPsYR4D7GEeA+xhHgPsYR4D7GEeA+xhGOPsYRCD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAPsYRAD7GEQc+xhEdPsYRHj7GER4+xhEePsYRHj7GER4+xhEePsYRHj7GER4+xhEePsYRHj7GER4+xhEePsYRHT7GEQc+xhEAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAD7GEQA+xhEjPsYRVj7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVY+xhEjPsYRAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAPsYRDz7GEbw+xhH/PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/z7GEbw+xhEPPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQA+xhEQPsYRvj7GEf8+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH/PsYRvj7GERA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAD7GEQA+xhElPsYRWj7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVo+xhElPsYRAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQA+xhEAPsYRCD7GER8+xhEhPsYRIT7GESE+xhEhPsYRIT7GESE+xhEhPsYRIT7GESE+xhEhPsYRIT7GESE+xhEfPsYRCD7GEQA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAD7GEQg+xhGRPsYR4j7GEeI+xhHiPsYR4j7GEeI+xhHiPsYR4j7GEeI+xhHiPsYR4j7GEeI+xhHiPsYR4j7GEeI+xhGRPsYRCD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAPsYRFj7GEdY+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEdY+xhEWPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQA+xhEBPsYRUz7GEaA+xhGiPsYRoj7GEaI+xhGiPsYRoj7GEaI+xhGiPsYRoj7GEaI+xhGiPsYRoj7GEaI+xhGgPsYRUz7GEQE+xhEAPsYRXD7GEf4+xhH9PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAD7GEQA+xhEAOMwUADzIEQE8yBEBPMgRATzIEQE8yBEBPMgRATzIEQE8yBEBPMgRATzIEQE8yBEBPMgRATjMFAA+xhEAPsYRAD7GEQA+xhFcPsYR/j7GEf0+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVw+xhH+PsYR/T7GEVg+xhEAPsURAD/GEQA+xhEAPccRAD3HEQA9xxEAPccRAD3HEQA9xxEAPccRAD3HEQA9xxEAPccRAD3HEQA9xxEAPsYRAD/GEQA+xhEAPsYRAD7GEVw+xhH+PsYR/T7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRVz7GEf0+xhH/PsYRZj7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRaT7GEf8+xhH8PsYRVD7GEQAAAAAAAAAAAD7GEQA+xhE2PsYR7z7GEf8+xhHOPsYRZj7GEVg+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWD7GEWc+xhHQPsYR/z7GEe0+xhEzPsYRAAAAAAAAAAAAPsYRAD7GEQc+xhGgPsYR/z7GEf8+xhH/PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/T7GEf0+xhH9PsYR/z7GEf8+xhH/PsYRnT7GEQc+xhEAAAAAAAAAAAA+xhEAPsYRAD7GERs+xhGgPsYR7z7GEf0+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH+PsYR/j7GEf4+xhH9PsYR7j7GEZ0+xhEZPsYRAD7GEQAAAAAAAAAAAD7HEQA+xhEAPsYRAD7GEQc+xhE2PsYRVz7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVw+xhFcPsYRXD7GEVc+xhE1PsYRBz7GEQA+xhEAPscQAAAAAAAAAAAAAAAAAD7HEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD3GEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "blue":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4VobAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4VoaAAAAAAAAAAAAAAAAAN9ZGwDgWRsA4FkbAOBZGwfgWRsz4FkbVOBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1TgWRsy4FkbBuBZGwDgWRsA4VoaAAAAAAAAAAAA4FkbAOBZGwDgWRsZ4FkbneBZG+3gWRv84Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/OBZG+3gWRub4FkbGOBZGwDgWRsAAAAAAAAAAADgWRsA4FkbB+BZG53gWRv/4Fkb/+BZG//gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv/4Fkb/+BZG//gWRub4FkbBuBZGwAAAAAAAAAAAOBZGwDgWRs14Fkb7uBZG//gWRvQ4FkbaeBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG2rgWRvS4Fkb/+BZG+3gWRsy4FkbAAAAAAAAAAAA4FkbAOBZG1fgWRv94Fkb/+BZG2fgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZG2rgWRv/4Fkb/OBZG1TgWRsAAAAAAAAAAADgWRsA4FkbXOBZG/7gWRv94FkbWOBZGwDgWRsA4FkbAOBaHADgWhwA4FocAOBaHADgWhwA4FocAOBaHADgWhwA4FocAOBaHADgWhwA4FocAOBaHADgWhwA4FkbAOBZGwDgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAOBZGwDgWRsA4FodAeBaHALgWhwC4FocAuBaHALgWhwC4FocAuBaHALgWhwC4FocAuBaHALgWhwC4FocAuBaHQHgWRsA4FkbAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsA4VkbAuBZG1bgWRuj4FkbpeBZG6XgWRul4FkbpeBZG6XgWRul4FkbpeBZG6XgWRul4FkbpeBZG6XgWRul4Fkbo+BZG1bhWRsC4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsAAAAAAAAAAADgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwDgWRsW4Fkb1uBZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb1uBZGxbgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAOBZGwjgWRuO4Fkb4OBZG+DgWRvg4Fkb4OBZG+DgWRvg4Fkb4OBZG+DgWRvg4Fkb4OBZG+DgWRvg4Fkb4OBZG+DgWRuO4FkbCOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsA4FkbAOBZGwfgWRsd4FkbHuBZGx7gWRse4FkbHuBZGx7gWRse4FkbHuBZGx7gWRse4FkbHuBZGx7gWRse4FkbHeBZGwfgWRsA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsAAAAAAAAAAADgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAOBZGwDgWRsj4FkbVuBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1bgWRsj4FkbAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsA4FkbD+BZG7zgWRv/4Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/+BZG7zgWRsP4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsAAAAAAAAAAADgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwDgWRsQ4FkbvuBZG//gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv/4FkbvuBZGxDgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAOBZGwDgWRsl4FkbWuBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1rgWRsl4FkbAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsAAAAAAAAAAADgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwDgWRsA4FkbCOBZGx/gWRsh4FkbIeBZGyHgWRsh4FkbIeBZGyHgWRsh4FkbIeBZGyHgWRsh4FkbIeBZGyHgWRsf4FkbCOBZGwDgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAOBZGwjgWRuR4Fkb4uBZG+LgWRvi4Fkb4uBZG+LgWRvi4Fkb4uBZG+LgWRvi4Fkb4uBZG+LgWRvi4Fkb4uBZG+LgWRuR4FkbCOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsA4FkbFuBZG9bgWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG9bgWRsW4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsAAAAAAAAAAADgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwDgWRsB4FkbU+BZG6DgWRui4FkbouBZG6LgWRui4FkbouBZG6LgWRui4FkbouBZG6LgWRui4FkbouBZG6LgWRug4FkbU+BZGwHgWRsA4FkbXOBZG/7gWRv94FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAOBZGwDgWRsA5EcTAOJTGQHiUxkB4lMZAeJTGQHiUxkB4lMZAeJTGQHiUxkB4lMZAeJTGQHiUxkB4lMZAeRHEwDgWRsA4FkbAOBZGwDgWRtc4Fkb/uBZG/3gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1zgWRv+4Fkb/eBZG1jgWRsA31kbAN9ZGgDgWBoA4VcaAOFXGgDhVxoA4VcaAOFXGgDhVxoA4VcaAOFXGgDhVxoA4VcaAOFXGgDhVxoA4FgaAN9ZGgDgWRsA4FkbAOBZG1zgWRv+4Fkb/eBZG1ngWRsAAAAAAAAAAADgWRsA4FkbV+BZG/3gWRv/4FkbZuBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbaeBZG//gWRv84FkbVOBZGwAAAAAAAAAAAOBZGwDgWRs24Fkb7+BZG//gWRvO4FkbZuBZG1jgWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWOBZG2fgWRvQ4Fkb/+BZG+3gWRsz4FkbAAAAAAAAAAAA4FkbAOBZGwfgWRug4Fkb/+BZG//gWRv/4Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/eBZG/3gWRv94Fkb/+BZG//gWRv/4FkbneBZGwfgWRsAAAAAAAAAAADgWRsA4FkbAOBZGxvgWRug4Fkb7+BZG/3gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv+4Fkb/uBZG/7gWRv94Fkb7uBZG53gWRsZ4FkbAOBZGwAAAAAAAAAAAOBZGgDgWRsA4FkbAOBZGwfgWRs24FkbV+BZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1zgWRtc4FkbXOBZG1fgWRs14FkbB+BZGwDgWRsA4VobAAAAAAAAAAAAAAAAAOBZGgDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "violet":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA+VapAAAAAAAAAAAAAAAAAPdUpwD3VagA91WoAPdVqAf3Vagz91WoVPdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFT3Vagy91WoBvdVqAD3VagA+VapAAAAAAAAAAAA91WoAPdVqAD3VagZ91WonfdVqO33Vaj891Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/PdVqO33Vaib91WoGPdVqAD3VagAAAAAAAAAAAD3VagA91WoB/dVqJ33Vaj/91Wo//dVqP/3Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj/91Wo//dVqP/3Vaib91WoBvdVqAAAAAAAAAAAAPdVqAD3Vag191Wo7vdVqP/3VajQ91WoafdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqGr3VajS91Wo//dVqO33Vagy91WoAAAAAAAAAAAA91WoAPdVqFf3Vaj991Wo//dVqGf3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqGr3Vaj/91Wo/PdVqFT3VagAAAAAAAAAAAD3VagA91WoXPdVqP73Vaj991WoWPdVqAD3VakA91WpAPdVqAD3VKgA91SoAPdUqAD3VKgA91SoAPdUqAD3VKgA91SoAPdUqAD3VKgA91SoAPdUqAD3VagA91WpAPdVqQD3VagA91WoXPdVqP73Vaj991WoWfdVqAAAAAAAAAAAAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAPdVqAD3VagA91SpAfdUqAL3VKgC91SoAvdUqAL3VKgC91SoAvdUqAL3VKgC91SoAvdUqAL3VKgC91SoAvdUqQH3VagA91WoAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAAAAAAAAAAAA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagA91WoAvdVqFb3Vaij91WopfdVqKX3Vail91WopfdVqKX3Vail91WopfdVqKX3Vail91WopfdVqKX3Vail91Woo/dVqFb3VagC91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagAAAAAAAAAAAD3VagA91WoXPdVqP73Vaj991WoWfdVqAD3VagW91Wo1vdVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo1vdVqBb3VagA91WoXPdVqP73Vaj991WoWfdVqAAAAAAAAAAAAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAPdVqAj3VaiO91Wo4PdVqOD3Vajg91Wo4PdVqOD3Vajg91Wo4PdVqOD3Vajg91Wo4PdVqOD3Vajg91Wo4PdVqOD3VaiO91WoCPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAAAAAAAAAAAA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagA91WoAPdVqAf3Vagd91WoHvdVqB73Vage91WoHvdVqB73Vage91WoHvdVqB73Vage91WoHvdVqB73Vage91WoHfdVqAf3VagA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagAAAAAAAAAAAD3VagA91WoXPdVqP73Vaj991WoWfdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoXPdVqP73Vaj991WoWfdVqAAAAAAAAAAAAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAPdVqAD3Vagj91WoVvdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFb3Vagj91WoAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAAAAAAAAAAAA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagA91WoD/dVqLz3Vaj/91Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo//dVqLz3VagP91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagAAAAAAAAAAAD3VagA91WoXPdVqP73Vaj991WoWfdVqAD3VagQ91WovvdVqP/3Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj/91WovvdVqBD3VagA91WoXPdVqP73Vaj991WoWfdVqAAAAAAAAAAAAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAPdVqAD3Vagl91WoWvdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFr3Vagl91WoAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAAAAAAAAAAAA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagAAAAAAAAAAAD3VagA91WoXPdVqP73Vaj991WoWfdVqAD3VagA91WoCPdVqB/3Vagh91WoIfdVqCH3Vagh91WoIfdVqCH3Vagh91WoIfdVqCH3Vagh91WoIfdVqCH3Vagf91WoCPdVqAD3VagA91WoXPdVqP73Vaj991WoWfdVqAAAAAAAAAAAAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAPdVqAj3VaiR91Wo4vdVqOL3Vaji91Wo4vdVqOL3Vaji91Wo4vdVqOL3Vaji91Wo4vdVqOL3Vaji91Wo4vdVqOL3VaiR91WoCPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAAAAAAAAAAAA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagA91WoFvdVqNb3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqNb3VagW91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagAAAAAAAAAAAD3VagA91WoXPdVqP73Vaj991WoWfdVqAD3VagB91WoU/dVqKD3Vaii91WoovdVqKL3Vaii91WoovdVqKL3Vaii91WoovdVqKL3Vaii91WoovdVqKL3Vaig91WoU/hVqAH3VagA91WoXPdVqP73Vaj991WoWfdVqAAAAAAAAAAAAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAPdVqAD3VagA7FqvAPVXqgH1V6oB9VeqAfVXqgH1V6oB9VeqAfVXqgH1V6oB9VeqAfVXqgH1V6oB9VeqAexarwD3VagA91WoAPdVqAD3Vahc91Wo/vdVqP33VahZ91WoAAAAAAAAAAAA91WoAPdVqFz3Vaj+91Wo/fdVqFj3VagA9lWoAPZVqQD2VagA9lapAPZWqQD2VqkA9lapAPZWqQD2VqkA9lapAPZWqQD2VqkA9lapAPZWqQD2VqkA9lWoAPZVqQD2VagA91WoAPdVqFz3Vaj+91Wo/fdVqFn3VagAAAAAAAAAAAD3VagA91WoV/dVqP33Vaj/91WoZvdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoafdVqP/3Vaj891WoVPdVqAAAAAAAAAAAAPdVqAD3Vag291Wo7/dVqP/3VajO91WoZvdVqFj3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWPdVqGf3VajQ91Wo//dVqO33Vagz91WoAAAAAAAAAAAA91WoAPdVqAf3Vaig91Wo//dVqP/3Vaj/91Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo/fdVqP33Vaj991Wo//dVqP/3Vaj/91WonfdVqAf3VagAAAAAAAAAAAD3VagA91WoAPdVqBv3Vaig91Wo7/dVqP33Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj+91Wo/vdVqP73Vaj991Wo7vdVqJ33VagZ91WoAPdVqAAAAAAAAAAAAPhVqAD3VagA91WoAPdVqAf3Vag291WoV/dVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFz3Vahc91WoXPdVqFf3Vag191WoB/dVqAD3VagA91WoAAAAAAAAAAAAAAAAAPhVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdUpwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "pink":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAiinqAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSrpAAAAAAAAAAAAAAAAAIgo5wCJKekAiSnpAIkp6QeJKekziSnpVIkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VSJKekyiSnpBokp6QCJKekAiSrrAAAAAAAAAAAAiSnpAIkp6QCJKekZiSnpnYkp6e2JKen8iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ikp6e2JKembiSnpGIkp6QCJKekAAAAAAAAAAACJKekAiSnpB4kp6Z2JKen/iSnp/4kp6f+JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen/iSnp/4kp6f+JKembiSnpBokp6QAAAAAAAAAAAIkp6QCJKek1iSnp7okp6f+JKenQiSnpaYkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6WqJKenSiSnp/4kp6e2JKekyiSnpAAAAAAAAAAAAiSnpAIkp6VeJKen9iSnp/4kp6WeJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6WqJKen/iSnp/Ikp6VSJKekAAAAAAAAAAACJKekAiSnpXIkp6f6JKen9iSnpWIkp6QCJKekAiCnpAIkq6QCJKukAiSrpAIkq6QCJKukAiSrpAIkq6QCJKukAiSrpAIkq6QCJKukAiSrpAIkq6QCJKukAiCnpAIkp6QCJKekAiSnpXIkp6f6JKen9iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelciSnp/okp6f2JKelZiSnpAIkp6QCJKekAiSvpAYkq6QKJKukCiSrpAokq6QKJKukCiSrpAokq6QKJKukCiSrpAokq6QKJKukCiSrpAokr6QGJKekAiSnpAIkp6QCJKelciSnp/okp6f2JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAiSnqAokp6VaJKemjiSnppYkp6aWJKemliSnppYkp6aWJKemliSnppYkp6aWJKemliSnppYkp6aWJKemliSnpo4kp6VaJKeoCiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAAAAAAAAAAACJKekAiSnpXIkp6f6JKen9iSnpWYkp6QCJKekWiSnp1okp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp1okp6RaJKekAiSnpXIkp6f6JKen9iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelciSnp/okp6f2JKelZiSnpAIkp6QiJKemOiSnp4Ikp6eCJKengiSnp4Ikp6eCJKengiSnp4Ikp6eCJKengiSnp4Ikp6eCJKengiSnp4Ikp6eCJKemOiSnpCIkp6QCJKelciSnp/okp6f2JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAiSnpAIkp6QeJKekdiSnpHokp6R6JKekeiSnpHokp6R6JKekeiSnpHokp6R6JKekeiSnpHokp6R6JKekeiSnpHYkp6QeJKekAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAAAAAAAAAAACJKekAiSnpXIkp6f6JKen9iSnpWYkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpXIkp6f6JKen9iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelciSnp/okp6f2JKelZiSnpAIkp6QCJKekjiSnpVokp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VaJKekjiSnpAIkp6QCJKelciSnp/okp6f2JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAiSnpD4kp6byJKen/iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/4kp6byJKekPiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAAAAAAAAAAACJKekAiSnpXIkp6f6JKen9iSnpWYkp6QCJKekQiSnpvokp6f+JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen/iSnpvokp6RCJKekAiSnpXIkp6f6JKen9iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelciSnp/okp6f2JKelZiSnpAIkp6QCJKekliSnpWokp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VqJKekliSnpAIkp6QCJKelciSnp/okp6f2JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAAAAAAAAAAACJKekAiSnpXIkp6f6JKen9iSnpWYkp6QCJKekAiSnpCIkp6R+JKekhiSnpIYkp6SGJKekhiSnpIYkp6SGJKekhiSnpIYkp6SGJKekhiSnpIYkp6SGJKekfiSnpCIkp6QCJKekAiSnpXIkp6f6JKen9iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelciSnp/okp6f2JKelZiSnpAIkp6QiJKemRiSnp4okp6eKJKeniiSnp4okp6eKJKeniiSnp4okp6eKJKeniiSnp4okp6eKJKeniiSnp4okp6eKJKemRiSnpCIkp6QCJKelciSnp/okp6f2JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAiSnpFokp6daJKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6daJKekWiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAAAAAAAAAAACJKekAiSnpXIkp6f6JKen9iSnpWYkp6QCJKekBiSnpU4kp6aCJKemiiSnpookp6aKJKemiiSnpookp6aKJKemiiSnpookp6aKJKemiiSnpookp6aKJKemgiSnpU4kp6QGJKekAiSnpXIkp6f6JKen9iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelciSnp/okp6f2JKelZiSnpAIkp6QCJKekAjxroAIsl6QGLJekBiyXpAYsl6QGLJekBiyXpAYsl6QGLJekBiyXpAYsl6QGLJekBiyXpAY8f6ACJKekAiSnpAIkp6QCJKelciSnp/okp6f2JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VyJKen+iSnp/Ykp6ViJKekAiCnpAIgo6ACJKOkAiijpAIoo6QCKKOkAiijpAIoo6QCKKOkAiijpAIoo6QCKKOkAiijpAIoo6QCKKOkAiSjpAIgp6ACJKekAiSnpAIkp6VyJKen+iSnp/Ykp6VmJKekAAAAAAAAAAACJKekAiSnpV4kp6f2JKen/iSnpZokp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpaYkp6f+JKen8iSnpVIkp6QAAAAAAAAAAAIkp6QCJKek2iSnp74kp6f+JKenOiSnpZokp6ViJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWIkp6WeJKenQiSnp/4kp6e2JKekziSnpAAAAAAAAAAAAiSnpAIkp6QeJKemgiSnp/4kp6f+JKen/iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/Ykp6f2JKen9iSnp/4kp6f+JKen/iSnpnYkp6QeJKekAAAAAAAAAAACJKekAiSnpAIkp6RuJKemgiSnp74kp6f2JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen+iSnp/okp6f6JKen9iSnp7okp6Z2JKekZiSnpAIkp6QAAAAAAAAAAAIgq6QCJKekAiSnpAIkp6QeJKek2iSnpV4kp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VyJKelciSnpXIkp6VeJKek1iSnpB4kp6QCJKekAiinqAAAAAAAAAAAAAAAAAIgq6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIgo6QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "black":
            iconBase64 := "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CwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALXBoQC/4aEAv9GhALWRoQCwAAAAAAAAAAABoQCwAaEAtcGhAL/hoQC/0aEAtZGhALABoQCwAaEAsjGhALVhoQC1kaEAtZGhALWRoQC1kaEAtZGhALWRoQC1kaEAtZGhALWRoQC1kaEAtZGhALWRoQC1YaEAsjGhALABoQCwAaEAtcGhAL/hoQC/0aEAtZGhALAAAAAAAAAAAAGhALABoQC1waEAv+GhAL/RoQC1kaEAsAGhALDxoQC7waEAv/GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/xoQC7waEAsPGhALABoQC1waEAv+GhAL/RoQC1kaEAsAAAAAAAAAAAAaEAsAGhALXBoQC/4aEAv9GhALWRoQCwAaEAsQGhALvhoQC/8aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv/GhALvhoQCxAaEAsAGhALXBoQC/4aEAv9GhALWRoQCwAAAAAAAAAAABoQCwAaEAtcGhAL/hoQC/0aEAtZGhALABoQCwAaEAslGhALWhoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1oaEAslGhALABoQCwAaEAtcGhAL/hoQC/0aEAtZGhALAAAAAAAAAAAAGhALABoQC1waEAv+GhAL/RoQC1kaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQC1waEAv+GhAL/RoQC1kaEAsAAAAAAAAAAAAaEAsAGhALXBoQC/4aEAv9GhALWRoQCwAaEAsAGhALCBoQCx8aEAshGhALIRoQCyEaEAshGhALIRoQCyEaEAshGhALIRoQCyEaEAshGhALIRoQCyEaEAsfGhALCBoQCwAaEAsAGhALXBoQC/4aEAv9GhALWRoQCwAAAAAAAAAAABoQCwAaEAtcGhAL/hoQC/0aEAtZGhALABoQCwgaEAuRGhAL4hoQC+IaEAviGhAL4hoQC+IaEAviGhAL4hoQC+IaEAviGhAL4hoQC+IaEAviGhAL4hoQC+IaEAuRGhALCBoQCwAaEAtcGhAL/hoQC/0aEAtZGhALAAAAAAAAAAAAGhALABoQC1waEAv+GhAL/RoQC1kaEAsAGhALFhoQC9YaEAv/GhAL/xoQC/8aEAv/GhAL/xoQC/8aEAv/GhAL/xoQC/8aEAv/GhAL/xoQC/8aEAv/GhAL/xoQC9YaEAsWGhALABoQC1waEAv+GhAL/RoQC1kaEAsAAAAAAAAAAAAaEAsAGhALXBoQC/4aEAv9GhALWRoQCwAaDwsBGhALUxoQC6AaEAuiGhALohoQC6IaEAuiGhALohoQC6IaEAuiGhALohoQC6IaEAuiGhALohoQC6IaEAugGhALUxoPCwEaEAsAGhALXBoQC/4aEAv9GhALWRoQCwAAAAAAAAAAABoQCwAaEAtcGhAL/hoQC/0aEAtZGhALABoQCwAaEAsAFxUAABoSBwEaEgcBGhIHARoSBwEaEgcBGhIHARoSBwEaEgcBGhIHARoSBwEaEgcBGhIHARcVAAAaEAsAGhALABoQCwAaEAtcGhAL/hoQC/0aEAtZGhALAAAAAAAAAAAAGhALABoQC1waEAv+GhAL/RoQC1gaEAsAGhALABkQCgAaEAoAGhEKABoRCgAaEQoAGhEKABoRCgAaEQoAGhEKABoRCgAaEQoAGhEKABoRCgAaEQoAGhAKABkQCgAaEAoAGhALABoQC1waEAv+GhAL/RoQC1kaEAsAAAAAAAAAAAAaEAsAGhALVxoQC/0aEAv/GhALZhoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALaRoQC/8aEAv8GhALVBoQCwAAAAAAAAAAABoQCwAaEAs2GhAL7xoQC/8aEAvOGhALZhoQC1gaEAtZGhALWRoQC1kaEAtZGhALWRoQC1kaEAtZGhALWRoQC1kaEAtZGhALWRoQC1kaEAtZGhALWRoQC1kaEAtZGhALWBoQC2caEAvQGhAL/xoQC+0aEAszGhALAAAAAAAAAAAAGhALABoQCwcaEAugGhAL/xoQC/8aEAv/GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/RoQC/0aEAv9GhAL/xoQC/8aEAv/GhALnRoQCwcaEAsAAAAAAAAAAAAaEAsAGhALABoQCxsaEAugGhAL7xoQC/0aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv+GhAL/hoQC/4aEAv9GhAL7hoQC50aEAsZGhALABoQCwAAAAAAAAAAABoQCwAaEAsAGhALABoQCwcaEAs2GhALVxoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1waEAtcGhALXBoQC1caEAs1GhALBxoQCwAaEAsAGhALAAAAAAAAAAAAAAAAABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABoQCwAaEAsAGhALABkPCwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "grey":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AAAAAAAAAAAAAAAAAHR0dAB1dXUAdXV1AHV1dQd1dXUzdXV1VHV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVR1dXUydXV1BnV1dQB1dXUAdXV1AAAAAAAAAAAAdXV1AHV1dQB1dXUZdXV1nXV1de11dXX8dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/HV1de11dXWbdXV1GHV1dQB1dXUAAAAAAAAAAAB1dXUAdXV1B3V1dZ11dXX/dXV1/3V1df91dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX/dXV1/3V1df91dXWbdXV1BnV1dQAAAAAAAAAAAHV1dQB1dXU1dXV17nV1df91dXXQdXV1aXV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dWp1dXXSdXV1/3V1de11dXUydXV1AAAAAAAAAAAAdXV1AHV1dVd1dXX9dXV1/3V1dWd1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dWp1dXX/dXV1/HV1dVR1dXUAAAAAAAAAAAB1dXUAdXV1XHV1df51dXX9dXV1WHV1dQB1dXUAdnZ2AHZ2dgB2dnYAdnZ2AHZ2dgB2dnYAdnZ2AHZ2dgB2dnYAdnZ2AHZ2dgB2dnYAdnZ2AHZ2dgB2dnYAdnZ2AHZ2dgB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AHV1dQB1dXUAd3d3AXZ2dgJ2dnYCdnZ2AnZ2dgJ2dnYCdnZ2AnZ2dgJ2dnYCdnZ2AnZ2dgJ2dnYCdnZ2And3dwF1dXUAdXV1AHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAdXV1AnV1dVZ1dXWjdXV1pXV1daV1dXWldXV1pXV1daV1dXWldXV1pXV1daV1dXWldXV1pXV1daV1dXWldXV1o3V1dVZ1dXUCdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAAAAAAAAAAAB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQB1dXUWdXV11nV1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV11nV1dRZ1dXUAdXV1XHV1df51dXX9dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AHV1dQh1dXWOdXV14HV1deB1dXXgdXV14HV1deB1dXXgdXV14HV1deB1dXXgdXV14HV1deB1dXXgdXV14HV1deB1dXWOdXV1CHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAdXV1AHV1dQd1dXUddXV1HnV1dR51dXUedXV1HnV1dR51dXUedXV1HnV1dR51dXUedXV1HnV1dR51dXUedXV1HXV1dQd1dXUAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAAAAAAAAAAAB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AHV1dQB1dXUjdXV1VnV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVZ1dXUjdXV1AHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAdXV1D3V1dbx1dXX/dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/3V1dbx1dXUPdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAAAAAAAAAAAB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQB1dXUQdXV1vnV1df91dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX/dXV1vnV1dRB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AHZ2dgB1dXUldXV1WnV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVp1dXUldnZ2AHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAdnZ2AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB2dnYAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAAAAAAAAAAAB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQB1dXUAdXV1CHV1dR91dXUhdXV1IXV1dSF1dXUhdXV1IXV1dSF1dXUhdXV1IXV1dSF1dXUhdXV1IXV1dSF1dXUfdXV1CHV1dQB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AHV1dQh1dXWRdXV14nV1deJ1dXXidXV14nV1deJ1dXXidXV14nV1deJ1dXXidXV14nV1deJ1dXXidXV14nV1deJ1dXWRdXV1CHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAdXV1FnV1ddZ1dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1ddZ1dXUWdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAAAAAAAAAAAB1dXUAdXV1XHV1df51dXX9dXV1WXV1dQB1dXUBdXV1U3V1daB1dXWidXV1onV1daJ1dXWidXV1onV1daJ1dXWidXV1onV1daJ1dXWidXV1onV1daJ1dXWgdXV1U3Z2dgF1dXUAdXV1XHV1df51dXX9dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AHV1dQB1dXUAdXV1AHV1dQF1dXUBdXV1AXV1dQF1dXUBdXV1AXV1dQF1dXUBdXV1AXV1dQF1dXUBdXV1AXV1dQB1dXUAdXV1AHV1dQB1dXVcdXV1/nV1df11dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVx1dXX+dXV1/XV1dVh1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dVx1dXX+dXV1/XV1dVl1dXUAAAAAAAAAAAB1dXUAdXV1V3V1df11dXX/dXV1ZnV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1aXV1df91dXX8dXV1VHV1dQAAAAAAAAAAAHV1dQB1dXU2dXV173V1df91dXXOdXV1ZnV1dVh1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WHV1dWd1dXXQdXV1/3V1de11dXUzdXV1AAAAAAAAAAAAdXV1AHV1dQd1dXWgdXV1/3V1df91dXX/dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/XV1df11dXX9dXV1/3V1df91dXX/dXV1nXV1dQd1dXUAAAAAAAAAAAB1dXUAdXV1AHV1dRt1dXWgdXV173V1df11dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX+dXV1/nV1df51dXX9dXV17nV1dZ11dXUZdXV1AHV1dQAAAAAAAAAAAHZ2dgB1dXUAdXV1AHV1dQd1dXU2dXV1V3V1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVx1dXVcdXV1XHV1dVd1dXU1dXV1B3V1dQB1dXUAdXV1AAAAAAAAAAAAAAAAAHZ2dgB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHR0dAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        case "white":
            iconBase64 := "AAABAAEAICAAAAEAIACoEAAAFgAAACgAAAAgAAAAQAAAAAEAIAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4eHhAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4eHhAAAAAAAAAAAAAAAAAN/f3wDg4OAA4ODgAODg4Afg4OAz4ODgVODg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4FTg4OAy4ODgBuDg4ADg4OAA4eHhAAAAAAAAAAAA4ODgAODg4ADg4OAZ4ODgneDg4O3g4OD84ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/ODg4O3g4OCb4ODgGODg4ADg4OAAAAAAAAAAAADg4OAA4ODgB+Dg4J3g4OD/4ODg/+Dg4P/g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD/4ODg/+Dg4P/g4OCb4ODgBuDg4AAAAAAAAAAAAODg4ADg4OA14ODg7uDg4P/g4ODQ4ODgaeDg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Grg4ODS4ODg/+Dg4O3g4OAy4ODgAAAAAAAAAAAA4ODgAODg4Ffg4OD94ODg/+Dg4Gfg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4Grg4OD/4ODg/ODg4FTg4OAAAAAAAAAAAADg4OAA4ODgXODg4P7g4OD94ODgWODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgXODg4P7g4OD94ODgWeDg4AAAAAAAAAAAAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAODg4ADg4OAA4ODgAeDg4ALg4OAC4ODgAuDg4ALg4OAC4ODgAuDg4ALg4OAC4ODgAuDg4ALg4OAC4ODgAuDg4AHg4OAA4ODgAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAA4eHhAuDg4Fbg4OCj4ODgpeDg4KXg4OCl4ODgpeDg4KXg4OCl4ODgpeDg4KXg4OCl4ODgpeDg4KXg4OCl4ODgo+Dg4Fbh4eEC4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAAAAAAAAAAAADg4OAA4ODgXODg4P7g4OD94ODgWeDg4ADg4OAW4ODg1uDg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg1uDg4Bbg4OAA4ODgXODg4P7g4OD94ODgWeDg4AAAAAAAAAAAAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAODg4Ajg4OCO4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4ODg4OCO4ODgCODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAA4ODgAODg4Afg4OAd4ODgHuDg4B7g4OAe4ODgHuDg4B7g4OAe4ODgHuDg4B7g4OAe4ODgHuDg4B7g4OAe4ODgHeDg4Afg4OAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAAAAAAAAAAAADg4OAA4ODgXODg4P7g4OD94ODgWeDg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgXODg4P7g4OD94ODgWeDg4AAAAAAAAAAAAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAODg4ADg4OAj4ODgVuDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fbg4OAj4ODgAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAA4ODgD+Dg4Lzg4OD/4ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/+Dg4Lzg4OAP4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAAAAAAAAAAAADg4OAA4ODgXODg4P7g4OD94ODgWeDg4ADg4OAQ4ODgvuDg4P/g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD/4ODgvuDg4BDg4OAA4ODgXODg4P7g4OD94ODgWeDg4AAAAAAAAAAAAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAODg4ADg4OAl4ODgWuDg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Frg4OAl4ODgAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAAAAAAAAAAAADg4OAA4ODgXODg4P7g4OD94ODgWeDg4ADg4OAA4ODgCODg4B/g4OAh4ODgIeDg4CHg4OAh4ODgIeDg4CHg4OAh4ODgIeDg4CHg4OAh4ODgIeDg4CHg4OAf4ODgCODg4ADg4OAA4ODgXODg4P7g4OD94ODgWeDg4AAAAAAAAAAAAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAODg4Ajg4OCR4ODg4uDg4OLg4ODi4ODg4uDg4OLg4ODi4ODg4uDg4OLg4ODi4ODg4uDg4OLg4ODi4ODg4uDg4OLg4OCR4ODgCODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAA4ODgFuDg4Nbg4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4Nbg4OAW4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAAAAAAAAAAAADg4OAA4ODgXODg4P7g4OD94ODgWeDg4ADg4OAB4ODgU+Dg4KDg4OCi4ODgouDg4KLg4OCi4ODgouDg4KLg4OCi4ODgouDg4KLg4OCi4ODgouDg4KLg4OCg4ODgU+Dg4AHg4OAA4ODgXODg4P7g4OD94ODgWeDg4AAAAAAAAAAAAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAODg4ADg4OAA5OTkAOLi4gHi4uIB4uLiAeLi4gHi4uIB4uLiAeLi4gHi4uIB4uLiAeLi4gHi4uIB4uLiAeTk5ADg4OAA4ODgAODg4ADg4OBc4ODg/uDg4P3g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fzg4OD+4ODg/eDg4Fjg4OAA39/fAN/f3wDg4OAA4eHhAOHh4QDh4eEA4eHhAOHh4QDh4eEA4eHhAOHh4QDh4eEA4eHhAOHh4QDh4eEA4ODgAN/f3wDg4OAA4ODgAODg4Fzg4OD+4ODg/eDg4Fng4OAAAAAAAAAAAADg4OAA4ODgV+Dg4P3g4OD/4ODgZuDg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgaeDg4P/g4OD84ODgVODg4AAAAAAAAAAAAODg4ADg4OA24ODg7+Dg4P/g4ODO4ODgZuDg4Fjg4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWODg4Gfg4ODQ4ODg/+Dg4O3g4OAz4ODgAAAAAAAAAAAA4ODgAODg4Afg4OCg4ODg/+Dg4P/g4OD/4ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/eDg4P3g4OD94ODg/+Dg4P/g4OD/4ODgneDg4Afg4OAAAAAAAAAAAADg4OAA4ODgAODg4Bvg4OCg4ODg7+Dg4P3g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD+4ODg/uDg4P7g4OD94ODg7uDg4J3g4OAZ4ODgAODg4AAAAAAAAAAAAODg4ADg4OAA4ODgAODg4Afg4OA24ODgV+Dg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Fzg4OBc4ODgXODg4Ffg4OA14ODgB+Dg4ADg4OAA4eHhAAAAAAAAAAAAAAAAAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////8AAAAOAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABwAAAA/////8="
        default:
            throw Error("Unsupported icon colour: " iconColour)
    }
    return iconBase64
}

AddSystemMenuItem(menu, itemType) {
    switch itemType {
        case "settings":
            menu.Add("Settings...", ShowConfigDialog)
        case "reload":
            menu.Add("Reload", (*) => Reload())
        case "exit":
            menu.Add("Exit", (*) => ExitApp())
    }
}

RebuildMenus() {
    global scriptConfig

    ApplyMenuTheme(scriptConfig["uiTheme"])
    InitTrayIcon()
    InitTrayMenu()
    BuildMenu()
}

ApplyMenuTheme(theme) {
    switch theme {
        case "light":
            preferredMode := "ForceLight"
        case "dark":
            preferredMode := "ForceDark"
        case "system":
            preferredMode := "AllowDark"
        default:
            throw Error("Unsupported menu theme: " theme)
    }

    try {
        SetPreferredTheme(preferredMode)
        FlushMenuThemes()
    } catch as err {
        ShowBannerMessage("Menu theme unavailable.", err.Message)
    }
}

SetPreferredTheme(option) {
    static options := Map(
        "Default", 0,
        "AllowDark", 1,
        "ForceDark", 2,
        "ForceLight", 3
    )

    if !options.Has(option)
        throw Error("Unsupported preferred application mode: " option)

    hModule := DllCall("kernel32.dll\LoadLibraryW", "str", "uxtheme.dll", "ptr")
    if !hModule
        throw OSError()

    try {
        functionAddress := DllCall(
            "kernel32.dll\GetProcAddress",
            "ptr", hModule,
            "ptr", 135,
            "ptr"
        )
        if !functionAddress
            throw Error("SetPreferredTheme is unavailable.")

        DllCall(functionAddress, "int", options[option], "int")
    } finally {
        DllCall("kernel32.dll\FreeLibrary", "ptr", hModule)
    }
}

FlushMenuThemes() {
    hModule := DllCall("kernel32.dll\LoadLibraryW", "str", "uxtheme.dll", "ptr")
    if !hModule
        throw OSError()

    try {
        functionAddress := DllCall(
            "kernel32.dll\GetProcAddress",
            "ptr", hModule,
            "ptr", 136,
            "ptr"
        )
        if !functionAddress
            throw Error("FlushMenuThemes is unavailable.")

        DllCall(functionAddress)
    } finally {
        DllCall("kernel32.dll\FreeLibrary", "ptr", hModule)
    }
}

RegisterTrayMessageHandler() {
    OnMessage(0x404, HandleTrayIconMessage)
}

HandleTrayIconMessage(wParam, lParam, *) {
    if (lParam = 0x203) {
        ShowConfigDialog()
        return 1
    }
    if (lParam = 0x205) {
        A_TrayMenu.Show()
        return 1
    }
}

InitTrayIcon() {
    global scriptConfig
    global scriptName

    A_IconTip := scriptName
    try {
        hIcon := CreateHicon(SelectIconBase64(scriptConfig["iconColour"]))
        if !hIcon
            throw Error("HICON returned null.")
        TraySetIcon("HICON:" hIcon)
    } catch as err {
        TraySetIcon("*")
        ShowBannerMessage("Custom icon failed; using default.", err.Message)
    }
    A_IconHidden := !scriptConfig["showTrayIcon"]
}

InitTrayMenu() {
    global scriptConfig
    global menuItems

    A_TrayMenu.Delete()
    hasMenuItem := false
    pendingSeparator := false
    for item in menuItems {
        itemType := item["type"]
        if (itemType = "separator") {
            if hasMenuItem
                pendingSeparator := true
            continue
        }
        if !IsSystemMenuItem(itemType)
            continue
        if !MenuRouteIncludes(GetSystemItemRoute(itemType, scriptConfig), "traymenu")
            continue
        if pendingSeparator && hasMenuItem {
            A_TrayMenu.Add()
            pendingSeparator := false
        }
        AddSystemMenuItem(A_TrayMenu, itemType)
        hasMenuItem := true
    }
}

ExpandEnvVars(value) {
    size := DllCall("ExpandEnvironmentStrings", "Str", value, "Ptr", 0, "UInt", 0, "UInt")
    if !size
        return value
    envBuffer := Buffer(size * 2)
    if !DllCall("ExpandEnvironmentStrings", "Str", value, "Ptr", envBuffer, "UInt", size, "UInt")
        return value
    return StrGet(envBuffer)
}

LaunchTarget(entryType, target, displayName, *) {
    try {
        switch entryType {
            case "program":
                if !SplitProgramTarget(target, &programPath, &parameters)
                    throw ValueError("Invalid program target.")
                runTarget := '"' programPath '"'
                if (parameters != "")
                    runTarget .= " " parameters
                Run(runTarget)
            case "shellpath":
                Run('"' target '"')
            case "url":
                Run(target)
            case "explorerpath":
                Run('explorer.exe /n, "' target '"')
        }
    } catch as err {
        ShowBannerMessage("Could not open item.", displayName, err.Message)
    }
}

MenuLabel(name, shortcutKey) {
    label := StrReplace(name, "&", "&&")
    if (shortcutKey != "")
        label .= "`t&" StrUpper(shortcutKey)
    return label
}

BuildMenu() {
    global scriptConfig
    global popupMenu
    global menuItems

    popupMenu.Delete()
    hasMenuItem := false
    pendingSeparator := false
    usedShortcutKeys := Map()

    for item in menuItems {
        if item.Has("_invalidReason")
            continue

        if (item["type"] = "separator") {
            if hasMenuItem
                pendingSeparator := true
            continue
        }

        if IsSystemMenuItem(item["type"]) {
            if !MenuRouteIncludes(GetSystemItemRoute(item["type"], scriptConfig), "popupmenu")
                continue
            if pendingSeparator && hasMenuItem {
                popupMenu.Add()
                pendingSeparator := false
            }
            AddSystemMenuItem(popupMenu, item["type"])
            hasMenuItem := true
            continue
        }

        if !InStr("|program|explorerpath|shellpath|url|", "|" item["type"] "|")
            continue

        if pendingSeparator && hasMenuItem {
            popupMenu.Add()
            pendingSeparator := false
        }
        target := item["type"] = "url" ? item["target"] : ExpandEnvVars(item["target"])
        itemShortcutKey := item["shortcutKey"]
        if (itemShortcutKey != "") {
            normalisedShortcutKey := StrLower(itemShortcutKey)
            if usedShortcutKeys.Has(normalisedShortcutKey)
                itemShortcutKey := ""
            else
                usedShortcutKeys[normalisedShortcutKey] := true
        }
        popupMenu.Add(MenuLabel(item["name"], itemShortcutKey), LaunchTarget.Bind(item["type"], target, item["name"]))
        hasMenuItem := true
    }
}

MouseButtonKeyName(mouseButton) {
    switch NormaliseMouseButton(mouseButton) {
        case "left": return "LButton"
        case "middle": return "MButton"
        case "right": return "RButton"
    }
    return ""
}

HotkeyModifierPrefix(modifier) {
    switch NormaliseHotkeyModifier(modifier) {
        case "ctrl": return "^#"
        case "alt": return "!#"
        case "shift": return "+#"
    }
    return ""
}

GetHotkeyOptions() {
    return [
        "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
        "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
        "0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
        "-", "=", "[", "]", ";", "'", "#", ",", ".", "/", "\", "``"
    ]
}

GetKeyboardHotkeyName(modifier, hotkey) {
    ; Scan codes allow punctuation keys without confusing them with hotkey modifier symbols.
    scanCode := GetKeySC(hotkey)
    if !scanCode
        return ""

    character := RegExMatch(hotkey, "i)^[a-z]$") ? StrLower(hotkey) : hotkey
    keyModifiers := DllCall("user32\VkKeyScanW", "UShort", Ord(character), "Short")
    if (keyModifiers = -1)
        return ""
    keyModifiers := (keyModifiers >> 8) & 0xFF
    if (keyModifiers & 0x06)
        return ""

    prefix := HotkeyModifierPrefix(modifier)
    ; Some punctuation characters require Shift on the active keyboard layout.
    if ((keyModifiers & 0x01) && NormaliseHotkeyModifier(modifier) != "shift")
        prefix .= "+"
    return prefix . Format("sc{:03X}", scanCode)
}

NormaliseMouseButton(value) {
    switch StrLower(Trim(value)) {
        case "left": return "left"
        case "middle": return "middle"
        case "right": return "right"
    }
    return ""
}

MouseButtonLabel(value) {
    switch NormaliseMouseButton(value) {
        case "left": return "Left"
        case "middle": return "Middle"
        case "right": return "Right"
    }
    return ""
}

NormaliseHotkeyModifier(value) {
    normalisedValue := StrLower(StrReplace(Trim(value), " ", ""))
    switch normalisedValue {
        case "ctrl", "win+ctrl", "ctrl+win": return "ctrl"
        case "alt", "win+alt", "alt+win": return "alt"
        case "shift", "win+shift", "shift+win": return "shift"
    }
    return ""
}

HotkeyModifierLabel(value) {
    switch NormaliseHotkeyModifier(value) {
        case "ctrl": return "Win + Ctrl"
        case "alt": return "Win + Alt"
        case "shift": return "Win + Shift"
    }
    return ""
}

NormaliseHotkey(value) {
    if (Type(value) != "String")
        return ""
    for hotkeyOption in GetHotkeyOptions() {
        if (StrLower(hotkeyOption) = StrLower(value))
            return RegExMatch(hotkeyOption, "^[A-Z]$") ? StrUpper(value) : hotkeyOption
    }
    return ""
}

RegisterGlobalTriggers() {
    global scriptConfig
    global mouseTriggerHotkey
    global keyboardTriggerHotkey

    if (mouseTriggerHotkey != "")
        Hotkey(mouseTriggerHotkey, "Off")
    if (keyboardTriggerHotkey != "")
        Hotkey(keyboardTriggerHotkey, "Off")

    mouseTriggerHotkey := "*" MouseButtonKeyName(scriptConfig["mouseButton"])
    keyboardTriggerHotkey := GetKeyboardHotkeyName(
        scriptConfig["hotkeyModifier"],
        scriptConfig["hotkey"]
    )

    Hotkey(mouseTriggerHotkey, HandleMouseButton, "On I1")
    Hotkey(keyboardTriggerHotkey, ShowMenuAtMouse, "On")
}

ShowMenuAtMouse(*) {
    global popupMenuEnabled
    global popupMenu
    global mouseTriggerHotkey
    global keyboardTriggerHotkey
    if !popupMenuEnabled
        return
    MouseGetPos(&x, &y)
    ; Allow clicks and key presses to operate the menu without retriggering it.
    if (mouseTriggerHotkey != "")
        Hotkey(mouseTriggerHotkey, "Off")
    if (keyboardTriggerHotkey != "")
        Hotkey(keyboardTriggerHotkey, "Off")
    try popupMenu.Show(x, y)
    finally {
        if (mouseTriggerHotkey != "")
            Hotkey(mouseTriggerHotkey, "On")
        if (keyboardTriggerHotkey != "")
            Hotkey(keyboardTriggerHotkey, "On")
    }
}

HandleMouseButton(*) {
    global scriptConfig
    global popupMenuEnabled

    ; Replayed mouse events at level 1 can trigger other scripts' default-level hook hotkeys,
    ; while this trigger's own I1 hotkey ignores them.
    previousSendLevel := SendLevel(1)
    mouseButton := MouseButtonKeyName(scriptConfig["mouseButton"])
    clickButton := MouseButtonLabel(scriptConfig["mouseButton"])
    MouseGetPos(&pressedX, &pressedY)
    startedAt := A_TickCount

    try {
        loop {
            MouseGetPos(&currentX, &currentY)
            if (Abs(currentX - pressedX) > scriptConfig["mouseThresholdPx"]
                || Abs(currentY - pressedY) > scriptConfig["mouseThresholdPx"]) {
                Click(clickButton " Down " pressedX " " pressedY)
                try {
                    MouseMove(currentX, currentY, 0)
                    while GetKeyState(mouseButton, "P")
                        Sleep(10)
                } finally {
                    Click(clickButton " Up")
                }
                return
            }

            if !GetKeyState(mouseButton, "P") {
                Click(clickButton)
                return
            }

            if ((A_TickCount - startedAt) >= scriptConfig["mouseClickDuration"]) {
                if popupMenuEnabled
                    ShowMenuAtMouse()
                return
            }

            Sleep(10)
        }
    } finally {
        SendLevel(previousSendLevel)
    }
}

GetLicenceText() {
    text := "
    (
MIT License

Copyright (c) 2026 {scriptAuthor}

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
    )"
    text := StrReplace(text, "{ScriptNameSentenceCase}", scriptName)
    text := StrReplace(text, "{ScriptNameUpperCase}", StrUpper(scriptName))
    text := StrReplace(text, "{scriptVersion}", scriptVersion)
    text := StrReplace(text, "{scriptAuthor}", scriptAuthor)
    text := StrReplace(text, "{scriptDate}", scriptDate)
    text := Trim(text, "`r`n`t ")
    return text
}

GetAttributionsText() {
    text := "
    (
This project includes third-party code and artwork which are not relicenced under the project's own MIT Licence. Their respective licence terms apply separately. Their licence notices must be kept and distributed with any copies of this project that include those components.

Name:       JXON_ahk2
Type:       AutoHotkey JSON parser and serialiser
Author:     TheArkive
Source:     https://github.com/TheArkive/JXON_ahk2
Licence:    MIT
Terms:      https://opensource.org/license/mit
Changes:    No changes made.
Notes:      The code is included in this script. The original
            source files are not included. When redistributing,
            retain the copyright and permission notice below.

MIT Licence

Copyright (c) 2021 TheArkive

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Name:       square-menu
Type:       Icon
Author:     Lucide Icons and Contributors
Source:     https://lucide.dev/icons/square-menu
Licence:    ISC
Terms:      https://opensource.org/license/isc
Changes:    Converted 256x256 PNG > 32x32 ICO > Base64.
            Colour set: Red (#EC2020), Orange (#E87E0C),
            Yellow (#F2D307), Green (#11C63E), Blue (#1B59E0),
            Violet (#A855F7), Pink (#E92989), Black (#0B101A),
            Grey (#757575), White (#E0E0E0)
Notes:      The icons are included in this script. The original
            source files are not included. When redistributing,
            retain the copyright and permission notice below.

ISC License

Copyright (c) 2026 Lucide Icons and Contributors

Permission to use, copy, modify, and/or distribute this software for any purpose with or without fee is hereby granted, provided that the above copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
    )"
    text := StrReplace(text, "{ScriptNameSentenceCase}", scriptName)
    text := StrReplace(text, "{ScriptNameUpperCase}", StrUpper(scriptName))
    text := StrReplace(text, "{scriptVersion}", scriptVersion)
    text := StrReplace(text, "{scriptAuthor}", scriptAuthor)
    text := StrReplace(text, "{scriptDate}", scriptDate)
    text := Trim(text, "`r`n`t ")
    return text
}

ShowAboutWindow(ownerHwnd := 0) {
    licenceText := GetLicenceText()
    attributionsText := GetAttributionsText()

    options := "+Border -Resize -MinimizeBox -MaximizeBox"
    if ownerHwnd
        options .= " +Owner" ownerHwnd
    aboutGui := Gui(options, scriptName " - About")
    ApplyGuiTheme(aboutGui)

    SetThemedGuiFont(aboutGui, "s10 Bold")
    aboutGui.Add("Text", "y+30 w540 Center", scriptName)

    aboutGui.SetFont()
    SetThemedGuiFont(aboutGui, "s10")
    aboutGui.Add("Text", "y+12 w540 Center", "Version: " scriptVersion)
    
    aboutGui.Add("Text", "y+6 w540 Center", "Date: " scriptDate)
    
    aboutGui.Add("Text", "y+6 w540 Center", "Author: " scriptAuthor)

    aboutGui.Add("Text", "y+20 w540 Center", "For help, please see the README file:")

    aboutUrlLink := aboutGui.Add("Link", "y+6", '<a href="' scriptUrl '">' scriptUrl '</a>')
    aboutUrlLink.GetPos(&urlX, &urlY, &urlWidth, &urlHeight)
    aboutUrlLink.Move(urlX + Floor((540 - urlWidth) / 2), urlY)

    aboutGui.SetFont()
    SetThemedGuiFont(aboutGui, "s10")
    aboutGui.Add("Text", "xm y+20 w540", "Licence:")
    aboutGui.SetFont()
    SetThemedGuiFont(aboutGui, "s9", "Consolas")
    aboutGui.Add("Edit", DarkControlOptions("ReadOnly -HScroll xm y+4 w540 r12"), licenceText)

    SetThemedGuiFont(aboutGui, "s10")
    aboutGui.SetFont()
    aboutGui.Add("Text", "xm y+12 w540", "Attributions:")
    aboutGui.SetFont()
    SetThemedGuiFont(aboutGui, "s9", "Consolas")
    aboutGui.Add("Edit", DarkControlOptions("ReadOnly -HScroll xm y+4 w540 r12"), attributionsText)

    aboutGui.SetFont()
    SetThemedGuiFont(aboutGui, "s10")
    aboutOkButton := aboutGui.Add("Button", "xm y+12 Default w95 h28", "Close")
    closeDialog := CloseAboutWindow.Bind(aboutGui, ownerHwnd)
    aboutOkButton.OnEvent("Click", closeDialog)

    aboutGui.OnEvent("Close", closeDialog)
    aboutGui.OnEvent("Escape", closeDialog)
    ApplyGuiControlTheme(aboutGui)
    if ownerHwnd
        WinSetEnabled(false, "ahk_id " ownerHwnd)
    try {
        aboutGui.Show("AutoSize Center")
        aboutOkButton.Focus()
    } catch as err {
        if UnregisterGuiDropdownLists(aboutGui)
            aboutGui.Destroy()
        if ownerHwnd
            WinSetEnabled(true, "ahk_id " ownerHwnd)
        throw err
    }
}

CloseAboutWindow(aboutGui, ownerHwnd, *) {
    if UnregisterGuiDropdownLists(aboutGui)
        aboutGui.Destroy()
    if ownerHwnd {
        WinSetEnabled(true, "ahk_id " ownerHwnd)
        if (WinGetID("A") != ownerHwnd)
            WinActivate("ahk_id " ownerHwnd)
    }
    return true
}

Init() {
    global configFile
    global menuItems
    global popupMenu
    global scriptConfig

    RegisterGuiThemeHandling()
    firstRun := !FileExist(configFile)
    configLoaded := LoadConfig(configFile)
    if !configLoaded {
        menuItems := [
            Map("index", 1, "type", "settings"),
            Map("index", 2, "type", "reload"),
            Map("index", 3, "type", "exit")
        ]
    }

    ApplyMenuTheme(scriptConfig["uiTheme"])
    popupMenu := Menu()
    InitTrayIcon()
    InitTrayMenu()
    BuildMenu()
    RegisterTrayMessageHandler()
    RegisterGlobalTriggers()
    if (firstRun && configLoaded)
        ShowBannerMessage("To activate the menu, hold down the middle mouse button or press Win + Ctrl + E.")
}

; ================================================================================================================================================================
; GLOBAL VARIABLES.
; ================================================================================================================================================================

global scriptName               := "GlobalMenu"
global scriptAuthor             := "Ellie Melloy"
global scriptVersion            := "1.0"
global scriptDate               := "2026-12-31"
global scriptUrl                := "https://github.com/EllieMelloy/GlobalMenu"
global configFile               := A_ScriptDir "\" scriptName ".json"
global menuItems                := []
global configDialogOpen         := false
global activeConfigDialog       := 0
global popupMenuEnabled         := true
global popupMenu                := 0
global configNeedsSave          := false
global mouseTriggerHotkey       := ""
global keyboardTriggerHotkey    := ""
global darkDropdownListWindows  := Map()
global themedGuiWindowHandles   := Map()
global darkListBrush            := 0
global scriptConfig             := Map(
    "bannerMessageEnabled", true,
    "bannerMessageTime", 3000,
    "bannerMessageTrayTip", false,
    "hotkey", "E",
    "hotkeyModifier", "ctrl",
    "iconColour", "Orange",
    "mouseButton", "middle",
    "mouseClickDuration", 500,
    "mouseThresholdPx", 5,
    "exitMenuItem", "traymenu",
    "reloadMenuItem", "traymenu",
    "settingsMenuItem", "both",
    "showTrayIcon", true,
    "uiTheme", "light"
)

; ================================================================================================================================================================
; INITIALISATION.
; ================================================================================================================================================================

CoordMode("Mouse", "Screen")
CoordMode("Menu", "Screen")

Init()

