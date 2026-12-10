import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/network_connection.dart';
import 'package:moumou/services/network/network_client.dart';
import 'package:moumou/services/network/smb_client.dart';
import 'package:moumou/utils/error_codes.dart';

void main() {
  test('SmbClient.connect 使用自定义端口而非硬编码 445', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    expect(server.port, isNot(NetworkProtocol.smb.defaultPort));

    final connected = Completer<bool>();
    final sub = server.listen((socket) async {
      if (!connected.isCompleted) connected.complete(true);
      socket.listen((_) {}, onError: (Object _) {});
      try {
        // 构造 36 字节的 SMB1 帧头（NetBIOS length=32 < 33），让
        // SmbTransport._negotiatePeek 立即终止协商，避免等待 3s 读超时。
        final invalidReply = Uint8List(36)
          ..[3] = 32
          ..[4] = 0xFF
          ..[5] = 0x53 // 'S'
          ..[6] = 0x4D // 'M'
          ..[7] = 0x42; // 'B'
        socket.add(invalidReply);
        await socket.flush();
        await socket.close();
      } catch (_) {
        // 忽略对端提前断开导致的写异常
      }
    });
    addTearDown(sub.cancel);

    final client = SmbClient(
      NetworkConnection(
        name: 'custom-port-smb',
        protocol: NetworkProtocol.smb,
        host: InternetAddress.loopbackIPv4.address,
        port: server.port,
        username: 'user',
        password: 'password',
      ),
    );

    NetworkClientException? caught;
    try {
      await client.connect();
    } on NetworkClientException catch (e) {
      caught = e;
    }

    expect(
      await connected.future.timeout(const Duration(seconds: 2)),
      isTrue,
      reason: '应连接到指定的自定义端口而非默认 445',
    );
    expect(caught, isNotNull);
    expect(caught!.code, NetworkErrorCode.smbServerMessage);
    expect(caught.args['message'], contains(':${server.port}'));
  });
}
