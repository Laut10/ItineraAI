import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../models/message.dart';

final chatProvider =
    AsyncNotifierProviderFamily<ChatNotifier, List<Message>, String>(
        ChatNotifier.new);

class ChatNotifier extends FamilyAsyncNotifier<List<Message>, String> {
  io.Socket? _socket;

  @override
  Future<List<Message>> build(String tripId) async {
    ref.onDispose(() => _socket?.disconnect());
    final messages = await _loadHistory(tripId);
    await _connectSocket(tripId);
    return messages;
  }

  Future<List<Message>> _loadHistory(String tripId) async {
    final data = await DioClient.instance
        .get<List<dynamic>>(ApiConstants.messages(tripId));
    final msgs = data.map((e) => Message.fromJson(e as Map<String, dynamic>)).toList();
    return msgs.reversed.toList();
  }

  Future<void> _connectSocket(String tripId) async {
    final token = await SecureStorage.instance.getAccessToken();
    final baseUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');

    _socket = io.io(
      '$baseUrl/chat',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .build(),
    );

    _socket!.onConnect((_) {
      _socket!.emit('join-trip', {'tripId': tripId});
    });

    _socket!.on('new-message', (data) {
      final message = Message.fromJson(data as Map<String, dynamic>);
      state = AsyncData([...state.valueOrNull ?? [], message]);
    });
  }

  void sendMessage(String tripId, String content) {
    _socket?.emit('send-message', {'tripId': tripId, 'content': content});
  }
}
