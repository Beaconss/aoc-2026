const std = @import("std");

const Id = struct {
    value: u32 = 0,
    seen_count: u32 = 0,
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    const start = std.Io.Timestamp.now(io, .awake);

    var input: std.ArrayList(u32) = .empty;
    defer input.deinit(init.gpa);

    const file_embed = @embedFile("input");
    var token = std.mem.tokenizeSequence(u8, file_embed, "\n");
    _ = token.next();
    while (token.next()) |line| {
        try input.append(init.gpa, try std.fmt.parseInt(u32, line, 10));
    }

    var seen_ids: std.AutoHashMap(u32, u32) = .init(init.gpa); //key = id.value, value = id.seen_count
    defer seen_ids.deinit();
    var most_common_ids: [3]Id = @splat(.{});
    var least_common_ids: [3]Id = @splat(.{ .seen_count = std.math.maxInt(u32) });
    for (input.items) |id| {
        const seen_id = try seen_ids.getOrPut(id);
        if (!seen_id.found_existing) seen_id.value_ptr.* = 0;
        seen_id.value_ptr.* += 1;
    }

    var seen_ids_iterator = seen_ids.iterator();
    while (seen_ids_iterator.next()) |seen_id| {
        for (0..3) |i| {
            update_most_common: {
                if (most_common_ids[i].seen_count < seen_id.value_ptr.*) {
                    for (0..3) |j| {
                        if (i != j and (seen_id.key_ptr.* == most_common_ids[j].value or most_common_ids[j].seen_count < most_common_ids[i].seen_count)) break :update_most_common;
                    }
                    most_common_ids[i].value = seen_id.key_ptr.*;
                    most_common_ids[i].seen_count = seen_id.value_ptr.*;
                }
            }

            update_least_common: {
                if (least_common_ids[i].seen_count > seen_id.value_ptr.*) {
                    for (0..3) |j| {
                        if (i != j and (seen_id.key_ptr.* == least_common_ids[j].value or least_common_ids[j].seen_count > least_common_ids[i].seen_count)) break :update_least_common;
                    }
                    least_common_ids[i].value = seen_id.key_ptr.*;
                    least_common_ids[i].seen_count = seen_id.value_ptr.*;
                }
            }
        }
    }

    const result_most_common: u64 = most_common_ids[0].value * most_common_ids[1].value * most_common_ids[2].value;
    const result_least_common: u64 = least_common_ids[0].value * least_common_ids[1].value * least_common_ids[2].value;

    const end = std.Io.Timestamp.now(io, .awake);
    std.debug.print("nanoseconds taken: {any}\n", .{end.toNanoseconds() - start.toNanoseconds()});

    std.debug.print("most common ids: {d}, {d}, {d}, seen: {d}, {d}, {d}\nresult: {d}\n", .{ most_common_ids[0].value, most_common_ids[1].value, most_common_ids[2].value, most_common_ids[0].seen_count, most_common_ids[1].seen_count, most_common_ids[2].seen_count, result_most_common });
    std.debug.print("least common ids: {d}, {d}, {d}, seen: {d}, {d}, {d}\nresult: {d}\n", .{ least_common_ids[0].value, least_common_ids[1].value, least_common_ids[2].value, least_common_ids[0].seen_count, least_common_ids[1].seen_count, least_common_ids[2].seen_count, result_least_common });
}
