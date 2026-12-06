import 'dart:collection';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';

typedef Graph = Map<String, List<String>>;

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  final graph = Graph();
  for (final line in lines) {
    final [a, conns] = line.split('-');
    for (final b in conns.split(',')) {
      graph.putIfAbsent(a, () => []).add(b);
      graph.putIfAbsent(b, () => []).add(a);
    }
  }

  print(graph);

  // find all corner (nodes with list size 2)
  final cornerNodes = graph.entries
      .toList()
      .where((element) => element.value.length == 2)
      .toList();
  final corners = cornerNodes.map((e) => e.key).toList();
  print(cornerNodes);
  print(corners);

  // find node with shortest total dist to all other nodes
  var shortest = "";
  var shortestDist = -1;
  for (final node in graph.keys) {
    final dist = totalDist(graph, node);
    if (dist < shortestDist || shortestDist == -1) {
      shortest = node;
      shortestDist = dist;
    }
  }
  print(shortest);
}

int totalDist(Graph graph, String start) {
  final seen = <String>{};
  final dists = <String, int>{};
  final q = Queue<(String, int)>();
  q.add((start, 0));
  while (q.isNotEmpty) {
    var (cur, dist) = q.removeFirst();
    if (seen.contains(cur)) continue;
    seen.add(cur);
    dists[cur] = dist;
    for (final n in graph[cur]!) {
      q.add((n, dist + 1));
    }
  }

  return dists.values.reduce((value, element) => value + element);
}
