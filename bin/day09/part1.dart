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

String? place(Point p) {
  var up = p.up()?.c ?? "#";
  var down = p.down()?.c ?? "#";
  var left = p.left()?.c ?? "#";
  var right = p.right()?.c ?? "#";

  bool knownBlocked, knownConnected;

  // F
  knownBlocked = ({"#", "L", "J", "-"}.contains(up) && {"#", "7", "J", "|"}.contains(left));
  knownConnected = ({"-", "7", "J"}.contains(right) && {"|", "J", "L"}.contains(down));
  if (knownBlocked || knownConnected) {
    return "F";
  }

  // 7
  knownBlocked = ({"#", "L", "J", "-"}.contains(up) && {"#", "L", "F", "|"}.contains(right));
  knownConnected = ({"-", "F", "L"}.contains(left) && {"|", "J", "L"}.contains(down));
  if (knownBlocked || knownConnected) {
    return "7";
  }

  // J
  knownBlocked = ({"#", "F", "7", "-"}.contains(down) && {"#", "L", "F", "|"}.contains(right));
  knownConnected = ({"-", "F", "L"}.contains(left) && {"|", "7", "F"}.contains(up));
  if (knownBlocked || knownConnected) {
    return "J";
  }

  // L
  knownBlocked = ({"#", "F", "7", "-"}.contains(down) && {"#", "J", "7", "|"}.contains(left));
  knownConnected = ({"-", "7", "J"}.contains(right) && {"|", "7", "F"}.contains(up));
  if (knownBlocked || knownConnected) {
    return "L";
  }

  // -
  knownBlocked = ({"#", "J", "L", "-"}.contains(up) && {"#", "7", "F", "-"}.contains(down));
  knownConnected = ({"-", "F", "L"}.contains(left) && {"-", "7", "J"}.contains(right));
  if (knownBlocked || knownConnected) {
    return "-";
  }

  // |
  knownBlocked = ({"#", "J", "7", "|"}.contains(left) && {"#", "F", "L", "|"}.contains(right));
  knownConnected = ({"|", "F", "7"}.contains(up) && {"|", "L", "J"}.contains(down));
  if (knownBlocked || knownConnected) {
    return "|";
  }

  return null;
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

  @override
  Iterator<Point> get iterator => rows.expand((row) => row).iterator;
}
