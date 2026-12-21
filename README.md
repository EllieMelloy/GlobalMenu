# GlobalMenu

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

## Purpose and features

A global context menu for quick access to configurable URLs, programs, and file system paths.

Items can be launched with the mouse, arrow keys and Enter, or their optional underlined shortcut key.

The menu and script dialogs support Light, Dark, and Follow system themes.

Timed message banners can display launch errors or other messages, with an option to choose between
internal AutoHotkey banners or Windows toast notifications.

## Usage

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

## Configuration

### Settings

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

### Item configuration

Launch items and settings are stored in a JSON file beside the script. Items appear in ascending index order.

Each launch item has a type, display name, optional single-letter or digit shortcut key, and destination.

Windows environment variables in file system and program destinations are expanded when the menu is built.

Saving an item with a duplicate shortcut key is allowed but shows a warning. Duplicate keys remain in the
configuration, but only the first item in the list will be assigned the shortcut in the menu.

#### Supported launch item types

- URL:                      Opens a web address in the default browser.
- Program (.exe or .lnk):   Launches an .exe program or .lnk Windows shortcut.
- Directory (explorer):     Opens a file system path in File Explorer by calling explorer.exe. A new window is
                            always opened, but may take longer than the Directory (shell) method.
- Directory (shell):        Opens a file system path through the Windows shell. This is faster than calling
                            explorer.exe, but if an existing Explorer window is already open at that location
                            then Windows will generally activate the existing window instead of opening a new one.
- Separator:                Adds a visual separator between menu groups; it has no name, key, or destination.

## Known Issues

Toast notifications on Windows 10 may remain visible after they are displayed. This behaviour is unpredictable and
is an issue specific to Windows 10, not AutoHotkey.

Recommended action if running on Windows 10 is to use the built-in AutoHotkey notifications provided by the script
instead of toast notifications.

## Screenshots

Popup Menu.

<img width="648" height="708" alt="Light Mode Menu" src="https://github.com/user-attachments/assets/446f5d2b-1fdf-40ce-aee2-7e6ad8388e92" />
<img width="618" height="716" alt="Dark Mode Menu" src="https://github.com/user-attachments/assets/46b7da93-33c3-4760-b7f1-7ac09fad4e5f" />

Tray menu and Settings dialogs.

<img width="1277" height="1147" alt="Light Mode Dialogs" src="https://github.com/user-attachments/assets/76498219-e4e2-440b-bb95-8caa8ddb452b" />
<img width="1262" height="1145" alt="Dark Mode Dialogs" src="https://github.com/user-attachments/assets/a9c45b2c-8b5e-4eb6-8133-e9bdbbd3ca89" />

