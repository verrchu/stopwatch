import SwiftUI

struct TaskMenuView: View {
    @ObservedObject var session: TimerSession
    let dismiss: () -> Void

    @MainActor
    final class Draft: ObservableObject {
        enum Target { case first, additional }
        @Published var target: Target?
        @Published var name = "" {
            didSet { if invalid { invalid = false } }
        }
        @Published private(set) var invalid = false

        func cancel() {
            target = nil
            name = ""
        }

        func create(in session: TimerSession) -> Bool {
            // Another surface can start the first task before the menu redraws.
            guard target == (session.tasks.isEmpty ? .first : .additional) else {
                cancel()
                return false
            }
            guard session.addIdleTask(name) else {
                invalid = true
                return false
            }
            cancel()
            return true
        }
    }

    @StateObject private var draft = Draft()
    @FocusState private var editing: Bool
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    nonisolated static func backingOpacity(
        contrast: ColorSchemeContrast, reduceTransparency: Bool
    ) -> Double {
        if reduceTransparency { return 1 }
        return contrast == .increased ? 0.85 : 0.06
    }

    var body: some View {
        let empty = session.tasks.isEmpty
        VStack(spacing: 0) {
            HStack {
                Text("Tasks")
                Spacer()
                if !empty { Text("Time spent") }
            }
            .font(.system(size: 14, weight: .semibold))
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            if !empty {
                tasks
                divider
            }
            if draft.target != nil {
                editor.frame(minHeight: empty ? 54 : nil)
            } else if empty {
                createTask
            } else {
                command("New Task…", symbol: "plus") { draft.target = .additional }
            }
            divider
            command("Quit", symbol: "power", shortcut: "⌘Q") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
        .padding(9)
        .frame(width: 356)
        .fixedSize(horizontal: false, vertical: true)
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background {
            // Let the popover clip the glass to its corners and arrow.
            Color.black
                .opacity(Self.backingOpacity(contrast: contrast,
                                             reduceTransparency: reduceTransparency))
                .glassEffect(.regular, in: Rectangle())
                .ignoresSafeArea()
        }
        .environment(\.colorScheme, .dark)
        .environment(\.appearsActive, true)
        .onChange(of: empty) { draft.cancel() }
        .onExitCommand {
            if draft.target != nil { draft.cancel() } else { dismiss() }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(.white.opacity(0.14))
            .frame(height: 1)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
    }

    private var createTask: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return Button { draft.target = .first } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus").font(.system(size: 15, weight: .semibold))
                Text("Create Task").font(.system(size: 17, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(.white.opacity(0.045), in: shape)
            .overlay { shape.strokeBorder(.white.opacity(0.38)).allowsHitTesting(false) }
            .contentShape(shape)
            .modifier(MenuHighlight())
        }
        .padding(.horizontal, 4)
        .frame(height: 54)
        .accessibilityLabel("Create Task")
    }

    private var tasks: some View {
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(session.tasks, id: \.self) { name in row(name) }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(height: CGFloat(min(session.tasks.count, 5)) * 52 - 2)
            .onAppear {
                if let selected = session.selectedTask {
                    reader.scrollTo(selected, anchor: .center)
                }
            }
            .onChange(of: session.tasks.last) { _, added in
                if let added { reader.scrollTo(added, anchor: .bottom) }
            }
        }
    }

    private func row(_ name: String) -> some View {
        let selected = name == session.selectedTask
        let running = selected && session.timer.isRunning
        let total = session.total(for: name).timerDisplay
        let mint = TimerStatus.mint
        let shape = RoundedRectangle(cornerRadius: 12)
        return HStack(spacing: 4) {
            Button { select(name, pause: running) } label: {
                Image(systemName: running ? "pause.fill" : "play.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(running ? mint : .white)
                    .frame(width: 33, height: 33)
                    .modifier(ButtonSurface())
            }
            .accessibilityLabel(running ? "Pause \(name)" : "Play \(name)")
            .help(running ? "Pause task" : "Start task")
            HStack(spacing: 10) {
                Text(verbatim: name)
                    .font(.system(size: 17, weight: selected ? .semibold : .regular))
                    .lineLimit(2)
                    .truncationMode(.middle)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 2)
                Text(verbatim: total)
                    .font(.system(size: 17, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(running ? mint : .white)
                    .fixedSize()
            }
            .padding(.leading, 4)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .help(name)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(name)
            .accessibilityValue("Task total \(total)")
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 3)
        .padding(.trailing, 2)
        // Keep the mint total legible without darkening the rest of the menu.
        .background(Color(red: 0.02, green: 0.19, blue: 0.15)
            .opacity(running ? 0.23 : 0), in: shape)
        .overlay {
            shape.strokeBorder((running ? mint : .white).opacity(selected ? 0.27 : 0))
                .allowsHitTesting(false)
        }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                TextField("Task name", text: $draft.name)
                    .font(.system(size: 16))
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .writingToolsBehavior(.disabled)
                    .focused($editing)
                    .task {
                        // Wait for the text field to join the popover's key window.
                        await Task.yield()
                        if !Task.isCancelled { editing = true }
                    }
                    .onSubmit { create() }
                Button("Create") { create() }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)
                    .help("Add this task without starting it")
                Button(action: draft.cancel) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .frame(width: 24, height: 24)
                }
                .keyboardShortcut(.cancelAction)
                .accessibilityLabel("Cancel new task")
                .help("Cancel")
            }
            if draft.invalid {
                Text("Enter a new, nonblank name on one line.")
                    .foregroundStyle(Color(red: 1, green: 0.81, blue: 0.55))
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
    }

    private func command(
        _ label: String, symbol: String, shortcut: String = "", action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 11) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .medium))
                    .frame(width: 19)
                Text(label).font(.system(size: 16))
                Spacer()
                Text(shortcut)
                    .font(.system(size: 14))
            }
            .frame(height: 37)
            .padding(.horizontal, 12)
            .contentShape(Rectangle())
            .modifier(MenuHighlight())
        }
        .accessibilityLabel(label)
    }

    func select(_ name: String, pause: Bool = false) {
        if pause {
            if session.selectedTask == name { session.perform(.pauseImmediately) }
        } else {
            session.selectTask(name)
        }
    }

    private func create() {
        if !draft.create(in: session), draft.invalid { editing = true }
    }
}

private struct MenuHighlight: ViewModifier {
    @StateObject private var hover = HoverState()

    func body(content: Content) -> some View {
        content
            .background(.white.opacity(hover.active ? 0.1 : 0),
                        in: RoundedRectangle(cornerRadius: 10))
            .onHover { hover.active = $0 }
    }
}
