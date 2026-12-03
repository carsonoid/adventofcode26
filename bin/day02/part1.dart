import 'dart:convert';
import 'dart:io';

final pattern = <String>["r", "o", "y", "g", "b", "v"];

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  for (final input in lines) {
    var cur = "r";
    var count = 0;
    for (var next in input.trim().split('')) {
      final dist = getDist(cur, next);
      print("$cur to $next is $dist");
      count += dist;
      cur = next;
    }
    print(count);
  }
}

int getDist(String cur, String next) {
  if (cur == next) {
    return pattern.length;
  }

  final ci = pattern.indexOf(cur);
  final ni = pattern.indexOf(next);
  if (ci > ni) {
    return 6 + ni - ci;
  }
  return ni - ci;
}
