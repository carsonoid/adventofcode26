import 'dart:convert';
import 'dart:io';

typedef Vec = (int, int);

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final lines = file.readAsLinesSync(encoding: utf8).map((e) => e.split(" "));

  final script = StringBuffer();
  script.write("""
(declare-sort Point 0)
(declare-fun x (Point) Real)
(declare-fun y (Point) Real)

(define-fun between ((p Point) (a Point) (b Point)) Bool
  (and
    (= (* 2 (x p)) (+ (x a) (x b)))
    (= (* 2 (y p)) (+ (y a) (y b)))))
""");

  final points = <String>{};
  for (final parts in lines) {
    points.add(parts.first);

    switch (parts.sublist(1)) {
      case ["is", "at", var _]:
        continue;

      case ["is", var _, "from", var ref]:
        points.add(ref);

      case ["is", "between", var p1, "and", var p2]:
        print("is between $p1 and $p2");
        points.add(p1);
        points.add(p2);

      case _:
        throw Exception("unmatched input");
    }
  }

  for (final point in points) {
    script.writeln("(declare-const $point Point)");
  }

  for (final parts in lines) {
    switch (parts.sublist(1)) {
      case ["is", "at", var s]:
        print("is at $s");
        final [x, y] = s.split(",");
        script.writeln("(assert (= (x ${parts.first}) $x))");
        script.writeln("(assert (= (y ${parts.first}) $y))");

      case ["is", var d, "from", var ref]:
        print("is $d from $ref");
        final [x, y] = d.split(",").map((e) => e.replaceAll("+", "")).toList();
        script.writeln("(assert (= (x ${parts.first}) (+ (x $ref) $x)))");
        script.writeln("(assert (= (y ${parts.first}) (+ (y $ref) $y)))");

      case ["is", "between", var p1, "and", var p2]:
        print("is between $p1 and $p2");
        script.writeln("(assert (between ${parts.first} $p1 $p2))");

      case _:
        throw Exception("unmatched input");
    }
  }

  script.writeln();
  script.writeln("(check-sat)");
  script.writeln("(get-value ((x X) (y X)))");

  final argDir = file.parent;
  final scriptPath = argDir.uri.resolve("test.z3").toFilePath();

  File(scriptPath).writeAsStringSync(script.toString());

  final process = Process.runSync("z3", [scriptPath]);
  print(process.stdout);

  final parts = process.stdout.split(" ");
  final x = parts[2].split(".").first;
  final y = parts[5].split(".").first;
  print("$x,$y");
}
