import Combine
import SwiftUI

/// Each display owns its draft. The first selection from any display or the menu ends them all.
@MainActor
final class FirstTaskEditor: ObservableObject {
    enum Action { case create, start, cancel }

    @Published private(set) var isEditing = false
    @Published var name = ""
    var editingChanged: (() -> Void)?
    private let session: TimerSession
    private var selection: AnyCancellable?

    init(session: TimerSession) {
        self.session = session
        selection = session.firstSelection.sink { [weak self] _ in self?.perform(.cancel) }
    }

    var canStart: Bool {
        isEditing && session.selectedTask == nil && session.validatedTaskName(name) != nil
    }

    func perform(_ action: Action) {
        switch action {
        case .create:
            guard !isEditing, session.selectedTask == nil else { return }
            isEditing = true
        case .start:
            guard isEditing, session.selectedTask == nil else { return }
            session.addTask(name)
            return
        case .cancel:
            guard isEditing else { return }
            isEditing = false
            name = ""
        }
        editingChanged?()
    }
}

struct FirstTaskView: View {
    @ObservedObject var editor: FirstTaskEditor
    // Saving a matching name in the menu can invalidate a draft without selecting a task.
    @ObservedObject var session: TimerSession

    var body: some View {
        if editor.isEditing {
            let canStart = editor.canStart
            HStack(spacing: TimerShape.editorSpacing) {
                // Reserve the space occupied by the attached task name field.
                Color.clear
                    .frame(width: TimerShape.nameField.width, height: TimerShape.nameField.height)
                    .accessibilityHidden(true)
                Button { editor.perform(.start) } label: {
                    editorSymbol("play.fill", color: TimerStatus.mint)
                }
                .disabled(!canStart)
                .opacity(canStart ? 1 : 0.45)
                .accessibilityLabel("Start task")
                .help(canStart || session.tasks.isEmpty
                      ? "Start task"
                      : "Enter a unique name or click Play in the task list")
                Button { editor.perform(.cancel) } label: {
                    editorSymbol("xmark", color: .white)
                }
                .accessibilityLabel("Cancel new task")
                .help("Cancel")
            }
            .buttonStyle(.plain)
        } else {
            Button { editor.perform(.create) } label: {
                HStack(spacing: 9) {
                    Image(systemName: "plus").font(.system(size: 16, weight: .semibold))
                    Text("Create Task").font(.system(size: 18, weight: .medium))
                }
                .frame(width: TimerShape.createButton.width, height: TimerShape.createButton.height)
                .overlay { Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1) }
                .modifier(ButtonSurface())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Create task")
            .help("Create task")
        }
    }

    private func editorSymbol(_ symbol: String, color: Color) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: TimerShape.editorHeight, height: TimerShape.editorHeight)
            .background(color.opacity(color == .white ? 0 : 0.1), in: Circle())
            .overlay { Circle().strokeBorder(color.opacity(0.32), lineWidth: 1) }
            .modifier(ButtonSurface())
    }
}

struct FirstTaskName: View {
    @ObservedObject var editor: FirstTaskEditor
    @FocusState private var focused: Bool

    var body: some View {
        TextField("Task name", text: $editor.name)
            .font(.system(size: 18, weight: .medium))
            .textFieldStyle(.plain)
            .autocorrectionDisabled()
            .writingToolsBehavior(.disabled)
            .focused($focused)
            .task {
                // Let the field join its panel before requesting keyboard focus.
                await Task.yield()
                if editor.isEditing { focused = true }
            }
            .onSubmit {
                editor.perform(.start)
                if editor.isEditing { focused = true }
            }
            .onExitCommand { editor.perform(.cancel) }
            .padding(.horizontal, 13)
            .frame(width: TimerShape.nameField.width, height: TimerShape.nameField.height)
            .background(.black.opacity(0.18), in: Capsule())
            .overlay {
                Capsule().strokeBorder(focused ? TimerStatus.mint : .white.opacity(0.48),
                                       lineWidth: focused ? 1.5 : 1)
                    .allowsHitTesting(false)
            }
            .accessibilityLabel("Task name")
            .foregroundStyle(.white)
            .environment(\.layoutDirection, .leftToRight)
            .environment(\.appearsActive, true)
    }
}
