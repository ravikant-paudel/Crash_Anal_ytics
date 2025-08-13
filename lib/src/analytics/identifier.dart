// Copyright (c) 2021. The Ravikant Authors. All rights reserved.

/// User's metadata to be set in crashlytics and analytics
class Identifier {
  final String mobile;
  final String userIdx;
  final String userName;
  final String deviceId;
  final String email;
  final String roles;

  Identifier({
    required this.mobile,
    required this.userIdx,
    required this.deviceId,
    required this.userName,
    required this.email,
    required this.roles,
  });

  Map<String, String> toJson({String? keyPrefix}) {
    final _keyPrefix = keyPrefix ?? '';
    return {
      '${_keyPrefix}mobile': mobile,
      '${_keyPrefix}user_idx': userIdx,
      '${_keyPrefix}user_name': userName,
      '${_keyPrefix}device_id': deviceId,
      '${_keyPrefix}email': email,
      '${_keyPrefix}roles': roles,
    };
  }
}
