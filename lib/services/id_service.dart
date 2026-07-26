class IdService {
  static String next() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }
}
