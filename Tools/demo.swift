import SwiftUI

let size = CGSize(width: 860, height: 430)
let model = Model()
func port(_ number: Int, _ pid: Int32, _ process: String, _ folder: String) -> Port {
    Port(number: number, pid: pid, process: process, folder: "/demo/\(folder)", isSystem: false)
}
let ports = [port(3000, 1, "node", "web-shop"), port(4321, 2, "node", "blog"), port(5432, 3, "postgres", "shop-database"),
             port(8000, 4, "python3", "old-experiment")]

MainActor.assumeIsolated {
    renderCard("Portbar", "See what runs on which port,\nand stop it.")
    render(size: size, seconds: 9.5, still: 3, to: CommandLine.arguments[1]) { t in
        let open = ramp(t, 1.5, 0.25) * (1 - ramp(t, 8.9, 0.25))
        model.ports = t < 5.9 || t > 9.2 ? ports : Array(ports.dropLast())
        model.confirming = t > 4.7 && t < 5.9 ? ports[3].id : nil
        var scene = Scene(size: size)
        scene.icons = [BarIcon(symbol: "network", active: open > 0.1), BarIcon(symbol: "wifi"), BarIcon(symbol: "battery.75percent")]
        scene.say([(0, "What's still\nrunning?"), (1.5, "Every port,\nby project."), (4.1, "Stop the one\nyou forgot."), (6.5, "Done.")], at: t)
        scene.panel = AnyView(Panel(model: model))
        scene.panelX = 484
        scene.panelOpacity = open
        let stop = CGPoint(x: 484 + 306, y: 46 + 62 + 44 * 3 + 28)
        scene.move([(0, CGPoint(x: 420, y: 330)), (1.3, scene.center(of: 0)), (3, CGPoint(x: 560, y: 180)), (4.5, stop), (6.1, stop), (7.1, CGPoint(x: 420, y: 330)),
                    (8.7, scene.center(of: 0))], clicks: [1.45, 4.65, 5.85, 8.85], at: t)
        return scene
    }
}
