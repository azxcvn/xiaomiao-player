import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/models/network_connection.dart';
import 'package:moumou/services/network/network_client.dart';
import 'package:moumou/services/network/smb_client.dart';
import 'package:moumou/utils/error_codes.dart';

/// SMB 客户端连接自定义端口（非 445）的回归测试：
/// 应用层必须把 NetworkConnection.port 透传到 smb_connect，fork 的
/// SmbTransport 也必须按该端口建立 socket，而不是硬编码 445。
void main() {
  test('SmbClient.connect 连接到配置的自定义端口', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final customPort = server.port;
    expect(customPort, isNot(NetworkProtocol.smb.defaultPort));

    final connected = Completer<bool>();
    final sub = server.listen((socket) async {
      if (!connected.isCompleted) connected.complete(true);
      socket.listen((_) {}, onError: (Object _) {});
      try {
        // 回一个非法 SMB1 帧头让协商尽快失败，避免测试等满超时。
        final invalidReply = Uint8List(36)
          ..[3] = 32
          ..[4] = 0xFF
          ..[5] = 0x53
          ..[6] = 0x4D
          ..[7] = 0x42;
        socket.add(invalidReply);
        await socket.flush();
        await socket.close();
      } catch (_) {
        // 对端提前断开时忽略写异常
      }
    });
    addTearDown(sub.cancel);

    final client = SmbClient(
      NetworkConnection(
        name: 'custom-port-smb',
        protocol: NetworkProtocol.smb,
        host: InternetAddress.loopbackIPv4.address,
        port: customPort,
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
      reason: '应该连到配置的自定义端口，而不是默认 445',
    );
    expect(caught, isNotNull);
    expect(caught!.code, NetworkErrorCode.smbServerMessage);
    expect(caught.args['message'], contains(':$customPort'));
  });
}
