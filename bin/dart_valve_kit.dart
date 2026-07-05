import 'package:dart_valve_kit/dart_valve_kit.dart' as dart_valve_kit;

void main(List<String> arguments) {
  final vtf = dart_valve_kit.VTFFile.fromFile('file');

  print(vtf.header);
  print('${vtf.height}, ${vtf.width}');
}
