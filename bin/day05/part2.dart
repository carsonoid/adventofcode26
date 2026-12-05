import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) {
  final file = File(arguments[0]);
  var buttons = file
      .readAsStringSync(encoding: utf8)
      .trim()
      .split(' ')
      .map((x) => Button.fromString(x))
      .toList();

  print(buttons);

  // Button.fromString("[3]").test();
  // Button.fromString("[*11]").test();
  // Button.fromString("[/7]").test(start: 118);
  // Button.fromString("[1->8]").test(start: 101);
  // Button.fromString("[oct]").test(start: 123);
  // Button.fromString("[bksp]").test(start: 26);
  // Button.fromString("[*2]").test(start: 4096);

  final Set<int> vals = {};

  dfs(vals, buttons, 0);

  print(vals);
  print(vals.reduce((value, element) => value + element));
}

void dfs(Set<int> vals, List<Button> buttons, int value) {
  final bool Function(Button) filterFunc = (value != 0)
      ? (_) => true
      : (e) => e.type == ButtonType.append || e.type == ButtonType.replace;

  for (final button in buttons.where(filterFunc)) {
    final next = button.operate(value);
    if (!vals.contains(next)) {
      vals.add(next);
      dfs(vals, buttons, next);
    }
  }
}

const debugEnabled = false;

void debug(String s) {
  if (debugEnabled) print(s);
}

enum ButtonType { append, multiply, divide, replace, octal, backspace }

class Button {
  final String original;
  final ButtonType type;
  final int? value;
  final String? replaceTarget;
  final String? replaceWith;

  new({
    required this.original,
    required this.type,
    this.value,
    this.replaceTarget,
    this.replaceWith,
  });

  factory Button.fromString(String v) {
    print('"$v"');
    final parts = v.split('')
      ..removeAt(0)
      ..removeLast();

    final original = parts.join("");

    switch (parts) {
      case [var a]:
        return Button(
          original: original,
          type: ButtonType.append,
          value: int.parse(a),
        );
      case ["*", var a, ...var rest]:
        return Button(
          original: original,
          type: ButtonType.multiply,
          value: int.parse(a + rest.join("")),
        );
      case ["/", var a, ...var rest]:
        return Button(
          original: original,
          type: ButtonType.divide,
          value: int.parse(a + rest.join("")),
        );
      case [var a, "-", ">", var b]:
        return Button(
          original: original,
          type: ButtonType.replace,
          replaceTarget: a,
          replaceWith: b,
        );
      case ["o", "c", "t"]:
        return Button(original: original, type: ButtonType.octal);
      case ["b", "k", "s", "p"]:
        return Button(original: original, type: ButtonType.backspace);
    }

    throw Exception("unknown type");
  }

  int operate(int cur) {
    final val = _operate(cur);
    return (val > 9999) ? cur : val;
  }

  int _operate(int cur) {
    switch (type) {
      case ButtonType.append:
        if (cur == 0) {
          return value!;
        }
        return int.parse(cur.toString() + value.toString());
      case ButtonType.multiply:
        return cur * value!;
      case ButtonType.divide:
        return (cur / value!).toInt();
      case ButtonType.replace:
        return int.parse(
          cur.toString().replaceAll(replaceTarget!, replaceWith!),
        );
      case ButtonType.octal:
        return cur.parseOctal();
      case ButtonType.backspace:
        if (cur == 0) return 0;
        final parts = cur.toString().split('')..removeLast();
        final result = parts.join('');
        if (result.isEmpty) return 0;
        return int.parse(result);
    }
  }

  void test({int? start}) {
    var value = start ?? 0;
    for (var i = 0; i < 2; i++) {
      value = operate(value);
    }
    print(value);
  }

  @override
  String toString() {
    // return "$original ${type.toString().split(".").last.toUpperCase()}";
    return original;
  }
}

extension Octal on int {
  int parseOctal() {
    if (this == 0) return 0;

    var octalNumber = this;

    var result = "";
    while (octalNumber > 0) {
      int remainder = octalNumber % 8;
      octalNumber = octalNumber ~/ 8;
      result = remainder.toString() + result;
    }
    return int.parse(result);
  }
}
