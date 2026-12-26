import Combine
import SwiftUI

private final class TimerHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

enum DisplayID: Hashable {
    case direct(CGDirectDisplayID)
    case other(ObjectIdentifier)

    @MainActor
    static func visibleFrames() -> [DisplayID: NSRect] {
        var frames: [DisplayID: NSRect] = [:]
        for screen in NSScreen.screens {
            let id = screen.cgDirectDisplayID.map(Self.direct) ?? .other(ObjectIdentifier(screen))
            frames[id] = screen.visibleFrame
        }
        return frames
    }
}

struct TimerPlacement {
    var visibleFrame: NSRect
    // Keep an inset in screen points so moving a display does not move its timer within it.
    private var inset = NSPoint(x: 16, y: 16)

    init(visibleFrame: NSRect) {
        self.visibleFrame = visibleFrame
    }

    func origin(for size: NSSize) -> NSPoint {
        let proposed = NSPoint(
            x: visibleFrame.maxX - size.width - inset.x,
            y: visibleFrame.maxY - size.height - inset.y
        )
        return clamped(proposed, for: size)
    }

    @discardableResult
    mutating func move(to frame: NSRect) -> NSPoint {
        // Remember the visible position after a drag, even if the pointer went past the Dock.
        let origin = clamped(frame.origin, for: frame.size)
        inset.x = visibleFrame.maxX - (origin.x + frame.width)
        inset.y = visibleFrame.maxY - (origin.y + frame.height)
        return origin
    }

    private func clamped(_ origin: NSPoint, for size: NSSize) -> NSPoint {
        NSPoint(
            x: max(visibleFrame.minX, min(origin.x, visibleFrame.maxX - size.width)),
            y: max(visibleFrame.minY, min(origin.y, visibleFrame.maxY - size.height))
        )
    }
}

/// Only the text field needs keyboard focus. Making the glass window key changes its tint.
private final class TaskNamePanel: NSPanel {
    override var canBecomeKey: Bool { true }

    init(editor: FirstTaskEditor, parent: NSPanel) {
        let field = TimerShape.nameFieldFrame(in: parent.frame.size)
        let view = TimerHostingView(rootView: FirstTaskName(editor: editor))
        view.sizingOptions = []
        super.init(contentRect: parent.convertToScreen(field),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        appearance = parent.appearance
        contentView = view
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        isExcludedFromWindowsMenu = true
        isMovable = false
        hidesOnDeactivate = false
        level = parent.level
        collectionBehavior = parent.collectionBehavior.union(.ignoresCycle)
    }
}

final class TimerPanel: NSPanel, NSWindowDelegate {
    private let display: DisplayID
    private var placement: TimerPlacement
    private let session: TimerSession
    private let editor: FirstTaskEditor
    private var press = TimerPress()
    private var breakChanges: AnyCancellable?
    private var namePanel: TaskNamePanel?

    override var canBecomeKey: Bool { false }

    init(session: TimerSession, clock: WallClock, display: DisplayID, visibleFrame: NSRect) {
        self.display = display
        self.session = session
        placement = TimerPlacement(visibleFrame: visibleFrame)
        let timer = TimerView(session: session, clock: clock)
        editor = timer.editor
        let view = TimerHostingView(rootView: timer)
        view.sizingOptions = []
        let size = TimerView.size
        super.init(contentRect: NSRect(origin: placement.origin(for: size), size: size),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        appearance = NSAppearance(named: .darkAqua)
        contentView = view
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        isMovable = true
        level = .floating
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications]
        delegate = self
        editor.editingChanged = { [weak self] in self?.updateKeyboardFocus() }
        breakChanges = session.breakChanges.sink { [weak self] onBreak in
            self?.position(onBreak: onBreak)
        }
    }

    func windowWillClose(_ notification: Notification) {
        editor.perform(.cancel)
        editor.editingChanged = nil
        breakChanges = nil
    }

    private func updateKeyboardFocus() {
        press = TimerPress()
        if editor.isEditing {
            let field = TaskNamePanel(editor: editor, parent: self)
            namePanel = field
            addChildWindow(field, ordered: .above)
            field.makeKey()
        } else if let field = namePanel {
            namePanel = nil
            field.makeFirstResponder(nil)
            removeChildWindow(field)
            field.close()
        }
    }

    override func sendEvent(_ event: NSEvent) {
        switch press.handle(event, in: frame, for: session.timer, editing: editor.isEditing) {
        case .forward: super.sendEvent(event)
        case .consume: break
        case .drag(let proposed):
            press.applyDrag(proposed, to: &placement)
            position()
        case .perform(let action): session.perform(action)
        case .edit(let action): editor.perform(action)
        }
    }

    func windowDidMove(_ notification: Notification) {
        // Keep the intended inset when a break temporarily lifts the panel above a screen edge.
        guard frame.origin != placement.origin(for: frame.size) else { return }
        // AppKit can reposition a window before the application receives a display change.
        guard DisplayID.visibleFrames()[display] == placement.visibleFrame else { return }
        placement.move(to: frame)
        position()
    }

    func updateVisibleFrame(_ visibleFrame: NSRect) {
        placement.visibleFrame = visibleFrame
        position()
    }

    private func position(onBreak: Bool? = nil) {
        let size = TimerShape.size(onBreak: onBreak ?? (session.breakDuration != nil))
        let target = NSRect(origin: placement.origin(for: size), size: size)
        if target != frame {
            if frame.size != size { press = TimerPress() }
            setFrame(target, display: false)
        }
    }
}
