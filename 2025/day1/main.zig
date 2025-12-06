// const builtin = @import("builtin");
const std = @import("std");

fn nextLine(reader: *std.Io.Reader) !?[]const u8 {
    const line = (try reader.takeDelimiter(
        '\n',
    )) orelse return null;
    // trim annoying windows-only carriage return character
    if (@import("builtin").os.tag == .windows) {
        return std.mem.trimRight(u8, line, "\r");
    } else {
        return line;
    }
}

pub fn main() !void {
    const argv = std.os.argv;
    const argc = argv.len;

    if (argc != 2) {
        std.log.err("Incorrect number of arguments!\nUsage: <prog> <input file>\n", .{});

        return;
    }

    const filename: []const u8 = std.mem.span(argv[1]);

    var io = std.Io.Threaded.init_single_threaded;
    defer io.deinit();
    // var ioio = io.io();

    var file = try std.fs.cwd().openFile(filename, .{ .mode = .read_only });
    defer file.close();

    var buffor: [200]u8 = undefined;

    // Buffered reader
    var input: std.fs.File.Reader = file.reader(io.io(), &buffor);

    var answer: u32 = 0;
    var currentAngle: u32 = 50;

    while (try nextLine(&input.interface)) |line| {
        if (line.len < 2) {
            std.log.err("Incorrect input!\n", .{});
            return;
        }

        var rotation = try std.fmt.parseInt(u32, line[1..], 10);
        answer += rotation / 100;
        rotation %= 100;

        if (line[0] == 'R') {
            if (rotation + currentAngle >= 100) {
                answer += 1;
            }
            currentAngle = (currentAngle + rotation) % 100;
        } else if (line[0] == 'L') {
            if (currentAngle <= rotation and currentAngle != 0) {
                answer += 1;
            }
            currentAngle = (currentAngle + 100 - (rotation % 100)) % 100;
        }
        // std.debug.print("Answer is {d}, rotation angle: {d}\n", .{ answer, currentAngle });
        // std.debug.print("Read rotation angle: {d}\n", .{rotation});
    }

    std.debug.print("Answer is {d}\n", .{answer});
}
