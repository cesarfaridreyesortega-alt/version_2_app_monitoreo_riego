import 'dart:io';
import 'dart:convert';

void main() async {
  final file = File('build_out.txt');
  if (!await file.exists()) return;
  
  try {
    // Attempt utf16-le
    final bytes = await file.readAsBytes();
    final str = utf8.decode(bytes, allowMalformed: true);
    final lines = str.split('\n');
    bool inError = false;
    for (int i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.contains('Error') || line.contains('error')) {
          inError = true;
          print('---');
          print(line);
        } else if (inError && line.trim().isNotEmpty) {
          print(line);
        } else if (inError && line.trim().isEmpty) {
          inError = false;
        }
    }
  } catch(e) {
     print(e);
  }
}
