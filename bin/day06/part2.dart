import 'dart:collection';
import 'dart:convert';
import 'dart:io';

typedef Graph = Map<int, List<int>>;

typedef Grid = List<List<int>>;

class Point {
  int x, y, value;

  new(this.x, this.y, this.value);

  @override
  String toString() => 'Point({x: $x, y: $y}, $value)';
}

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  final graph = Graph();
  for (final line in lines) {
    final [aStr, conns] = line.split('-');
    final a = int.parse(aStr);
    for (final bStr in conns.split(',')) {
      final b = int.parse(bStr);
      graph.putIfAbsent(a, () => []).add(b);
      graph.putIfAbsent(b, () => []).add(a);
    }
  }

  final grid = buildGrid(graph);

  // only 4 possible orientations
  // original
  // rotated clockwise 3 times
  // flipped vertical
  // flipped vertical and rotated clockwise 3 times
  for (final orientation in [
    grid,
    rotateGridClockwise(grid),
    rotateGridClockwise(rotateGridClockwise(grid)),
    rotateGridClockwise(rotateGridClockwise(rotateGridClockwise(grid))),
    flipGridVertical(grid),
    rotateGridClockwise(flipGridVertical(grid)),
    rotateGridClockwise(rotateGridClockwise(flipGridVertical(grid))),
    rotateGridClockwise(
      rotateGridClockwise(rotateGridClockwise(flipGridVertical(grid))),
    ),
  ]) {
    testGrid(orientation);
  }
}

void testGrid(Grid grid) {
  final p1 = findInGrid(grid, 1);
  final p2 = findInGrid(grid, 2);
  final p3 = findInGrid(grid, 3);

  final dx = 47 - p1.x;
  final dy = 30 - p1.y;

  if (p2.x + dx == 29 &&
      p2.y + dy == 59 &&
      p3.x + dx == 56 &&
      p3.y + dy == 35) {
    final answer = findInGrid(grid, 2026);
    print('${answer.x + dx},${answer.y + dy}');
  }
}

Grid rotateGridClockwise(Grid grid) {
  final height = grid.length;
  final width = grid[0].length;
  final newGrid = List.generate(width, (_) => List.filled(height, 0));
  for (var (y, row) in grid.indexed) {
    for (var (x, v) in row.indexed) {
      newGrid[x][height - y - 1] = v;
    }
  }
  return newGrid;
}

Grid rotateGridCounterClockwise(Grid grid) {
  final height = grid.length;
  final width = grid[0].length;
  final newGrid = List.generate(width, (_) => List.filled(height, 0));
  for (var (y, row) in grid.indexed) {
    for (var (x, v) in row.indexed) {
      newGrid[width - x - 1][y] = v;
    }
  }
  return newGrid;
}

Grid flipGridVertical(Grid grid) {
  final height = grid.length;
  final width = grid[0].length;
  final newGrid = List.generate(height, (_) => List.filled(width, 0));
  for (var (y, row) in grid.indexed) {
    for (var (x, v) in row.indexed) {
      newGrid[height - y - 1][x] = v;
    }
  }
  return newGrid;
}

Point findInGrid(Grid grid, int value) {
  for (var (y, row) in grid.indexed) {
    for (var (x, v) in row.indexed) {
      if (v == value) {
        return Point(x, y, value);
      }
    }
  }
  throw Exception("Value $value not found in grid");
}

void printGrid(Grid grid) {
  for (final row in grid) {
    print(row);
  }
}

Grid buildGrid(Graph graph) {
  // find a start corner (first node with list size 2)
  final start = graph.entries
      .toList()
      .where((element) => element.value.length == 2)
      .first;

  // follow edge until we come back to start
  var (x, y) = (0, 0);
  var (width, height) = (0, 0);

  final seen = <int>{};
  final edges = <Point>[];
  final queue = Queue<int>();
  var turns = -1;
  queue.add(start.key);
  while (queue.isNotEmpty) {
    final cur = queue.removeFirst();
    if (seen.contains(cur)) continue;
    seen.add(cur);
    final neighbors = graph[cur]!;

    final p = Point(x, y, cur);
    edges.add(p);

    if (neighbors.length == 2) {
      turns++;
    }

    // handle incr based on turns
    switch (turns) {
      case 0:
        x++;
      case 1:
        width = x + 1;
        y++;
      case 2:
        height = y + 1;
        x--;
      case 3:
        y--;
    }

    // queue first neighbor of cur that isn't seen and has < 4 conns
    for (final n in neighbors) {
      if (seen.contains(n)) continue;
      final numConns = graph[n]!.length;
      if (numConns > 3) continue;
      queue.add(n);
      break;
    }
  }

  final grid = List.generate(height, (_) => List.filled(width, 0));

  for (final p in edges) {
    grid[p.y][p.x] = p.value;
  }

  for (var (y, row) in grid.indexed) {
    for (var (x, value) in row.indexed) {
      final unplaced = graph[value]!.where((n) => !seen.contains(n));
      if (unplaced.isNotEmpty) {
        grid[y + 1][x] = unplaced.first;
        seen.add(unplaced.first);
      }
    }
  }

  return grid;
}
