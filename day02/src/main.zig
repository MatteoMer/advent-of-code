const std = @import("std");
const day02 = @import("day02");
const Allocator = std.mem.Allocator;

pub fn ex01(alloc: Allocator, reader: *std.fs.File.Reader) !void {
    var line_writer = std.Io.Writer.Allocating.init(alloc);
    defer line_writer.deinit();
    var add: u64 = 0;

    while (reader.interface.streamDelimiter(&line_writer.writer, ',')) |_| {
        const line = line_writer.written();
        var split_iterator = std.mem.splitScalar(u8, line, '-');
        var start = try std.fmt.parseInt(u64, split_iterator.next() orelse return error.BadInput, 10);
        const end = try std.fmt.parseInt(u64, split_iterator.next() orelse return error.BadInput, 10);

        while (start <= end) : (start += 1) {
            var buf: [64]u8 = undefined;
            const s = try std.fmt.bufPrint(&buf, "{d}", .{start});

            if (s.len % 2 == 1) continue;
            const h_len = s.len / 2;
            const first_h = try std.fmt.parseInt(u64, s[0..h_len], 10);
            const second_h = try std.fmt.parseInt(u64, s[h_len..], 10);
            if (first_h == second_h) {
                add += start;
            }
        }

        line_writer.clearRetainingCapacity(); // empty the line buffer
        reader.interface.toss(1); // skip the newline
    } else |err| if (err != error.EndOfStream) return err;
    std.debug.print("addition of the illegal ids: {d}\n", .{add});
}

pub fn ex02(alloc: Allocator, reader: *std.fs.File.Reader) !void {
    var line_writer = std.Io.Writer.Allocating.init(alloc);
    defer line_writer.deinit();
    var add: u64 = 0;

    while (reader.interface.streamDelimiter(&line_writer.writer, ',')) |_| {
        const line = line_writer.written();
        var split_iterator = std.mem.splitScalar(u8, line, '-');
        var start = try std.fmt.parseInt(u64, split_iterator.next() orelse return error.BadInput, 10);
        const end = try std.fmt.parseInt(u64, split_iterator.next() orelse return error.BadInput, 10);
        std.debug.print("start: {d}, end: {d}\n", .{ start, end });

        while (start <= end) : (start += 1) {
            var buf: [64]u8 = undefined;
            const s = try std.fmt.bufPrint(&buf, "{d}", .{start});

            var lps: [32]u32 = undefined;
            @memset(&lps, 0);
            var len: u32 = 0;
            var i: u32 = 1;
            while (i < s.len) {
                if (s[i] == s[len]) {
                    len += 1;
                    lps[i] = len;
                    i += 1;
                } else if (len != 0) {
                    len = lps[len - 1];
                } else {
                    lps[i] = 0;
                    i += 1;
                }
            }
            if (len != 0) {
                const lps_len = lps[s.len - 1];
                const p = s.len - lps_len;
                if (s.len % p == 0) {
                    add += start;
                }
            }
        }

        line_writer.clearRetainingCapacity(); // empty the line buffer
        reader.interface.toss(1); // skip the newline
    } else |err| if (err != error.EndOfStream) return err;
    std.debug.print("addition of the illegal ids: {d}\n", .{add});
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    var file = try std.fs.cwd().openFile("./input", .{ .mode = .read_only });
    defer file.close();
    var buf: [1024]u8 = undefined;
    var reader = file.reader(&buf);

    //try ex01(&alloc, &reader);
    try ex02(alloc, &reader);
}
