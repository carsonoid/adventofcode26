import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main(List<String> arguments) {
  final file = File(arguments[0]);
  final barcodes = file
      .readAsLinesSync(encoding: utf8)
      .map((line) => Barcode(line))
      .toList();

  var total = 0;
  for (final bc in barcodes) {
    print("");
    final ideal = solveBarcode(bc);
    print("$bc solved best by $ideal");
    total += ideal.length;
  }
  print("Total: $total");
}

final values = "roygbv".split("");

String solveBarcode(Barcode bc) {
  print("solve $bc starting at ${bc.startSize}");
  for (var size = bc.startSize; size <= bc.value.length; size++) {
    final result = solveBarcodeWithSize(bc, size);
    if (result != "") {
      return result;
    }
  }
  throw Exception("No solution found for barcode $bc");
}

String solveBarcodeWithSize(Barcode bc, int size) {
  var result = [];

  print("=== test size $size");
  // collect all chars every 'size' and make sure they all agree
  for (var col = 0; col < size; col++) {
    var pos = col;
    var chars = [];
    while (pos <= bc.value.length - 1) {
      chars.add(bc.value.elementAt(pos));
      pos += size;
    }
    stdout.write(chars);
    if (chars.where((e) => e != "?").toSet().length <= 1) {
      print(" agree");
      result.add(chars.firstWhere((e) => e != "?", orElse: () => "*"));
    } else {
      print(" no agree");
      return "";
    }
  }

  return result.join("");
}

final wildcard = '?'.codeUnitAt(0);

class Barcode {
  late List<String> value;
  late int startSize;

  Barcode(String v) {
    value = v.split('');
    startSize = max(value.where((e) => e != '?').toSet().length, 1);
  }

  // bool test(String code) {
  //   print("test $code for $value");
  //   var pos = 0;
  //   var codePos = 0;
  //   while (pos <= value.length - 1) {
  //     final next = value.codeUnitAt(pos);
  //     final nextCode = code.codeUnitAt(codePos);
  //     if (next != wildcard && next != nextCode) {
  //       return false;
  //     }
  //     pos++;
  //     codePos = (codePos + 1) % code.length;
  //   }

  //   return true;
  // }

  @override
  String toString() {
    return value.join("");
  }
}
