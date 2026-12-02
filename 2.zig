const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const start = std.Io.Timestamp.now(io, .awake);

    const file = @embedFile("input_2");
    var waypoints_values: [0xFF]u8 = undefined;
    var waypoints_num: [0xFF]u16 = undefined;
    for ("roygbv", 0..6) |waypoint, i| {
        waypoints_values[waypoint] = @intCast(i);
        waypoints_num[waypoint] = 0;
    }

    var current_waypoint: u8 = 'r';
    var distance: u64 = 0;
    for (1..file.len - 1) |i| {
        const next_waypoint = file[i];
        waypoints_num[next_waypoint] += 1;
        if (waypoints_values[next_waypoint] > waypoints_values[current_waypoint]) {
            distance += waypoints_values[next_waypoint] - waypoints_values[current_waypoint];
        } else {
            distance += 6 - (waypoints_values[current_waypoint] - waypoints_values[next_waypoint]);
        }
        current_waypoint = next_waypoint;
    }

    const max_distance = blk: {
        var distance_travelled: u64 = 0;
        var jump_modifier: u8 = 1;
        for ("vbgyor") |waypoint| {
            if (waypoints_num[waypoint] == 0) {
                jump_modifier += 1;
                continue;
            }

            if (waypoint == 'r') {
                distance_travelled += waypoints_num[waypoint] * 6;
            } else {
                distance_travelled += (waypoints_num[waypoint] - 1) * 6 + (6 - jump_modifier);
                jump_modifier = 1;
            }
        }
        break :blk distance_travelled;
    };

    const end = std.Io.Timestamp.now(io, .awake);
    std.debug.print("nanoseconds taken for both parts: {any}\n", .{end.toNanoseconds() - start.toNanoseconds()});

    std.debug.print("distance travelled: {d}\n", .{distance});
    std.debug.print("max possible distance: {d}\n", .{max_distance});
}
