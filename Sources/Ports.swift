import Foundation

struct Port: Identifiable, Equatable {
    let number: Int
    let pid: Int32
    let process: String
    let folder: String?
    let isSystem: Bool
    var id: String { "\(pid):\(number)" }
}

enum Ports {
    /// Listening TCP ports of the current user.
    static func scan() -> [Port] {
        let lsof = Process()
        lsof.executableURL = URL(fileURLWithPath: "/usr/sbin/lsof")
        lsof.arguments = ["-nP", "-iTCP", "-sTCP:LISTEN", "-Fpn"]
        let pipe = Pipe()
        lsof.standardOutput = pipe
        lsof.standardError = FileHandle.nullDevice
        guard (try? lsof.run()) != nil else { return [] }
        let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        lsof.waitUntilExit()
        return parse(output).map { pid, number in
            let path = executable(pid)
            return Port(number: number, pid: pid, process: (path as NSString).lastPathComponent,
                        folder: workingFolder(pid),
                        isSystem: path.hasPrefix("/System/") || path.hasPrefix("/usr/libexec/"))
        }
        .sorted { ($0.number, $0.pid) < ($1.number, $1.pid) }
    }

    /// Reads lsof's field output: "p<pid>" lines, each followed by its "n<address>:<port>" lines.
    static func parse(_ output: String) -> [(Int32, Int)] {
        var pid: Int32 = 0
        var seen = Set<String>()
        var result: [(Int32, Int)] = []
        for line in output.split(separator: "\n") {
            if line.first == "p" { pid = Int32(line.dropFirst()) ?? 0 }
            // One port often listens on both IPv4 and IPv6. List it once.
            if line.first == "n", pid > 0, let text = line.split(separator: ":").last, let port = Int(text),
               seen.insert("\(pid):\(port)").inserted {
                result.append((pid, port))
            }
        }
        return result
    }

    private static func executable(_ pid: Int32) -> String {
        var buffer = [CChar](repeating: 0, count: 4096)
        return proc_pidpath(pid, &buffer, 4096) > 0 ? String(cString: buffer) : "Unknown"
    }

    /// The folder a server was started in is usually its project.
    private static func workingFolder(_ pid: Int32) -> String? {
        var info = proc_vnodepathinfo()
        let size = Int32(MemoryLayout<proc_vnodepathinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDVNODEPATHINFO, 0, &info, size) == size else { return nil }
        let path = withUnsafeBytes(of: &info.pvi_cdir.vip_path) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
        return path.isEmpty || path == "/" ? nil : path
    }
}
