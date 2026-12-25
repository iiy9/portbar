// Run with ./Tests/run.sh.
import Darwin
import Foundation

func check(_ ok: Bool, _ name: String) { print(ok ? "ok   \(name)" : "FAIL \(name)"); if !ok { failures += 1 } }
var failures = 0

let parsed = Ports.parse("p12\nf3\nn*:3000\nf4\nn[::1]:3000\nn127.0.0.1:9229\np40\nn*:3000\n")
check(parsed.map { "\($0.0):\($0.1)" } == ["12:3000", "12:9229", "40:3000"], "lsof output, IPv4 and IPv6 merged")
let ports = Ports.scan()
let expected = Int(CommandLine.arguments[1])!
let server = ports.first { $0.number == expected }
check(server != nil, "finds a real server")
check(server?.folder.map { ($0 as NSString).lastPathComponent } == "demo-project", "names its project folder")
check(server?.isSystem == false, "not marked as system")

exit(failures == 0 ? 0 : 1)
