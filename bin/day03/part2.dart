import 'dart:collection';
import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  var grid = Grid(lines);
  grid.print();
  solveGrid(grid);
}

void solveGrid(Grid g) {
  var count = 0;
  for (final topLeft in g) {
    if (topLeft.matches("#")) {
      for (var y = topLeft.y; y < g.width; y++) {
        for (var x = topLeft.x + 1; x < g.width; x++) {
          final topRight = g.get(x, y);
          if (topRight!.matches("#")) {
            final width = topRight.x - topLeft.x;
            final height = topRight.y - topLeft.y;
            final bottomLeft = g.get(topLeft.x - height, topLeft.y + width);
            if (bottomLeft == null) break;
            final bottomRight = g.get(
              bottomLeft.x + width,
              bottomLeft.y + height,
            );
            if (bottomRight == null) break;
            if ([
              topLeft,
              topRight,
              bottomLeft,
              bottomRight,
            ].every((e) => e.matches("#"))) {
              // square!
              count++;
            }
          }
        }
      }
    }
  }
  print("Count: $count");
}

class Point {
  int x, y;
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

  @override
  String toString() {
    return c;
  }
}

class Grid with Iterable<Point> {
  late int height, width;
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
