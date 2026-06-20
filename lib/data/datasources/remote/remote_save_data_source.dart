abstract class RemoteSaveDataSource {
  Future<Map<String, dynamic>?> read();
  Future<void> write(Map<String, dynamic> data);
  Future<void> delete();
}
