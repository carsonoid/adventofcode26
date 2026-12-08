import 'dart:convert';
import 'dart:io';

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
        pStart = int.parse(l.split("Password start: ").last);
      case var l when l.startsWith("Password length: "):
        pLength = int.parse(l.split("Password length: ").last);
    }
  }

  print("Seed: $seed, Password start: $pStart, Password length: $pLength");

  var code = seed.split("");
  final minLength = pStart + pLength;
  var i = 0;
  while (code.length < minLength) {
    code.addAll(code.sublist(i, i * 2 + 1).reversed);
    i++;
  }
  print(code.sublist(pStart - 1, pStart + pLength - 1).join());
}
