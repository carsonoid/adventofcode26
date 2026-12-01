import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  var ids = <String, int>{};

  for (var line in lines) {
    var count = ids[line];
    count ??= 0;
    count++;
    ids[line] = count;
  }
  print(ids);

  var counts = <(String, int)>[];
  ids.forEach((key, value) {
    counts.add((key, value));
  });

  counts.sort((a, b) => b.$2.compareTo(a.$2));

  print(
    int.parse(counts[0].$1) * int.parse(counts[1].$1) * int.parse(counts[2].$1),
  );
}
