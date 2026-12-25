//
//  OutputSavePanel.swift
//  EasyToConvert
//

import AppKit
import UniformTypeIdentifiers

enum OutputSavePanel {
    static func chooseDestinations(for sources: [URL], format: ImageFormat) -> [URL]? {
        guard let first = sources.first else { return nil }
        if sources.count == 1 {
            return chooseSingle(source: first, format: format)
        }
        return MultiOutputSavePanel.choose(sources: sources, format: format)
    }

    private static func chooseSingle(source: URL, format: ImageFormat) -> [URL]? {
        let panel = NSSavePanel()
        panel.message = L10n.text("conversion.saveLocation")
        panel.canCreateDirectories = true
        panel.allowedContentTypes = [format.utType]
        panel.directoryURL = source.deletingLastPathComponent()
        panel.nameFieldStringValue = source.deletingPathExtension().lastPathComponent
        guard panel.runModal() == .OK, let url = panel.url else {
            return nil
        }
        return [url]
    }
}

@MainActor
private final class MultiOutputSavePanel: NSObject, NSWindowDelegate, NSTextFieldDelegate {
    private let sources: [URL]
    private let format: ImageFormat
    private var folder: URL
    private var fields: [NSTextField] = []
    private var firstNameLabel: NSTextField?
    private let folderPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let window: NSPanel
    private var accepted = false

    private init(sources: [URL], format: ImageFormat) {
        self.sources = sources
        self.format = format
        self.folder = sources[0].deletingLastPathComponent()
        self.window = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 220),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        super.init()
        window.title = ""
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentView = makeContent()
        rebuildFolderPopup()
        fitWindowToContent()
    }

    static func choose(sources: [URL], format: ImageFormat) -> [URL]? {
        let controller = MultiOutputSavePanel(sources: sources, format: format)
        return controller.run()
    }

    private func run() -> [URL]? {
        let response: NSApplication.ModalResponse
        if let parent = NSApp.keyWindow ?? NSApp.mainWindow, parent !== window {
            parent.beginSheet(window)
            response = NSApplication.shared.runModal(for: window)
            parent.endSheet(window)
        } else {
            window.center()
            response = NSApplication.shared.runModal(for: window)
        }
        window.orderOut(nil)
        guard accepted, response == .OK else { return nil }
        return destinations()
    }

    func windowWillClose(_ notification: Notification) {
        accepted = false
        NSApplication.shared.stopModal(withCode: .cancel)
    }

    private func makeContent() -> NSView {
        let root = NSView()
        root.translatesAutoresizingMaskIntoConstraints = false

        let title = NSTextField(labelWithString: L10n.text("conversion.saveLocation"))
        title.font = .systemFont(ofSize: 15, weight: .semibold)
        title.translatesAutoresizingMaskIntoConstraints = false

        let grid = NSGridView(numberOfColumns: 2, rows: 0)
        grid.rowSpacing = 10
        grid.columnSpacing = 12
        grid.translatesAutoresizingMaskIntoConstraints = false
        grid.column(at: 0).xPlacement = .trailing
        grid.column(at: 1).xPlacement = .fill

        let defaults = defaultNames()
        for (index, source) in sources.enumerated() {
            let sourceLabel = NSTextField(labelWithString: source.lastPathComponent)
            if firstNameLabel == nil {
                firstNameLabel = sourceLabel
            }
            sourceLabel.alignment = .right
            sourceLabel.textColor = .secondaryLabelColor
            sourceLabel.lineBreakMode = .byTruncatingMiddle
            sourceLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            sourceLabel.widthAnchor.constraint(equalToConstant: 132).isActive = true

            let field = NSTextField(string: defaults[index])
            field.delegate = self
            field.isBezeled = true
            field.bezelStyle = .roundedBezel
            field.drawsBackground = true
            field.backgroundColor = .textBackgroundColor
            field.wantsLayer = true
            field.layer?.cornerRadius = 6
            field.layer?.borderWidth = 1
            field.layer?.borderColor = NSColor.separatorColor.cgColor
            field.translatesAutoresizingMaskIntoConstraints = false
            field.widthAnchor.constraint(greaterThanOrEqualToConstant: 260).isActive = true
            fields.append(field)

            grid.addRow(with: [sourceLabel, field])
        }

        let whereLabel = NSTextField(labelWithString: L10n.text("conversion.where"))
        whereLabel.alignment = .right
        whereLabel.textColor = .secondaryLabelColor
        whereLabel.translatesAutoresizingMaskIntoConstraints = false

        folderPopup.translatesAutoresizingMaskIntoConstraints = false
        folderPopup.target = self
        folderPopup.action = #selector(folderChanged(_:))

        let cancel = NSButton(title: L10n.text("conversion.cancel"), target: self, action: #selector(cancel))
        cancel.bezelStyle = .rounded
        cancel.keyEquivalent = "\u{1b}"
        cancel.translatesAutoresizingMaskIntoConstraints = false

        let save = NSButton(title: L10n.text("conversion.save"), target: self, action: #selector(save))
        save.bezelStyle = .rounded
        save.keyEquivalent = "\r"
        save.bezelColor = .controlAccentColor
        save.translatesAutoresizingMaskIntoConstraints = false

        root.addSubview(title)
        root.addSubview(grid)
        root.addSubview(whereLabel)
        root.addSubview(folderPopup)
        root.addSubview(cancel)
        root.addSubview(save)

        NSLayoutConstraint.activate([
            root.widthAnchor.constraint(equalToConstant: 480),

            title.topAnchor.constraint(equalTo: root.topAnchor, constant: 22),
            title.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 24),
            title.trailingAnchor.constraint(lessThanOrEqualTo: root.trailingAnchor, constant: -24),

            grid.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 18),
            grid.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 24),
            grid.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),

            whereLabel.topAnchor.constraint(equalTo: grid.bottomAnchor, constant: 16),
            whereLabel.trailingAnchor.constraint(equalTo: (firstNameLabel ?? whereLabel).trailingAnchor),
            whereLabel.leadingAnchor.constraint(greaterThanOrEqualTo: root.leadingAnchor, constant: 24),

            folderPopup.leadingAnchor.constraint(equalTo: whereLabel.trailingAnchor, constant: 12),
            folderPopup.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),
            folderPopup.centerYAnchor.constraint(equalTo: whereLabel.centerYAnchor),

            save.topAnchor.constraint(equalTo: folderPopup.bottomAnchor, constant: 20),
            save.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -24),
            save.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -18),
            save.widthAnchor.constraint(greaterThanOrEqualToConstant: 72),

            cancel.trailingAnchor.constraint(equalTo: save.leadingAnchor, constant: -10),
            cancel.centerYAnchor.constraint(equalTo: save.centerYAnchor),
            cancel.widthAnchor.constraint(greaterThanOrEqualToConstant: 72)
        ])
        return root
    }

    private func fitWindowToContent() {
        guard let root = window.contentView else { return }
        root.layoutSubtreeIfNeeded()
        let size = root.fittingSize
        window.setContentSize(NSSize(width: 480, height: max(size.height, 180)))
    }

    private func standardFolders() -> [URL] {
        let manager = FileManager.default
        return [
            manager.urls(for: .desktopDirectory, in: .userDomainMask).first,
            manager.urls(for: .documentDirectory, in: .userDomainMask).first,
            manager.urls(for: .downloadsDirectory, in: .userDomainMask).first,
            manager.urls(for: .picturesDirectory, in: .userDomainMask).first
        ].compactMap { $0 }
    }

    private func rebuildFolderPopup() {
        folderPopup.removeAllItems()
        var urls = standardFolders()
        if !urls.contains(where: { sameFolder($0, folder) }) {
            urls.insert(folder, at: 0)
        }
        for url in urls {
            let item = NSMenuItem()
            item.title = FileManager.default.displayName(atPath: url.path)
            let icon = NSWorkspace.shared.icon(forFile: url.path)
            icon.size = NSSize(width: 16, height: 16)
            item.image = icon
            item.representedObject = url
            folderPopup.menu?.addItem(item)
        }
        folderPopup.menu?.addItem(.separator())
        let other = NSMenuItem(
            title: L10n.text("conversion.otherFolder"),
            action: nil,
            keyEquivalent: ""
        )
        folderPopup.menu?.addItem(other)
        selectCurrentFolder()
    }

    private func selectCurrentFolder() {
        if let index = folderPopup.itemArray.firstIndex(where: {
            guard let url = $0.representedObject as? URL else { return false }
            return sameFolder(url, folder)
        }) {
            folderPopup.selectItem(at: index)
        }
    }

    private func sameFolder(_ lhs: URL, _ rhs: URL) -> Bool {
        lhs.standardizedFileURL.path == rhs.standardizedFileURL.path
    }

    @objc private func folderChanged(_ sender: NSPopUpButton) {
        if let url = sender.selectedItem?.representedObject as? URL {
            folder = url
            return
        }
        chooseOtherFolder()
    }

    private func chooseOtherFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.directoryURL = folder
        if panel.runModal() == .OK, let url = panel.url {
            folder = url
        }
        rebuildFolderPopup()
    }

    private func defaultNames() -> [String] {
        var used = Set<String>()
        var names: [String] = []
        for source in sources {
            let base = source.deletingPathExtension().lastPathComponent
            var candidate = base
            var index = 1
            while used.contains(candidate.lowercased()) || fileExists(named: candidate) {
                candidate = "\(base) (\(index))"
                index += 1
            }
            used.insert(candidate.lowercased())
            names.append(candidate)
        }
        return names
    }

    private func fileExists(named base: String) -> Bool {
        let url = folder.appendingPathComponent(base).appendingPathExtension(format.fileExtension)
        return FileManager.default.fileExists(atPath: url.path)
    }

    @objc private func cancel() {
        accepted = false
        NSApplication.shared.stopModal(withCode: .cancel)
    }

    @objc private func save() {
        window.makeFirstResponder(nil)
        accepted = true
        NSApplication.shared.stopModal(withCode: .OK)
    }
    
    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        if commandSelector == #selector(NSResponder.insertNewline(_:)) {
            save()
            return true
        }
        return false
    }

    private func destinations() -> [URL] {
        var used = Set<String>()
        var urls: [URL] = []
        let defaults = defaultNames()
        for index in sources.indices {
            let fallback = defaults[index]
            var base = sanitizedBase(fields[index].stringValue, fallback: fallback)
            var suffix = 1
            let original = base
            while used.contains(base.lowercased()) {
                base = "\(original) (\(suffix))"
                suffix += 1
            }
            used.insert(base.lowercased())
            urls.append(folder.appendingPathComponent(base).appendingPathExtension(format.fileExtension))
        }
        return urls
    }

    private func sanitizedBase(_ raw: String, fallback: String) -> String {
        var name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        name = name.replacingOccurrences(of: "/", with: "-")
        name = name.replacingOccurrences(of: ":", with: "-")
        if name.isEmpty {
            name = fallback
        }
        let ext = ".\(format.fileExtension)"
        if name.lowercased().hasSuffix(ext) {
            name = String(name.dropLast(ext.count))
        }
        if name.isEmpty {
            return fallback
        }
        return name
    }
}
