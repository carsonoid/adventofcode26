import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8);

  String seed = "";
  int pStart = 0;
  int pLength = 0;
  for (final line in lines) {
    switch (line) {
      case var l when l.startsWith("Seed: "):
        seed = l.split("Seed: ").last;
      case var l when l.startsWith("Password start: "):
        pStart = int.parse(l.split("Password start: ").last) + 100000000000000;
      case var l when l.startsWith("Password length: "):
        pLength = int.parse(l.split("Password length: ").last);
    }
  }

  print("Seed: $seed, Password start: $pStart, Password length: $pLength");
  final ret = [];
  for (var i = 0; i < pLength; i++) {
    ret.add(findChar(seed, pStart - 1 + i));
  }
  print(ret.join());
}

String findChar(String seed, int at) {
  var i = at;
  while (i >= seed.length) {
    final n = (sqrt(1 + 8 * (i - seed.length)).floor() - 1) ~/ 2;
    i = (2 * n - i + seed.length + n * (n + 1) / 2).floor();
  }
  return seed[i];
}
