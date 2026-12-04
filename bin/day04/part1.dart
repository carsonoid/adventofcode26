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

String solveBarcode(Barcode bc) {
  print("solve $bc starting at ${bc.startSize}");
  for (var size = bc.startSize; size <= bc.value.length; size++) {
    final result = solveBarcodeWithSize(bc, size);
    if (result != null) return result;
  }
  throw StateError("No solution found for barcode $bc");
}

String? solveBarcodeWithSize(Barcode bc, int size) {
  final result = <String>[];

  print("=== test size $size");
  // collect all chars every 'size' and make sure they all agree
  for (var col = 0; col < size; col++) {
    var pos = col;
    final chars = <String>[];
    while (pos <= bc.value.length - 1) {
      chars.add(bc.value[pos]);
      pos += size;
    }
    stdout.write(chars);
    if (chars.where((e) => e != "?").toSet().length <= 1) {
      print(" agree");
      result.add(chars.firstWhere((e) => e != "?", orElse: () => "*"));
    } else {
      print(" no agree");
      return null;
    }
  }

  return result.join("");
}

class Barcode {
  final String value;
  final int startSize;

  Barcode(String v)
    : value = v,
      startSize = max(v.split('').where((e) => e != '?').toSet().length, 1);

  @override
  String toString() {
    return value;
  }
}
