import 'dart:convert';
import 'dart:io';

final pattern = <String>["r", "o", "y", "g", "b", "v"];

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  for (final input in lines) {
    var counts = <String, int>{};
    for (var next in input.trim().split('')) {
      counts.update(next, (value) => value + 1, ifAbsent: () => 1);
    }
    print(counts);

    var total = 0;
    for (final e in counts.entries) {
      print("${e.key}: ${e.value}");
      total += e.value * 6;
      total -= 1;
    }
    print(total);
  }
}
