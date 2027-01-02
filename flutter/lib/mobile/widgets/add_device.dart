import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/formatter/id_formatter.dart';
import 'package:flutter_hbb/common/widgets/dialog.dart';
import 'package:get/get.dart';

import '../../common.dart';
import '../../models/platform_model.dart';

/// A machine typed into [addDeviceDialog] that has not been reached yet.
///
/// The core only keeps machines it has connected to at least once, so the name
/// and password wait here, in memory only, for the first successful login. The
/// core then stores the password encrypted, as its own "Remember password" does.
class PendingDevice {
  PendingDevice(this.id, this.name, this._password);

  final String id;
  final String name;
  String? _password;

  static PendingDevice? current;

  /// The password for [id], handed out once so that a wrong one falls back to
  /// the usual password prompt instead of being retried forever.
  static String? takePassword(String id) {
    final device = current;
    if (device == null || device.id != id) return null;
    final password = device._password;
    device._password = null;
    return password;
  }

  /// Call once [id] is connected: gives the saved machine its name.
  static Future<void> onConnected(String id) async {
    final device = current;
    if (device == null || device.id != id) return;
    current = null;
    if (device.name.isNotEmpty) {
      await bind.mainSetPeerAlias(id: id, alias: device.name);
    }
  }
}

void addDeviceDialog(BuildContext pageContext) {
  final name = TextEditingController();
  final id = IDTextEditingController();
  final password = TextEditingController();
  var idError = '';
  var passwordError = '';
  gFFI.dialogManager.show((setState, close, context) {
    submit() async {
      final peerId = id.id.replaceAll(' ', '');
      final pwd = password.text.trim();
      setState(() {
        idError = peerId.isEmpty ? translate('Empty') : '';
        passwordError = pwd.isEmpty ? translate('Empty Password') : '';
      });
      if (peerId.isEmpty || pwd.isEmpty) return;
      close();
      // An older saved password would be tried first and hide the new one.
      if (await bind.mainPeerExists(id: peerId)) {
        await bind.mainForgetPassword(id: peerId);
      }
      PendingDevice.current = PendingDevice(peerId, name.text.trim(), pwd);
      if (pageContext.mounted) connect(pageContext, peerId);
    }

    return CustomAlertDialog(
      title: Text(translate('Add device')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: name,
            autofocus: true,
            decoration: InputDecoration(labelText: translate('Name')),
          ),
          TextField(
            controller: id,
            inputFormatters: [IDTextInputFormatter()],
            keyboardType: TextInputType.visiblePassword,
            decoration: InputDecoration(
                labelText: translate('Remote ID'),
                errorText: idError.isEmpty ? null : idError),
          ).marginOnly(top: 8),
          PasswordWidget(
            controller: password,
            autoFocus: false,
            errorText: passwordError.isEmpty ? null : passwordError,
          ).marginOnly(top: 8),
          Text(translate('add_device_tip'),
                  style: Theme.of(context).textTheme.bodySmall)
              .marginOnly(top: 12),
        ],
      ),
      actions: [
        dialogButton('Cancel', onPressed: close, isOutline: true),
        dialogButton('Connect', onPressed: submit),
      ],
      onSubmit: submit,
      onCancel: close,
    );
  });
}
