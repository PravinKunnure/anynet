class FormData {
  final Map<String, dynamic> fields;
  final Map<String, List<int>> files; // key: filename, value: bytes

  FormData({this.fields = const {}, this.files = const {}});
}
