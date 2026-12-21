; ================================================================================================================================================================
; SCRIPT INFORMATION.
; ================================================================================================================================================================

/*

Name:           GlobalMenu
Description:    Global quick-access menu for opening URLs, programs, and file system paths.
Type:           AutoHotkey v2 Script
Version:        1.0
Date:           2026-12-21
Requirements:   AutoHotkey v2
Dependencies:   JXON_ahk2 read and write support is bundled with the script.
                No separate JXON installation is required.
Author:         Ellie Melloy
Author URL:     https://github.com/EllieMelloy
Project URL:    https://github.com/EllieMelloy/GlobalMenu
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
    On first run it creates a JSON configuration file in the script directory, with a default configuration.

    Open the menu from anywhere with either global trigger:
    - Press Win+Ctrl+E (the default keyboard trigger).
    - Press and hold the middle mouse (scroll wheel) button (default) for the configured threshold (default 500 ms).
      If the mouse stays still until the threshold, the menu opens. Releasing sooner passes the click through at the current
      cursor position. Moving the mouse cancels the menu trigger and passes the held mouse button through from its original
      press position, allowing normal dragging.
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
        - Mouse button threshold (500-10000 ms).
        - Enabling banners, their display duration, and whether to use Windows toast notifications or the built-in AutoHotkey
          notifications.
        - Enabling the tray icon and selecting its colour.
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
    Full licence terms for included components: See THIRD-PARTY-NOTICES.md.

    Name:           JXON_ahk2
    Type:           AutoHotkey JSON parser and serialiser
    Author:         TheArkive
    Author URL:     https://github.com/TheArkive
    Project URL:    https://github.com/TheArkive/JXON_ahk2
    Licence:        MIT
    Terms:          https://opensource.org/license/mit
    Changes:        None
    Notes:          The original source files are not included in this
                    distribution.

    Name:           square-menu
    Type:           Icon
    Author:         Lucide Icons and Contributors
    Author URL:     https://lucide.dev
    Project URL:    https://lucide.dev/icons/square-menu
    Licence:        ISC
    Terms:          https://opensource.org/license/isc
    Notes:          Adjusted icon colours:
                        #EC2020 (Red), #E87E0C (Orange), #F2D307 (Yellow),
                        #11C63E (Green), #1B59E0 (Blue), #A855F7 (Violet),
                        #E92989 (Pink), #0B101A (Black), #757575 (Grey),
                        #E0E0E0 (White)
                    Converted 48x48 PNG to 32x32 ICO.
                    Encoded ICO to Base64 string.
                    The original source files are not included in this
                    distribution.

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

        this.windowWidth := 535
        this.windowHeight := 810
        this.guiMarginX := 13
        this.items := CloneItems(menuItems)
        this.originalConfig := CloneConfig(scriptConfig)
        this.itemsChanged := false
        this.editor := 0
        this.window := Gui("", scriptName " -  Settings")
        this.window.SetFont("s10")
        ApplyGuiTheme(this.window)

        this.window.Add("Text", "xm y+12 w130", "Items:")

        itemListOptions := "xm y+4 w" this.windowWidth - (2 * this.guiMarginX) " r15"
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
        this.clickDuration := this.window.Add("Edit", DarkControlOptions("x200 yp-3 w80"))
        this.clickDuration.Text := scriptConfig["clickDuration"]

        this.window.Add("Text", "xm y+20 w170", "Keyboard modifier")
        this.hotkeyModifier := this.window.Add("DropDownList", "x200 yp-3 w200", ["Win + Ctrl", "Win + Alt", "Win + Shift"])

        this.window.Add("Text", "xm y+12 w170", "Key")
        this.hotkeyKey := this.window.Add("DropDownList", "x200 yp-3 w200", GetHotkeyKeyOptions())

        this.bannerEnabled := this.window.Add("CheckBox", "xm y+20 w400", "Enable message banners")
        this.bannerEnabled.Value := scriptConfig["ShowBannerMessageEnabled"]
        
        this.bannerTrayTip := this.window.Add("CheckBox", "xm y+12 w400", "Use Windows toast notifications for message banners")
        this.bannerTrayTip.Value := scriptConfig["ShowBannerMessageTrayTip"]

        this.window.Add("Text", "xm y+12 w130", "Banner duration (ms)")
        this.bannerTime := this.window.Add("Edit", DarkControlOptions("x200 yp-3 w80"))
        this.bannerTime.Text := scriptConfig["ShowBannerMessageTime"]

        this.window.Add("Text", "xm y+20 w170", "Show 'Settings' in")
        this.configRoute := this.window.Add("DropDownList", "x200 yp-3 w200", ["Popup menu", "Tray menu", "Popup and tray menus"])

        this.window.Add("Text", "xm y+12 w170", "Show 'Reload' in")
        this.reloadRoute := this.window.Add("DropDownList", "x200 yp-3 w200", ["Popup menu", "Tray menu", "Popup and tray menus", "Hide"])

        this.window.Add("Text", "xm y+12 w170", "Show 'Exit' in")
        this.exitRoute := this.window.Add("DropDownList", "x200 yp-3 w200", ["Popup menu", "Tray menu", "Popup and tray menus"])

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

        this.window.OnEvent("Close", this.OnClose.Bind(this))
        this.window.OnEvent("Escape", this.OnCancel.Bind(this))
        this.configRoute.Choose(MenuRouteChoice(scriptConfig["showSettingsIn"]))
        this.reloadRoute.Choose(MenuRouteChoice(scriptConfig["showReloadIn"], true))
        this.exitRoute.Choose(MenuRouteChoice(scriptConfig["showExitIn"]))
        this.iconColour.Choose(scriptConfig["iconColour"])
        this.uiTheme.Choose(UiThemeChoice(scriptConfig["uiTheme"]))
        this.mouseButton.Choose(MouseButtonLabel(scriptConfig["mouseButton"]))
        this.hotkeyModifier.Choose(HotkeyModifierLabel(scriptConfig["hotkeyModifier"]))
        this.hotkeyKey.Choose(scriptConfig["hotkeyKey"])

        ApplyGuiControlTheme(this.window)
        this.RefreshList()

        this.window.Show("w" this.windowWidth " h" this.windowHeight)
    }

    RefreshList(selectIndex := 0) {
        labels := []
        for item in this.items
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
        selectedType := selected ? this.items[selected]["type"] : ""
        canEdit := selected && !IsSystemMenuItem(selectedType)
        this.editButton.Opt(canEdit ? "-Disabled" : "+Disabled")
        this.deleteButton.Opt(canEdit ? "-Disabled" : "+Disabled")
        this.upButton.Opt(selected > 1 ? "-Disabled" : "+Disabled")
        this.downButton.Opt(selected && selected < this.items.Length ? "-Disabled" : "+Disabled")
    }

    OnAdd(*) {
        if this.editor
            return
        selected := this.itemList.Value
        insertPosition := selected ? selected + 1 : this.items.Length + 1
        this.OpenItemEditor(0, 0, "Add Item", insertPosition)
    }

    OnEdit(*) {
        if this.editor
            return
        selected := this.itemList.Value
        if !selected
            return
        item := this.items[selected]
        if IsSystemMenuItem(item["type"])
            return
        itemName := item["type"] = "separator" ? "---- Separator ----" : item["name"]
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
            this.items[position] := item
        } else {
            this.items.InsertAt(insertPosition, item)
            this.ReindexItems()
            position := insertPosition
        }
        this.itemsChanged := true
        duplicateKey := item.Has("key") ? item["key"] : ""
        if (duplicateKey != "" && HasDuplicateShortcutKey(this.items, duplicateKey, position)) {
            ShowBannerMessage(
                "Shortcut '" StrUpper(duplicateKey) "' is already used.",
                "Shortcut will only apply to first item."
            )
        }
        this.RefreshList(position)
    }

    OnEditorClosed(*) {
        this.editor := 0
        this.window.Opt("-Disabled")
        WinActivate("ahk_id " this.window.Hwnd)
    }

    OnDelete(*) {
        selected := this.itemList.Value
        if !selected || IsSystemMenuItem(this.items[selected]["type"])
            return
        this.items.RemoveAt(selected)
        this.ReindexItems()
        this.itemsChanged := true
        this.RefreshList(Min(selected, this.items.Length))
    }

    OnMoveUp(*) {
        selected := this.itemList.Value
        if (selected <= 1)
            return
        this.SwapItems(selected, selected - 1)
    }

    OnMoveDown(*) {
        selected := this.itemList.Value
        if (selected < 1 || selected >= this.items.Length)
            return
        this.SwapItems(selected, selected + 1)
    }

    SwapItems(first, second) {
        temp := this.items[first]
        this.items[first] := this.items[second]
        this.items[second] := temp
        this.ReindexItems()
        this.itemsChanged := true
        this.RefreshList(second)
    }

    ReindexItems() {
        for index, item in this.items
            item["index"] := index
    }

    IsDirty() {
        global configNeedsSave

        if configNeedsSave
            return true
        if this.itemsChanged
            return true
        return this.bannerEnabled.Value != this.originalConfig["ShowBannerMessageEnabled"]
            || this.bannerTrayTip.Value != this.originalConfig["ShowBannerMessageTrayTip"]
            || Trim(this.bannerTime.Text) != this.originalConfig["ShowBannerMessageTime"]
            || Trim(this.clickDuration.Text) != this.originalConfig["clickDuration"]
            || NormaliseMouseButton(this.mouseButton.Text) != this.originalConfig["mouseButton"]
            || NormaliseHotkeyModifier(this.hotkeyModifier.Text) != this.originalConfig["hotkeyModifier"]
            || NormaliseHotkeyKey(this.hotkeyKey.Text) != this.originalConfig["hotkeyKey"]
            || (this.showTrayIcon.Value = 1) != this.originalConfig["showTrayIcon"]
            || NormaliseMenuRoute(this.configRoute.Text) != this.originalConfig["showSettingsIn"]
            || NormaliseMenuRoute(this.reloadRoute.Text) != this.originalConfig["showReloadIn"]
            || NormaliseMenuRoute(this.exitRoute.Text) != this.originalConfig["showExitIn"]
            || this.iconColour.Text != this.originalConfig["iconColour"]
            || NormaliseUiTheme(this.uiTheme.Text) != this.originalConfig["uiTheme"]
    }

    ReadConfig(&config) {
        bannerTimeText := Trim(this.bannerTime.Text)
        clickDurationText := Trim(this.clickDuration.Text)
        if !RegExMatch(bannerTimeText, "^\d+$") || bannerTimeText < 101 || bannerTimeText > 10000 {
            ShowConfirmationDialog(
                "Banner duration must be an integer from 101 to 10000 milliseconds.",
                scriptName " - Invalid setting",
                "OK",
                this.window.Hwnd
            )
            return false
        }
        if !RegExMatch(clickDurationText, "^\d+$") || clickDurationText < 500 || clickDurationText > 10000 {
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
        hotkeyKey := NormaliseHotkeyKey(this.hotkeyKey.Text)
        if (mouseButton = "" || hotkeyModifier = "" || hotkeyKey = ""
            || GetKeyboardHotkeyName(hotkeyModifier, hotkeyKey) = "") {
            ShowConfirmationDialog(
                "Select a valid mouse button, keyboard modifier, and key.",
                scriptName " - Invalid setting",
                "OK",
                this.window.Hwnd
            )
            return false
        }

        showTrayIcon := this.showTrayIcon.Value = 1
        configRoute := NormaliseMenuRoute(this.configRoute.Text)
        reloadRoute := NormaliseMenuRoute(this.reloadRoute.Text)
        exitRoute := NormaliseMenuRoute(this.exitRoute.Text)
        uiTheme := NormaliseUiTheme(this.uiTheme.Text)
        if (uiTheme = "") {
            ShowConfirmationDialog("Select a valid theme.", scriptName " - Invalid setting", "OK", this.window.Hwnd)
            return false
        }
        if !HasRequiredMenuAccess(showTrayIcon, configRoute, exitRoute) {
            ShowConfirmationDialog(
                "If the tray icon is disabled, Settings and Exit must be enabled in the popup menu.",
                scriptName " - Settings",
                "OK",
                this.window.Hwnd
            )
            return false
        }

        config := Map(
            "ShowBannerMessageEnabled", this.bannerEnabled.Value = 1,
            "ShowBannerMessageTrayTip", this.bannerTrayTip.Value = 1,
            "ShowBannerMessageTime", bannerTimeText + 0,
            "clickDuration", clickDurationText + 0,
            "mouseButton", mouseButton,
            "hotkeyModifier", hotkeyModifier,
            "hotkeyKey", hotkeyKey,
            "showTrayIcon", showTrayIcon,
            "showSettingsIn", configRoute,
            "showReloadIn", reloadRoute,
            "showExitIn", exitRoute,
            "iconColour", this.iconColour.Text,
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
        if WriteConfigFile(this.items, config)
            this.Finish()
    }

    OnCancel(*) {
        if this.IsDirty() {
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
        this.windowWidth := 550
        this.windowHeight := 190
        this.originalItem := IsObject(originalItem) ? CloneItems([originalItem])[1] : Map()
        this.saveCallback := saveCallback
        this.closeCallback := closeCallback
        this.window := Gui("+Owner" ownerHwnd, title)
        this.window.Opt("+OwnDialogs")
        this.window.SetFont("s10")
        ApplyGuiTheme(this.window)

        this.window.Add("Text", "xm y+12 w50", "Type")
        typeOptions := []
        for itemType in ItemTypeOrder()
            typeOptions.Push(ItemTypeLabel(itemType))
        this.typeControl := this.window.Add("DropDownList", "x80 yp-3 w200", typeOptions)
        this.typeControl.OnEvent("Change", this.UpdateFields.Bind(this))

        this.window.Add("Text", "xm y+12 w50", "Name")
        this.nameControl := this.window.Add("Edit", DarkControlOptions("x80 yp-3 w455"))

        this.window.Add("Text", "xm y+12 w50", "Target")
        this.targetControl := this.window.Add("Edit", DarkControlOptions("x80 yp-3 w360"))

        this.browseButton := this.window.Add("Button", "x+8 yp-2 w88 h28", "Browse...")
        this.browseButton.OnEvent("Click", this.OnBrowse.Bind(this))

        this.window.Add("Text", "xm y+12 w50", "Key")
        this.keyControl := this.window.Add("Edit", DarkControlOptions("x80 yp-3 w80"))

        this.okButton := this.window.Add("Button", "Default xm y+20 w80 h28", "OK")
        this.okButton.OnEvent("Click", this.OnSave.Bind(this))

        this.cancelButton := this.window.Add("Button", "x+8 yp w80 h28", "Cancel")
        this.cancelButton.OnEvent("Click", this.OnCancel.Bind(this))

        this.window.OnEvent("Close", this.OnClose.Bind(this))
        this.window.OnEvent("Escape", this.OnCancel.Bind(this))

        if this.originalItem.Has("type") {
            this.typeControl.Choose(ItemTypeLabel(this.originalItem["type"]))
            if (this.originalItem["type"] != "separator") {
                this.nameControl.Text := this.originalItem["name"]
                this.keyControl.Text := this.originalItem["key"]
                this.targetControl.Text := this.originalItem["target"]
            }
        } else {
            this.typeControl.Choose(ItemTypeLabel("program"))
        }
        this.UpdateFields()
        ApplyGuiControlTheme(this.window)
        this.window.Show("w" this.windowWidth " h" this.windowHeight)
    }

    UpdateFields(*) {
        entryType := ItemTypeFromLabel(this.typeControl.Text)
        disabled := entryType = "separator" ? "+Disabled" : "-Disabled"
        this.nameControl.Opt(disabled)
        this.keyControl.Opt(disabled)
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
        key := Trim(this.keyControl.Text)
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
        if (key != "" && !RegExMatch(key, "^[A-Za-z0-9]$")) {
            ShowConfirmationDialog(
                "Key must be blank or a single letter or number.",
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

        item := Map("type", entryType, "name", name, "key", key, "target", target)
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

    if scriptConfig["ShowBannerMessageEnabled"] {
        if (!scriptConfig["ShowBannerMessageTrayTip"]) {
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

            SetTimer(() => DestroyThemedGui(bannerGui), scriptConfig["ShowBannerMessageTime"])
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
            SetTimer(ClearBannerTrayTip, -scriptConfig["ShowBannerMessageTime"])
        }
    }
}

FormatToastLine(text) {
    text := Trim(RegExReplace(text, "[\r\n]+", " "))
    if (StrLen(text) > 48)
        text := SubStr(text, 1, 45) "..."
    return text
}

ClearBannerTrayTip(*) {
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
        "items": [
            { "index": 1, "type": "url", "name": "DuckDuckGo (example url)", "key": "d", "target": "https://duckduckgo.com" },
            { "index": 2, "type": "separator" },
            { "index": 3, "type": "program", "name": "Notepad (example program)", "key": "n", "target": "%WINDIR%\\System32\\notepad.exe" },
            { "index": 4, "type": "program", "name": "Task Manager (example shortcut)", "key": "t", "target": "%ALLUSERSPROFILE%\\Microsoft\\Windows\\Start Menu\\Programs\\System Tools\\Task Manager.lnk" },
            { "index": 5, "type": "separator" },
            { "index": 6, "type": "shellpath", "name": "Desktop (example shellpath)", "key": "1", "target": "%USERPROFILE%\\Desktop" },
            { "index": 7, "type": "explorerpath", "name": "Desktop (example explorerpath)", "key": "2", "target": "%USERPROFILE%\\Desktop" },
            { "index": 8, "type": "separator" },
            { "index": 9, "type": "settings" },
            { "index": 10, "type": "reload" },
            { "index": 11, "type": "exit" }
        ],
        "config": {
            "ShowBannerMessageEnabled": true,
            "ShowBannerMessageTrayTip": false,
            "ShowBannerMessageTime": 5000,
            "clickDuration": 500,
            "mouseButton": "middle",
            "hotkeyModifier": "ctrl",
            "hotkeyKey": "E",
            "showTrayIcon": true,
            "showSettingsIn": "both",
            "showReloadIn": "traymenu",
            "showExitIn": "traymenu",
            "iconColour": "Pink",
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

    if !(entries is Map) || !entries.Has("items") || !entries.Has("config")
        || !(entries["items"] is Array) || !(entries["config"] is Map) {
        ShowDialogMessage("LoadConfig: Invalid data.", "Expected an items array and a settings section.", configPath)
        return false
    }

    loadedConfig := entries["config"]
    advisories := []
    requiredConfig := [
        "ShowBannerMessageEnabled", "ShowBannerMessageTrayTip", "ShowBannerMessageTime",
        "clickDuration", "iconColour"
    ]
    for settingName in requiredConfig {
        if !loadedConfig.Has(settingName) {
            ShowDialogMessage("LoadConfig: Missing configuration property.", settingName)
            return false
        }
    }

    bannerEnabled := loadedConfig["ShowBannerMessageEnabled"]
    trayTipEnabled := loadedConfig["ShowBannerMessageTrayTip"]
    bannerTime := loadedConfig["ShowBannerMessageTime"]
    clickDuration := loadedConfig["clickDuration"]
    needsConfigSave := !loadedConfig.Has("mouseButton")
        || !loadedConfig.Has("hotkeyModifier")
        || !loadedConfig.Has("hotkeyKey")
    mouseButton := loadedConfig.Has("mouseButton")
        ? (Type(loadedConfig["mouseButton"]) = "String" ? NormaliseMouseButton(loadedConfig["mouseButton"]) : "")
        : "middle"
    hotkeyModifier := loadedConfig.Has("hotkeyModifier")
        ? (Type(loadedConfig["hotkeyModifier"]) = "String" ? NormaliseHotkeyModifier(loadedConfig["hotkeyModifier"]) : "")
        : "ctrl"
    hotkeyKey := loadedConfig.Has("hotkeyKey")
        ? (Type(loadedConfig["hotkeyKey"]) = "String" ? NormaliseHotkeyKey(loadedConfig["hotkeyKey"]) : "")
        : "E"
    if (IsInteger(clickDuration) && clickDuration >= 1 && clickDuration < 500) {
        adjustedDuration := 500
        migrationMessage := Format(
            "The saved threshold is below the supported 500-10000 ms range. Using {1} ms; save Settings to update the configuration.",
            adjustedDuration
        )
        advisories.Push(migrationMessage)
        clickDuration := adjustedDuration
        needsConfigSave := true
    }
    showTrayIcon := loadedConfig.Has("showTrayIcon") ? loadedConfig["showTrayIcon"] : true
    if loadedConfig.Has("showSettingsIn") {
        configRoute := Type(loadedConfig["showSettingsIn"]) = "String"
            ? NormaliseMenuRoute(loadedConfig["showSettingsIn"]) : ""
    } else if loadedConfig.Has("configMenuItem") {
        configRoute := Type(loadedConfig["configMenuItem"]) = "String"
            ? NormaliseMenuRoute(loadedConfig["configMenuItem"]) : ""
    } else {
        configRoute := "both"
    }
    reloadRoute := !loadedConfig.Has("showReloadIn") ? "traymenu"
        : Type(loadedConfig["showReloadIn"]) = "String"
            ? NormaliseMenuRoute(loadedConfig["showReloadIn"]) : ""
    exitRoute := !loadedConfig.Has("showExitIn") ? "traymenu"
        : Type(loadedConfig["showExitIn"]) = "String"
            ? NormaliseMenuRoute(loadedConfig["showExitIn"]) : ""
    iconColour := Type(loadedConfig["iconColour"]) = "String"
        ? NormaliseIconColour(Trim(loadedConfig["iconColour"])) : ""
    uiTheme := loadedConfig.Has("uiTheme")
        ? (Type(loadedConfig["uiTheme"]) = "String" ? NormaliseUiTheme(loadedConfig["uiTheme"]) : "")
        : "light"
    if ((bannerEnabled != true && bannerEnabled != false)
        || (trayTipEnabled != true && trayTipEnabled != false)
        || (showTrayIcon != true && showTrayIcon != false)
        || !IsInteger(bannerTime) || bannerTime <= 100 || bannerTime > 10000
        || !IsInteger(clickDuration) || clickDuration < 500 || clickDuration > 10000
        || (mouseButton = "") || (hotkeyModifier = "") || (hotkeyKey = "")
        || (GetKeyboardHotkeyName(hotkeyModifier, hotkeyKey) = "")
        || !IsValidMenuRoute(configRoute)
        || !IsValidMenuRoute(reloadRoute, true)
        || !IsValidMenuRoute(exitRoute)
        || !HasRequiredMenuAccess(showTrayIcon, configRoute, exitRoute)
        || (iconColour = "")
        || (uiTheme = "")) {
        ShowDialogMessage(
            "LoadConfig: Invalid setting.",
            "One or more settings, triggers, or menu routes are invalid. Settings and Exit must have an access path if the tray icon is disabled."
        )
        return false
    }

    scriptConfig := Map(
        "ShowBannerMessageEnabled", bannerEnabled,
        "ShowBannerMessageTrayTip", trayTipEnabled,
        "ShowBannerMessageTime", bannerTime,
        "clickDuration", clickDuration,
        "mouseButton", mouseButton,
        "hotkeyModifier", hotkeyModifier,
        "hotkeyKey", hotkeyKey,
        "showTrayIcon", showTrayIcon,
        "showSettingsIn", configRoute,
        "showReloadIn", reloadRoute,
        "showExitIn", exitRoute,
        "iconColour", iconColour,
        "uiTheme", uiTheme
    )
    configNeedsSave := needsConfigSave

    orderedItems := []
    usedIndexes := Map()
    systemItems := Map()
    maxItemIndex := 0
    for entryPosition, entry in entries["items"] {
        if !(entry is Map) {
            advisories.Push("Item " entryPosition " is not an object and was skipped.")
            continue
        }

        entryType := entry.Has("type") && Type(entry["type"]) = "String" ? StrLower(Trim(entry["type"])) : ""
        if (!entry.Has("index") || !IsInteger(entry["index"]) || entry["index"] < 1) {
            advisories.Push("Item " entryPosition " has an invalid index and was skipped.")
            continue
        }

        itemIndex := entry["index"] + 0
        maxItemIndex := Max(maxItemIndex, itemIndex)
        if usedIndexes.Has(itemIndex) {
            advisories.Push("Index " itemIndex " is duplicated; the later item was skipped.")
            continue
        }
        usedIndexes[itemIndex] := true

        item := Map("index", itemIndex, "type", entryType)
        if IsSystemMenuItem(entryType) {
            if systemItems.Has(entryType) {
                advisories.Push("Duplicate built-in item '" entryType "' was skipped.")
                continue
            }
            systemItems[entryType] := true
        } else if (entryType != "separator") {
            if !InStr("|program|explorerpath|shellpath|url|", "|" entryType "|")
                || !entry.Has("name") || !entry.Has("key") || !entry.Has("target")
                || Type(entry["name"]) != "String" || Type(entry["key"]) != "String" || Type(entry["target"]) != "String" {
                advisories.Push("Item " entryPosition " has invalid fields and was skipped.")
                continue
            }

            name := Trim(entry["name"])
            key := Trim(entry["key"])
            target := Trim(entry["target"])
            resolvedTarget := entryType = "url" ? target : ExpandEnvVars(target)
            if (name = "" || target = "" || (key != "" && !RegExMatch(key, "^[A-Za-z0-9]$"))) {
                advisories.Push("Item " entryPosition " has an empty name/target or invalid key and was skipped.")
                continue
            }
            if !IsValidItemTarget(entryType, resolvedTarget, true) {
                advisories.Push("Item " entryPosition " has an invalid or unavailable target and was skipped.")
                continue
            }

            item["name"] := name
            item["key"] := key
            item["target"] := target
        } else if (entry.Has("name") || entry.Has("key") || entry.Has("target")) {
            advisories.Push("Separator item " entryPosition " has unexpected fields and was skipped.")
            continue
        }

        insertPosition := 1
        while (insertPosition <= orderedItems.Length && orderedItems[insertPosition]["index"] < itemIndex)
            insertPosition += 1
        orderedItems.InsertAt(insertPosition, item)
    }

    for entryType in ["settings", "reload", "exit"] {
        if !systemItems.Has(entryType) {
            maxItemIndex += 1
            orderedItems.Push(Map("index", maxItemIndex, "type", entryType))
        }
    }

    menuItems := orderedItems
    ShowConfigAdvisories(advisories)
    return true
}

IsSystemMenuItem(itemType) {
    return InStr("|settings|reload|exit|", "|" itemType "|") != 0
}

IsValidMenuRoute(route, allowHide := false) {
    validRoutes := allowHide ? "|" scriptName "|traymenu|both|hide|" : "|" scriptName "|traymenu|both|"
    return InStr(validRoutes, "|" route "|") != 0
}

HasRequiredMenuAccess(showTrayIcon, configRoute, exitRoute) {
    return showTrayIcon
        || (MenuRouteIncludes(configRoute, scriptName)
            && MenuRouteIncludes(exitRoute, scriptName))
}

GetSystemItemRoute(itemType, config) {
    switch itemType {
        case "settings":
            return config["showSettingsIn"]
        case "reload":
            return config["showReloadIn"]
        case "exit":
            return config["showExitIn"]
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
    return item["name"]
}

NormaliseMenuRoute(label) {
    route := StrLower(Trim(label))
    switch route {
        case "popup menu", "popupmenu":
            return StrLower(scriptName)
        case "tray menu", "traymenu":
            return "traymenu"
        case "popup and tray menus", "popupandtraymenus", "both":
            return "both"
        case "hide":
            return "hide"
    }
    return route = StrLower(Trim(scriptName)) ? route : ""
}

MenuRouteChoice(route, allowHide := false) {
    switch route {
        case scriptName:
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

CloneItems(source) {
    result := []
    for item in source {
        copy := Map()
        for key, value in item
            copy[key] := value
        result.Push(copy)
    }
    return result
}

HasDuplicateShortcutKey(items, key, ignoredIndex) {
    normalisedKey := StrLower(key)
    for index, item in items {
        if (index = ignoredIndex || !item.Has("key") || item["key"] = "")
            continue
        if (StrLower(item["key"]) = normalisedKey)
            return true
    }
    return false
}

WriteConfigFile(items, config) {
    global scriptConfig
    global configFile
    global configDialogOpen
    global menuItems
    global configNeedsSave

    orderedItems := []
    for index, item in items {
        serializedItem := Map("index", index, "type", item["type"])
        if (item["type"] != "separator" && !IsSystemMenuItem(item["type"])) {
            serializedItem["name"] := item["name"]
            serializedItem["key"] := item["key"]
            serializedItem["target"] := item["target"]
        }
        orderedItems.Push(serializedItem)
    }

    serializedConfig := Map(
        "ShowBannerMessageEnabled", config["ShowBannerMessageEnabled"],
        "ShowBannerMessageTrayTip", config["ShowBannerMessageTrayTip"],
        "ShowBannerMessageTime", config["ShowBannerMessageTime"],
        "clickDuration", config["clickDuration"],
        "mouseButton", config["mouseButton"],
        "hotkeyModifier", config["hotkeyModifier"],
        "hotkeyKey", config["hotkeyKey"],
        "showTrayIcon", config["showTrayIcon"],
        "showSettingsIn", config["showSettingsIn"],
        "showReloadIn", config["showReloadIn"],
        "showExitIn", config["showExitIn"],
        "iconColour", config["iconColour"],
        "uiTheme", config["uiTheme"]
    )
    root := Map("items", orderedItems, "config", serializedConfig)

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
        menuItems := CloneItems(orderedItems)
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

OpenConfigDialog(*) {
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
            iconBase64 := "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7AAgIOwAICDsACAg7AAgIOwAHx/sABwc7gAgIOwAICDsWSAg7P8gIOz/ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxZICDs/yAg7P8gIOxZICDsABwc7gIfH+wqICDsVCAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FQfH+wqHBzuAiAg7AAgIOxZICDs/yAg7P8gIOxZICDsAAAAAAAAAAAAICDsACAg7FkgIOz/ICDs/yAg7FkgIOwAICDsDyAg7LYgIOz+ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/iAg7LYgIOwPICDsACAg7FkgIOz/ICDs/yAg7FkgIOwAAAAAAAAAAAAgIOwAICDsWSAg7P8gIOz/ICDsWSAg7AAgIOwPICDstiAg7P4gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz/ICDs/yAg7P8gIOz+ICDstiAg7A8gIOwAICDsWSAg7P8gIOz/ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxZICDs/yAg7P8gIOxZICDsABwc7gIfH+wqICDsVCAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FkgIOxZICDsWSAg7FQfH+wqHBzuAiAg7AAgIOxZICDs/yAg7P8gIOxZICDsAAAAAAAAAAAAICDsACAg7FkgIOz/ICDs/yAg7FkgIOwAHBzuAB8f7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsACAg7AAgIOwAICDsAB8f7AAcHO4AICDsACAg7FkgIOz/ICDs/yAg7FkgIOwAAAAAAAAAAAAgIOwAICDsWSAg7P8gIOz/ICDsWSAg7AAPD/QAHx/tCSAg7BYgIOwYICDsGCAg7BggIOwYICDsGCAg7BggIOwYICDsGCAg7BggIOwYICDsGCAg7BggIOwWHx/tCQ8P9AAgIOwAICDsWSAg7P8gIOz/ICDsWSAg7AAAAAAAAAAAACAg7AAgIOxZICDs/yAg7P8gIOxZICDsAB8f7QogIOyOICDs4SAg7OggIOznICDs5yAg7OcgIOznICDs5yAg7OcgIOznICDs5yAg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"
        case "orange":
            iconBase64 := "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6AAMfugADH7oAAx+6AAMfugADH3nAAx95wAMfugADH7oWQx+6P8Mfuj/DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhZDH7o/wx+6P8MfuhZDH7oAAx95wIMfecqDH7oVAx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FQMfecqDH3nAgx+6AAMfuhZDH7o/wx+6P8MfuhZDH7oAAAAAAAAAAAADH7oAAx+6FkMfuj/DH7o/wx+6FkMfugADH3nDwx957YMfuj+DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/gx957YMfecPDH7oAAx+6FkMfuj/DH7o/wx+6FkMfugAAAAAAAAAAAAMfugADH7oWQx+6P8Mfuj/DH7oWQx+6AAMfecPDH3ntgx+6P4Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj/DH7o/wx+6P8Mfuj+DH3ntgx95w8MfugADH7oWQx+6P8Mfuj/DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhZDH7o/wx+6P8MfuhZDH7oAAx95wIMfecqDH7oVAx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FkMfuhZDH7oWQx+6FQMfecqDH3nAgx+6AAMfuhZDH7o/wx+6P8MfuhZDH7oAAAAAAAAAAAADH7oAAx+6FkMfuj/DH7o/wx+6FkMfugADH3nAAx95wAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx+6AAMfugADH7oAAx95wAMfecADH7oAAx+6FkMfuj/DH7o/wx+6FkMfugAAAAAAAAAAAAMfugADH7oWQx+6P8Mfuj/DH7oWQx+6AAMfugADH3nCQx+6BYMfugYDH7oGAx+6BgMfugYDH7oGAx+6BgMfugYDH7oGAx+6BgMfugYDH7oGAx+6BgMfugWDH3nCQx+6AAMfugADH7oWQx+6P8Mfuj/DH7oWQx+6AAAAAAAAAAAAAx+6AAMfuhZDH7o/wx+6P8MfuhZDH7oAAx95woMfeeODH7o4Qx+6OgMfujnDH7o5wx+6OcMfujnDH7o5wx+6OcMfujnDH7o5wx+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"
        case "yellow":
            iconBase64 := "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"
        case "green":
            iconBase64 := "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EQA+xhEAPsYRAD7GEQA+xhEAPcYQAD/JDQA+xhEAPsYRWT7GEf8+xhH/PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAD/JDQI9xhAqPsYRVD7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVQ9xhAqP8kNAj7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVk+xhH/PsYR/z7GEVk+xhEAPcURDz3FEbY+xhH+PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/j3FEbY9xREPPsYRAD7GEVk+xhH/PsYR/z7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRWT7GEf8+xhH/PsYRWT7GEQA9xREPPcURtj7GEf4+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH+PcURtj3FEQ8+xhEAPsYRWT7GEf8+xhH/PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAD/JDQI9xhAqPsYRVD7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVQ9xhAqP8kNAj7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVk+xhH/PsYR/z7GEVk+xhEAP8kNAD3GEAA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD3GEAA/yQ0APsYRAD7GEVk+xhH/PsYR/z7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRWT7GEf8+xhH/PsYRWT7GEQBG1wAAPcYQCT7GERY+xhEYPsYRGD7GERg+xhEYPsYRGD7GERg+xhEYPsYRGD7GERg+xhEYPsYRGD7GERg+xhEWPcYQCUbXAAA+xhEAPsYRWT7GEf8+xhH/PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAD3GEAo9xhGOPsYR4T7GEeg+xhHnPsYR5z7GEec+xhHnPsYR5z7GEec+xhHnPsYR5z7GEec+xhHnPsYR6D7GEeE9xhGOPcYQCj7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVk+xhH/PsYR/z7GEVk+xhEAPcUREj3FEc0+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z3FEc09xRESPsYRAD7GEVk+xhH/PsYR/z7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRWT7GEf8+xhH/PsYRWT7GEQA+xw8FPcYQWD7GEaA+xhGnPsYRpj7GEaY+xhGmPsYRpj7GEaY+xhGmPsYRpj7GEaY+xhGmPsYRpj7GEac+xhGgPcYQWD7HDwU+xhEAPsYRWT7GEf8+xhH/PsYRWT7GEQAAAAAAAAAAAD7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAD3FEAA9xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA9xhEAPcUQAD7GEQA+xhFZPsYR/z7GEf8+xhFZPsYRAAAAAAAAAAAAPsYRAD7GEVk+xhH/PsYR/z7GEVg+xhEAPMYPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8xg8APsYRAD7GEVg+xhH/PsYR/z7GEVk+xhEAAAAAAAAAAAA+xhEAPsYRVD7GEf0+xhH/PsYQbkLFFwA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQBCxRcAPsYQbj7GEf8+xhH6PcURUT3FEQAAAAAAAAAAAD7GEQA+xhE2PsYR4D7GEf8+xhHNPcYQbT7GEVg+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWD3GEG0+xhHNPsYR/z7GEd4+xhA1PsYQAAAAAAAAAAAAPMYQADvGEAo9xhGUPsYR/j7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH9PcYQkT3HEAk9xxAAAAAAAAAAAAA8xhAAPcYQADzGDxo+xhCRPsYR3T7GEfo+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH/PsYR/z7GEf8+xhH6PsYR3T7GEZA8xg4aPcYQAD3HEAAAAAAAAAAAAAAAAAA+xhEAPMYQADvFEAk9xhAzPcURUT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT7GEVk+xhFZPsYRWT3FEVE+xhAzPcURCT3GEAA+xhAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8xRAAPMUQAD3GEAA9xREAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPsYRAD7GEQA+xhEAPcURAD7GEAA9xREAPcURAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////+AAAAfAAAADgAAAAYAAAAGAAAABgAAAAYD//wGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgP//AYAAAAGAAAABgAAAAYAAAAHAAAAD4AAAB/////8="
        case "blue":
            iconBase64 := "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GwDgWRsA4FkbAOBZGwDgWRsA4FkaAONZHADgWRsA4FkbWeBZG//gWRv/4FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtZ4Fkb/+BZG//gWRtZ4FkbAONZHALgWRoq4FkbVOBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1TgWRoq41kcAuBZGwDgWRtZ4Fkb/+BZG//gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1ngWRv/4Fkb/+BZG1ngWRsA31kaD99ZGrbgWRv+4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/t9ZGrbfWRoP4FkbAOBZG1ngWRv/4Fkb/+BZG1ngWRsAAAAAAAAAAADgWRsA4FkbWeBZG//gWRv/4FkbWeBZGwDfWRoP31katuBZG/7gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv/4Fkb/+BZG//gWRv+31katt9ZGg/gWRsA4FkbWeBZG//gWRv/4FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtZ4Fkb/+BZG//gWRtZ4FkbAONZHALgWRoq4FkbVOBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1ngWRtZ4FkbWeBZG1TgWRoq41kcAuBZGwDgWRtZ4Fkb/+BZG//gWRtZ4FkbAAAAAAAAAAAA4FkbAOBZG1ngWRv/4Fkb/+BZG1ngWRsA41kcAOBZGgDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGwDgWRsA4FkbAOBZGgDjWRwA4FkbAOBZG1ngWRv/4Fkb/+BZG1ngWRsAAAAAAAAAAADgWRsA4FkbWeBZG//gWRv/4FkbWeBZGwDxWSMA4FkaCeBZGxbgWRsY4FkbGOBZGxjgWRsY4FkbGOBZGxjgWRsY4FkbGOBZGxjgWRsY4FkbGOBZGxjgWRsW4FkaCfFZIwDgWRsA4FkbWeBZG//gWRv/4FkbWeBZGwAAAAAAAAAAAOBZGwDgWRtZ4Fkb/+BZG//gWRtZ4FkbAOBZGgrgWRqO4Fkb4eBZG+jgWRvn4Fkb5+BZG+fgWRvn4Fkb5+BZG+fgWRvn4Fkb5+BZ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"
        case "violet":
            iconBase64 := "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qAD3VagA91WoAPdVqAD3VagA91SoAPVRqgD3VagA91WoWfdVqP/3Vaj/91WoWfdVqAAAAAAAAAAAAPdVqAD3VahZ91Wo//dVqP/3VahZ91WoAPVRqgL3VKgq91WoVPdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFT3VKgq9VGqAvdVqAD3VahZ91Wo//dVqP/3VahZ91WoAAAAAAAAAAAA91WoAPdVqFn3Vaj/91Wo//dVqFn3VagA91WoD/dVqLb3Vaj+91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo/vdVqLb3VagP91WoAPdVqFn3Vaj/91Wo//dVqFn3VagAAAAAAAAAAAD3VagA91WoWfdVqP/3Vaj/91WoWfdVqAD3VagP91WotvdVqP73Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj/91Wo//dVqP/3Vaj+91WotvdVqA/3VagA91WoWfdVqP/3Vaj/91WoWfdVqAAAAAAAAAAAAPdVqAD3VahZ91Wo//dVqP/3VahZ91WoAPVRqgL3VKgq91WoVPdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFn3VahZ91WoWfdVqFT3VKgq9VGqAvdVqAD3VahZ91Wo//dVqP/3VahZ91WoAAAAAAAAAAAA91WoAPdVqFn3Vaj/91Wo//dVqFn3VagA9VGqAPdUqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdVqAD3VagA91WoAPdUqAD1UaoA91WoAPdVqFn3Vaj/91Wo//dVqFn3VagAAAAAAAAAAAD3VagA91WoWfdVqP/3Vaj/91WoWfdVqADvRLAA9lSpCfdVqBb3VagY91WoGPdVqBj3VagY91WoGPdVqBj3VagY91WoGPdVqBj3VagY91WoGPdVqBj3VagW9lSpCe9EsAD3VagA91WoWfdVqP/3Vaj/91WoWfdVqAAAAAAAAAAAAPdVqAD3VahZ91Wo//dVqP/3VahZ91WoAPZUqQr3VaiO91Wo4fdVqOj3Vajn91Wo5/dVqOf3Vajn91Wo5/dVqOf3Vajn91Wo5/dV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"
        case "pink":
            iconBase64 := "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6QCJKekAiSnpAIkp6QCJKekAiSjpAIcm6wCJKekAiSnpWYkp6f+JKen/iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelZiSnp/4kp6f+JKelZiSnpAIcm6wKJKOkqiSnpVIkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VSJKOkqhybrAokp6QCJKelZiSnp/4kp6f+JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VmJKen/iSnp/4kp6VmJKekAiSjpD4ko6baJKen+iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/oko6baJKOkPiSnpAIkp6VmJKen/iSnp/4kp6VmJKekAAAAAAAAAAACJKekAiSnpWYkp6f+JKen/iSnpWYkp6QCJKOkPiSjptokp6f6JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen/iSnp/4kp6f+JKen+iSjptoko6Q+JKekAiSnpWYkp6f+JKen/iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelZiSnp/4kp6f+JKelZiSnpAIcm6wKJKOkqiSnpVIkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VmJKelZiSnpWYkp6VSJKOkqhybrAokp6QCJKelZiSnp/4kp6f+JKelZiSnpAAAAAAAAAAAAiSnpAIkp6VmJKen/iSnp/4kp6VmJKekAhybrAIko6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIkp6QCJKekAiSnpAIko6QCHJusAiSnpAIkp6VmJKen/iSnp/4kp6VmJKekAAAAAAAAAAACJKekAiSnpWYkp6f+JKen/iSnpWYkp6QCBIfEAiCfqCYkp6RaJKekYiSnpGIkp6RiJKekYiSnpGIkp6RiJKekYiSnpGIkp6RiJKekYiSnpGIkp6RiJKekWiCfqCYEh8QCJKekAiSnpWYkp6f+JKen/iSnpWYkp6QAAAAAAAAAAAIkp6QCJKelZiSnp/4kp6f+JKelZiSnpAIgn6gqJKOmOiSnp4Ykp6eiJKenniSnp54kp6eeJKenniSnp54kp6eeJKenniSnp54kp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"
        case "black":
            iconBase64 := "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"
        case "grey":
            iconBase64 := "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dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHNzcwB1dXUAdXV1WXV1df91dXX/dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVZdXV1/3V1df91dXVZdXV1AHNzcwJ1dXUqdXV1VHV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVR1dXUqc3NzAnV1dQB1dXVZdXV1/3V1df91dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVl1dXX/dXV1/3V1dVl1dXUAdXV1D3V1dbZ1dXX+dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/nV1dbZ1dXUPdXV1AHV1dVl1dXX/dXV1/3V1dVl1dXUAAAAAAAAAAAB1dXUAdXV1WXV1df91dXX/dXV1WXV1dQB1dXUPdXV1tnV1df51dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX+dXV1tnV1dQ91dXUAdXV1WXV1df91dXX/dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVZdXV1/3V1df91dXVZdXV1AHNzcwJ1dXUqdXV1VHV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVR1dXUqc3NzAnV1dQB1dXVZdXV1/3V1df91dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVl1dXX/dXV1/3V1dVl1dXUAc3NzAHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQBzc3MAdXV1AHV1dVl1dXX/dXV1/3V1dVl1dXUAAAAAAAAAAAB1dXUAdXV1WXV1df91dXX/dXV1WXV1dQBtbW0AdHR0CXV1dRZ1dXUYdXV1GHV1dRh1dXUYdXV1GHV1dRh1dXUYdXV1GHV1dRh1dXUYdXV1GHV1dRh1dXUWdHR0CW1tbQB1dXUAdXV1WXV1df91dXX/dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVZdXV1/3V1df91dXVZdXV1AHR0dAp1dXWOdXV14XV1deh1dXXndXV153V1ded1dXXndXV153V1ded1dXXndXV153V1ded1dXXndXV16HV1deF1dXWOdHR0CnV1dQB1dXVZdXV1/3V1df91dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVl1dXX/dXV1/3V1dVl1dXUAdXV1EnV1dc11dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1dc11dXUSdXV1AHV1dVl1dXX/dXV1/3V1dVl1dXUAAAAAAAAAAAB1dXUAdXV1WXV1df91dXX/dXV1WXV1dQB0dHQFdXV1WHV1daB1dXWndXV1pnV1daZ1dXWmdXV1pnV1daZ1dXWmdXV1pnV1daZ1dXWmdXV1pnV1dad1dXWgdXV1WHR0dAV1dXUAdXV1WXV1df91dXX/dXV1WXV1dQAAAAAAAAAAAHV1dQB1dXVZdXV1/3V1df91dXVZdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXVZdXV1/3V1df91dXVZdXV1AAAAAAAAAAAAdXV1AHV1dVl1dXX/dXV1/3V1dVh1dXUAdHR0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB0dHQAdXV1AHV1dVh1dXX/dXV1/3V1dVl1dXUAAAAAAAAAAAB1dXUAdXV1VHV1df11dXX/dXV1bnh4eAB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB4eHgAdXV1bnV1df91dXX6dXV1UXV1dQAAAAAAAAAAAHR0dAB0dHQ2dXV14HV1df91dXXNdXV1bXV1dVh1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WHV1dW11dXXNdXV1/3V1dd50dHQ1dHR0AAAAAAAAAAAAdXV1AHV1dQp1dXWUdXV1/nV1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX9dXV1kXV1dQl1dXUAAAAAAAAAAAB1dXUAdHR0AHNzcxp0dHSRdXV13XV1dfp1dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX/dXV1/3V1df91dXX6dXV13XV1dZBzc3MadXV1AHV1dQAAAAAAAAAAAAAAAAB1dXUAdHR0AHJycgl0dHQzdXV1UXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVl1dXVZdXV1WXV1dVF0dHQzdHR0CXR0dAB1dXUAAAAAAAAAAAAAAAAAAAAAAAAAAABzc3MAc3NzAHR0dAB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHV1dQB1dXUAdXV1AHR0dAB0dHQAdHR0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/////+AAAAfAAAADgAAAAYAAAAGAAAABgAAAAYD//wGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgAAAAYAAAAGAAAABgP//AYAAAAGAAAABgAAAAYAAAAHAAAAD4AAAB/////8="
        case "white":
            iconBase64 := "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4ADg4OAA4ODgAODg4ADg4OAA4ODgAOPj4wDg4OAA4ODgWeDg4P/g4OD/4ODgWeDg4AAAAAAAAAAAAODg4ADg4OBZ4ODg/+Dg4P/g4OBZ4ODgAOPj4wLg4OAq4ODgVODg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4FTg4OAq4+PjAuDg4ADg4OBZ4ODg/+Dg4P/g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fng4OD/4ODg/+Dg4Fng4OAA39/fD9/f37bg4OD+4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/t/f37bf398P4ODgAODg4Fng4OD/4ODg/+Dg4Fng4OAAAAAAAAAAAADg4OAA4ODgWeDg4P/g4OD/4ODgWeDg4ADf398P39/ftuDg4P7g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD/4ODg/+Dg4P/g4OD+39/ftt/f3w/g4OAA4ODgWeDg4P/g4OD/4ODgWeDg4AAAAAAAAAAAAODg4ADg4OBZ4ODg/+Dg4P/g4OBZ4ODgAOPj4wLg4OAq4ODgVODg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4Fng4OBZ4ODgWeDg4FTg4OAq4+PjAuDg4ADg4OBZ4ODg/+Dg4P/g4OBZ4ODgAAAAAAAAAAAA4ODgAODg4Fng4OD/4ODg/+Dg4Fng4OAA4+PjAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADg4OAA4ODgAODg4ADj4+MA4ODgAODg4Fng4OD/4ODg/+Dg4Fng4OAAAAAAAAAAAADg4OAA4ODgWeDg4P/g4OD/4ODgWeDg4ADx8fEA4ODgCeDg4Bbg4OAY4ODgGODg4Bjg4OAY4ODgGODg4Bjg4OAY4ODgGODg4Bjg4OAY4ODgGODg4Bjg4OAW4ODgCfHx8QDg4OAA4ODgWeDg4P/g4OD/4ODgWeDg4AAAAAAAAAAAAODg4ADg4OBZ4ODg/+Dg4P/g4OBZ4ODgAODg4Arg4OCO4ODg4eDg4Ojg4ODn4ODg5+Dg4Ofg4ODn4ODg5+Dg4Ofg4ODn4ODg5+Dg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"
        default:
            throw Error("Unsupported icon colour: " iconColour)
    }
    return iconBase64
}

AddSystemMenuItem(menu, itemType) {
    global configMenuItemLabel

    switch itemType {
        case "settings":
            menu.Add(configMenuItemLabel, OpenConfigDialog)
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
        SetPreferredAppMode(preferredMode)
        FlushMenuThemes()
    } catch as err {
        ShowBannerMessage("Menu theme unavailable.", err.Message)
    }
}

SetPreferredAppMode(option) {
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
            throw Error("SetPreferredAppMode is unavailable.")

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
        OpenConfigDialog()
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

MenuLabel(name, key) {
    label := StrReplace(name, "&", "&&")
    if (key != "")
        label .= "`t&" StrUpper(key)
    return label
}

BuildMenu() {
    global scriptConfig
    global popupMenu
    global menuItems

    popupMenu.Delete()
    hasMenuItem := false
    pendingSeparator := false
    usedKeys := Map()

    for item in menuItems {
        if (item["type"] = "separator") {
            if hasMenuItem
                pendingSeparator := true
            continue
        }

        if IsSystemMenuItem(item["type"]) {
            if !MenuRouteIncludes(GetSystemItemRoute(item["type"], scriptConfig), scriptName)
                continue
            if pendingSeparator && hasMenuItem {
                popupMenu.Add()
                pendingSeparator := false
            }
            AddSystemMenuItem(popupMenu, item["type"])
            hasMenuItem := true
            continue
        }

        if pendingSeparator && hasMenuItem {
            popupMenu.Add()
            pendingSeparator := false
        }
        target := item["type"] = "url" ? item["target"] : ExpandEnvVars(item["target"])
        itemKey := item["key"]
        if (itemKey != "") {
            normalisedKey := StrLower(itemKey)
            if usedKeys.Has(normalisedKey)
                itemKey := ""
            else
                usedKeys[normalisedKey] := true
        }
        popupMenu.Add(MenuLabel(item["name"], itemKey), LaunchTarget.Bind(item["type"], target, item["name"]))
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

GetHotkeyKeyOptions() {
    return [
        "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
        "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
        "0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
        "-", "=", "[", "]", ";", "'", "#", ",", ".", "/", "\", "``"
    ]
}

GetKeyboardHotkeyName(modifier, key) {
    ; Scan codes allow punctuation keys without confusing them with hotkey modifier symbols.
    scanCode := GetKeySC(key)
    if !scanCode
        return ""

    character := RegExMatch(key, "i)^[a-z]$") ? StrLower(key) : key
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

NormaliseHotkeyKey(value) {
    if (Type(value) != "String")
        return ""
    for key in GetHotkeyKeyOptions() {
        if (StrLower(key) = StrLower(value))
            return RegExMatch(key, "^[A-Z]$") ? StrUpper(value) : key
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
        scriptConfig["hotkeyKey"]
    )

    Hotkey(mouseTriggerHotkey, HandleMouseButton, "On")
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

    mouseButton := MouseButtonKeyName(scriptConfig["mouseButton"])
    clickButton := MouseButtonLabel(scriptConfig["mouseButton"])
    MouseGetPos(&pressedX, &pressedY)
    startedAt := A_TickCount

    loop {
        MouseGetPos(&currentX, &currentY)
        if (currentX != pressedX || currentY != pressedY) {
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

        if ((A_TickCount - startedAt) >= scriptConfig["clickDuration"]) {
            if popupMenuEnabled
                ShowMenuAtMouse()
            return
        }

        Sleep(10)
    }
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

global scriptName           := "GlobalMenu"
global configFile           := A_ScriptDir "\" scriptName ".json"
global menuItems            := []
global configMenuItemLabel  := "Settings..."
global configDialogOpen     := false
global activeConfigDialog   := 0
global popupMenuEnabled     := true
global popupMenu            := 0
global configNeedsSave      := false
global mouseTriggerHotkey   := ""
global keyboardTriggerHotkey := ""
global darkDropdownListWindows := Map()
global themedGuiWindowHandles := Map()
global darkListBrush        := 0
global scriptConfig         := Map(
    "ShowBannerMessageEnabled", true,
    "ShowBannerMessageTrayTip", false,
    "ShowBannerMessageTime", 3000,
    "clickDuration", 500,
    "mouseButton", "middle",
    "hotkeyModifier", "ctrl",
    "hotkeyKey", "E",
    "showTrayIcon", true,
    "showSettingsIn", "both",
    "showReloadIn", "traymenu",
    "showExitIn", "traymenu",
    "iconColour", "Orange",
    "uiTheme", "light"
)

; ================================================================================================================================================================
; INITIALISATION.
; ================================================================================================================================================================

CoordMode("Mouse", "Screen")
CoordMode("Menu", "Screen")

Init()

