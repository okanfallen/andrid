import 'package:idle_rpg/data/data.dart';

class RemoteSaveDataSourceImpl implements RemoteSaveDataSource {
  @override
  Future<Map<String, dynamic>?> read() async {
    return null;
  }

  @override
  Future<void> write(Map<String, dynamic> data) async {}

  @override
  Future<void> delete() async {}
}
