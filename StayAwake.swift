import SwiftUI

final class Caffeine: ObservableObject {
    @Published private(set) var isActive = false

    // Screen: keeps the display on.
    @Published var keepDisplayOn = false { didSet { restart() } }
    // Power: blocks system sleep while plugged in.
    @Published var blockSystemSleep = true { didSet { restart() } }

    private var process: Process?

    init() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.stop() }
    }

    // Awake: turns sleep prevention on or off.
    func toggle() {
        if isActive { stop() } else { start() }
    }

    private func start() {
        var args = ["-i"]
        if blockSystemSleep { args.append("-s") }
        if keepDisplayOn { args.append("-d") }
        args += ["-w", String(ProcessInfo.processInfo.processIdentifier)]

        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        p.arguments = args
        p.terminationHandler = { [weak self] finished in
            DispatchQueue.main.async {
                if self?.process === finished { self?.stop() }
            }
        }
        do { try p.run() } catch {
            NSLog("Could not start caffeinate: \(error)")
            return
        }
        process = p
        isActive = true
    }

    private func stop() {
        process?.terminationHandler = nil
        process?.terminate()
        process = nil
        isActive = false
    }

    private func restart() {
        guard isActive else { return }
        stop()
        start()
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct SquareButton: View {
    let symbol: String
    let selected: Bool
    let label: String
    let help: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)

        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .frame(width: 48, height: 48)
                    .foregroundStyle(selected ? Color.white : Color.primary.opacity(0.8))
                    .background {
                        if selected {
                            shape.fill(Color.accentColor.gradient)
                        } else {
                            shape.fill(Color.primary.opacity(hovering ? 0.14 : 0.07))
                        }
                    }
                    .overlay(shape.strokeBorder(Color.primary.opacity(0.08)))
                    .shadow(color: selected ? Color.accentColor.opacity(0.35) : .clear, radius: 6, y: 2)

                Text(label)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .help(help)
        .accessibilityLabel(help)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.15), value: hovering)
        .animation(.easeOut(duration: 0.15), value: selected)
    }
}

struct Panel: View {
    @ObservedObject var caffeine: Caffeine
    @State private var overQuit = false

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                SquareButton(symbol: caffeine.isActive ? "eye.fill" : "eye",
                             selected: caffeine.isActive, label: "Awake",
                             help: "Stay awake (click again to stop)") {
                    caffeine.toggle()
                }

                separator

                SquareButton(symbol: "display", selected: caffeine.keepDisplayOn, label: "Screen",
                             help: "Keep display on") {
                    caffeine.keepDisplayOn.toggle()
                }
                SquareButton(symbol: "powerplug", selected: caffeine.blockSystemSleep, label: "Power",
                             help: "Block system sleep (only while plugged in)") {
                    caffeine.blockSystemSleep.toggle()
                }
            }

            Divider()

            // Quit: closes the app and allows sleep.
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Text("Quit")
                    .font(.system(size: 12, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.primary.opacity(overQuit ? 0.16 : 0.1)))
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .keyboardShortcut("q")
            .onHover { overQuit = $0 }
        }
        .padding(14)
        .frame(width: 232)
    }

    private var separator: some View {
        Divider().frame(height: 48)
    }
}

@main
struct StayAwakeApp: App {
    @StateObject private var caffeine = Caffeine()

    var body: some Scene {
        MenuBarExtra {
            Panel(caffeine: caffeine)
        } label: {
            Image(nsImage: icon)
        }
        .menuBarExtraStyle(.window)
    }

    // Menu bar icon: green cup when on, grey when off.
    private var icon: NSImage {
        let on = caffeine.isActive
        let base = NSImage(systemSymbolName: "cup.and.saucer.fill",
                           accessibilityDescription: nil) ?? NSImage()
        let color: NSColor = on ? .systemGreen : .systemGray
        let image = base.withSymbolConfiguration(
            NSImage.SymbolConfiguration(paletteColors: [color])) ?? base
        image.isTemplate = false
        image.accessibilityDescription = on ? "StayAwake on" : "StayAwake off"
        return image
    }
}
