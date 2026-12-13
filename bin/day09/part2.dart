import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);
  final grid = Grid(lines);

  var updated = true;

  while (updated) {
    print("LOOP");
    grid.print();
    updated = false;

    for (final p in grid.where((p) => p.c == ".")) {
      final newTrace = place(p);
      if (newTrace != null) {
        updated = true;
        grid.update(p.x, p.y, newTrace);
      }
    }
    print("");
  }
  grid.print();

  print("");
  grid.printPretty();

  print("");
  print(printTime(grid));
}

int printTime(Grid grid) {
  var t = 0;

  for (final p in grid) {
    final fx = p.x * 1000;
    final fy = p.y;
    final f = 1 + (fx + fy);

    switch (p.c) {
      case "|":
        t += 2 * f;
      case "-":
        t += 3 * f;
      case "F":
        t += 5 * f;
      case "7":
        t += 7 * f;
      case "L":
        t += 11 * f;
      case "J":
        t += 13 * f;
    }
  }

  return t;
}

final connectsToUp = {"L", "J", "|"};
final connectsToDown = {"F", "7", "|"};
final connectsToLeft = {"J", "7", "-"};
final connectsToRight = {"F", "L", "-"};

final blocksFromAbove = {"#", "L", "J", "-"};
final blocksFromBelow = {"#", "F", "7", "-"};
final blocksFromLeft = {"#", "J", "7", "|"};
final blocksFromRight = {"#", "F", "L", "|"};

final doesNotConnectUp = {"F", "7", "-"};
final doesNotConnectDown = {"L", "J", "-"};
final doesNotConnectLeft = {"F", "L", "|"};
final doesNotConnectRight = {"J", "7", "|"};

String? place(Point p) {
  var above = p.up()?.c ?? "#";
  var below = p.down()?.c ?? "#";
  var leftOf = p.left()?.c ?? "#";
  var rightOf = p.right()?.c ?? "#";

  var possible = {"F", "7", "J", "L", "-", "|"};

  // filter out impossible candidates based on surrounding walls
  if (blocksFromAbove.contains(above)) possible.removeAll(connectsToUp);
  if (blocksFromBelow.contains(below)) possible.removeAll(connectsToDown);
  if (blocksFromLeft.contains(leftOf)) possible.removeAll(connectsToLeft);
  if (blocksFromRight.contains(rightOf)) possible.removeAll(connectsToRight);

  // filter out impossible candidates based on required connections
  if (connectsToDown.contains(above)) possible.removeAll(doesNotConnectUp);
  if (connectsToUp.contains(below)) possible.removeAll(doesNotConnectDown);
  if (connectsToRight.contains(leftOf)) possible.removeAll(doesNotConnectLeft);
  if (connectsToLeft.contains(rightOf)) possible.removeAll(doesNotConnectRight);

  if (possible.length == 2) {
    possible = possible.where((candidate) {
      // check open sides, if both lead to traces then follow one open side to
      // see if you reach the other withough going through p
      switch (candidate) {
        case "F":
          if (connectsToLeft.contains(rightOf) && wouldCloseLoop(p.right()!, Dir.left, p.down()!)) return false;
          if (connectsToUp.contains(below) && wouldCloseLoop(p.down()!, Dir.up, p.right()!)) return false;
        case "7":
          if (connectsToRight.contains(leftOf) && wouldCloseLoop(p.left()!, Dir.right, p.down()!)) return false;
          if (connectsToUp.contains(below) && wouldCloseLoop(p.down()!, Dir.up, p.left()!)) return false;
        case "L":
          if (connectsToRight.contains(leftOf) && wouldCloseLoop(p.left()!, Dir.right, p.up()!)) return false;
          if (connectsToLeft.contains(rightOf) && wouldCloseLoop(p.right()!, Dir.left, p.up()!)) return false;
        case "J":
          if (connectsToDown.contains(above) && wouldCloseLoop(p.up()!, Dir.down, p.left()!)) return false;
          if (connectsToRight.contains(leftOf) && wouldCloseLoop(p.left()!, Dir.right, p.up()!)) return false;
        case "-":
          if (connectsToRight.contains(leftOf) && wouldCloseLoop(p.left()!, Dir.right, p.right()!)) return false;
          if (connectsToLeft.contains(rightOf) && wouldCloseLoop(p.right()!, Dir.left, p.left()!)) return false;
        case "|":
          if (connectsToDown.contains(above) && wouldCloseLoop(p.up()!, Dir.down, p.down()!)) return false;
          if (connectsToUp.contains(below) && wouldCloseLoop(p.down()!, Dir.up, p.up()!)) return false;
      }

      return true;
    }).toSet();
  }

  possible.removeWhere((candidate) => createsOddDotRegion(p, candidate));

  // print("${p.verbose()}: $possible");

  if (possible.length == 1) {
    return possible.first;
  }

  return null;
}

enum Dir { up, down, left, right }

bool wouldCloseLoop(Point p, Dir from, Point t) {
  // print("FOLLOW: ${p.verbose()}");

  final seen = <Point>{};

  while (true) {
    // print(p.verbose());

    if (p == t) {
      // print("REACHED TARGET: ${p.verbose()}");
      return true;
    }

    if (seen.contains(p)) {
      // print("LOOP DETECTED: ${p.verbose()}");
      return false;
    }
    seen.add(p);

    if ([".", "#"].contains(p.c)) {
      // print("STOP: ${p.verbose()}");
      return false;
    }

    // follow the trace
    switch ((p.c, from)) {
      case ("F", Dir.down):
        p = p.right()!;
        from = Dir.left;
      case ("F", Dir.right):
        p = p.down()!;
        from = Dir.up;
      case ("7", Dir.left):
        p = p.down()!;
        from = Dir.up;
      case ("7", Dir.down):
        p = p.left()!;
        from = Dir.right;
      case ("J", Dir.left):
        p = p.up()!;
        from = Dir.down;
      case ("J", Dir.up):
        p = p.left()!;
        from = Dir.right;
      case ("L", Dir.up):
        p = p.right()!;
        from = Dir.left;
      case ("L", Dir.right):
        p = p.up()!;
        from = Dir.down;
      case ("-", Dir.left):
        p = p.right()!;
        from = Dir.left;
      case ("-", Dir.right):
        p = p.left()!;
        from = Dir.right;
      case ("|", Dir.up):
        p = p.down()!;
        from = Dir.up;
      case ("|", Dir.down):
        p = p.up()!;
        from = Dir.down;
      case _:
        throw Exception("Unknown trace at ${p.verbose()} with source $from");
    }
  }
}

// I'm done with this day and this is the last bit I couldn't quite figure out
// so credit to the LLM for writing this bit.Although I did do some cleanup myself.
bool createsOddDotRegion(Point p, String candidate) {
  final original = p.c;
  p.c = candidate;

  try {
    final seen = <Point>{};

    // Only regions touching the tentative placement can change their boundary count.
    for (final start in p.neighbors().where((point) => point.c == ".")) {
      if (!seen.add(start)) continue;

      final pending = <Point>[start];
      var connections = 0;

      while (pending.isNotEmpty) {
        final point = pending.removeLast();

        if (connectsToDown.contains(point.up()?.c)) connections++;
        if (connectsToUp.contains(point.down()?.c)) connections++;
        if (connectsToRight.contains(point.left()?.c)) connections++;
        if (connectsToLeft.contains(point.right()?.c)) connections++;

        for (final neighbor in point.neighbors()) {
          if (neighbor.c == "." && seen.add(neighbor)) pending.add(neighbor);
        }
      }

      if (connections.isOdd) return true;
    }

    return false;
  } finally {
    p.c = original;
  }
}

class Point {
  final int x, y;
  String c;
  Grid g;

  new(this.g, this.x, this.y, this.c);

  bool matches(String v) {
    return v == c;
  }

  Point? left() => g.get(x - 1, y);
  Point? right() => g.get(x + 1, y);
  Point? up() => g.get(x, y - 1);
  Point? down() => g.get(x, y + 1);
  List<Point> neighbors() {
    final neighbors = <Point>[];
    if (left() != null) neighbors.add(left()!);
    if (right() != null) neighbors.add(right()!);
    if (up() != null) neighbors.add(up()!);
    if (down() != null) neighbors.add(down()!);
    return neighbors;
  }

  String verbose() {
    return "Point(x: $x, y: $y, c: $c)";
  }

  @override
  String toString() {
    return c;
  }
}

class Grid with Iterable<Point> {
  late final int height, width;
  List<List<Point>> rows = [];

  Grid(List<String> lines) {
    height = lines.length;
    width = lines.isEmpty ? 0 : lines[0].length;
    for (final (y, line) in lines.indexed) {
      if (line == "") {
        return;
      }

      final row = <Point>[];
      for (final (x, c) in line.split('').indexed) {
        row.add(Point(this, x, y, c));
      }
      rows.add(row);
    }
  }

  Point? get(int x, y) {
    if (y < 0 || y >= rows.length || x < 0 || x >= rows[y].length) {
      return null;
    }
    return rows[y][x];
  }

  void update(int x, y, String v) {
    rows[y][x].c = v;
  }

  void print() {
    for (final (row) in rows) {
      for (final (point) in row) {
        stdout.write(point.c);
      }
      stdout.write("\n");
    }
  }

  void printPretty() {
    for (final (row) in rows) {
      for (final (point) in row) {
        var c = point.c;
        switch (c) {
          case "#":
            c = "█";
          case ".":
            c = " ";
          case "7":
            c = "┐";
          case "F":
            c = "┌";
          case "L":
            c = "└";
          case "J":
            c = "┘";
          case "-":
            c = "─";
          case "|":
            c = "│";
        }
        stdout.write(c);
      }
      stdout.write("\n");
    }
  }

  @override
  Iterator<Point> get iterator => rows.expand((row) => row).iterator;
}
