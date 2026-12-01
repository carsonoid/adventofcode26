import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  final ids = <String, int>{};

  for (var line in lines) {
    ids.update(line, (count) => count + 1, ifAbsent: () => 1);
  }
  print(ids);

  final counts = ids.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  print(
    int.parse(counts[0].key) *
        int.parse(counts[1].key) *
        int.parse(counts[2].key),
  );
}
