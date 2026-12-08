import 'dart:collection';
import 'dart:convert';
import 'dart:io';

typedef Vec = (int, int);

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  final instructions = <String, String>{};
  for (final line in lines) {
    final parts = line.split(' ');
    instructions[parts.first] = parts.sublist(1, parts.length).join(' ');
  }

  final pos = resolveInstruction("SHOVEL", instructions);
  print("${pos.$1},${pos.$2}");
}

Vec resolveInstruction(String start, Map<String, String> instructions) {
  final positions = <String, Vec>{};
  final queue = Queue<String>();
  queue.add(start);

  while (queue.isNotEmpty) {
    final key = queue.removeLast();
    stdout.write("$key ");

    switch (instructions[key]!.split(" ")) {
      case ["is", "at", var s]:
        print("is at $s");
        final parts = s.split(",").map(int.parse).toList();
        positions[key] = (parts[0], parts[1]);

      case ["is", var d, "from", var ref]:
        print("is $d from $ref");

        final refPos = positions[ref];
        if (refPos == null) {
          queue.add(key);
          queue.add(ref);
          continue;
        }

        final deltaParts = d.split(",").map(int.parse).toList();
        positions[key] = (refPos.$1 + deltaParts[0], refPos.$2 + deltaParts[1]);

      case ["is", "between", var p1, "and", var p2]:
        print("is between $p1 and $p2");
        final pos1 = positions[p1];
        if (pos1 == null) {
          queue.add(key);
          queue.add(p1);
          continue;
        }

        final pos2 = positions[p2];
        if (pos2 == null) {
          queue.add(key);
          queue.add(p2);
          continue;
        }

        // find between port and set key to it
        final x = (pos1.$1 + pos2.$1) / 2;
        final y = (pos1.$2 + pos2.$2) / 2;
        positions[key] = (x.truncate(), y.truncate());

      case _:
        throw Exception("unmatched input");
    }
  }

  return positions[start]!;
}
